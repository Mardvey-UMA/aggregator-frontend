import 'package:uuid/uuid.dart';

/// Event categories for analytics
enum EventCategory {
  auth,
  navigation,
  content,
  engagement,
  error,
  performance,
  session,
}

/// Event types for analytics
enum EventType {
  // Auth events
  register,
  login,
  logout,
  tokenRefresh,

  // Navigation events
  screenView,
  screenExit,

  // Content events
  feedLoad,
  feedRefresh,
  feedScroll,
  contentView,
  contentClick,
  contentImpression,

  // Engagement events
  bookmark,
  unbookmark,
  share,
  search,

  // Error events
  apiError,
  appError,
  networkError,

  // Performance events
  apiLatency,
  appLaunch,
  coldStart,

  // Session events
  sessionStart,
  sessionEnd,
  appBackground,
  appForeground,
}

/// Base analytics event model
class AnalyticsEvent {
  final String id;
  final EventCategory category;
  final EventType type;
  final String name;
  final DateTime timestamp;
  final Map<String, dynamic> properties;
  final String? userId;
  final String? sessionId;

  AnalyticsEvent({
    String? id,
    required this.category,
    required this.type,
    required this.name,
    DateTime? timestamp,
    this.properties = const {},
    this.userId,
    this.sessionId,
  })  : id = id ?? const Uuid().v4(),
        timestamp = timestamp ?? DateTime.now();

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'category': category.name,
      'type': type.name,
      'name': name,
      'timestamp': timestamp.toIso8601String(),
      'properties': properties,
      if (userId != null) 'userId': userId,
      if (sessionId != null) 'sessionId': sessionId,
    };
  }

  factory AnalyticsEvent.fromJson(Map<String, dynamic> json) {
    return AnalyticsEvent(
      id: json['id'] as String,
      category: EventCategory.values.firstWhere(
        (e) => e.name == json['category'],
      ),
      type: EventType.values.firstWhere(
        (e) => e.name == json['type'],
      ),
      name: json['name'] as String,
      timestamp: DateTime.parse(json['timestamp'] as String),
      properties: json['properties'] as Map<String, dynamic>? ?? {},
      userId: json['userId'] as String?,
      sessionId: json['sessionId'] as String?,
    );
  }
}

/// Auth event factory
class AuthEvent {
  static AnalyticsEvent register({
    required String userId,
    String? sessionId,
    Map<String, dynamic>? extra,
  }) {
    return AnalyticsEvent(
      category: EventCategory.auth,
      type: EventType.register,
      name: 'user_register',
      userId: userId,
      sessionId: sessionId,
      properties: {
        ...?extra,
      },
    );
  }

  static AnalyticsEvent login({
    required String userId,
    String? sessionId,
    String? method,
    Map<String, dynamic>? extra,
  }) {
    return AnalyticsEvent(
      category: EventCategory.auth,
      type: EventType.login,
      name: 'user_login',
      userId: userId,
      sessionId: sessionId,
      properties: {
        if (method != null) 'method': method,
        ...?extra,
      },
    );
  }

  static AnalyticsEvent logout({
    String? userId,
    String? sessionId,
    Map<String, dynamic>? extra,
  }) {
    return AnalyticsEvent(
      category: EventCategory.auth,
      type: EventType.logout,
      name: 'user_logout',
      userId: userId,
      sessionId: sessionId,
      properties: {...?extra},
    );
  }

  static AnalyticsEvent tokenRefresh({
    String? userId,
    String? sessionId,
    bool success = true,
  }) {
    return AnalyticsEvent(
      category: EventCategory.auth,
      type: EventType.tokenRefresh,
      name: 'token_refresh',
      userId: userId,
      sessionId: sessionId,
      properties: {'success': success},
    );
  }
}

/// Screen event factory
class ScreenEvent {
  static AnalyticsEvent view({
    required String screenName,
    String? screenClass,
    String? userId,
    String? sessionId,
    Map<String, dynamic>? extra,
  }) {
    return AnalyticsEvent(
      category: EventCategory.navigation,
      type: EventType.screenView,
      name: 'screen_view',
      userId: userId,
      sessionId: sessionId,
      properties: {
        'screen_name': screenName,
        if (screenClass != null) 'screen_class': screenClass,
        ...?extra,
      },
    );
  }

