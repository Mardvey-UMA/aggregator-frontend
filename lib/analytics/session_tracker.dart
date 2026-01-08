import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

import '../core/utils/logger.dart';
import 'models/analytics_event.dart';

/// Session tracker for managing user sessions
class SessionTracker with WidgetsBindingObserver {
  static const String _sessionIdKey = 'analytics_session_id';
  static const String _sessionStartKey = 'analytics_session_start';
  static const String _lastActiveKey = 'analytics_last_active';

  // Session timeout (30 minutes of inactivity)
  static const Duration _sessionTimeout = Duration(minutes: 30);

  String? _currentSessionId;
  DateTime? _sessionStartTime;
  DateTime? _lastActiveTime;
  int _screenCount = 0;
  String? _userId;

  final void Function(AnalyticsEvent) _onEvent;

  SessionTracker({
    required void Function(AnalyticsEvent) onEvent,
  }) : _onEvent = onEvent;

  /// Initialize session tracker
  Future<void> initialize() async {
    WidgetsBinding.instance.addObserver(this);

    final prefs = await SharedPreferences.getInstance();

    // Check for existing session
    final savedSessionId = prefs.getString(_sessionIdKey);
    final savedStartTime = prefs.getString(_sessionStartKey);
    final savedLastActive = prefs.getString(_lastActiveKey);

    if (savedSessionId != null &&
        savedStartTime != null &&
        savedLastActive != null) {
      final lastActive = DateTime.parse(savedLastActive);
      final timeSinceLastActive = DateTime.now().difference(lastActive);

      // Resume session if within timeout
      if (timeSinceLastActive < _sessionTimeout) {
        _currentSessionId = savedSessionId;
        _sessionStartTime = DateTime.parse(savedStartTime);
        _lastActiveTime = lastActive;
        AppLogger.info('Resumed session: $_currentSessionId');
        return;
      }
    }

    // Start new session
    await startNewSession();
  }

  /// Start a new session
  Future<void> startNewSession() async {
    // End previous session if exists
    if (_currentSessionId != null) {
      await endSession();
    }

    _currentSessionId = const Uuid().v4();
    _sessionStartTime = DateTime.now();
    _lastActiveTime = _sessionStartTime;
    _screenCount = 0;

    // Save session data
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_sessionIdKey, _currentSessionId!);
    await prefs.setString(_sessionStartKey, _sessionStartTime!.toIso8601String());
    await prefs.setString(_lastActiveKey, _lastActiveTime!.toIso8601String());

    // Track session start event
    _onEvent(SessionEvent.sessionStart(
      sessionId: _currentSessionId!,
      userId: _userId,
    ));

    AppLogger.info('Started new session: $_currentSessionId');
  }

  /// End the current session
  Future<void> endSession() async {
    if (_currentSessionId == null || _sessionStartTime == null) return;

    final durationMs = DateTime.now().difference(_sessionStartTime!).inMilliseconds;

    // Track session end event
    _onEvent(SessionEvent.sessionEnd(
      sessionId: _currentSessionId!,
      durationMs: durationMs,
      screenCount: _screenCount,
      userId: _userId,
    ));

    AppLogger.info(
      'Ended session: $_currentSessionId (${durationMs}ms, $_screenCount screens)',
    );

    // Clear session data
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_sessionIdKey);
    await prefs.remove(_sessionStartKey);
    await prefs.remove(_lastActiveKey);

    _currentSessionId = null;
    _sessionStartTime = null;
    _lastActiveTime = null;
    _screenCount = 0;
  }

  /// Update last active time
  Future<void> updateLastActive() async {
    _lastActiveTime = DateTime.now();

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_lastActiveKey, _lastActiveTime!.toIso8601String());
  }

  /// Increment screen count
  void incrementScreenCount() {
    _screenCount++;
  }

  /// Set user ID for session
  void setUserId(String? userId) {
    _userId = userId;
  }

  /// Get current session ID
  String? get currentSessionId => _currentSessionId;

  /// Get current user ID
  String? get currentUserId => _userId;

  /// Get session duration in milliseconds
  int get sessionDurationMs {
    if (_sessionStartTime == null) return 0;
    return DateTime.now().difference(_sessionStartTime!).inMilliseconds;
  }

  /// Get screen count
  int get screenCount => _screenCount;

  /// Check if session is active
  bool get isSessionActive => _currentSessionId != null;

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    switch (state) {
      case AppLifecycleState.resumed:
        _handleAppResumed();
        break;
      case AppLifecycleState.paused:
        _handleAppPaused();
        break;
      case AppLifecycleState.inactive:
      case AppLifecycleState.detached:
      case AppLifecycleState.hidden:
        break;
    }
  }

  void _handleAppResumed() {
    // Check if session timed out
    if (_lastActiveTime != null) {
      final timeSinceLastActive = DateTime.now().difference(_lastActiveTime!);
      if (timeSinceLastActive >= _sessionTimeout) {
        // Start new session due to timeout
        startNewSession();
        return;
      }
    }

    // Track app foreground
    _onEvent(SessionEvent.appForeground(
      userId: _userId,
      sessionId: _currentSessionId,
    ));

    updateLastActive();
    AppLogger.info('App resumed');
  }

  void _handleAppPaused() {
    // Track app background
    _onEvent(SessionEvent.appBackground(
      userId: _userId,
      sessionId: _currentSessionId,
    ));

    updateLastActive();
    AppLogger.info('App paused');
  }

  /// Dispose session tracker
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
  }
}
