import 'package:freezed_annotation/freezed_annotation.dart';

import 'feed_item.dart';

part 'feed_response.freezed.dart';
part 'feed_response.g.dart';

/// Pagination metadata for feed responses
@freezed
class PageMetadata with _$PageMetadata {
  const factory PageMetadata({
    /// Current page (0-indexed)
    required int page,

    /// Page size
    required int size,

    /// Total items across all pages
    required int totalElements,

    /// Total number of pages
    required int totalPages,

    /// Whether there's a next page
    required bool hasNext,

    /// Whether there's a previous page
    required bool hasPrevious,
  }) = _PageMetadata;

  factory PageMetadata.fromJson(Map<String, dynamic> json) =>
      _$PageMetadataFromJson(json);
}

/// Paginated feed response
@freezed
class FeedResponse with _$FeedResponse {
  const factory FeedResponse({
    /// List of feed items
    required List<FeedItem> content,

    /// Pagination metadata
    required PageMetadata pagination,
  }) = _FeedResponse;

  factory FeedResponse.fromJson(Map<String, dynamic> json) =>
      _$FeedResponseFromJson(json);
}

/// Request parameters for fetching feed
class FeedRequest {
  final int page;
  final int size;
  final List<String>? categories;
  final List<String>? contentTypes;

  const FeedRequest({
    this.page = 0,
    this.size = 20,
    this.categories,
    this.contentTypes,
  });

  Map<String, dynamic> toQueryParameters() {
    final params = <String, dynamic>{
      'page': page.toString(),
      'size': size.toString(),
    };

    if (categories != null && categories!.isNotEmpty) {
      params['categories'] = categories!.join(',');
    }

    if (contentTypes != null && contentTypes!.isNotEmpty) {
      params['contentTypes'] = contentTypes!.join(',');
    }

    return params;
  }
}

/// Search request parameters
class SearchRequest {
  final String query;
  final int page;
  final int size;

  const SearchRequest({
    required this.query,
    this.page = 0,
    this.size = 20,
  });

  Map<String, dynamic> toQueryParameters() {
    return {
      'q': query,
      'page': page.toString(),
      'size': size.toString(),
    };
  }
}