  static AnalyticsEvent exit({
    required String screenName,
    required int durationMs,
    String? userId,
    String? sessionId,
    Map<String, dynamic>? extra,
  }) {
    return AnalyticsEvent(
      category: EventCategory.navigation,
      type: EventType.screenExit,
      name: 'screen_exit',
      userId: userId,
      sessionId: sessionId,
      properties: {
        'screen_name': screenName,
        'duration_ms': durationMs,
        ...?extra,
      },
    );
  }
}

/// Content event factory
class ContentEvent {
  static AnalyticsEvent feedLoad({
    required int itemCount,
    required int page,
    int? loadTimeMs,
    String? userId,
    String? sessionId,
  }) {
    return AnalyticsEvent(
      category: EventCategory.content,
      type: EventType.feedLoad,
      name: 'feed_load',
      userId: userId,
      sessionId: sessionId,
      properties: {
        'item_count': itemCount,
        'page': page,
        if (loadTimeMs != null) 'load_time_ms': loadTimeMs,
      },
    );
  }

  static AnalyticsEvent feedRefresh({
    required int itemCount,
    int? loadTimeMs,
    String? userId,
    String? sessionId,
  }) {
    return AnalyticsEvent(
      category: EventCategory.content,
      type: EventType.feedRefresh,
      name: 'feed_refresh',
      userId: userId,
      sessionId: sessionId,
      properties: {
        'item_count': itemCount,
        if (loadTimeMs != null) 'load_time_ms': loadTimeMs,
      },
    );
  }

  static AnalyticsEvent feedScroll({
    required double scrollDepth,
    required int visibleItemCount,
    required int totalItemCount,
    String? userId,
    String? sessionId,
  }) {
    return AnalyticsEvent(
      category: EventCategory.content,
      type: EventType.feedScroll,
      name: 'feed_scroll',
      userId: userId,
      sessionId: sessionId,
      properties: {
        'scroll_depth': scrollDepth,
        'visible_item_count': visibleItemCount,
        'total_item_count': totalItemCount,
      },
    );
  }

  static AnalyticsEvent contentView({
    required String contentId,
    required String contentType,
    String? title,
    String? category,
    int? readingTimeMinutes,
    String? userId,
    String? sessionId,
  }) {
    return AnalyticsEvent(
      category: EventCategory.content,
      type: EventType.contentView,
      name: 'content_view',
      userId: userId,
      sessionId: sessionId,
      properties: {
        'content_id': contentId,
        'content_type': contentType,
        if (title != null) 'title': title,
        if (category != null) 'category': category,
        if (readingTimeMinutes != null) 'reading_time_minutes': readingTimeMinutes,
      },
    );
  }

  static AnalyticsEvent contentClick({
    required String contentId,
    required String contentType,
    String? linkUrl,
    String? userId,
    String? sessionId,
  }) {
    return AnalyticsEvent(
      category: EventCategory.content,
      type: EventType.contentClick,
      name: 'content_click',
      userId: userId,
      sessionId: sessionId,
      properties: {
        'content_id': contentId,
        'content_type': contentType,
        if (linkUrl != null) 'link_url': linkUrl,
      },
    );
  }

  static AnalyticsEvent contentImpression({
    required String contentId,
    required int visibleTimeMs,
    required int position,
    String? userId,
    String? sessionId,
  }) {
    return AnalyticsEvent(
      category: EventCategory.content,
      type: EventType.contentImpression,
      name: 'content_impression',
      userId: userId,
      sessionId: sessionId,
      properties: {
        'content_id': contentId,
        'visible_time_ms': visibleTimeMs,
        'position': position,
      },
    );
  }
}

/// Engagement event factory
class EngagementEvent {
  static AnalyticsEvent bookmark({
    required String contentId,
    String? userId,
    String? sessionId,
  }) {
    return AnalyticsEvent(
      category: EventCategory.engagement,
      type: EventType.bookmark,
      name: 'content_bookmark',
      userId: userId,
      sessionId: sessionId,
      properties: {'content_id': contentId},
    );
  }

  static AnalyticsEvent unbookmark({
    required String contentId,
    String? userId,
    String? sessionId,
  }) {
    return AnalyticsEvent(
      category: EventCategory.engagement,
      type: EventType.unbookmark,
      name: 'content_unbookmark',
      userId: userId,
      sessionId: sessionId,
      properties: {'content_id': contentId},
    );
  }

