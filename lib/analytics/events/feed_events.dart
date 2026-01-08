import '../models/analytics_event.dart';

/// Detailed feed interaction event tracking
class FeedEventTracker {
  final void Function(AnalyticsEvent) _track;
  final String? Function() _getUserId;
  final String? Function() _getSessionId;

  FeedEventTracker({
    required void Function(AnalyticsEvent) track,
    required String? Function() getUserId,
    required String? Function() getSessionId,
  })  : _track = track,
        _getUserId = getUserId,
        _getSessionId = getSessionId;

  // ============================================================
  // FEED LOAD EVENTS
  // ============================================================

  /// Feed viewed (initial load)
  void feedViewed({
    required int itemCount,
    required int page,
    int? loadTimeMs,
    List<String>? categories,
    List<String>? contentTypes,
  }) {
    _track(AnalyticsEvent(
      category: EventCategory.content,
      type: EventType.feedLoad,
      name: 'feed_viewed',
      userId: _getUserId(),
      sessionId: _getSessionId(),
      properties: {
        'item_count': itemCount,
        'page': page,
        'is_initial_load': page == 0,
        if (loadTimeMs != null) 'load_time_ms': loadTimeMs,
        if (categories != null && categories.isNotEmpty)
          'categories': categories,
        if (contentTypes != null && contentTypes.isNotEmpty)
          'content_types': contentTypes,
      },
    ));
  }

  /// Feed refreshed (pull-to-refresh)
  void feedRefreshed({
    required int itemCount,
    required int newItemCount,
    int? loadTimeMs,
  }) {
    _track(AnalyticsEvent(
      category: EventCategory.content,
      type: EventType.feedRefresh,
      name: 'feed_refreshed',
      userId: _getUserId(),
      sessionId: _getSessionId(),
      properties: {
        'item_count': itemCount,
        'new_item_count': newItemCount,
        if (loadTimeMs != null) 'load_time_ms': loadTimeMs,
      },
    ));
  }

  /// Feed pagination (load more)
  void feedPaginated({
    required int currentPage,
    required int itemCount,
    required int totalItems,
    int? loadTimeMs,
  }) {
    _track(AnalyticsEvent(
      category: EventCategory.content,
      type: EventType.feedLoad,
      name: 'feed_paginated',
      userId: _getUserId(),
      sessionId: _getSessionId(),
      properties: {
        'current_page': currentPage,
        'item_count': itemCount,
        'total_items': totalItems,
        if (loadTimeMs != null) 'load_time_ms': loadTimeMs,
      },
    ));
  }

  /// Feed load failed
  void feedLoadFailed({
    required String errorMessage,
    required int statusCode,
    required int page,
  }) {
    _track(AnalyticsEvent(
      category: EventCategory.error,
      type: EventType.apiError,
      name: 'feed_load_failed',
      userId: _getUserId(),
      sessionId: _getSessionId(),
      properties: {
        'error_message': errorMessage,
        'status_code': statusCode,
        'page': page,
      },
    ));
  }

  // ============================================================
  // FEED ITEM IMPRESSION EVENTS
  // ============================================================

  /// Feed item became visible (impression tracking)
  void feedItemImpression({
    required String contentId,
    required String contentType,
    required int position,
    required int visibleTimeMs,
    String? title,
    String? primaryCategory,
    double? recommendationScore,
  }) {
    // Only track if visible for at least 1 second
    if (visibleTimeMs >= 1000) {
      _track(AnalyticsEvent(
        category: EventCategory.content,
        type: EventType.contentImpression,
        name: 'feed_item_impression',
        userId: _getUserId(),
        sessionId: _getSessionId(),
        properties: {
          'content_id': contentId,
          'content_type': contentType,
          'position': position,
          'visible_time_ms': visibleTimeMs,
          if (title != null) 'title': title,
          if (primaryCategory != null) 'primary_category': primaryCategory,
          if (recommendationScore != null)
            'recommendation_score': recommendationScore,
        },
      ));
    }
  }

  /// Multiple feed items became visible
  void feedItemsImpression({
    required List<Map<String, dynamic>> items,
  }) {
    for (final item in items) {
      if (item['visible_time_ms'] >= 1000) {
        feedItemImpression(
          contentId: item['content_id'] as String,
          contentType: item['content_type'] as String,
          position: item['position'] as int,
          visibleTimeMs: item['visible_time_ms'] as int,
          title: item['title'] as String?,
          primaryCategory: item['primary_category'] as String?,
          recommendationScore: item['recommendation_score'] as double?,
        );
      }
    }
  }

  // ============================================================
  // FEED ITEM CLICK EVENTS
  // ============================================================

