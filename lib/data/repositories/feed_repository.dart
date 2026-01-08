import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../config/api_config.dart';
import '../../core/utils/logger.dart';
import '../../domain/repositories/feed_repository_interface.dart';
import '../api/api_client.dart';
import '../api/api_exceptions.dart';
import '../models/feed/feed_item.dart';
import '../models/feed/feed_response.dart';

/// Provider for FeedRepository
final feedRepositoryProvider = Provider<IFeedRepository>((ref) {
  final apiClient = ref.watch(apiClientProvider);
  return FeedRepository(apiClient: apiClient);
});

/// Implementation of feed repository
class FeedRepository implements IFeedRepository {
  final ApiClient _apiClient;

  FeedRepository({required ApiClient apiClient}) : _apiClient = apiClient;

  @override
  Future<FeedResponse> getFeed(FeedRequest request) async {
    try {
      AppLogger.info('Fetching feed: page=${request.page}, size=${request.size}');

      final response = await _apiClient.get(
        ApiConfig.feedEndpoint,
        service: ApiService.content,
        queryParameters: request.toQueryParameters(),
      );

      if (response.statusCode == 200) {
        final feedResponse = FeedResponse.fromJson(
          response.data as Map<String, dynamic>,
        );

        AppLogger.info(
          'Feed loaded: ${feedResponse.content.length} items, '
          'page ${feedResponse.pagination.page + 1}/${feedResponse.pagination.totalPages}',
        );
        return feedResponse;
      }

      throw _handleErrorResponse(response.statusCode, response.data);
    } on ApiException {
      rethrow;
    } catch (e, stackTrace) {
      AppLogger.error('Get feed failed', e, stackTrace);
      rethrow;
    }
  }

  @override
  Future<List<FeedItem>> getTrending({int limit = 20}) async {
    try {
      AppLogger.info('Fetching trending content: limit=$limit');

      final response = await _apiClient.get(
        ApiConfig.trendingEndpoint,
        service: ApiService.content,
        queryParameters: {'limit': limit.toString()},
      );

      if (response.statusCode == 200) {
        final items = (response.data as List)
            .map((item) => FeedItem.fromJson(item as Map<String, dynamic>))
            .toList();

        AppLogger.info('Trending loaded: ${items.length} items');
        return items;
      }

      throw _handleErrorResponse(response.statusCode, response.data);
    } on ApiException {
      rethrow;
    } catch (e, stackTrace) {
      AppLogger.error('Get trending failed', e, stackTrace);
      rethrow;
    }
  }

  @override
  Future<FeedResponse> search(SearchRequest request) async {
    try {
      AppLogger.info('Searching content: query="${request.query}"');

      final response = await _apiClient.get(
        ApiConfig.searchEndpoint,
        service: ApiService.content,
        queryParameters: request.toQueryParameters(),
      );

      if (response.statusCode == 200) {
        final feedResponse = FeedResponse.fromJson(
          response.data as Map<String, dynamic>,
        );

        AppLogger.info('Search results: ${feedResponse.pagination.totalElements} total');
        return feedResponse;
      }

      throw _handleErrorResponse(response.statusCode, response.data);
    } on ApiException {
      rethrow;
    } catch (e, stackTrace) {
      AppLogger.error('Search failed', e, stackTrace);
      rethrow;
    }
  }

  @override
  Future<FeedItem> getContentById(String id, {String? sessionId}) async {
    try {
      AppLogger.info('Fetching content: $id');

      final headers = <String, dynamic>{};
      if (sessionId != null) {
        headers['X-Session-Id'] = sessionId;
      }

      final response = await _apiClient.get(
        '${ApiConfig.contentEndpoint}/$id',
        service: ApiService.content,
        options: headers.isNotEmpty
            ? _apiClient.createOptions(headers: headers)
            : null,
      );

      if (response.statusCode == 200) {
        final feedItem = FeedItem.fromJson(
          response.data as Map<String, dynamic>,
        );

        AppLogger.info('Content loaded: ${feedItem.title ?? feedItem.id}');
        return feedItem;
      }

      throw _handleErrorResponse(response.statusCode, response.data);
    } on ApiException {
      rethrow;
    } catch (e, stackTrace) {
      AppLogger.error('Get content by ID failed', e, stackTrace);
      rethrow;
    }
  }

