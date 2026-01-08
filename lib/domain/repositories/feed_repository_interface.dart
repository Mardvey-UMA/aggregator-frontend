import '../../data/models/feed/feed_item.dart';
import '../../data/models/feed/feed_response.dart';

/// Abstract interface for feed repository
///
/// Defines the contract for content feed operations
abstract class IFeedRepository {
  /// Get personalized feed with pagination
  ///
  /// Returns [FeedResponse] with content and pagination info
  /// Throws [UnauthorizedException] if not authenticated
  Future<FeedResponse> getFeed(FeedRequest request);

  /// Get trending content
  ///
  /// Returns list of [FeedItem] sorted by engagement
  /// [limit] - Maximum number of items (default: 20, max: 100)
  Future<List<FeedItem>> getTrending({int limit = 20});

  /// Search content by query
  ///
  /// Returns [FeedResponse] with matching content
  /// Throws [BadRequestException] if query is less than 2 characters
  Future<FeedResponse> search(SearchRequest request);

  /// Get content by ID
  ///
  /// Returns [FeedItem] with full details
  /// Automatically records a view for authenticated users
  /// Throws [NotFoundException] if content not found
  Future<FeedItem> getContentById(String id, {String? sessionId});

  /// Get similar content to the specified item
  ///
  /// Returns list of [FeedItem] similar to source content
  /// [limit] - Maximum number of items (default: 5, max: 50)
  /// Throws [NotFoundException] if source content not found
  Future<List<FeedItem>> getSimilarContent(String id, {int limit = 5});

  /// Get content by category
  ///
  /// Returns [FeedResponse] with content in the specified category
  Future<FeedResponse> getContentByCategory(
    String category, {
    int page = 0,
    int size = 20,
  });

  /// Bookmark content
  ///
  /// Creates a bookmark for the specified content
  /// Throws [NotFoundException] if content not found
  /// Throws [ConflictException] if already bookmarked
  Future<void> bookmarkContent(String id);

  /// Remove bookmark
  ///
  /// Removes bookmark for the specified content
  /// Throws [NotFoundException] if bookmark not found
  Future<void> removeBookmark(String id);

  /// Get user bookmarks
  ///
  /// Returns [FeedResponse] with bookmarked content
  Future<FeedResponse> getBookmarks({int page = 0, int size = 20});
}
