import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../config/api_config.dart';
import '../../core/utils/logger.dart';
import '../../domain/repositories/auth_repository_interface.dart';
import '../api/api_client.dart';
import '../api/api_exceptions.dart';
import '../models/auth/auth_response.dart';
import '../models/auth/login_request.dart';
import '../models/auth/register_request.dart';
import '../services/token_service.dart';

/// Provider for AuthRepository
final authRepositoryProvider = Provider<IAuthRepository>((ref) {
  final apiClient = ref.watch(apiClientProvider);
  final tokenService = ref.watch(tokenServiceProvider);
  return AuthRepository(apiClient: apiClient, tokenService: tokenService);
});

/// Implementation of authentication repository
class AuthRepository implements IAuthRepository {
  final ApiClient _apiClient;
  final TokenService _tokenService;

  AuthRepository({
    required ApiClient apiClient,
    required TokenService tokenService,
  })  : _apiClient = apiClient,
        _tokenService = tokenService;

  @override
  Future<AuthResponse> register(RegisterRequest request) async {
    try {
      AppLogger.info('Registering user: ${request.email}');

      final response = await _apiClient.post(
        ApiConfig.registerEndpoint,
        service: ApiService.auth,
        data: request.toJson(),
      );

      if (response.statusCode == 201) {
        final authResponse = AuthResponse.fromJson(
          response.data as Map<String, dynamic>,
        );

        // Save tokens
        await _saveAuthResponse(authResponse);

        AppLogger.info('User registered successfully: ${authResponse.user.id}');
        return authResponse;
      }

      throw _handleErrorResponse(response.statusCode, response.data);
    } on ApiException {
      rethrow;
    } catch (e, stackTrace) {
      AppLogger.error('Registration failed', e, stackTrace);
      rethrow;
    }
  }

  @override
  Future<AuthResponse> login(LoginRequest request) async {
    try {
      AppLogger.info('Logging in user: ${request.email}');

      final response = await _apiClient.post(
        ApiConfig.loginEndpoint,
        service: ApiService.auth,
        data: request.toJson(),
      );

      if (response.statusCode == 200) {
        final authResponse = AuthResponse.fromJson(
          response.data as Map<String, dynamic>,
        );

        // Save tokens
        await _saveAuthResponse(authResponse);

        AppLogger.info('User logged in successfully: ${authResponse.user.id}');
        return authResponse;
      }

      throw _handleErrorResponse(response.statusCode, response.data);
    } on ApiException {
      rethrow;
    } catch (e, stackTrace) {
      AppLogger.error('Login failed', e, stackTrace);
      rethrow;
    }
  }

  @override
  Future<AuthResponse> refreshToken(String refreshToken) async {
    try {
      AppLogger.info('Refreshing access token');

      final response = await _apiClient.post(
        ApiConfig.refreshTokenEndpoint,
        service: ApiService.auth,
        data: RefreshTokenRequest(refreshToken: refreshToken).toJson(),
      );

      if (response.statusCode == 200) {
        final authResponse = AuthResponse.fromJson(
          response.data as Map<String, dynamic>,
        );

        // Save new tokens
        await _saveAuthResponse(authResponse);

        AppLogger.info('Token refreshed successfully');
        return authResponse;
      }

      throw _handleErrorResponse(response.statusCode, response.data);
    } on ApiException {
      rethrow;
    } catch (e, stackTrace) {
      AppLogger.error('Token refresh failed', e, stackTrace);
      rethrow;
    }
  }

  @override
  Future<void> logout() async {
    try {
      AppLogger.info('Logging out user');

      final refreshToken = await _tokenService.getRefreshToken();

      if (refreshToken != null) {
        try {
          await _apiClient.post(
            ApiConfig.logoutEndpoint,
            service: ApiService.auth,
            data: LogoutRequest(refreshToken: refreshToken).toJson(),
          );
        } catch (e) {
          // Continue with local logout even if server call fails
          AppLogger.warning('Server logout failed, continuing with local logout');
        }
      }

      // Clear local tokens
      await _tokenService.deleteTokens();

      AppLogger.info('User logged out successfully');
    } catch (e, stackTrace) {
      AppLogger.error('Logout failed', e, stackTrace);
      // Still clear tokens on error
      await _tokenService.deleteTokens();
      rethrow;
    }
  }

