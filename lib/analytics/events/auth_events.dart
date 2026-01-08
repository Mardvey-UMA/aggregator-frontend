import '../models/analytics_event.dart';

/// Detailed authentication event tracking
class AuthEventTracker {
  final void Function(AnalyticsEvent) _track;

  AuthEventTracker(this._track);

  // ============================================================
  // REGISTRATION EVENTS
  // ============================================================

  /// User started the registration process
  void registrationStarted({
    String? userId,
    String? sessionId,
  }) {
    _track(AnalyticsEvent(
      category: EventCategory.auth,
      type: EventType.register,
      name: 'registration_started',
      userId: userId,
      sessionId: sessionId,
      properties: {
        'step': 'started',
      },
    ));
  }

  /// User successfully completed registration
  void registrationCompleted({
    required String userId,
    required String email,
    required String username,
    String? sessionId,
  }) {
    _track(AnalyticsEvent(
      category: EventCategory.auth,
      type: EventType.register,
      name: 'registration_completed',
      userId: userId,
      sessionId: sessionId,
      properties: {
        'step': 'completed',
        'email': email,
        'username': username,
        'registration_method': 'email',
      },
    ));
  }

  /// Registration failed with error
  void registrationFailed({
    required String errorMessage,
    required int statusCode,
    String? email,
    String? sessionId,
  }) {
    _track(AnalyticsEvent(
      category: EventCategory.error,
      type: EventType.appError,
      name: 'registration_failed',
      userId: null,
      sessionId: sessionId,
      properties: {
        'step': 'failed',
        'error_message': errorMessage,
        'status_code': statusCode,
        if (email != null) 'attempted_email': email,
      },
    ));
  }

  /// Registration validation error
  void registrationValidationError({
    required String field,
    required String errorMessage,
    String? sessionId,
  }) {
    _track(AnalyticsEvent(
      category: EventCategory.error,
      type: EventType.appError,
      name: 'registration_validation_error',
      userId: null,
      sessionId: sessionId,
      properties: {
        'field': field,
        'error_message': errorMessage,
      },
    ));
  }

  // ============================================================
  // LOGIN EVENTS
  // ============================================================

  /// User started login process
  void loginStarted({
    String? email,
    String? sessionId,
  }) {
    _track(AnalyticsEvent(
      category: EventCategory.auth,
      type: EventType.login,
      name: 'login_started',
      userId: null,
      sessionId: sessionId,
      properties: {
        'step': 'started',
        if (email != null) 'email': email,
      },
    ));
  }

  /// User successfully logged in
  void loginCompleted({
    required String userId,
    required String email,
    String? sessionId,
  }) {
    _track(AnalyticsEvent(
      category: EventCategory.auth,
      type: EventType.login,
      name: 'login_completed',
      userId: userId,
      sessionId: sessionId,
      properties: {
        'step': 'completed',
        'email': email,
        'login_method': 'email',
      },
    ));
  }

  /// Login failed with error
  void loginFailed({
    required String errorMessage,
    required int statusCode,
    String? email,
    String? sessionId,
  }) {
    _track(AnalyticsEvent(
      category: EventCategory.error,
      type: EventType.appError,
      name: 'login_failed',
      userId: null,
      sessionId: sessionId,
      properties: {
        'step': 'failed',
        'error_message': errorMessage,
        'status_code': statusCode,
        if (email != null) 'attempted_email': email,
      },
    ));
  }

  /// Login validation error
  void loginValidationError({
    required String field,
    required String errorMessage,
    String? sessionId,
  }) {
    _track(AnalyticsEvent(
      category: EventCategory.error,
      type: EventType.appError,
      name: 'login_validation_error',
      userId: null,
      sessionId: sessionId,
      properties: {
        'field': field,
        'error_message': errorMessage,
      },
    ));
  }

  // ============================================================
  // LOGOUT EVENTS
  // ============================================================

  /// User logged out successfully
  void logoutCompleted({
    String? userId,
    String? sessionId,
    required int sessionDurationMs,
  }) {
    _track(AnalyticsEvent(
      category: EventCategory.auth,
      type: EventType.logout,
      name: 'logout_completed',
      userId: userId,
      sessionId: sessionId,
      properties: {
        'session_duration_ms': sessionDurationMs,
      },
    ));
  }

  /// Logout failed
  void logoutFailed({
    String? userId,
    String? sessionId,
    required String errorMessage,
  }) {
    _track(AnalyticsEvent(
      category: EventCategory.error,
      type: EventType.appError,
      name: 'logout_failed',
      userId: userId,
      sessionId: sessionId,
      properties: {
        'error_message': errorMessage,
      },
    ));
  }

  // ============================================================
  // TOKEN EVENTS
  // ============================================================

  /// Access token refreshed successfully
  void tokenRefreshSucceeded({
    String? userId,
    String? sessionId,
  }) {
    _track(AnalyticsEvent(
      category: EventCategory.auth,
      type: EventType.tokenRefresh,
      name: 'token_refresh_succeeded',
      userId: userId,
      sessionId: sessionId,
      properties: {
        'success': true,
      },
    ));
  }

  /// Token refresh failed
  void tokenRefreshFailed({
    String? userId,
    String? sessionId,
    required String errorMessage,
    required int statusCode,
  }) {
    _track(AnalyticsEvent(
      category: EventCategory.error,
      type: EventType.apiError,
      name: 'token_refresh_failed',
      userId: userId,
      sessionId: sessionId,
      properties: {
        'success': false,
        'error_message': errorMessage,
        'status_code': statusCode,
      },
    ));
  }

  /// Access token expired
  void tokenExpired({
    String? userId,
    String? sessionId,
  }) {
    _track(AnalyticsEvent(
      category: EventCategory.auth,
      type: EventType.tokenRefresh,
      name: 'token_expired',
      userId: userId,
      sessionId: sessionId,
      properties: {
        'event': 'token_expired',
      },
    ));
  }

  // ============================================================
  // SESSION EVENTS
  // ============================================================

  /// User session resumed after timeout
  void sessionResumed({
    String? userId,
    required String sessionId,
    required int inactiveMs,
  }) {
    _track(AnalyticsEvent(
      category: EventCategory.session,
      type: EventType.sessionStart,
      name: 'session_resumed',
      userId: userId,
      sessionId: sessionId,
      properties: {
        'inactive_duration_ms': inactiveMs,
      },
    ));
  }

  /// User session timed out
  void sessionTimedOut({
    String? userId,
    String? sessionId,
    required int sessionDurationMs,
  }) {
    _track(AnalyticsEvent(
      category: EventCategory.session,
      type: EventType.sessionEnd,
      name: 'session_timed_out',
      userId: userId,
      sessionId: sessionId,
      properties: {
        'session_duration_ms': sessionDurationMs,
        'reason': 'timeout',
      },
    ));
  }

  /// Password reset requested
  void passwordResetRequested({
    required String email,
    String? sessionId,
  }) {
    _track(AnalyticsEvent(
      category: EventCategory.auth,
      type: EventType.login,
      name: 'password_reset_requested',
      userId: null,
      sessionId: sessionId,
      properties: {
        'email': email,
      },
    ));
  }

  /// Email verification requested
  void emailVerificationRequested({
    String? userId,
    required String email,
    String? sessionId,
  }) {
    _track(AnalyticsEvent(
      category: EventCategory.auth,
      type: EventType.register,
      name: 'email_verification_requested',
      userId: userId,
      sessionId: sessionId,
      properties: {
        'email': email,
      },
    ));
  }
}
