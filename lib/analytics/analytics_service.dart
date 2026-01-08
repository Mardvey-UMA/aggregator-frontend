import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/utils/logger.dart';
import '../data/api/api_client.dart';
import 'event_tracker.dart';
import 'events/auth_events.dart';
import 'events/feed_events.dart';
import 'events/navigation_events.dart';
import 'events/onboarding_events.dart';
import 'models/analytics_event.dart';
import 'screen_tracker.dart';
import 'session_tracker.dart';

/// Main analytics service that coordinates all tracking components
class AnalyticsService {
  final EventTracker _eventTracker;
  final SessionTracker _sessionTracker;
  final ScreenTracker _screenTracker;

  // Detailed event trackers
  late final AuthEventTracker auth;
  late final FeedEventTracker feed;
  late final OnboardingEventTracker onboarding;
  late final NavigationEventTracker navigation;

  bool _isInitialized = false;

  AnalyticsService({
    required EventTracker eventTracker,
    required SessionTracker sessionTracker,
    required ScreenTracker screenTracker,
  })  : _eventTracker = eventTracker,
        _sessionTracker = sessionTracker,
        _screenTracker = screenTracker {
    // Initialize detailed event trackers
    auth = AuthEventTracker((event) => _eventTracker.track(event));
    feed = FeedEventTracker(
      track: (event) => _eventTracker.track(event),
      getUserId: () => _sessionTracker.currentUserId,
      getSessionId: () => _sessionTracker.currentSessionId,
    );
    onboarding = OnboardingEventTracker(
      track: (event) => _eventTracker.track(event),
      getUserId: () => _sessionTracker.currentUserId,
      getSessionId: () => _sessionTracker.currentSessionId,
    );
    navigation = NavigationEventTracker(
      track: (event) => _eventTracker.track(event),
      getUserId: () => _sessionTracker.currentUserId,
      getSessionId: () => _sessionTracker.currentSessionId,
    );
  }

  /// Factory constructor for creating analytics service with API client
  factory AnalyticsService.create({
    ApiClient? apiClient,
    bool debugMode = false,
  }) {
    // Create event tracker with optional API sending
    final eventTracker = debugMode
        ? DebugEventTracker(printEvents: true, persistEvents: false)
        : EventTracker(
            sendBatch: apiClient != null
                ? (events) => _sendEventsToApi(apiClient, events)
                : null,
          );

    // Create session tracker
    late SessionTracker sessionTracker;
    sessionTracker = SessionTracker(
      onEvent: (event) => eventTracker.track(event),
    );

    // Create screen tracker
    final screenTracker = ScreenTracker(
      onEvent: (event) => eventTracker.track(event),
      getSessionId: () => sessionTracker.currentSessionId,
      getUserId: () => sessionTracker.currentUserId,
      incrementScreenCount: () => sessionTracker.incrementScreenCount(),
    );

    return AnalyticsService(
      eventTracker: eventTracker,
      sessionTracker: sessionTracker,
      screenTracker: screenTracker,
    );
  }

  /// Send events to API endpoint
  static Future<void> _sendEventsToApi(
    ApiClient apiClient,
    List<AnalyticsEvent> events,
  ) async {
    try {
      final eventData = events.map((e) => e.toJson()).toList();
      await apiClient.post(
        '/analytics/events',
        data: {'events': eventData},
      );
      AppLogger.debug('Sent ${events.length} analytics events to API');
    } catch (e, stackTrace) {
      AppLogger.error('Failed to send analytics events', e, stackTrace);
      rethrow;
    }
  }

  /// Initialize analytics service
  Future<void> initialize() async {
    if (_isInitialized) return;

    await _eventTracker.initialize();
    await _sessionTracker.initialize();

    _isInitialized = true;
    AppLogger.info('AnalyticsService initialized');
  }

  /// Set user ID for tracking
  void setUserId(String? userId) {
    _sessionTracker.setUserId(userId);
    AppLogger.debug('Analytics user ID set: ${userId ?? 'null'}');
  }

  /// Get current session ID
  String? get sessionId => _sessionTracker.currentSessionId;

  /// Get current user ID
  String? get userId => _sessionTracker.currentUserId;

  /// Get route observer for automatic screen tracking
  AnalyticsRouteObserver get routeObserver => AnalyticsRouteObserver(
        screenTracker: _screenTracker,
      );

  // ============================================================
  // AUTH EVENTS
  // ============================================================

