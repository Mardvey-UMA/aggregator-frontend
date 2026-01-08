import '../models/analytics_event.dart';

/// Detailed navigation and screen view event tracking
class NavigationEventTracker {
  final void Function(AnalyticsEvent) _track;
  final String? Function() _getUserId;
  final String? Function() _getSessionId;

  NavigationEventTracker({
    required void Function(AnalyticsEvent) track,
    required String? Function() getUserId,
    required String? Function() getSessionId,
  })  : _track = track,
        _getUserId = getUserId,
        _getSessionId = getSessionId;

  // ============================================================
  // SCREEN VIEW EVENTS
  // ============================================================

  /// Screen viewed with full details
  void screenViewed({
    required String screenName,
    String? screenClass,
    String? previousScreen,
    Map<String, dynamic>? extra,
  }) {
    _track(AnalyticsEvent(
      category: EventCategory.navigation,
      type: EventType.screenView,
      name: 'screen_viewed',
      userId: _getUserId(),
      sessionId: _getSessionId(),
      properties: {
        'screen_name': screenName,
        if (screenClass != null) 'screen_class': screenClass,
        if (previousScreen != null) 'previous_screen': previousScreen,
        ...?extra,
      },
    ));
  }

  /// Screen duration tracked (when leaving screen)
  void screenDurationTracked({
    required String screenName,
    required int durationMs,
    Map<String, dynamic>? extra,
  }) {
    _track(AnalyticsEvent(
      category: EventCategory.navigation,
      type: EventType.screenExit,
      name: 'screen_duration_tracked',
      userId: _getUserId(),
      sessionId: _getSessionId(),
      properties: {
        'screen_name': screenName,
        'duration_ms': durationMs,
        'duration_seconds': (durationMs / 1000).round(),
        ...?extra,
      },
    ));
  }

  // ============================================================
  // SPECIFIC SCREEN EVENTS
  // ============================================================

  /// Splash screen viewed
  void splashScreenViewed() {
    _track(AnalyticsEvent(
      category: EventCategory.navigation,
      type: EventType.screenView,
      name: 'splash_screen_viewed',
      userId: _getUserId(),
      sessionId: _getSessionId(),
      properties: {
        'screen_name': 'splash',
      },
    ));
  }

  /// Login screen viewed
  void loginScreenViewed() {
    _track(AnalyticsEvent(
      category: EventCategory.navigation,
      type: EventType.screenView,
      name: 'login_screen_viewed',
      userId: _getUserId(),
      sessionId: _getSessionId(),
      properties: {
        'screen_name': 'login',
      },
    ));
  }

  /// Register screen viewed
  void registerScreenViewed() {
    _track(AnalyticsEvent(
      category: EventCategory.navigation,
      type: EventType.screenView,
      name: 'register_screen_viewed',
      userId: _getUserId(),
      sessionId: _getSessionId(),
      properties: {
        'screen_name': 'register',
      },
    ));
  }

  /// Feed screen viewed
  void feedScreenViewed() {
    _track(AnalyticsEvent(
      category: EventCategory.navigation,
      type: EventType.screenView,
      name: 'feed_screen_viewed',
      userId: _getUserId(),
      sessionId: _getSessionId(),
      properties: {
        'screen_name': 'feed',
      },
    ));
  }

  /// Bookmarks screen viewed
  void bookmarksScreenViewed() {
    _track(AnalyticsEvent(
      category: EventCategory.navigation,
      type: EventType.screenView,
      name: 'bookmarks_screen_viewed',
      userId: _getUserId(),
      sessionId: _getSessionId(),
      properties: {
        'screen_name': 'bookmarks',
      },
    ));
  }

  /// Profile/Settings screen viewed
  void profileScreenViewed() {
    _track(AnalyticsEvent(
      category: EventCategory.navigation,
      type: EventType.screenView,
      name: 'profile_screen_viewed',
      userId: _getUserId(),
      sessionId: _getSessionId(),
      properties: {
        'screen_name': 'profile',
      },
    ));
  }

