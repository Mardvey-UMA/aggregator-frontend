import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/utils/logger.dart';
import '../../../data/models/feed/feed_item.dart';
import '../../../data/models/feed/feed_response.dart';
import '../../../data/repositories/feed_repository.dart';
import '../../../domain/repositories/feed_repository_interface.dart';

/// Feed state containing items and pagination info
class FeedState {
  final List<FeedItem> items;
  final int currentPage;
  final bool hasMore;
  final bool isLoadingMore;
  final bool isRefreshing;
  final String? errorMessage;
  final int totalElements;

  const FeedState({
    this.items = const [],
    this.currentPage = 0,
    this.hasMore = true,
    this.isLoadingMore = false,
    this.isRefreshing = false,
    this.errorMessage = null,
    this.totalElements = 0,
  });

  bool get isEmpty => items.isEmpty;
  bool get hasError => errorMessage != null;

  FeedState copyWith({
    List<FeedItem>? items,
    int? currentPage,
    bool? hasMore,
    bool? isLoadingMore,
    bool? isRefreshing,
    String? errorMessage,
    int? totalElements,
  }) {
    return FeedState(
      items: items ?? this.items,
      currentPage: currentPage ?? this.currentPage,
      hasMore: hasMore ?? this.hasMore,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      isRefreshing: isRefreshing ?? this.isRefreshing,
      errorMessage: errorMessage,
      totalElements: totalElements ?? this.totalElements,
    );
  }
}

/// Feed notifier for managing feed state
class FeedNotifier extends AsyncNotifier<FeedState> {
  late final IFeedRepository _feedRepository;

  // Default page size
  static const int _pageSize = 20;

  @override
  Future<FeedState> build() async {
    _feedRepository = ref.watch(feedRepositoryProvider);

    // Load initial feed
    return _loadInitialFeed();
  }

  /// Load initial feed data
  Future<FeedState> _loadInitialFeed() async {
    try {
      AppLogger.info('Loading initial feed');

      final response = await _feedRepository.getFeed(
        const FeedRequest(page: 0, size: _pageSize),
      );

      return FeedState(
        items: response.content,
        currentPage: response.pagination.page,
        hasMore: response.pagination.hasNext,
        totalElements: response.pagination.totalElements,
      );
    } catch (e, stackTrace) {
      AppLogger.error('Failed to load initial feed', e, stackTrace);
      throw Exception('Failed to load feed: ${e.toString()}');
    }
  }

  /// Refresh the feed (pull-to-refresh)
  Future<void> refresh() async {
    final currentState = state.valueOrNull;
    if (currentState == null) return;

    // Don't refresh if already refreshing
    if (currentState.isRefreshing) return;

    state = AsyncData(currentState.copyWith(
      isRefreshing: true,
      errorMessage: null,
    ));

    try {
      AppLogger.info('Refreshing feed');

      final response = await _feedRepository.getFeed(
        const FeedRequest(page: 0, size: _pageSize),
      );

      state = AsyncData(FeedState(
        items: response.content,
        currentPage: response.pagination.page,
        hasMore: response.pagination.hasNext,
        isRefreshing: false,
        totalElements: response.pagination.totalElements,
      ));

      AppLogger.info('Feed refreshed: ${response.content.length} items');
    } catch (e, stackTrace) {
      AppLogger.error('Failed to refresh feed', e, stackTrace);

      state = AsyncData(currentState.copyWith(
        isRefreshing: false,
        errorMessage: 'Failed to refresh: ${e.toString()}',
      ));
    }
  }