  /// Feed item clicked
  void feedItemClicked({
    required String contentId,
    required String contentType,
    required int position,
    String? title,
    String? linkUrl,
    String? primaryCategory,
    double? recommendationScore,
  }) {
    _track(AnalyticsEvent(
      category: EventCategory.content,
      type: EventType.contentClick,
      name: 'feed_item_clicked',
      userId: _getUserId(),
      sessionId: _getSessionId(),
      properties: {
        'content_id': contentId,
        'content_type': contentType,
        'position': position,
        if (title != null) 'title': title,
        if (linkUrl != null) 'link_url': linkUrl,
        if (primaryCategory != null) 'primary_category': primaryCategory,
        if (recommendationScore != null)
          'recommendation_score': recommendationScore,
      },
    ));
  }

  /// External link clicked from feed item
  void feedItemLinkClicked({
    required String contentId,
    required String linkUrl,
    required int position,
  }) {
    _track(AnalyticsEvent(
      category: EventCategory.engagement,
      type: EventType.contentClick,
      name: 'feed_item_link_clicked',
      userId: _getUserId(),
      sessionId: _getSessionId(),
      properties: {
        'content_id': contentId,
        'link_url': linkUrl,
        'position': position,
        'action': 'external_link',
      },
    ));
  }

  // ============================================================
  // FEED SCROLL EVENTS
  // ============================================================

  /// Feed scrolled with depth tracking
  void feedScrollDepth({
    required double scrollDepth,
    required int visibleItemCount,
    required int totalItemCount,
  }) {
    // Track at milestone depths
    final depth = (scrollDepth * 100).round();
    if (depth == 25 || depth == 50 || depth == 75 || depth == 100) {
      _track(AnalyticsEvent(
        category: EventCategory.content,
        type: EventType.feedScroll,
        name: 'feed_scroll_depth_$depth',
        userId: _getUserId(),
        sessionId: _getSessionId(),
        properties: {
          'scroll_depth': scrollDepth,
          'depth_percentage': depth,
          'visible_item_count': visibleItemCount,
          'total_item_count': totalItemCount,
        },
      ));
    }
  }

  /// Feed scrolled to bottom (reached end)
  void feedScrolledToBottom({
    required int totalItemCount,
    required bool hasMore,
  }) {
    _track(AnalyticsEvent(
      category: EventCategory.content,
      type: EventType.feedScroll,
      name: 'feed_scrolled_to_bottom',
      userId: _getUserId(),
      sessionId: _getSessionId(),
      properties: {
        'total_item_count': totalItemCount,
        'has_more': hasMore,
      },
    ));
  }

  // ============================================================
  // BOOKMARK EVENTS
  // ============================================================

  /// Content bookmarked
  void contentBookmarked({
    required String contentId,
    required String contentType,
    String? title,
    int? position,
  }) {
    _track(AnalyticsEvent(
      category: EventCategory.engagement,
      type: EventType.bookmark,
      name: 'content_bookmarked',
      userId: _getUserId(),
      sessionId: _getSessionId(),
      properties: {
        'content_id': contentId,
        'content_type': contentType,
        if (title != null) 'title': title,
        if (position != null) 'position': position,
      },
    ));
  }

  /// Content unbookmarked
  void contentUnbookmarked({
    required String contentId,
    required String contentType,
    String? title,
    int? position,
  }) {
    _track(AnalyticsEvent(
      category: EventCategory.engagement,
      type: EventType.unbookmark,
      name: 'content_unbookmarked',
      userId: _getUserId(),
      sessionId: _getSessionId(),
      properties: {
        'content_id': contentId,
        'content_type': contentType,
        if (title != null) 'title': title,
        if (position != null) 'position': position,
      },
    ));
  }

  /// Bookmark failed
  void bookmarkFailed({
    required String contentId,
    required String errorMessage,
    required int statusCode,
  }) {
    _track(AnalyticsEvent(
      category: EventCategory.error,
      type: EventType.apiError,
      name: 'bookmark_failed',
      userId: _getUserId(),
      sessionId: _getSessionId(),
      properties: {
        'content_id': contentId,
        'error_message': errorMessage,
        'status_code': statusCode,
      },
    ));
  }

  // ============================================================
  // SEARCH EVENTS
  // ============================================================

  /// Search performed
  void searchPerformed({
    required String query,
    required int resultCount,
    int? loadTimeMs,
  }) {
    _track(AnalyticsEvent(
      category: EventCategory.engagement,
      type: EventType.search,
      name: 'search_performed',
      userId: _getUserId(),
      sessionId: _getSessionId(),
      properties: {
        'query': query,
        'query_length': query.length,
        'result_count': resultCount,
        if (loadTimeMs != null) 'load_time_ms': loadTimeMs,
      },
    ));
  }