  @override
  Future<UserResponse> getCurrentUser() async {
    try {
      AppLogger.info('Getting current user');

      final response = await _apiClient.get(
        ApiConfig.meEndpoint,
        service: ApiService.auth,
      );

      if (response.statusCode == 200) {
        final userResponse = UserResponse.fromJson(
          response.data as Map<String, dynamic>,
        );

        AppLogger.info('Got current user: ${userResponse.id}');
        return userResponse;
      }

      throw _handleErrorResponse(response.statusCode, response.data);
    } on ApiException {
      rethrow;
    } catch (e, stackTrace) {
      AppLogger.error('Get current user failed', e, stackTrace);
      rethrow;
    }
  }

  @override
  Future<UserResponse> updateCurrentUser(UpdateUserRequest request) async {
    try {
      AppLogger.info('Updating current user');

      final response = await _apiClient.put(
        ApiConfig.meEndpoint,
        service: ApiService.auth,
        data: request.toJson(),
      );

      if (response.statusCode == 200) {
        final userResponse = UserResponse.fromJson(
          response.data as Map<String, dynamic>,
        );

        AppLogger.info('User updated successfully: ${userResponse.id}');
        return userResponse;
      }

      throw _handleErrorResponse(response.statusCode, response.data);
    } on ApiException {
      rethrow;
    } catch (e, stackTrace) {
      AppLogger.error('Update user failed', e, stackTrace);
      rethrow;
    }
  }

  @override
  Future<void> deleteCurrentUser() async {
    try {
      AppLogger.info('Deleting current user');

      final response = await _apiClient.delete(
        ApiConfig.meEndpoint,
        service: ApiService.auth,
      );

      if (response.statusCode == 204) {
        // Clear local tokens
        await _tokenService.deleteTokens();
        AppLogger.info('User deleted successfully');
        return;
      }

      throw _handleErrorResponse(response.statusCode, response.data);
    } on ApiException {
      rethrow;
    } catch (e, stackTrace) {
      AppLogger.error('Delete user failed', e, stackTrace);
      rethrow;
    }
  }

  @override
  Future<bool> isAuthenticated() async {
    return _tokenService.hasValidTokens();
  }

  @override
  Future<bool> isTokenExpired() async {
    return _tokenService.isTokenExpired();
  }

  @override
  Future<void> clearAuthData() async {
    await _tokenService.deleteTokens();
  }

  /// Save authentication response to secure storage
  Future<void> _saveAuthResponse(AuthResponse authResponse) async {
    await _tokenService.saveRawTokens(
      accessToken: authResponse.accessToken,
      refreshToken: authResponse.refreshToken,
      expiresAt: authResponse.expiresAt,
    );
  }

  /// Convert error response to appropriate exception
  ApiException _handleErrorResponse(int? statusCode, dynamic data) {
    String message = 'An error occurred';
    List<ValidationError>? validationErrors;

    if (data is Map<String, dynamic>) {
      message = data['message'] as String? ?? message;

      if (data['details'] != null && data['details'] is List) {
        validationErrors = (data['details'] as List)
            .map((e) => ValidationError.fromJson(e as Map<String, dynamic>))
            .toList();
      }
    }

    switch (statusCode) {
      case 400:
        return BadRequestException(
          message: message,
          statusCode: statusCode,
          data: data,
          validationErrors: validationErrors,
        );
      case 401:
        return UnauthorizedException(
          message: message,
          statusCode: statusCode,
          data: data,
        );
      case 403:
        return ForbiddenException(
          message: message,
          statusCode: statusCode,
          data: data,
        );
      case 404:
        return NotFoundException(
          message: message,
          statusCode: statusCode,
          data: data,
        );
      case 409:
        return ConflictException(
          message: message,
          statusCode: statusCode,
          data: data,
        );
      default:
        return UnknownException(
          message: message,
          statusCode: statusCode,
          data: data,
        );
    }
  }
}