  /// Track user registration
  void trackRegister(String userId, {Map<String, dynamic>? extra}) {
    _eventTracker.track(AuthEvent.register(
      userId: userId,
      sessionId: sessionId,
      extra: extra,
    ));
  }

  /// Track user login
  void trackLogin(String userId, {String? method, Map<String, dynamic>? extra}) {
    setUserId(userId);
    _eventTracker.track(AuthEvent.login(
      userId: userId,
      sessionId: sessionId,
      method: method,
      extra: extra,
    ));
  }

  /// Track user logout
  void trackLogout({Map<String, dynamic>? extra}) {
    _eventTracker.track(AuthEvent.logout(
      userId: userId,
      sessionId: sessionId,
      extra: extra,
    ));
    setUserId(null);
  }

  /// Track token refresh
  void trackTokenRefresh({bool success = true}) {
    _eventTracker.track(AuthEvent.tokenRefresh(
      userId: userId,
      sessionId: sessionId,
      success: success,
    ));
  }

  // ============================================================
  // SCREEN EVENTS
  // ============================================================

  /// Track screen view
  void trackScreenView(
    String screenName, {
    String? screenClass,
    Map<String, dynamic>? extra,
  }) {
    _screenTracker.trackScreenView(
      screenName,
      screenClass: screenClass,
      extra: extra,
    );
  }

  /// End current screen tracking
  void endCurrentScreen() {
    _screenTracker.endCurrentScreen();
  }

  /// Get current screen name
  String? get currentScreenName => _screenTracker.currentScreenName;

  /// Get time spent on current screen
  int? get currentScreenDurationMs => _screenTracker.currentScreenDurationMs;

  // ============================================================
  // CONTENT EVENTS
  // ============================================================

  /// Track feed load
  void trackFeedLoad({
    required int itemCount,
    required int page,
    int? loadTimeMs,
  }) {
    _eventTracker.track(ContentEvent.feedLoad(
      itemCount: itemCount,
      page: page,
      loadTimeMs: loadTimeMs,
      userId: userId,
      sessionId: sessionId,
    ));
  }

  /// Track feed refresh
  void trackFeedRefresh({
    required int itemCount,
    int? loadTimeMs,
  }) {
    _eventTracker.track(ContentEvent.feedRefresh(
      itemCount: itemCount,
      loadTimeMs: loadTimeMs,
      userId: userId,
      sessionId: sessionId,
    ));
  }

  /// Track feed scroll
  void trackFeedScroll({
    required double scrollDepth,
    required int visibleItemCount,
    required int totalItemCount,
  }) {
    _eventTracker.track(ContentEvent.feedScroll(
      scrollDepth: scrollDepth,
      visibleItemCount: visibleItemCount,
      totalItemCount: totalItemCount,
      userId: userId,
      sessionId: sessionId,
    ));
  }

  /// Track content view
  void trackContentView({
    required String contentId,
    required String contentType,
    String? title,
    String? category,
    int? readingTimeMinutes,
  }) {
    _eventTracker.track(ContentEvent.contentView(
      contentId: contentId,
      contentType: contentType,
      title: title,
      category: category,
      readingTimeMinutes: readingTimeMinutes,
      userId: userId,
      sessionId: sessionId,
    ));
  }

  /// Track content click
  void trackContentClick({
    required String contentId,
    required String contentType,
    String? linkUrl,
  }) {
    _eventTracker.track(ContentEvent.contentClick(
      contentId: contentId,
      contentType: contentType,
      linkUrl: linkUrl,
      userId: userId,
      sessionId: sessionId,
    ));
  }

  /// Track content impression
  void trackContentImpression({
    required String contentId,
    required int visibleTimeMs,
    required int position,
  }) {
    _eventTracker.track(ContentEvent.contentImpression(
      contentId: contentId,
      visibleTimeMs: visibleTimeMs,
      position: position,
      userId: userId,
      sessionId: sessionId,
    ));
  }

  // ============================================================
  // ENGAGEMENT EVENTS
  // ============================================================

  /// Track bookmark
  void trackBookmark(String contentId) {
    _eventTracker.track(EngagementEvent.bookmark(
      contentId: contentId,
      userId: userId,
      sessionId: sessionId,
    ));
  }

  /// Track unbookmark
  void trackUnbookmark(String contentId) {
    _eventTracker.track(EngagementEvent.unbookmark(
      contentId: contentId,
      userId: userId,
      sessionId: sessionId,
    ));
  }

