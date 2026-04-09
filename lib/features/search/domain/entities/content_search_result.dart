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
  final String contentType;
  final String visibilityState;
  final double? distanceKm;
  final String gigType;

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
    this.contentType = '',
    this.visibilityState = '',
    this.distanceKm,
    this.gigType = '',
    this.commentCount = 0,
    this.shareCount = 0,
    this.bookmarkCount = 0,
    this.isLiked = false,
    this.isBookmarked = false,
  });

  ContentSearchResult copyWith({
    String? id,
    String? heroMediaAssetId,
    String? userId,
    String? caption,
    String? thumbnailUrl,
    int? viewCount,
    int? likeCount,
    String? creatorUsername,
    String? creatorAvatarUrl,
    int? publishedAtMs,
    String? contentType,
    String? visibilityState,
    double? distanceKm,
    String? gigType,
    int? commentCount,
    int? shareCount,
    int? bookmarkCount,
    bool? isLiked,
    bool? isBookmarked,
  }) {
    return ContentSearchResult(
      id: id ?? this.id,
      heroMediaAssetId: heroMediaAssetId ?? this.heroMediaAssetId,
      userId: userId ?? this.userId,
      caption: caption ?? this.caption,
      thumbnailUrl: thumbnailUrl ?? this.thumbnailUrl,
      viewCount: viewCount ?? this.viewCount,
      likeCount: likeCount ?? this.likeCount,
      creatorUsername: creatorUsername ?? this.creatorUsername,
      creatorAvatarUrl: creatorAvatarUrl ?? this.creatorAvatarUrl,
      publishedAtMs: publishedAtMs ?? this.publishedAtMs,
      contentType: contentType ?? this.contentType,
      visibilityState: visibilityState ?? this.visibilityState,
      distanceKm: distanceKm ?? this.distanceKm,
      gigType: gigType ?? this.gigType,
      commentCount: commentCount ?? this.commentCount,
      shareCount: shareCount ?? this.shareCount,
      bookmarkCount: bookmarkCount ?? this.bookmarkCount,
      isLiked: isLiked ?? this.isLiked,
      isBookmarked: isBookmarked ?? this.isBookmarked,
    );
  }
}
