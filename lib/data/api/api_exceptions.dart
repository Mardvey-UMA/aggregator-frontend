import 'package:dio/dio.dart';

/// Base class for all API exceptions
abstract class ApiException implements Exception {
  final String message;
  final int? statusCode;
  final dynamic data;

  const ApiException({
    required this.message,
    this.statusCode,
    this.data,
  });

  @override
  String toString() => 'ApiException: $message (statusCode: $statusCode)';
}

/// Exception thrown when there's a network connectivity issue
class NetworkException extends ApiException {
  const NetworkException({
    super.message = 'Network connection failed. Please check your internet connection.',
    super.statusCode,
    super.data,
  });
}

/// Exception thrown when the request times out
class TimeoutException extends ApiException {
  const TimeoutException({
    super.message = 'Request timed out. Please try again.',
    super.statusCode,
    super.data,
  });
}

/// Exception thrown when the server returns a 400 Bad Request
class BadRequestException extends ApiException {
  final List<ValidationError>? validationErrors;

  const BadRequestException({
    super.message = 'Invalid request. Please check your input.',
    super.statusCode = 400,
    super.data,
    this.validationErrors,
  });
}

/// Exception thrown when the user is not authenticated (401)
class UnauthorizedException extends ApiException {
  const UnauthorizedException({
    super.message = 'Authentication required. Please log in again.',
    super.statusCode = 401,
    super.data,
  });
}

/// Exception thrown when the user doesn't have permission (403)
class ForbiddenException extends ApiException {
  const ForbiddenException({
    super.message = 'You don\'t have permission to perform this action.',
    super.statusCode = 403,
    super.data,
  });
}

/// Exception thrown when a resource is not found (404)
class NotFoundException extends ApiException {
  const NotFoundException({
    super.message = 'The requested resource was not found.',
    super.statusCode = 404,
    super.data,
  });
}

/// Exception thrown when there's a conflict (409)
class ConflictException extends ApiException {
  const ConflictException({
    super.message = 'A conflict occurred. The resource may already exist.',
    super.statusCode = 409,
    super.data,
  });
}

/// Exception thrown when the server returns a 5xx error
class ServerException extends ApiException {
  const ServerException({
    super.message = 'Server error occurred. Please try again later.',
    super.statusCode = 500,
    super.data,
  });
}

/// Exception thrown when the request is cancelled
class CancelledException extends ApiException {
  const CancelledException({
    super.message = 'Request was cancelled.',
    super.statusCode,
    super.data,
  });
}

/// Exception thrown when token refresh fails
class TokenRefreshException extends ApiException {
  const TokenRefreshException({
    super.message = 'Session expired. Please log in again.',
    super.statusCode = 401,
    super.data,
  });
}

/// Exception thrown for unknown errors
class UnknownException extends ApiException {
  const UnknownException({
    super.message = 'An unexpected error occurred. Please try again.',
    super.statusCode,
    super.data,
  });
}

/// Represents a field validation error
class ValidationError {
  final String field;
  final String message;

  const ValidationError({
    required this.field,
    required this.message,
  });

  factory ValidationError.fromJson(Map<String, dynamic> json) {
    return ValidationError(
      field: json['field'] as String? ?? '',
      message: json['message'] as String? ?? '',
    );
  }
}

/// Utility class to convert DioException to ApiException
class ApiExceptionMapper {
  static ApiException fromDioException(DioException exception) {
    switch (exception.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return const TimeoutException();

      case DioExceptionType.connectionError:
        return const NetworkException();

      case DioExceptionType.cancel:
        return const CancelledException();

      case DioExceptionType.badResponse:
        return _handleBadResponse(exception.response);

      case DioExceptionType.badCertificate:
        return const NetworkException(
          message: 'Certificate verification failed.',
        );

      case DioExceptionType.unknown:
      default:
        if (exception.error != null) {
          return NetworkException(
            message: exception.error.toString(),
          );
        }
        return const UnknownException();
    }
  }

  static ApiException _handleBadResponse(Response? response) {
    if (response == null) {
      return const UnknownException();
    }

    final statusCode = response.statusCode;
    final data = response.data;

    String message = 'An error occurred';
    List<ValidationError>? validationErrors;

    if (data is Map<String, dynamic>) {
      message = data['message'] as String? ?? message;

      // Parse validation errors if present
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

      case 500:
      case 501:
      case 502:
      case 503:
      case 504:
        return ServerException(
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
