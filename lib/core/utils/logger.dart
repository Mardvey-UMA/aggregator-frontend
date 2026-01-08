import 'package:logger/logger.dart';

/// Application logger utility
/// Provides consistent logging throughout the app
class AppLogger {
  static final Logger _logger = Logger(
    printer: PrettyPrinter(
      methodCount: 2,
      errorMethodCount: 8,
      lineLength: 120,
      colors: true,
      printEmojis: true,
      dateTimeFormat: DateTimeFormat.onlyTimeAndSinceStart,
    ),
    level: Level.debug,
  );

  static final Logger _loggerNoStack = Logger(
    printer: PrettyPrinter(
      methodCount: 0,
      errorMethodCount: 8,
      lineLength: 120,
      colors: true,
      printEmojis: true,
      dateTimeFormat: DateTimeFormat.onlyTimeAndSinceStart,
    ),
    level: Level.debug,
  );

  /// Log a debug message
  static void debug(dynamic message, [dynamic error, StackTrace? stackTrace]) {
    _loggerNoStack.d(message, error: error, stackTrace: stackTrace);
  }

  /// Log an info message
  static void info(dynamic message, [dynamic error, StackTrace? stackTrace]) {
    _loggerNoStack.i(message, error: error, stackTrace: stackTrace);
  }

  /// Log a warning message
  static void warning(dynamic message, [dynamic error, StackTrace? stackTrace]) {
    _loggerNoStack.w(message, error: error, stackTrace: stackTrace);
  }

  /// Log an error message
  static void error(dynamic message, [dynamic error, StackTrace? stackTrace]) {
    _logger.e(message, error: error, stackTrace: stackTrace);
  }

  /// Log a fatal error message
  static void fatal(dynamic message, [dynamic error, StackTrace? stackTrace]) {
    _logger.f(message, error: error, stackTrace: stackTrace);
  }

  /// Log network request
  static void request({
    required String method,
    required String url,
    Map<String, dynamic>? headers,
    dynamic body,
  }) {
    final buffer = StringBuffer();
    buffer.writeln('┌─────────────────────────────────────────────────────────');
    buffer.writeln('│ REQUEST: $method $url');
    if (headers != null && headers.isNotEmpty) {
      buffer.writeln('│ Headers: $headers');
    }
    if (body != null) {
      buffer.writeln('│ Body: $body');
    }
    buffer.writeln('└─────────────────────────────────────────────────────────');
    _loggerNoStack.i(buffer.toString());
  }

  /// Log network response
  static void response({
    required int? statusCode,
    required String url,
    dynamic body,
    int? responseTime,
  }) {
    final buffer = StringBuffer();
    buffer.writeln('┌─────────────────────────────────────────────────────────');
    buffer.writeln('│ RESPONSE: $statusCode $url');
    if (responseTime != null) {
      buffer.writeln('│ Time: ${responseTime}ms');
    }
    if (body != null) {
      final bodyStr = body.toString();
      if (bodyStr.length > 500) {
        buffer.writeln('│ Body: ${bodyStr.substring(0, 500)}...');
      } else {
        buffer.writeln('│ Body: $bodyStr');
      }
    }
    buffer.writeln('└─────────────────────────────────────────────────────────');

    if (statusCode != null && statusCode >= 200 && statusCode < 300) {
      _loggerNoStack.i(buffer.toString());
    } else {
      _loggerNoStack.w(buffer.toString());
    }
  }

  /// Log network error
  static void networkError({
    required String method,
    required String url,
    required String error,
    int? statusCode,
  }) {
    final buffer = StringBuffer();
    buffer.writeln('┌─────────────────────────────────────────────────────────');
    buffer.writeln('│ ERROR: $method $url');
    if (statusCode != null) {
      buffer.writeln('│ Status: $statusCode');
    }
    buffer.writeln('│ Error: $error');
    buffer.writeln('└─────────────────────────────────────────────────────────');
    _logger.e(buffer.toString());
  }
}

/// Logger output filter for production
class ProductionFilter extends LogFilter {
  @override
  bool shouldLog(LogEvent event) {
    // In production, only log warnings and above
    return event.level.index >= Level.warning.index;
  }
}

/// Logger output filter for development
class DevelopmentFilter extends LogFilter {
  @override
  bool shouldLog(LogEvent event) {
    // In development, log everything
    return true;
  }
}
