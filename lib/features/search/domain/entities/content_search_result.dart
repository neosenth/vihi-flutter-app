/// UI model for a video returned by discover search.
/// FeedContent-shaped when search service calls feed (commentCount, shareCount, bookmarkCount, isLiked, isBookmarked).
/// Uses caption (aligned with video/feed schema).
class ContentSearchResult {
  final String id;
  final String heroMediaAssetId;
  final String userId;
  final String caption;
  final String? thumbnailUrl;
  final int viewCount;
  final int likeCount;
  final String creatorUsername;
  final String? creatorAvatarUrl;
  final int publishedAtMs;

  /// From feed-shaped search response (engagement + user state).
  final int commentCount;
  final int shareCount;
  final int bookmarkCount;
  final bool isLiked;
  final bool isBookmarked;

  const ContentSearchResult({
    required this.id,
    this.heroMediaAssetId = '',
    required this.userId,
    this.caption = '',
    this.thumbnailUrl,
    this.viewCount = 0,
    this.likeCount = 0,
    this.creatorUsername = '',
    this.creatorAvatarUrl,
    this.publishedAtMs = 0,
    this.commentCount = 0,
    this.shareCount = 0,
    this.bookmarkCount = 0,
    this.isLiked = false,
    this.isBookmarked = false,
  });
}
