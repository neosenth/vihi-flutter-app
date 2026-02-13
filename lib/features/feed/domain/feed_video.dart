import '../../interaction/presentation/video_interaction_overrides.dart';

/// Minimal creator info for feed/profile display. Resolved by creator_id via GetUserSummaries.
class CreatorSummary {
  const CreatorSummary({
    required this.id,
    this.username = '',
    this.displayName,
    this.avatarUrl,
    this.isVerified = false,
  });

  final String id;
  final String username;
  final String? displayName;
  final String? avatarUrl;
  final bool isVerified;
}

/// Domain model for a single video in the feed.
/// Playback URLs are resolved asynchronously via [FeedPlaybackResolver].
/// Creator display (username, avatar) is resolved by [creatorId] via GetUserSummaries + cache.
class FeedVideo {
  final String id;
  /// Creator user ID; use with GetUserSummaries (or creator resolver) to get username/avatar.
  final String creatorId;
  final String? hlsUrl;
  final String? thumbnailUrl;
  final String? vttUrl;
  final String username;
  /// Creator display name (from CreatorSummary / GetUserSummaries).
  final String? displayName;
  /// Creator avatar URL (from CreatorSummary / GetUserSummaries).
  final String? creatorAvatarUrl;
  final String caption;
  final int likeCount;
  final int commentCount;
  final int shareCount;
  final int saveCount;
  /// From feed API or local overrides after like.
  final bool? isLiked;
  /// From feed API or local overrides after bookmark.
  final bool? isBookmarked;
  /// From feed API or local overrides (user has commented on this video).
  final bool? isCommented;
  final bool isResolved;
  final String? error;
  /// Owner-only: from GetCreatorFeed when viewer == creator (processing/draft UI).
  final String? visibility;
  final String? videoStatus;

  const FeedVideo({
    required this.id,
    this.creatorId = '',
    this.hlsUrl,
    this.thumbnailUrl,
    this.vttUrl,
    this.username = '',
    this.displayName,
    this.creatorAvatarUrl,
    this.caption = '',
    this.likeCount = 0,
    this.commentCount = 0,
    this.shareCount = 0,
    this.saveCount = 0,
    this.isLiked,
    this.isBookmarked,
    this.isCommented,
    this.isResolved = false,
    this.error,
    this.visibility,
    this.videoStatus,
  });

  FeedVideo copyWith({
    String? id,
    String? creatorId,
    String? hlsUrl,
    String? thumbnailUrl,
    String? vttUrl,
    String? username,
    String? displayName,
    String? creatorAvatarUrl,
    String? caption,
    int? likeCount,
    int? commentCount,
    int? shareCount,
    int? saveCount,
    bool? isLiked,
    bool? isBookmarked,
    bool? isCommented,
    bool? isResolved,
    String? error,
    String? visibility,
    String? videoStatus,
  }) {
    return FeedVideo(
      id: id ?? this.id,
      creatorId: creatorId ?? this.creatorId,
      hlsUrl: hlsUrl ?? this.hlsUrl,
      thumbnailUrl: thumbnailUrl ?? this.thumbnailUrl,
      vttUrl: vttUrl ?? this.vttUrl,
      username: username ?? this.username,
      displayName: displayName ?? this.displayName,
      creatorAvatarUrl: creatorAvatarUrl ?? this.creatorAvatarUrl,
      caption: caption ?? this.caption,
      likeCount: likeCount ?? this.likeCount,
      commentCount: commentCount ?? this.commentCount,
      shareCount: shareCount ?? this.shareCount,
      saveCount: saveCount ?? this.saveCount,
      isLiked: isLiked ?? this.isLiked,
      isBookmarked: isBookmarked ?? this.isBookmarked,
      isCommented: isCommented ?? this.isCommented,
      isResolved: isResolved ?? this.isResolved,
      error: error ?? this.error,
      visibility: visibility ?? this.visibility,
      videoStatus: videoStatus ?? this.videoStatus,
    );
  }

  /// Merge optional overrides (from local like/bookmark/comment/share) into this video.
  FeedVideo mergeWith(VideoInteractionState? o) {
    if (o == null) return this;
    return copyWith(
      likeCount: o.likeCount ?? likeCount,
      isLiked: o.isLiked ?? isLiked,
      commentCount: o.commentCount ?? commentCount,
      saveCount: o.saveCount ?? saveCount,
      isBookmarked: o.isBookmarked ?? isBookmarked,
      isCommented: o.isCommented ?? isCommented,
      shareCount: o.shareCount ?? shareCount,
    );
  }

  bool get hasPlayableUrl => (hlsUrl != null && hlsUrl!.isNotEmpty);
  bool get hasVttPreview => (vttUrl != null && vttUrl!.isNotEmpty);

  /// True when backend reports this video as processing (own profile).
  bool get isProcessing =>
      videoStatus != null &&
      videoStatus!.toUpperCase().contains('PROCESSING');

  /// True when backend reports draft/private (own profile).
  bool get isDraft =>
      visibility != null &&
      visibility!.toUpperCase().contains('PRIVATE');
}