  /// Track search
  void trackSearch({
    required String query,
    required int resultCount,
  }) {
    _eventTracker.track(EngagementEvent.search(
      query: query,
      resultCount: resultCount,
      userId: userId,
      sessionId: sessionId,
    ));
  }

  // ============================================================
  // ERROR EVENTS
  // ============================================================

  /// Track API error
  void trackApiError({
    required String endpoint,
    required int statusCode,
    String? message,
  }) {
    _eventTracker.track(ErrorEvent.apiError(
      endpoint: endpoint,
      statusCode: statusCode,
      message: message,
      userId: userId,
      sessionId: sessionId,
    ));
  }

  /// Track app error
  void trackAppError({
    required String error,
    String? stackTrace,
    String? context,
  }) {
    _eventTracker.track(ErrorEvent.appError(
      error: error,
      stackTrace: stackTrace,
      context: context,
      userId: userId,
      sessionId: sessionId,
    ));
  }

  /// Track network error
  void trackNetworkError({
    required String url,
    String? message,
  }) {
    _eventTracker.track(ErrorEvent.networkError(
      url: url,
      message: message,
      userId: userId,
      sessionId: sessionId,
    ));
  }

  // ============================================================
  // PERFORMANCE EVENTS
  // ============================================================

  /// Track API latency
  void trackApiLatency({
    required String endpoint,
    required int latencyMs,
    required int statusCode,
    String? method,
  }) {
    _eventTracker.track(PerformanceEvent.apiLatency(
      endpoint: endpoint,
      latencyMs: latencyMs,
      statusCode: statusCode,
      method: method,
      userId: userId,
      sessionId: sessionId,
    ));
  }

  /// Track app launch
  void trackAppLaunch({
    required int launchTimeMs,
    bool coldStart = true,
  }) {
    _eventTracker.track(PerformanceEvent.appLaunch(
      launchTimeMs: launchTimeMs,
      coldStart: coldStart,
      userId: userId,
      sessionId: sessionId,
    ));
  }

  // ============================================================
  // SESSION & UTILITY
  // ============================================================

  /// Get session duration in milliseconds
  int get sessionDurationMs => _sessionTracker.sessionDurationMs;

  /// Get session screen count
  int get sessionScreenCount => _sessionTracker.screenCount;

  /// Get total screen time in milliseconds
  int get totalScreenTimeMs => _screenTracker.totalScreenTimeMs;

  /// Get event queue size
  int get eventQueueSize => _eventTracker.queueSize;

  /// Flush all pending events
  Future<void> flush() async {
    await _eventTracker.flushAll();
  }

  /// Track custom event
  void trackCustomEvent({
    required EventCategory category,
    required EventType type,
    required String name,
    Map<String, dynamic>? properties,
  }) {
    _eventTracker.track(AnalyticsEvent(
      category: category,
      type: type,
      name: name,
      properties: properties ?? {},
      userId: userId,
      sessionId: sessionId,
    ));
  }

  /// Dispose analytics service
  Future<void> dispose() async {
    _screenTracker.endCurrentScreen();
    await _sessionTracker.endSession();
    await _eventTracker.dispose();
    _sessionTracker.dispose();
    AppLogger.info('AnalyticsService disposed');
  }
}

/// Provider for analytics service
final analyticsServiceProvider = Provider<AnalyticsService>((ref) {
  final apiClient = ref.watch(apiClientProvider);

  // Use debug mode in debug builds
  const debugMode = bool.fromEnvironment('dart.vm.product') == false;

  final service = AnalyticsService.create(
    apiClient: apiClient,
    debugMode: debugMode,
  );

  ref.onDispose(() {
    service.dispose();
  });

  return service;
});

/// Provider for analytics initialization
final analyticsInitializationProvider = FutureProvider<void>((ref) async {
  final analyticsService = ref.watch(analyticsServiceProvider);
  await analyticsService.initialize();
});

/// Helper mixin for widgets that need analytics tracking
mixin AnalyticsTrackingMixin<T extends StatefulWidget> on State<T> {
  AnalyticsService get analytics;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      onScreenView();
    });
  }

  /// Override this to customize screen tracking
  void onScreenView() {
    final screenName = widget.runtimeType.toString();
    analytics.trackScreenView(screenName, screenClass: screenName);
  }

  @override
  void dispose() {
    analytics.endCurrentScreen();
    super.dispose();
  }
}

/// Extension for easy analytics access in widgets
extension AnalyticsRef on WidgetRef {
  AnalyticsService get analytics => watch(analyticsServiceProvider);
}
