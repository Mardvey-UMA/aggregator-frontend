import 'dart:async';
import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../core/utils/logger.dart';
import 'models/analytics_event.dart';

/// Event tracker with offline queue and batch sending
class EventTracker {
  static const String _queueKey = 'analytics_event_queue';
  static const int _maxQueueSize = 1000;
  static const int _batchSize = 50;
  static const Duration _flushInterval = Duration(seconds: 30);

  final List<AnalyticsEvent> _eventQueue = [];
  final Future<void> Function(List<AnalyticsEvent>)? _sendBatch;

  Timer? _flushTimer;
  bool _isFlushing = false;
  bool _isInitialized = false;

  EventTracker({
    Future<void> Function(List<AnalyticsEvent>)? sendBatch,
  }) : _sendBatch = sendBatch;

  /// Initialize event tracker and load persisted queue
  Future<void> initialize() async {
    if (_isInitialized) return;

    // Load persisted events
    await _loadPersistedQueue();

    // Start flush timer
    _startFlushTimer();

    _isInitialized = true;
    AppLogger.info('EventTracker initialized with ${_eventQueue.length} queued events');
  }

  /// Track an event
  void track(AnalyticsEvent event) {
    if (!_isInitialized) {
      AppLogger.warning('EventTracker not initialized, event queued');
    }

    _eventQueue.add(event);

    // Trim queue if too large
    if (_eventQueue.length > _maxQueueSize) {
      final removed = _eventQueue.length - _maxQueueSize;
      _eventQueue.removeRange(0, removed);
      AppLogger.warning('Event queue trimmed, removed $removed old events');
    }

    // Persist queue
    _persistQueue();

    // Auto-flush if batch is full
    if (_eventQueue.length >= _batchSize) {
      flush();
    }

    AppLogger.debug('Event tracked: ${event.name} (queue: ${_eventQueue.length})');
  }

  /// Flush events to backend
  Future<void> flush() async {
    if (_isFlushing || _eventQueue.isEmpty) return;

    _isFlushing = true;

    try {
      // Take batch from queue
      final batch = _eventQueue.take(_batchSize).toList();

      if (_sendBatch != null) {
        await _sendBatch!(batch);

        // Remove sent events from queue
        _eventQueue.removeRange(0, batch.length);
        await _persistQueue();

        AppLogger.info('Flushed ${batch.length} events, ${_eventQueue.length} remaining');
      } else {
        // No send function, just log events
        for (final event in batch) {
          AppLogger.debug('Event: ${event.name} - ${jsonEncode(event.properties)}');
        }
        _eventQueue.removeRange(0, batch.length);
        await _persistQueue();
      }
    } catch (e, stackTrace) {
      AppLogger.error('Failed to flush events', e, stackTrace);
      // Events remain in queue for retry
    } finally {
      _isFlushing = false;
    }
  }

  /// Force flush all events
  Future<void> flushAll() async {
    while (_eventQueue.isNotEmpty && !_isFlushing) {
      await flush();
    }
  }

  /// Get queue size
  int get queueSize => _eventQueue.length;

  /// Check if queue is empty
  bool get isEmpty => _eventQueue.isEmpty;

  /// Start automatic flush timer
  void _startFlushTimer() {
    _flushTimer?.cancel();
    _flushTimer = Timer.periodic(_flushInterval, (_) {
      flush();
    });
  }

  /// Stop automatic flush timer
  void _stopFlushTimer() {
    _flushTimer?.cancel();
    _flushTimer = null;
  }

  /// Persist queue to storage
  Future<void> _persistQueue() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonList = _eventQueue.map((e) => jsonEncode(e.toJson())).toList();
      await prefs.setStringList(_queueKey, jsonList);
    } catch (e) {
      AppLogger.warning('Failed to persist event queue: $e');
    }
  }

  /// Load persisted queue from storage
  Future<void> _loadPersistedQueue() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonList = prefs.getStringList(_queueKey);

      if (jsonList != null && jsonList.isNotEmpty) {
        for (final json in jsonList) {
          try {
            final event = AnalyticsEvent.fromJson(
              jsonDecode(json) as Map<String, dynamic>,
            );
            _eventQueue.add(event);
          } catch (e) {
            AppLogger.warning('Failed to parse persisted event: $e');
          }
        }
      }
    } catch (e) {
      AppLogger.warning('Failed to load persisted event queue: $e');
    }
  }

  /// Clear event queue
  Future<void> clearQueue() async {
    _eventQueue.clear();
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_queueKey);
    AppLogger.info('Event queue cleared');
  }

  /// Get events by category
  List<AnalyticsEvent> getEventsByCategory(EventCategory category) {
    return _eventQueue.where((e) => e.category == category).toList();
  }

  /// Get events by type
  List<AnalyticsEvent> getEventsByType(EventType type) {
    return _eventQueue.where((e) => e.type == type).toList();
  }

  /// Get events in time range
  List<AnalyticsEvent> getEventsInRange(DateTime start, DateTime end) {
    return _eventQueue.where((e) {
      return e.timestamp.isAfter(start) && e.timestamp.isBefore(end);
    }).toList();
  }

  /// Dispose event tracker
  Future<void> dispose() async {
    _stopFlushTimer();

    // Final flush before dispose
    await flushAll();

    // Persist any remaining events
    await _persistQueue();

    AppLogger.info('EventTracker disposed');
  }
}

/// Debug event tracker for development
class DebugEventTracker extends EventTracker {
  final bool printEvents;
  final bool persistEvents;

  DebugEventTracker({
    this.printEvents = true,
    this.persistEvents = false,
  }) : super(sendBatch: null);

  @override
  void track(AnalyticsEvent event) {
    if (printEvents) {
      _printEvent(event);
    }

    if (persistEvents) {
      super.track(event);
    }
  }

  void _printEvent(AnalyticsEvent event) {
    final buffer = StringBuffer();
    buffer.writeln('┌─ Analytics Event ─────────────────');
    buffer.writeln('│ Name: ${event.name}');
    buffer.writeln('│ Category: ${event.category.name}');
    buffer.writeln('│ Type: ${event.type.name}');
    buffer.writeln('│ Timestamp: ${event.timestamp.toIso8601String()}');

    if (event.userId != null) {
      buffer.writeln('│ User ID: ${event.userId}');
    }
    if (event.sessionId != null) {
      buffer.writeln('│ Session ID: ${event.sessionId}');
    }

    if (event.properties.isNotEmpty) {
      buffer.writeln('│ Properties:');
      event.properties.forEach((key, value) {
        buffer.writeln('│   $key: $value');
      });
    }

    buffer.write('└───────────────────────────────────');

    AppLogger.debug(buffer.toString());
  }
}