  static AnalyticsEvent search({
    required String query,
    required int resultCount,
    String? userId,
    String? sessionId,
  }) {
    return AnalyticsEvent(
      category: EventCategory.engagement,
      type: EventType.search,
      name: 'content_search',
      userId: userId,
      sessionId: sessionId,
      properties: {
        'query': query,
        'result_count': resultCount,
      },
    );
  }
}

/// Error event factory
class ErrorEvent {
  static AnalyticsEvent apiError({
    required String endpoint,
    required int statusCode,
    String? message,
    String? userId,
    String? sessionId,
  }) {
    return AnalyticsEvent(
      category: EventCategory.error,
      type: EventType.apiError,
      name: 'api_error',
      userId: userId,
      sessionId: sessionId,
      properties: {
        'endpoint': endpoint,
        'status_code': statusCode,
        if (message != null) 'message': message,
      },
    );
  }

  static AnalyticsEvent appError({
    required String error,
    String? stackTrace,
    String? context,
    String? userId,
    String? sessionId,
  }) {
    return AnalyticsEvent(
      category: EventCategory.error,
      type: EventType.appError,
      name: 'app_error',
      userId: userId,
      sessionId: sessionId,
      properties: {
        'error': error,
        if (stackTrace != null) 'stack_trace': stackTrace,
        if (context != null) 'context': context,
      },
    );
  }

  static AnalyticsEvent networkError({
    required String url,
    String? message,
    String? userId,
    String? sessionId,
  }) {
    return AnalyticsEvent(
      category: EventCategory.error,
      type: EventType.networkError,
      name: 'network_error',
      userId: userId,
      sessionId: sessionId,
      properties: {
        'url': url,
        if (message != null) 'message': message,
      },
    );
  }
}

/// Performance event factory
class PerformanceEvent {
  static AnalyticsEvent apiLatency({
    required String endpoint,
    required int latencyMs,
    required int statusCode,
    String? method,
    String? userId,
    String? sessionId,
  }) {
    return AnalyticsEvent(
      category: EventCategory.performance,
      type: EventType.apiLatency,
      name: 'api_latency',
      userId: userId,
      sessionId: sessionId,
      properties: {
        'endpoint': endpoint,
        'latency_ms': latencyMs,
        'status_code': statusCode,
        if (method != null) 'method': method,
      },
    );
  }

  static AnalyticsEvent appLaunch({
    required int launchTimeMs,
    bool coldStart = true,
    String? userId,
    String? sessionId,
  }) {
    return AnalyticsEvent(
      category: EventCategory.performance,
      type: coldStart ? EventType.coldStart : EventType.appLaunch,
      name: coldStart ? 'cold_start' : 'app_launch',
      userId: userId,
      sessionId: sessionId,
      properties: {
        'launch_time_ms': launchTimeMs,
        'cold_start': coldStart,
      },
    );
  }
}

/// Session event factory
class SessionEvent {
  static AnalyticsEvent sessionStart({
    required String sessionId,
    String? userId,
  }) {
    return AnalyticsEvent(
      category: EventCategory.session,
      type: EventType.sessionStart,
      name: 'session_start',
      userId: userId,
      sessionId: sessionId,
      properties: {},
    );
  }

  static AnalyticsEvent sessionEnd({
    required String sessionId,
    required int durationMs,
    required int screenCount,
    String? userId,
  }) {
    return AnalyticsEvent(
      category: EventCategory.session,
      type: EventType.sessionEnd,
      name: 'session_end',
      userId: userId,
      sessionId: sessionId,
      properties: {
        'duration_ms': durationMs,
        'screen_count': screenCount,
      },
    );
  }

  static AnalyticsEvent appBackground({
    String? userId,
    String? sessionId,
  }) {
    return AnalyticsEvent(
      category: EventCategory.session,
      type: EventType.appBackground,
      name: 'app_background',
      userId: userId,
      sessionId: sessionId,
      properties: {},
    );
  }

  static AnalyticsEvent appForeground({
    String? userId,
    String? sessionId,
  }) {
    return AnalyticsEvent(
      category: EventCategory.session,
      type: EventType.appForeground,
      name: 'app_foreground',
      userId: userId,
      sessionId: sessionId,
      properties: {},
    );
  }
}
