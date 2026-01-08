import '../models/analytics_event.dart';

/// Detailed onboarding flow event tracking
class OnboardingEventTracker {
  final void Function(AnalyticsEvent) _track;
  final String? Function() _getUserId;
  final String? Function() _getSessionId;

  OnboardingEventTracker({
    required void Function(AnalyticsEvent) track,
    required String? Function() getUserId,
    required String? Function() getSessionId,
  })  : _track = track,
        _getUserId = getUserId,
        _getSessionId = getSessionId;

  // ============================================================
  // ONBOARDING FLOW EVENTS
  // ============================================================

  /// Onboarding flow started
  void onboardingStarted() {
    _track(AnalyticsEvent(
      category: EventCategory.navigation,
      type: EventType.screenView,
      name: 'onboarding_started',
      userId: _getUserId(),
      sessionId: _getSessionId(),
      properties: {
        'step': 'started',
        'page': 0,
      },
    ));
  }

  /// Onboarding page viewed
  void onboardingPageViewed({
    required int pageIndex,
    required int totalPages,
    required String pageTitle,
  }) {
    _track(AnalyticsEvent(
      category: EventCategory.navigation,
      type: EventType.screenView,
      name: 'onboarding_page_viewed',
      userId: _getUserId(),
      sessionId: _getSessionId(),
      properties: {
        'page_index': pageIndex,
        'total_pages': totalPages,
        'page_title': pageTitle,
        'progress_percentage': ((pageIndex + 1) / totalPages * 100).round(),
      },
    ));
  }

  /// Onboarding page swiped (gesture navigation)
  void onboardingPageSwiped({
    required int fromPage,
    required int toPage,
    required String direction, // 'forward' or 'backward'
  }) {
    _track(AnalyticsEvent(
      category: EventCategory.engagement,
      type: EventType.screenView,
      name: 'onboarding_page_swiped',
      userId: _getUserId(),
      sessionId: _getSessionId(),
      properties: {
        'from_page': fromPage,
        'to_page': toPage,
        'direction': direction,
      },
    ));
  }

  /// Next button clicked
  void onboardingNextClicked({
    required int currentPage,
    required int totalPages,
  }) {
    _track(AnalyticsEvent(
      category: EventCategory.engagement,
      type: EventType.contentClick,
      name: 'onboarding_next_clicked',
      userId: _getUserId(),
      sessionId: _getSessionId(),
      properties: {
        'current_page': currentPage,
        'total_pages': totalPages,
      },
    ));
  }

  /// Back button clicked
  void onboardingBackClicked({
    required int currentPage,
    required int totalPages,
  }) {
    _track(AnalyticsEvent(
      category: EventCategory.engagement,
      type: EventType.contentClick,
      name: 'onboarding_back_clicked',
      userId: _getUserId(),
      sessionId: _getSessionId(),
      properties: {
        'current_page': currentPage,
        'total_pages': totalPages,
      },
    ));
  }

  /// Onboarding completed successfully
  void onboardingCompleted({
    required int totalPages,
    required int durationMs,
  }) {
    _track(AnalyticsEvent(
      category: EventCategory.navigation,
      type: EventType.screenExit,
      name: 'onboarding_completed',
      userId: _getUserId(),
      sessionId: _getSessionId(),
      properties: {
        'step': 'completed',
        'total_pages': totalPages,
        'duration_ms': durationMs,
        'completion_rate': 1.0,
      },
    ));
  }

  /// Onboarding skipped
  void onboardingSkipped({
    required int currentPage,
    required int totalPages,
    required int durationMs,
  }) {
    _track(AnalyticsEvent(
      category: EventCategory.navigation,
      type: EventType.screenExit,
      name: 'onboarding_skipped',
      userId: _getUserId(),
      sessionId: _getSessionId(),
      properties: {
        'step': 'skipped',
        'skipped_at_page': currentPage,
        'total_pages': totalPages,
        'duration_ms': durationMs,
        'completion_rate': (currentPage / totalPages),
      },
    ));
  }

  /// Time spent on onboarding page
  void onboardingPageTimeSpent({
    required int pageIndex,
    required int timeSpentMs,
  }) {
    _track(AnalyticsEvent(
      category: EventCategory.engagement,
      type: EventType.screenExit,
      name: 'onboarding_page_time_spent',
      userId: _getUserId(),
      sessionId: _getSessionId(),
      properties: {
        'page_index': pageIndex,
        'time_spent_ms': timeSpentMs,
      },
    ));
  }

  // ============================================================
  // CATEGORY SELECTION EVENTS (from API onboarding flow)
  // ============================================================

  /// Available categories loaded
  void onboardingCategoriesLoaded({
    required int categoryCount,
    required List<String> categories,
  }) {
    _track(AnalyticsEvent(
      category: EventCategory.content,
      type: EventType.feedLoad,
      name: 'onboarding_categories_loaded',
      userId: _getUserId(),
      sessionId: _getSessionId(),
      properties: {
        'category_count': categoryCount,
        'categories': categories,
      },
    ));
  }