  @override
  Future<List<FeedItem>> getSimilarContent(String id, {int limit = 5}) async {
    try {
      AppLogger.info('Fetching similar content for: $id');

      final response = await _apiClient.get(
        '${ApiConfig.contentEndpoint}/$id/similar',
        service: ApiService.content,
        queryParameters: {'limit': limit.toString()},
      );

      if (response.statusCode == 200) {
        final items = (response.data as List)
            .map((item) => FeedItem.fromJson(item as Map<String, dynamic>))
            .toList();

        AppLogger.info('Similar content loaded: ${items.length} items');
        return items;
      }

      throw _handleErrorResponse(response.statusCode, response.data);
    } on ApiException {
      rethrow;
    } catch (e, stackTrace) {
      AppLogger.error('Get similar content failed', e, stackTrace);
      rethrow;
    }
  }

  @override
  Future<FeedResponse> getContentByCategory(
    String category, {
    int page = 0,
    int size = 20,
  }) async {
    try {
      AppLogger.info('Fetching content by category: $category');

      final response = await _apiClient.get(
        '${ApiConfig.contentEndpoint}/category/$category',
        service: ApiService.content,
        queryParameters: {
          'page': page.toString(),
          'size': size.toString(),
        },
      );

      if (response.statusCode == 200) {
        final feedResponse = FeedResponse.fromJson(
          response.data as Map<String, dynamic>,
        );

        AppLogger.info('Category content loaded: ${feedResponse.content.length} items');
        return feedResponse;
      }

      throw _handleErrorResponse(response.statusCode, response.data);
    } on ApiException {
      rethrow;
    } catch (e, stackTrace) {
      AppLogger.error('Get content by category failed', e, stackTrace);
      rethrow;
    }
  }

  @override
  Future<void> bookmarkContent(String id) async {
    try {
      AppLogger.info('Bookmarking content: $id');

      final response = await _apiClient.post(
        '${ApiConfig.contentEndpoint}/$id/bookmark',
        service: ApiService.content,
      );

      if (response.statusCode == 201) {
        AppLogger.info('Content bookmarked: $id');
        return;
      }

      throw _handleErrorResponse(response.statusCode, response.data);
    } on ApiException {
      rethrow;
    } catch (e, stackTrace) {
      AppLogger.error('Bookmark content failed', e, stackTrace);
      rethrow;
    }
  }

  @override
  Future<void> removeBookmark(String id) async {
    try {
      AppLogger.info('Removing bookmark: $id');

      final response = await _apiClient.delete(
        '${ApiConfig.contentEndpoint}/$id/bookmark',
        service: ApiService.content,
      );

      if (response.statusCode == 204) {
        AppLogger.info('Bookmark removed: $id');
        return;
      }

      throw _handleErrorResponse(response.statusCode, response.data);
    } on ApiException {
      rethrow;
    } catch (e, stackTrace) {
      AppLogger.error('Remove bookmark failed', e, stackTrace);
      rethrow;
    }
  }

  @override
  Future<FeedResponse> getBookmarks({int page = 0, int size = 20}) async {
    try {
      AppLogger.info('Fetching bookmarks: page=$page');

      final response = await _apiClient.get(
        ApiConfig.bookmarksEndpoint,
        service: ApiService.content,
        queryParameters: {
          'page': page.toString(),
          'size': size.toString(),
        },
      );

      if (response.statusCode == 200) {
        final feedResponse = FeedResponse.fromJson(
          response.data as Map<String, dynamic>,
        );

        AppLogger.info('Bookmarks loaded: ${feedResponse.content.length} items');
        return feedResponse;
      }

      throw _handleErrorResponse(response.statusCode, response.data);
    } on ApiException {
      rethrow;
    } catch (e, stackTrace) {
      AppLogger.error('Get bookmarks failed', e, stackTrace);
      rethrow;
    }
  }

  /// Convert error response to appropriate exception
  ApiException _handleErrorResponse(int? statusCode, dynamic data) {
    String message = 'An error occurred';

    if (data is Map<String, dynamic>) {
      message = data['message'] as String? ?? message;
    }

    switch (statusCode) {
      case 400:
        return BadRequestException(
          message: message,
          statusCode: statusCode,
          data: data,
        );
      case 401:
        return UnauthorizedException(
          message: message,
          statusCode: statusCode,
          data: data,
        );
      case 403:
        return ForbiddenException(
          message: message,
          statusCode: statusCode,
          data: data,
        );
      case 404:
        return NotFoundException(
          message: message,
          statusCode: statusCode,
          data: data,
        );
      case 409:
        return ConflictException(
          message: message,
          statusCode: statusCode,
          data: data,
        );
      default:
        return UnknownException(
          message: message,
          statusCode: statusCode,
          data: data,
        );
    }
  }
}