  /// Search result clicked
  void searchResultClicked({
    required String contentId,
    required String query,
    required int position,
  }) {
    _track(AnalyticsEvent(
      category: EventCategory.engagement,
      type: EventType.contentClick,
      name: 'search_result_clicked',
      userId: _getUserId(),
      sessionId: _getSessionId(),
      properties: {
        'content_id': contentId,
        'query': query,
        'position': position,
      },
    ));
  }

  // ============================================================
  // FILTER EVENTS
  // ============================================================

  /// Feed filters applied
  void feedFiltersApplied({
    List<String>? categories,
    List<String>? contentTypes,
  }) {
    _track(AnalyticsEvent(
      category: EventCategory.engagement,
      type: EventType.feedLoad,
      name: 'feed_filters_applied',
      userId: _getUserId(),
      sessionId: _getSessionId(),
      properties: {
        'has_categories': categories != null && categories.isNotEmpty,
        'has_content_types': contentTypes != null && contentTypes.isNotEmpty,
        if (categories != null && categories.isNotEmpty)
          'categories': categories,
        if (contentTypes != null && contentTypes.isNotEmpty)
          'content_types': contentTypes,
      },
    ));
  }

  /// Feed filters cleared
  void feedFiltersCleared() {
    _track(AnalyticsEvent(
      category: EventCategory.engagement,
      type: EventType.feedLoad,
      name: 'feed_filters_cleared',
      userId: _getUserId(),
      sessionId: _getSessionId(),
      properties: {},
    ));
  }

  // ============================================================
  // TRENDING & CATEGORY EVENTS
  // ============================================================

  /// Trending feed viewed
  void trendingFeedViewed({
    required int itemCount,
    int? loadTimeMs,
  }) {
    _track(AnalyticsEvent(
      category: EventCategory.content,
      type: EventType.feedLoad,
      name: 'trending_feed_viewed',
      userId: _getUserId(),
      sessionId: _getSessionId(),
      properties: {
        'item_count': itemCount,
        if (loadTimeMs != null) 'load_time_ms': loadTimeMs,
        'feed_type': 'trending',
      },
    ));
  }

  /// Category feed viewed
  void categoryFeedViewed({
    required String category,
    required int itemCount,
    required int page,
    int? loadTimeMs,
  }) {
    _track(AnalyticsEvent(
      category: EventCategory.content,
      type: EventType.feedLoad,
      name: 'category_feed_viewed',
      userId: _getUserId(),
      sessionId: _getSessionId(),
      properties: {
        'category': category,
        'item_count': itemCount,
        'page': page,
        if (loadTimeMs != null) 'load_time_ms': loadTimeMs,
        'feed_type': 'category',
      },
    ));
  }

  /// Bookmarks feed viewed
  void bookmarksFeedViewed({
    required int itemCount,
    required int page,
    int? loadTimeMs,
  }) {
    _track(AnalyticsEvent(
      category: EventCategory.content,
      type: EventType.feedLoad,
      name: 'bookmarks_feed_viewed',
      userId: _getUserId(),
      sessionId: _getSessionId(),
      properties: {
        'item_count': itemCount,
        'page': page,
        if (loadTimeMs != null) 'load_time_ms': loadTimeMs,
        'feed_type': 'bookmarks',
      },
    ));
  }

  // ============================================================
  // CONTENT DETAIL EVENTS
  // ============================================================

  /// Content detail viewed
  void contentDetailViewed({
    required String contentId,
    required String contentType,
    String? title,
    String? primaryCategory,
    int? readingTimeMinutes,
  }) {
    _track(AnalyticsEvent(
      category: EventCategory.content,
      type: EventType.contentView,
      name: 'content_detail_viewed',
      userId: _getUserId(),
      sessionId: _getSessionId(),
      properties: {
        'content_id': contentId,
        'content_type': contentType,
        if (title != null) 'title': title,
        if (primaryCategory != null) 'primary_category': primaryCategory,
        if (readingTimeMinutes != null)
          'reading_time_minutes': readingTimeMinutes,
      },
    ));
  }

  /// Content reading time tracked
  void contentReadingTime({
    required String contentId,
    required int timeSpentMs,
    required double scrollDepth,
  }) {
    _track(AnalyticsEvent(
      category: EventCategory.engagement,
      type: EventType.contentView,
      name: 'content_reading_time',
      userId: _getUserId(),
      sessionId: _getSessionId(),
      properties: {
        'content_id': contentId,
        'time_spent_ms': timeSpentMs,
        'scroll_depth': scrollDepth,
      },
    ));
  }

  /// Share button clicked
  void contentShared({
    required String contentId,
    required String contentType,
    required String shareMethod,
  }) {
    _track(AnalyticsEvent(
      category: EventCategory.engagement,
      type: EventType.share,
      name: 'content_shared',
      userId: _getUserId(),
      sessionId: _getSessionId(),
      properties: {
        'content_id': contentId,
        'content_type': contentType,
        'share_method': shareMethod,
      },
    ));
  }
}
