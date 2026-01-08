import 'package:flutter/widgets.dart';

import '../core/utils/logger.dart';
import 'models/analytics_event.dart';

/// Screen view data for tracking
class ScreenViewData {
  final String screenName;
  final String? screenClass;
  final DateTime startTime;

  ScreenViewData({
    required this.screenName,
    this.screenClass,
    DateTime? startTime,
  }) : startTime = startTime ?? DateTime.now();

  int get durationMs => DateTime.now().difference(startTime).inMilliseconds;
}

/// Screen tracker for tracking screen views and durations
class ScreenTracker {
  final void Function(AnalyticsEvent) _onEvent;
  final String? Function() _getSessionId;
  final String? Function() _getUserId;
  final void Function() _incrementScreenCount;

  ScreenViewData? _currentScreen;
  final List<ScreenViewData> _screenHistory = [];

  // Minimum duration to track (ignore accidental screens)
  static const int _minimumDurationMs = 500;

  ScreenTracker({
    required void Function(AnalyticsEvent) onEvent,
    required String? Function() getSessionId,
    required String? Function() getUserId,
    required void Function() incrementScreenCount,
  })  : _onEvent = onEvent,
        _getSessionId = getSessionId,
        _getUserId = getUserId,
        _incrementScreenCount = incrementScreenCount;

  /// Track screen view
  void trackScreenView(
    String screenName, {
    String? screenClass,
    Map<String, dynamic>? extra,
  }) {
    // End previous screen if exists
    if (_currentScreen != null) {
      _endCurrentScreen();
    }

    // Start new screen
    _currentScreen = ScreenViewData(
      screenName: screenName,
      screenClass: screenClass,
    );

    // Track screen view event
    _onEvent(ScreenEvent.view(
      screenName: screenName,
      screenClass: screenClass,
      userId: _getUserId(),
      sessionId: _getSessionId(),
      extra: extra,
    ));

    // Increment session screen count
    _incrementScreenCount();

    AppLogger.info('Screen view: $screenName');
  }

  /// End current screen and track duration
  void _endCurrentScreen() {
    if (_currentScreen == null) return;

    final duration = _currentScreen!.durationMs;

    // Only track if duration is significant
    if (duration >= _minimumDurationMs) {
      _onEvent(ScreenEvent.exit(
        screenName: _currentScreen!.screenName,
        durationMs: duration,
        userId: _getUserId(),
        sessionId: _getSessionId(),
      ));

      // Add to history
      _screenHistory.add(_currentScreen!);

      AppLogger.info(
        'Screen exit: ${_currentScreen!.screenName} (${duration}ms)',
      );
    }

    _currentScreen = null;
  }

  /// Manually end current screen (e.g., when app goes to background)
  void endCurrentScreen() {
    _endCurrentScreen();
  }

  /// Get current screen name
  String? get currentScreenName => _currentScreen?.screenName;

  /// Get current screen duration
  int? get currentScreenDurationMs => _currentScreen?.durationMs;

  /// Get screen history
  List<ScreenViewData> get screenHistory => List.unmodifiable(_screenHistory);

  /// Get total screen time in milliseconds
  int get totalScreenTimeMs {
    int total = 0;
    for (final screen in _screenHistory) {
      total += screen.durationMs;
    }
    if (_currentScreen != null) {
      total += _currentScreen!.durationMs;
    }
    return total;
  }

  /// Get screen view count
  int get screenViewCount => _screenHistory.length + (_currentScreen != null ? 1 : 0);

  /// Clear screen history
  void clearHistory() {
    _screenHistory.clear();
  }

  /// Get time spent on specific screen
  int getTimeOnScreen(String screenName) {
    int total = 0;
    for (final screen in _screenHistory) {
      if (screen.screenName == screenName) {
        total += screen.durationMs;
      }
    }
    if (_currentScreen?.screenName == screenName) {
      total += _currentScreen!.durationMs;
    }
    return total;
  }

  /// Get visit count for specific screen
  int getVisitCount(String screenName) {
    int count = 0;
    for (final screen in _screenHistory) {
      if (screen.screenName == screenName) {
        count++;
      }
    }
    if (_currentScreen?.screenName == screenName) {
      count++;
    }
    return count;
  }
}

/// Route observer for automatic screen tracking
class AnalyticsRouteObserver extends RouteObserver<ModalRoute<dynamic>> {
  final ScreenTracker _screenTracker;
  final String Function(Route<dynamic>?) _getRouteName;

  AnalyticsRouteObserver({
    required ScreenTracker screenTracker,
    String Function(Route<dynamic>?)? getRouteName,
  })  : _screenTracker = screenTracker,
        _getRouteName = getRouteName ?? _defaultGetRouteName;

  static String _defaultGetRouteName(Route<dynamic>? route) {
    return route?.settings.name ?? 'Unknown';
  }

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    super.didPush(route, previousRoute);
    if (route is PageRoute) {
      _screenTracker.trackScreenView(
        _getRouteName(route),
        screenClass: route.runtimeType.toString(),
      );
    }
  }

  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) {
    super.didReplace(newRoute: newRoute, oldRoute: oldRoute);
    if (newRoute is PageRoute) {
      _screenTracker.trackScreenView(
        _getRouteName(newRoute),
        screenClass: newRoute.runtimeType.toString(),
      );
    }
  }

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) {
    super.didPop(route, previousRoute);
    if (previousRoute is PageRoute) {
      _screenTracker.trackScreenView(
        _getRouteName(previousRoute),
        screenClass: previousRoute.runtimeType.toString(),
      );
    }
  }
}
