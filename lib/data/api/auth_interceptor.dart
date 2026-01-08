import 'package:dio/dio.dart';

import '../../config/api_config.dart';
import '../../core/utils/logger.dart';
import '../services/token_service.dart';

/// Interceptor that adds authentication token to requests
class AuthInterceptor extends Interceptor {
  final TokenService _tokenService;

  /// List of endpoints that don't require authentication
  static const List<String> _publicEndpoints = [
    ApiConfig.loginEndpoint,
    ApiConfig.registerEndpoint,
    ApiConfig.refreshTokenEndpoint,
  ];

  AuthInterceptor(this._tokenService);

  @override
  void onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    // Check if this is a public endpoint
    final isPublicEndpoint = _publicEndpoints.any(
      (endpoint) => options.path.contains(endpoint),
    );

    if (isPublicEndpoint) {
      AppLogger.debug('Skipping auth for public endpoint: ${options.path}');
      handler.next(options);
      return;
    }

    try {
      // Get access token
      final accessToken = await _tokenService.getAccessToken();

      if (accessToken != null && accessToken.isNotEmpty) {
        options.headers[ApiConfig.authorizationHeader] =
            '${ApiConfig.bearerPrefix} $accessToken';
        AppLogger.debug('Added auth token to request: ${options.path}');
      } else {
        AppLogger.warning('No access token available for: ${options.path}');
      }

      // Add session ID for tracking
      final sessionId = await _tokenService.getOrCreateSessionId();
      options.headers[ApiConfig.sessionIdHeader] = sessionId;

    } catch (e, stackTrace) {
      AppLogger.error('Error adding auth token', e, stackTrace);
    }

    handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    // Log auth-related errors
    if (err.response?.statusCode == 401) {
      AppLogger.warning(
        'Unauthorized request: ${err.requestOptions.path}',
      );
    } else if (err.response?.statusCode == 403) {
      AppLogger.warning(
        'Forbidden request: ${err.requestOptions.path}',
      );
    }

    handler.next(err);
  }
}