  /// User selected categories
  void onboardingCategoriesSelected({
    required List<String> selectedCategories,
    required int totalAvailable,
  }) {
    _track(AnalyticsEvent(
      category: EventCategory.engagement,
      type: EventType.contentClick,
      name: 'onboarding_categories_selected',
      userId: _getUserId(),
      sessionId: _getSessionId(),
      properties: {
        'selected_count': selectedCategories.length,
        'selected_categories': selectedCategories,
        'total_available': totalAvailable,
        'selection_rate': (selectedCategories.length / totalAvailable),
      },
    ));
  }

  /// Category toggled (selected/deselected)
  void onboardingCategoryToggled({
    required String category,
    required bool isSelected,
  }) {
    _track(AnalyticsEvent(
      category: EventCategory.engagement,
      type: EventType.contentClick,
      name: 'onboarding_category_toggled',
      userId: _getUserId(),
      sessionId: _getSessionId(),
      properties: {
        'category': category,
        'is_selected': isSelected,
        'action': isSelected ? 'selected' : 'deselected',
      },
    ));
  }

  // ============================================================
  // CONTENT TYPE SELECTION EVENTS (from API onboarding flow)
  // ============================================================

  /// User selected content types
  void onboardingContentTypesSelected({
    required List<String> selectedContentTypes,
    required int totalAvailable,
  }) {
    _track(AnalyticsEvent(
      category: EventCategory.engagement,
      type: EventType.contentClick,
      name: 'onboarding_content_types_selected',
      userId: _getUserId(),
      sessionId: _getSessionId(),
      properties: {
        'selected_count': selectedContentTypes.length,
        'selected_content_types': selectedContentTypes,
        'total_available': totalAvailable,
        'selection_rate': (selectedContentTypes.length / totalAvailable),
      },
    ));
  }

  /// Content type toggled (selected/deselected)
  void onboardingContentTypeToggled({
    required String contentType,
    required bool isSelected,
  }) {
    _track(AnalyticsEvent(
      category: EventCategory.engagement,
      type: EventType.contentClick,
      name: 'onboarding_content_type_toggled',
      userId: _getUserId(),
      sessionId: _getSessionId(),
      properties: {
        'content_type': contentType,
        'is_selected': isSelected,
        'action': isSelected ? 'selected' : 'deselected',
      },
    ));
  }

  // ============================================================
  // ONBOARDING API EVENTS
  // ============================================================

  /// Onboarding status checked
  void onboardingStatusChecked({
    required String currentStep,
    required bool completed,
    required bool skipped,
  }) {
    _track(AnalyticsEvent(
      category: EventCategory.navigation,
      type: EventType.screenView,
      name: 'onboarding_status_checked',
      userId: _getUserId(),
      sessionId: _getSessionId(),
      properties: {
        'current_step': currentStep,
        'completed': completed,
        'skipped': skipped,
      },
    ));
  }

  /// Onboarding preferences saved to backend
  void onboardingPreferencesSaved({
    required String step,
    required bool success,
    List<String>? selectedCategories,
    List<String>? selectedContentTypes,
  }) {
    _track(AnalyticsEvent(
      category: EventCategory.engagement,
      type: EventType.contentClick,
      name: 'onboarding_preferences_saved',
      userId: _getUserId(),
      sessionId: _getSessionId(),
      properties: {
        'step': step,
        'success': success,
        if (selectedCategories != null) 'selected_categories': selectedCategories,
        if (selectedContentTypes != null)
          'selected_content_types': selectedContentTypes,
      },
    ));
  }

  /// Onboarding finalized on backend
  void onboardingFinalized({
    required bool success,
    required int totalDurationMs,
    List<String>? finalCategories,
    List<String>? finalContentTypes,
  }) {
    _track(AnalyticsEvent(
      category: EventCategory.navigation,
      type: EventType.screenExit,
      name: 'onboarding_finalized',
      userId: _getUserId(),
      sessionId: _getSessionId(),
      properties: {
        'success': success,
        'total_duration_ms': totalDurationMs,
        if (finalCategories != null) 'final_categories': finalCategories,
        if (finalContentTypes != null) 'final_content_types': finalContentTypes,
      },
    ));
  }

  /// Onboarding API call failed
  void onboardingApiFailed({
    required String endpoint,
    required String errorMessage,
    required int statusCode,
  }) {
    _track(AnalyticsEvent(
      category: EventCategory.error,
      type: EventType.apiError,
      name: 'onboarding_api_failed',
      userId: _getUserId(),
      sessionId: _getSessionId(),
      properties: {
        'endpoint': endpoint,
        'error_message': errorMessage,
        'status_code': statusCode,
      },
    ));
  }

  // ============================================================
  // ONBOARDING DROP-OFF TRACKING
  // ============================================================

  /// User dropped off onboarding (closed app or navigated away)
  void onboardingDropoff({
    required int currentPage,
    required int totalPages,
    required int durationMs,
  }) {
    _track(AnalyticsEvent(
      category: EventCategory.navigation,
      type: EventType.screenExit,
      name: 'onboarding_dropoff',
      userId: _getUserId(),
      sessionId: _getSessionId(),
      properties: {
        'dropoff_page': currentPage,
        'total_pages': totalPages,
        'duration_ms': durationMs,
        'completion_rate': (currentPage / totalPages),
      },
    ));
  }
}
