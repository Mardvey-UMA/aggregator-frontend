import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/utils/logger.dart';
import '../../../data/models/feed/feed_item.dart';
import '../../../data/models/feed/feed_response.dart';
import '../../../data/repositories/feed_repository.dart';
import '../../../domain/repositories/feed_repository_interface.dart';

/// Filter options for the feed
class FeedFilters {
  final List<String> categories;
  final List<String> contentTypes;
  final String? searchQuery;

  const FeedFilters({
    this.categories = const [],
    this.contentTypes = const [],
    this.searchQuery,
  });

  bool get hasFilters =>
      categories.isNotEmpty || contentTypes.isNotEmpty || searchQuery != null;

  FeedFilters copyWith({
    List<String>? categories,
    List<String>? contentTypes,
    String? searchQuery,
  }) {
    return FeedFilters(
      categories: categories ?? this.categories,
      contentTypes: contentTypes ?? this.contentTypes,
      searchQuery: searchQuery ?? this.searchQuery,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is FeedFilters &&
        _listEquals(other.categories, categories) &&
        _listEquals(other.contentTypes, contentTypes) &&
        other.searchQuery == searchQuery;
  }

  @override
  int get hashCode =>
      categories.hashCode ^ contentTypes.hashCode ^ searchQuery.hashCode;

  bool _listEquals<T>(List<T> a, List<T> b) {
    if (a.length != b.length) return false;
    for (int i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }
}

/// Extended feed state with filters
class FilteredFeedState {
  final List<FeedItem> items;
  final int currentPage;
  final bool hasMore;
  final bool isLoadingMore;
  final bool isRefreshing;
  final String? errorMessage;
  final int totalElements;
  final FeedFilters filters;

  const FilteredFeedState({
    this.items = const [],
    this.currentPage = 0,
    this.hasMore = true,
    this.isLoadingMore = false,
    this.isRefreshing = false,
    this.errorMessage = null,
    this.totalElements = 0,
    this.filters = const FeedFilters(),
  });

  bool get isEmpty => items.isEmpty;
  bool get hasError => errorMessage != null;
  bool get canLoadMore => hasMore && !isLoadingMore && !isRefreshing;

  FilteredFeedState copyWith({
    List<FeedItem>? items,
    int? currentPage,
    bool? hasMore,
    bool? isLoadingMore,
    bool? isRefreshing,
    String? errorMessage,
    int? totalElements,
    FeedFilters? filters,
  }) {
    return FilteredFeedState(
      items: items ?? this.items,
      currentPage: currentPage ?? this.currentPage,
      hasMore: hasMore ?? this.hasMore,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      isRefreshing: isRefreshing ?? this.isRefreshing,
      errorMessage: errorMessage,
      totalElements: totalElements ?? this.totalElements,
      filters: filters ?? this.filters,
    );
  }
}

/// Filtered feed notifier with category/content type filtering
class FilteredFeedNotifier extends AsyncNotifier<FilteredFeedState> {
  late final IFeedRepository _feedRepository;

  static const int _pageSize = 20;

  @override
  Future<FilteredFeedState> build() async {
    _feedRepository = ref.watch(feedRepositoryProvider);
    return _loadFeed(const FeedFilters());
  }

  /// Load feed with current filters
  Future<FilteredFeedState> _loadFeed(FeedFilters filters) async {
    try {
      AppLogger.info('Loading filtered feed: $filters');

      final request = FeedRequest(
        page: 0,
        size: _pageSize,
        categories: filters.categories.isEmpty ? null : filters.categories,
        contentTypes: filters.contentTypes.isEmpty ? null : filters.contentTypes,
      );

      final response = await _feedRepository.getFeed(request);

      return FilteredFeedState(
        items: response.content,
        currentPage: response.pagination.page,
        hasMore: response.pagination.hasNext,
        totalElements: response.pagination.totalElements,
        filters: filters,
      );
    } catch (e, stackTrace) {
      AppLogger.error('Failed to load filtered feed', e, stackTrace);
      throw Exception('Failed to load feed: ${e.toString()}');
    }
  }

  /// Apply new filters
  Future<void> applyFilters(FeedFilters filters) async {
    final currentState = state.valueOrNull;
    if (currentState != null && currentState.filters == filters) {
      return; // No change in filters
    }

    state = const AsyncLoading();

    try {
      final newState = await _loadFeed(filters);
      state = AsyncData(newState);
    } catch (e) {
      state = AsyncError(e, StackTrace.current);
    }
  }

  /// Clear all filters
  Future<void> clearFilters() async {
    await applyFilters(const FeedFilters());
  }

  /// Refresh feed with current filters
  Future<void> refresh() async {
    final currentState = state.valueOrNull;
    if (currentState == null || currentState.isRefreshing) return;

    state = AsyncData(currentState.copyWith(
      isRefreshing: true,
      errorMessage: null,
    ));

    try {
      final newState = await _loadFeed(currentState.filters);
      state = AsyncData(newState.copyWith(isRefreshing: false));
    } catch (e, stackTrace) {
      AppLogger.error('Failed to refresh filtered feed', e, stackTrace);
      state = AsyncData(currentState.copyWith(
        isRefreshing: false,
        errorMessage: 'Failed to refresh: ${e.toString()}',
      ));
    }
  }

  /// Load more items with current filters
  Future<void> loadMore() async {
    final currentState = state.valueOrNull;
    if (currentState == null || !currentState.canLoadMore) return;

    state = AsyncData(currentState.copyWith(
      isLoadingMore: true,
      errorMessage: null,
    ));

    try {
      final nextPage = currentState.currentPage + 1;

      final request = FeedRequest(
        page: nextPage,
        size: _pageSize,
        categories: currentState.filters.categories.isEmpty
            ? null
            : currentState.filters.categories,
        contentTypes: currentState.filters.contentTypes.isEmpty
            ? null
            : currentState.filters.contentTypes,
      );

      final response = await _feedRepository.getFeed(request);

      state = AsyncData(currentState.copyWith(
        items: [...currentState.items, ...response.content],
        currentPage: response.pagination.page,
        hasMore: response.pagination.hasNext,
        isLoadingMore: false,
        totalElements: response.pagination.totalElements,
      ));
    } catch (e, stackTrace) {
      AppLogger.error('Failed to load more filtered items', e, stackTrace);
      state = AsyncData(currentState.copyWith(
        isLoadingMore: false,
        errorMessage: 'Failed to load more: ${e.toString()}',
      ));
    }
  }

  /// Toggle category filter
  void toggleCategory(String category) {
    final currentState = state.valueOrNull;
    if (currentState == null) return;

    final categories = List<String>.from(currentState.filters.categories);
    if (categories.contains(category)) {
      categories.remove(category);
    } else {
      categories.add(category);
    }

    applyFilters(currentState.filters.copyWith(categories: categories));
  }

  /// Toggle content type filter
  void toggleContentType(String contentType) {
    final currentState = state.valueOrNull;
    if (currentState == null) return;

    final contentTypes = List<String>.from(currentState.filters.contentTypes);
    if (contentTypes.contains(contentType)) {
      contentTypes.remove(contentType);
    } else {
      contentTypes.add(contentType);
    }

    applyFilters(currentState.filters.copyWith(contentTypes: contentTypes));
  }

  /// Retry after error
  Future<void> retry() async {
    final currentFilters = state.valueOrNull?.filters ?? const FeedFilters();
    state = const AsyncLoading();

    try {
      final newState = await _loadFeed(currentFilters);
      state = AsyncData(newState);
    } catch (e) {
      state = AsyncError(e, StackTrace.current);
    }
  }
}

/// Provider for filtered feed
final filteredFeedProvider =
    AsyncNotifierProvider<FilteredFeedNotifier, FilteredFeedState>(() {
  return FilteredFeedNotifier();
});

/// Provider for current filters
final feedFiltersProvider = Provider<FeedFilters>((ref) {
  final feedState = ref.watch(filteredFeedProvider);
  return feedState.whenOrNull(
    data: (state) => state.filters,
  ) ?? const FeedFilters();
});

/// Pagination controller for scroll-based loading
class FeedPaginationController {
  final ScrollController scrollController;
  final VoidCallback onLoadMore;
  final double loadMoreThreshold;

  bool _isDisposed = false;

  FeedPaginationController({
    ScrollController? scrollController,
    required this.onLoadMore,
    this.loadMoreThreshold = 200.0,
  }) : scrollController = scrollController ?? ScrollController() {
    this.scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    if (_isDisposed) return;

    if (scrollController.position.pixels >=
        scrollController.position.maxScrollExtent - loadMoreThreshold) {
      onLoadMore();
    }
  }

  void dispose() {
    _isDisposed = true;
    scrollController.removeListener(_onScroll);
    scrollController.dispose();
  }
}

/// Provider for creating pagination controller
final feedPaginationControllerProvider =
    Provider.family<FeedPaginationController, VoidCallback>((ref, onLoadMore) {
  final controller = FeedPaginationController(onLoadMore: onLoadMore);

  ref.onDispose(() {
    controller.dispose();
  });

  return controller;
});

/// Trending feed provider
final trendingFeedProvider = FutureProvider<List<FeedItem>>((ref) async {
  final feedRepository = ref.watch(feedRepositoryProvider);
  return feedRepository.getTrending(limit: 10);
});

/// Bookmarks feed provider
class BookmarksFeedNotifier extends AsyncNotifier<FilteredFeedState> {
  late final IFeedRepository _feedRepository;

  static const int _pageSize = 20;

  @override
  Future<FilteredFeedState> build() async {
    _feedRepository = ref.watch(feedRepositoryProvider);
    return _loadBookmarks();
  }

  Future<FilteredFeedState> _loadBookmarks() async {
    try {
      final response = await _feedRepository.getBookmarks(page: 0, size: _pageSize);

      return FilteredFeedState(
        items: response.content,
        currentPage: response.pagination.page,
        hasMore: response.pagination.hasNext,
        totalElements: response.pagination.totalElements,
      );
    } catch (e, stackTrace) {
      AppLogger.error('Failed to load bookmarks', e, stackTrace);
      throw Exception('Failed to load bookmarks: ${e.toString()}');
    }
  }

  Future<void> refresh() async {
    final currentState = state.valueOrNull;
    if (currentState == null || currentState.isRefreshing) return;

    state = AsyncData(currentState.copyWith(isRefreshing: true));

    try {
      final newState = await _loadBookmarks();
      state = AsyncData(newState);
    } catch (e) {
      state = AsyncData(currentState.copyWith(
        isRefreshing: false,
        errorMessage: e.toString(),
      ));
    }
  }

  Future<void> loadMore() async {
    final currentState = state.valueOrNull;
    if (currentState == null || !currentState.canLoadMore) return;

    state = AsyncData(currentState.copyWith(isLoadingMore: true));

    try {
      final nextPage = currentState.currentPage + 1;
      final response = await _feedRepository.getBookmarks(
        page: nextPage,
        size: _pageSize,
      );

      state = AsyncData(currentState.copyWith(
        items: [...currentState.items, ...response.content],
        currentPage: response.pagination.page,
        hasMore: response.pagination.hasNext,
        isLoadingMore: false,
        totalElements: response.pagination.totalElements,
      ));
    } catch (e) {
      state = AsyncData(currentState.copyWith(
        isLoadingMore: false,
        errorMessage: e.toString(),
      ));
    }
  }
}

final bookmarksFeedProvider =
    AsyncNotifierProvider<BookmarksFeedNotifier, FilteredFeedState>(() {
  return BookmarksFeedNotifier();
});
