import 'dart:async';
import 'package:dio/dio.dart';

import '../../config/api_config.dart';
import '../../core/utils/logger.dart';
import '../services/token_service.dart';
import 'api_exceptions.dart';

/// Callback type for handling authentication failure (e.g., redirect to login)
typedef OnAuthFailure = void Function();

/// Interceptor that automatically refreshes expired tokens
///
/// Flow:
/// 1. Request fails with 401 Unauthorized
/// 2. Check if we have a refresh token
/// 3. If yes, attempt to refresh the access token
/// 4. If refresh succeeds, retry the original request with new token
/// 5. If refresh fails, clear tokens and notify auth failure
class RefreshTokenInterceptor extends Interceptor {
  final Dio _dio;
  final TokenService _tokenService;
  final OnAuthFailure? _onAuthFailure;

  // Flag to prevent multiple simultaneous refresh attempts
  bool _isRefreshing = false;

  // Queue of requests waiting for token refresh
  final List<_PendingRequest> _pendingRequests = [];

  // Lock for thread safety
  final _refreshLock = Completer<bool>();

  RefreshTokenInterceptor(
    this._dio,
    this._tokenService, {
    OnAuthFailure? onAuthFailure,
  }) : _onAuthFailure = onAuthFailure;

  @override
  void onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    // Proactively refresh token if it's about to expire
    // Skip for refresh endpoint to avoid infinite loop
    if (!options.path.contains(ApiConfig.refreshTokenEndpoint)) {
      final isExpired = await _tokenService.isTokenExpired();
      if (isExpired) {
        AppLogger.info('Token expired, attempting proactive refresh');
        final refreshed = await _attemptTokenRefresh();
        if (refreshed) {
          // Update the request with new token
          final newToken = await _tokenService.getAccessToken();
          if (newToken != null) {
            options.headers[ApiConfig.authorizationHeader] =
                '${ApiConfig.bearerPrefix} $newToken';
          }
        }
      }
    }

    handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    // Only handle 401 Unauthorized errors
    if (err.response?.statusCode != 401) {
      handler.next(err);
      return;
    }

    // Don't try to refresh if we're already on the refresh endpoint
    if (err.requestOptions.path.contains(ApiConfig.refreshTokenEndpoint)) {
      AppLogger.warning('Refresh token request failed');
      await _handleAuthFailure();
      handler.next(err);
      return;
    }

    // Don't retry if we've already tried to refresh for this request
    if (err.requestOptions.extra['retried'] == true) {
      AppLogger.warning('Already retried request after refresh');
      handler.next(err);
      return;
    }

    AppLogger.info('Received 401, attempting token refresh');

    // Attempt to refresh the token
    final refreshed = await _attemptTokenRefresh();

    if (refreshed) {
      // Retry the original request with new token
      try {
        final response = await _retryRequest(err.requestOptions);
        handler.resolve(response);
        return;
      } catch (retryError) {
        if (retryError is DioException) {
          handler.next(retryError);
        } else {
          handler.next(err);
        }
        return;
      }
    } else {
      // Refresh failed, handle auth failure
      await _handleAuthFailure();
      handler.reject(
        DioException(
          requestOptions: err.requestOptions,
          error: const TokenRefreshException(),
          type: DioExceptionType.unknown,
        ),
      );
    }
  }

  /// Attempt to refresh the access token
  Future<bool> _attemptTokenRefresh() async {
    // If already refreshing, wait for result
    if (_isRefreshing) {
      AppLogger.debug('Waiting for ongoing refresh');
      return _waitForRefresh();
    }

    _isRefreshing = true;

    try {
      final refreshToken = await _tokenService.getRefreshToken();

      if (refreshToken == null || refreshToken.isEmpty) {
        AppLogger.warning('No refresh token available');
        return false;
      }

      AppLogger.info('Attempting token refresh');

      // Create a separate Dio instance without interceptors to avoid loops
      final refreshDio = Dio(
        BaseOptions(
          baseUrl: ApiConfig.authBaseUrl,
          connectTimeout: ApiConfig.connectTimeout,
          receiveTimeout: ApiConfig.receiveTimeout,
          headers: {
            ApiConfig.contentTypeHeader: ApiConfig.applicationJson,
          },
        ),
      );

      final response = await refreshDio.post(
        ApiConfig.refreshTokenEndpoint,
        data: {'refreshToken': refreshToken},
      );

      if (response.statusCode == 200) {
        final data = response.data as Map<String, dynamic>;

        // Save new tokens
        await _tokenService.saveRawTokens(
          accessToken: data['accessToken'] as String,
          refreshToken: data['refreshToken'] as String,
          expiresAt: data['expiresAt'] as String?,
        );

        AppLogger.info('Token refresh successful');

        // Notify pending requests
        _completePendingRequests(true);

        return true;
      }

      AppLogger.warning('Token refresh failed: ${response.statusCode}');
      _completePendingRequests(false);
      return false;

    } catch (e, stackTrace) {
      AppLogger.error('Token refresh error', e, stackTrace);
      _completePendingRequests(false);
      return false;
    } finally {
      _isRefreshing = false;
    }
  }

  /// Wait for an ongoing refresh to complete
  Future<bool> _waitForRefresh() async {
    final completer = Completer<bool>();
    _pendingRequests.add(_PendingRequest(completer));

    return completer.future.timeout(
      const Duration(seconds: 30),
      onTimeout: () {
        AppLogger.warning('Refresh wait timeout');
        return false;
      },
    );
  }

  /// Complete all pending requests with refresh result
  void _completePendingRequests(bool success) {
    for (final request in _pendingRequests) {
      if (!request.completer.isCompleted) {
        request.completer.complete(success);
      }
    }
    _pendingRequests.clear();
  }

  /// Retry the original request with new token
  Future<Response> _retryRequest(RequestOptions options) async {
    // Get new access token
    final newToken = await _tokenService.getAccessToken();

    if (newToken == null || newToken.isEmpty) {
      throw DioException(
        requestOptions: options,
        error: const TokenRefreshException(),
        type: DioExceptionType.unknown,
      );
    }

    // Update request with new token
    options.headers[ApiConfig.authorizationHeader] =
        '${ApiConfig.bearerPrefix} $newToken';

    // Mark as retried to prevent infinite loops
    options.extra['retried'] = true;

    AppLogger.info('Retrying request: ${options.path}');

    // Retry the request
    return _dio.fetch(options);
  }

  /// Handle authentication failure (clear tokens and notify)
  Future<void> _handleAuthFailure() async {
    AppLogger.warning('Authentication failed, clearing tokens');

    await _tokenService.deleteTokens();

    // Notify the app to redirect to login
    _onAuthFailure?.call();
  }
}

/// Represents a pending request waiting for token refresh
class _PendingRequest {
  final Completer<bool> completer;

  _PendingRequest(this.completer);
}
