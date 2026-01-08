import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../config/api_config.dart';
import '../../core/utils/logger.dart';
import '../services/token_service.dart';
import 'api_exceptions.dart';
import 'auth_interceptor.dart';
import 'refresh_token_interceptor.dart';

/// Service type enum to determine which base URL to use
enum ApiService {
  auth,
  content,
}

/// Provider for ApiClient
final apiClientProvider = Provider<ApiClient>((ref) {
  final tokenService = ref.watch(tokenServiceProvider);
  return ApiClient(tokenService: tokenService);
});

/// Callback for auth failure to trigger app-level logout
typedef OnAuthFailure = void Function();

/// Main API client for handling HTTP requests
class ApiClient {
  late final Dio _authDio;
  late final Dio _contentDio;
  final TokenService _tokenService;
  OnAuthFailure? _onAuthFailure;

  ApiClient({
    required TokenService tokenService,
    OnAuthFailure? onAuthFailure,
  })  : _tokenService = tokenService,
        _onAuthFailure = onAuthFailure {
    _authDio = _createDio(ApiConfig.authBaseUrl);
    _contentDio = _createDio(ApiConfig.contentBaseUrl);

    _setupInterceptors();
  }

  /// Set the auth failure callback (for logout handling)
  void setOnAuthFailure(OnAuthFailure callback) {
    _onAuthFailure = callback;
    // Recreate interceptors with new callback
    _setupInterceptors();
  }

  Dio _createDio(String baseUrl) {
    return Dio(
      BaseOptions(
        baseUrl: baseUrl,
        connectTimeout: ApiConfig.connectTimeout,
        receiveTimeout: ApiConfig.receiveTimeout,
        sendTimeout: ApiConfig.sendTimeout,
        headers: {
          ApiConfig.contentTypeHeader: ApiConfig.applicationJson,
        },
        validateStatus: (status) => status != null && status < 500,
      ),
    );
  }

  void _setupInterceptors() {
    // Clear existing interceptors
    _authDio.interceptors.clear();
    _contentDio.interceptors.clear();

    // Add interceptors to auth Dio
    _authDio.interceptors.addAll([
      _LoggingInterceptor(),
      AuthInterceptor(_tokenService),
      RefreshTokenInterceptor(
        _authDio,
        _tokenService,
        onAuthFailure: _onAuthFailure,
      ),
    ]);

    // Add interceptors to content Dio
    _contentDio.interceptors.addAll([
      _LoggingInterceptor(),
      AuthInterceptor(_tokenService),
      RefreshTokenInterceptor(
        _contentDio,
        _tokenService,
        onAuthFailure: _onAuthFailure,
      ),
    ]);
  }

  /// Get the appropriate Dio instance based on service type
  Dio _getDio(ApiService service) {
    switch (service) {
      case ApiService.auth:
        return _authDio;
      case ApiService.content:
        return _contentDio;
    }
  }

  /// Perform a GET request
  Future<Response<T>> get<T>(
    String path, {
    ApiService service = ApiService.content,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
  }) async {
    try {
      final response = await _getDio(service).get<T>(
        path,
        queryParameters: queryParameters,
        options: options,
        cancelToken: cancelToken,
      );
      return response;
    } on DioException catch (e) {
      throw ApiExceptionMapper.fromDioException(e);
    }
  }

  /// Perform a POST request
  Future<Response<T>> post<T>(
    String path, {
    ApiService service = ApiService.content,
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
  }) async {
    try {
      final response = await _getDio(service).post<T>(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
        cancelToken: cancelToken,
      );
      return response;
    } on DioException catch (e) {
      throw ApiExceptionMapper.fromDioException(e);
    }
  }

  /// Perform a PUT request
  Future<Response<T>> put<T>(
    String path, {
    ApiService service = ApiService.content,
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
  }) async {
    try {
      final response = await _getDio(service).put<T>(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
        cancelToken: cancelToken,
      );
      return response;
    } on DioException catch (e) {
      throw ApiExceptionMapper.fromDioException(e);
    }
  }

  /// Perform a DELETE request
  Future<Response<T>> delete<T>(
    String path, {
    ApiService service = ApiService.content,
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
  }) async {
    try {
      final response = await _getDio(service).delete<T>(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
        cancelToken: cancelToken,
      );
      return response;
    } on DioException catch (e) {
      throw ApiExceptionMapper.fromDioException(e);
    }
  }

  /// Perform a PATCH request
  Future<Response<T>> patch<T>(
    String path, {
    ApiService service = ApiService.content,
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
  }) async {
    try {
      final response = await _getDio(service).patch<T>(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
        cancelToken: cancelToken,
      );
      return response;
    } on DioException catch (e) {
      throw ApiExceptionMapper.fromDioException(e);
    }
  }

  /// Get the token service for direct access
  TokenService get tokenService => _tokenService;

  /// Create Options with custom headers
  Options createOptions({
    Map<String, dynamic>? headers,
    String? contentType,
    ResponseType? responseType,
  }) {
    return Options(
      headers: headers,
      contentType: contentType,
      responseType: responseType,
    );
  }
}

/// Interceptor for logging requests and responses
class _LoggingInterceptor extends Interceptor {
  final Stopwatch _stopwatch = Stopwatch();

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    _stopwatch.reset();
    _stopwatch.start();

    AppLogger.request(
      method: options.method,
      url: '${options.baseUrl}${options.path}',
      headers: _sanitizeHeaders(options.headers),
      body: options.data,
    );

    handler.next(options);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    _stopwatch.stop();

    AppLogger.response(
      statusCode: response.statusCode,
      url: response.requestOptions.uri.toString(),
      body: response.data,
      responseTime: _stopwatch.elapsedMilliseconds,
    );

    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    _stopwatch.stop();

    AppLogger.networkError(
      method: err.requestOptions.method,
      url: err.requestOptions.uri.toString(),
      error: err.message ?? err.error?.toString() ?? 'Unknown error',
      statusCode: err.response?.statusCode,
    );

    handler.next(err);
  }

  /// Remove sensitive data from headers for logging
  Map<String, dynamic> _sanitizeHeaders(Map<String, dynamic> headers) {
    final sanitized = Map<String, dynamic>.from(headers);

    // Mask authorization token
    if (sanitized.containsKey(ApiConfig.authorizationHeader)) {
      final auth = sanitized[ApiConfig.authorizationHeader] as String?;
      if (auth != null && auth.length > 20) {
        sanitized[ApiConfig.authorizationHeader] =
            '${auth.substring(0, 15)}...***';
      }
    }

    return sanitized;
  }
}
