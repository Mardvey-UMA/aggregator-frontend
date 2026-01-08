import 'package:freezed_annotation/freezed_annotation.dart';

part 'feed_item.freezed.dart';
part 'feed_item.g.dart';

/// Content source type
enum ContentSource {
  @JsonValue('TELEGRAM')
  telegram,
  @JsonValue('RSS')
  rss,
  @JsonValue('TWITTER')
  twitter,
  @JsonValue('REDDIT')
  reddit,
}

/// Content type classification
enum ContentType {
  @JsonValue('SHORT_POST')
  shortPost,
  @JsonValue('MEDIUM_POST')
  mediumPost,
  @JsonValue('LONG_ARTICLE')
  longArticle,
  @JsonValue('VIDEO')
  video,
  @JsonValue('PODCAST')
  podcast,
}

/// Media type
enum MediaType {
  @JsonValue('IMAGE')
  image,
  @JsonValue('VIDEO')
  video,
  @JsonValue('AUDIO')
  audio,
}

/// Sentiment type
enum Sentiment {
  @JsonValue('POSITIVE')
  positive,
  @JsonValue('NEUTRAL')
  neutral,
  @JsonValue('NEGATIVE')
  negative,
}

/// Feed item model representing content in the feed
@freezed
class FeedItem with _$FeedItem {
  const factory FeedItem({
    /// Content UUID
    required String id,

    /// External identifier from source
    required String externalId,

    /// Content source platform
    required ContentSource source,

    /// Source channel identifier
    required String sourceChannelId,

    /// Source channel display name
    required String sourceChannelName,

    /// Content title (may be null)
    String? title,

    /// Full content text
    required String content,

    /// Content type classification
    required ContentType contentType,

    /// Character count
    required int contentLength,

    /// Whether content has media attachments
    required bool hasMedia,

    /// Type of media (if any)
    MediaType? mediaType,

    /// Array of media URLs
    @Default([]) List<String> mediaUrls,

    /// External link URL
    String? linkUrl,

    /// Publication timestamp
    required DateTime publishedAt,

    /// Creation timestamp in system
    required DateTime createdAt,

    /// Category scores (category name -> score 0.0-1.0)
    @Default({}) Map<String, double> categories,

    /// Extracted entities (type -> list of entities)
    @Default({}) Map<String, dynamic> entities,

    /// Extracted keywords
    @Default([]) List<String> keywords,

    /// Content sentiment
    required Sentiment sentiment,

    /// Sentiment score (-1.0 to 1.0)
    required double sentimentScore,

    /// Language code (e.g., "en")
    required String language,

    /// Estimated reading time in minutes
    required int readingTimeMinutes,

    /// Complexity score (0.0 to 1.0)
    required double complexityScore,

    /// Recommendation score
    double? recommendationScore,

    /// Human-readable recommendation reason
    String? recommendationReason,

    /// Recommendation UUID for tracking
    String? recommendationId,

    /// Number of views (24h window)
    int? viewCount,

    /// Total bookmarks
    int? bookmarkCount,

    /// Whether current user has bookmarked
    @Default(false) bool isBookmarked,

    /// True if contentLength > 2000
    @Default(false) bool longForm,

    /// Category with highest score
    String? primaryCategory,
  }) = _FeedItem;

  factory FeedItem.fromJson(Map<String, dynamic> json) =>
      _$FeedItemFromJson(json);
}