  /// Search screen viewed
  void searchScreenViewed() {
    _track(AnalyticsEvent(
      category: EventCategory.navigation,
      type: EventType.screenView,
      name: 'search_screen_viewed',
      userId: _getUserId(),
      sessionId: _getSessionId(),
      properties: {
        'screen_name': 'search',
      },
    ));
  }

  /// Content detail screen viewed
  void contentDetailScreenViewed({
    required String contentId,
  }) {
    _track(AnalyticsEvent(
      category: EventCategory.navigation,
      type: EventType.screenView,
      name: 'content_detail_screen_viewed',
      userId: _getUserId(),
      sessionId: _getSessionId(),
      properties: {
        'screen_name': 'content_detail',
        'content_id': contentId,
      },
    ));
  }

  // ============================================================
  // NAVIGATION ACTIONS
  // ============================================================

  /// Navigation bar item tapped
  void navigationBarTapped({
    required String destination,
    required int index,
    String? previousDestination,
  }) {
    _track(AnalyticsEvent(
      category: EventCategory.engagement,
      type: EventType.contentClick,
      name: 'navigation_bar_tapped',
      userId: _getUserId(),
      sessionId: _getSessionId(),
      properties: {
        'destination': destination,
        'index': index,
        if (previousDestination != null) 'previous_destination': previousDestination,
      },
    ));
  }

  /// Back button pressed
  void backButtonPressed({
    required String currentScreen,
    String? previousScreen,
  }) {
    _track(AnalyticsEvent(
      category: EventCategory.engagement,
      type: EventType.contentClick,
      name: 'back_button_pressed',
      userId: _getUserId(),
      sessionId: _getSessionId(),
      properties: {
        'current_screen': currentScreen,
        if (previousScreen != null) 'previous_screen': previousScreen,
      },
    ));
  }

  /// Deep link opened
  void deepLinkOpened({
    required String link,
    required String destination,
  }) {
    _track(AnalyticsEvent(
      category: EventCategory.navigation,
      type: EventType.screenView,
      name: 'deep_link_opened',
      userId: _getUserId(),
      sessionId: _getSessionId(),
      properties: {
        'link': link,
        'destination': destination,
      },
    ));
  }

  /// App link/universal link opened
  void appLinkOpened({
    required String url,
    required String source,
  }) {
    _track(AnalyticsEvent(
      category: EventCategory.navigation,
      type: EventType.screenView,
      name: 'app_link_opened',
      userId: _getUserId(),
      sessionId: _getSessionId(),
      properties: {
        'url': url,
        'source': source,
      },
    ));
  }

  // ============================================================
  // DRAWER & MENU EVENTS
  // ============================================================

  /// Navigation drawer opened
  void drawerOpened() {
    _track(AnalyticsEvent(
      category: EventCategory.engagement,
      type: EventType.contentClick,
      name: 'drawer_opened',
      userId: _getUserId(),
      sessionId: _getSessionId(),
      properties: {},
    ));
  }

  /// Navigation drawer closed
  void drawerClosed({
    required int durationMs,
  }) {
    _track(AnalyticsEvent(
      category: EventCategory.engagement,
      type: EventType.contentClick,
      name: 'drawer_closed',
      userId: _getUserId(),
      sessionId: _getSessionId(),
      properties: {
        'duration_ms': durationMs,
      },
    ));
  }

  /// Drawer menu item clicked
  void drawerMenuItemClicked({
    required String menuItem,
  }) {
    _track(AnalyticsEvent(
      category: EventCategory.engagement,
      type: EventType.contentClick,
      name: 'drawer_menu_item_clicked',
      userId: _getUserId(),
      sessionId: _getSessionId(),
      properties: {
        'menu_item': menuItem,
      },
    ));
  }

  // ============================================================
  // TAB NAVIGATION EVENTS
  // ============================================================

  /// Tab switched
  void tabSwitched({
    required String tabName,
    required int tabIndex,
    String? previousTab,
  }) {
    _track(AnalyticsEvent(
      category: EventCategory.engagement,
      type: EventType.contentClick,
      name: 'tab_switched',
      userId: _getUserId(),
      sessionId: _getSessionId(),
      properties: {
        'tab_name': tabName,
        'tab_index': tabIndex,
        if (previousTab != null) 'previous_tab': previousTab,
      },
    ));
  }