  /// Load more items (infinite scroll)
  Future<void> loadMore() async {
    final currentState = state.valueOrNull;
    if (currentState == null) return;

    // Don't load if already loading, refreshing, or no more items
    if (currentState.isLoadingMore ||
        currentState.isRefreshing ||
        !currentState.hasMore) {
      return;
    }

    state = AsyncData(currentState.copyWith(
      isLoadingMore: true,
      errorMessage: null,
    ));

    try {
      final nextPage = currentState.currentPage + 1;
      AppLogger.info('Loading more feed items: page $nextPage');

      final response = await _feedRepository.getFeed(
        FeedRequest(page: nextPage, size: _pageSize),
      );

      final newItems = [...currentState.items, ...response.content];

      state = AsyncData(currentState.copyWith(
        items: newItems,
        currentPage: response.pagination.page,
        hasMore: response.pagination.hasNext,
        isLoadingMore: false,
        totalElements: response.pagination.totalElements,
      ));

      AppLogger.info(
        'Loaded ${response.content.length} more items. '
        'Total: ${newItems.length}',
      );
    } catch (e, stackTrace) {
      AppLogger.error('Failed to load more items', e, stackTrace);

      state = AsyncData(currentState.copyWith(
        isLoadingMore: false,
        errorMessage: 'Failed to load more: ${e.toString()}',
      ));
    }
  }

  /// Retry loading after an error
  Future<void> retry() async {
    state = const AsyncLoading();

    try {
      final newState = await _loadInitialFeed();
      state = AsyncData(newState);
    } catch (e) {
      state = AsyncError(e, StackTrace.current);
    }
  }

  /// Toggle bookmark for an item
  Future<void> toggleBookmark(String itemId) async {
    final currentState = state.valueOrNull;
    if (currentState == null) return;

    // Find the item
    final itemIndex = currentState.items.indexWhere((item) => item.id == itemId);
    if (itemIndex == -1) return;

    final item = currentState.items[itemIndex];
    final isCurrentlyBookmarked = item.isBookmarked;

    // Optimistically update UI
    final updatedItems = List<FeedItem>.from(currentState.items);
    updatedItems[itemIndex] = item.copyWith(
      isBookmarked: !isCurrentlyBookmarked,
      bookmarkCount: (item.bookmarkCount ?? 0) + (isCurrentlyBookmarked ? -1 : 1),
    );

    state = AsyncData(currentState.copyWith(items: updatedItems));

    try {
      if (isCurrentlyBookmarked) {
        await _feedRepository.removeBookmark(itemId);
        AppLogger.info('Bookmark removed: $itemId');
      } else {
        await _feedRepository.bookmarkContent(itemId);
        AppLogger.info('Bookmark added: $itemId');
      }
    } catch (e, stackTrace) {
      AppLogger.error('Failed to toggle bookmark', e, stackTrace);

      // Revert on error
      state = AsyncData(currentState.copyWith(
        errorMessage: 'Failed to update bookmark',
      ));
    }
  }

  /// Update a single item in the feed (e.g., after viewing details)
  void updateItem(FeedItem updatedItem) {
    final currentState = state.valueOrNull;
    if (currentState == null) return;

    final itemIndex = currentState.items.indexWhere(
      (item) => item.id == updatedItem.id,
    );

    if (itemIndex != -1) {
      final updatedItems = List<FeedItem>.from(currentState.items);
      updatedItems[itemIndex] = updatedItem;
      state = AsyncData(currentState.copyWith(items: updatedItems));
    }
  }

  /// Clear error message
  void clearError() {
    final currentState = state.valueOrNull;
    if (currentState != null) {
      state = AsyncData(currentState.copyWith(errorMessage: null));
    }
  }
}

/// Provider for feed state
final feedProvider = AsyncNotifierProvider<FeedNotifier, FeedState>(() {
  return FeedNotifier();
});

/// Provider for checking if feed is empty
final isFeedEmptyProvider = Provider<bool>((ref) {
  final feedState = ref.watch(feedProvider);
  return feedState.whenOrNull(
    data: (state) => state.isEmpty && !state.isRefreshing,
  ) ?? false;
});

/// Provider for checking if feed has error
final feedErrorProvider = Provider<String?>((ref) {
  final feedState = ref.watch(feedProvider);
  return feedState.whenOrNull(
    data: (state) => state.errorMessage,
    error: (error, _) => error.toString(),
  );
});

/// Provider for feed items count
final feedItemCountProvider = Provider<int>((ref) {
  final feedState = ref.watch(feedProvider);
  return feedState.whenOrNull(
    data: (state) => state.items.length,
  ) ?? 0;
});