  // ============================================================
  // MODAL & DIALOG EVENTS
  // ============================================================

  /// Bottom sheet opened
  void bottomSheetOpened({
    required String sheetType,
    String? trigger,
  }) {
    _track(AnalyticsEvent(
      category: EventCategory.engagement,
      type: EventType.contentClick,
      name: 'bottom_sheet_opened',
      userId: _getUserId(),
      sessionId: _getSessionId(),
      properties: {
        'sheet_type': sheetType,
        if (trigger != null) 'trigger': trigger,
      },
    ));
  }

  /// Bottom sheet closed
  void bottomSheetClosed({
    required String sheetType,
    required int durationMs,
    required bool dismissedByUser,
  }) {
    _track(AnalyticsEvent(
      category: EventCategory.engagement,
      type: EventType.contentClick,
      name: 'bottom_sheet_closed',
      userId: _getUserId(),
      sessionId: _getSessionId(),
      properties: {
        'sheet_type': sheetType,
        'duration_ms': durationMs,
        'dismissed_by_user': dismissedByUser,
      },
    ));
  }

  /// Dialog shown
  void dialogShown({
    required String dialogType,
    String? trigger,
  }) {
    _track(AnalyticsEvent(
      category: EventCategory.engagement,
      type: EventType.contentClick,
      name: 'dialog_shown',
      userId: _getUserId(),
      sessionId: _getSessionId(),
      properties: {
        'dialog_type': dialogType,
        if (trigger != null) 'trigger': trigger,
      },
    ));
  }

  /// Dialog action taken
  void dialogActionTaken({
    required String dialogType,
    required String action,
  }) {
    _track(AnalyticsEvent(
      category: EventCategory.engagement,
      type: EventType.contentClick,
      name: 'dialog_action_taken',
      userId: _getUserId(),
      sessionId: _getSessionId(),
      properties: {
        'dialog_type': dialogType,
        'action': action,
      },
    ));
  }

  // ============================================================
  // ERROR SCREENS
  // ============================================================

  /// Error screen shown
  void errorScreenShown({
    required String errorType,
    required String errorMessage,
    String? context,
  }) {
    _track(AnalyticsEvent(
      category: EventCategory.error,
      type: EventType.appError,
      name: 'error_screen_shown',
      userId: _getUserId(),
      sessionId: _getSessionId(),
      properties: {
        'error_type': errorType,
        'error_message': errorMessage,
        if (context != null) 'context': context,
      },
    ));
  }

  /// Error retry button clicked
  void errorRetryClicked({
    required String errorType,
    required String context,
  }) {
    _track(AnalyticsEvent(
      category: EventCategory.engagement,
      type: EventType.contentClick,
      name: 'error_retry_clicked',
      userId: _getUserId(),
      sessionId: _getSessionId(),
      properties: {
        'error_type': errorType,
        'context': context,
      },
    ));
  }

  // ============================================================
  // APP STATE EVENTS
  // ============================================================

  /// App opened/resumed
  void appResumed({
    required int inactiveDurationMs,
  }) {
    _track(AnalyticsEvent(
      category: EventCategory.session,
      type: EventType.appForeground,
      name: 'app_resumed',
      userId: _getUserId(),
      sessionId: _getSessionId(),
      properties: {
        'inactive_duration_ms': inactiveDurationMs,
        'inactive_duration_seconds': (inactiveDurationMs / 1000).round(),
      },
    ));
  }

  /// App backgrounded/paused
  void appBackgrounded({
    required int activeDurationMs,
    String? currentScreen,
  }) {
    _track(AnalyticsEvent(
      category: EventCategory.session,
      type: EventType.appBackground,
      name: 'app_backgrounded',
      userId: _getUserId(),
      sessionId: _getSessionId(),
      properties: {
        'active_duration_ms': activeDurationMs,
        'active_duration_seconds': (activeDurationMs / 1000).round(),
        if (currentScreen != null) 'current_screen': currentScreen,
      },
    ));
  }
}
