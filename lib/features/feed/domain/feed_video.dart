/// Domain model for a single video in the feed.
/// Playback URLs are resolved asynchronously via [FeedPlaybackResolver].
class FeedVideo {
  final String id;
  final String? hlsUrl;
  final String? thumbnailUrl;
  final String? vttUrl;
  final String username;
  final String caption;
  final int likeCount;
  final int commentCount;
  final int shareCount;
  final int saveCount;
  final bool isResolved;
  final String? error;
  /// Owner-only: from GetCreatorFeed when viewer == creator (processing/draft UI).
  final String? visibility;
  final String? videoStatus;

  const FeedVideo({
    required this.id,
    this.hlsUrl,
    this.thumbnailUrl,
    this.vttUrl,
    this.username = '',
    this.caption = '',
    this.likeCount = 0,
    this.commentCount = 0,
    this.shareCount = 0,
    this.saveCount = 0,
    this.isResolved = false,
    this.error,
    this.visibility,
    this.videoStatus,
  });

  FeedVideo copyWith({
    String? id,
    String? hlsUrl,
    String? thumbnailUrl,
    String? vttUrl,
    String? username,
    String? caption,
    int? likeCount,
    int? commentCount,
    int? shareCount,
    int? saveCount,
    bool? isResolved,
    String? error,
    String? visibility,
    String? videoStatus,
  }) {
    return FeedVideo(
      id: id ?? this.id,
      hlsUrl: hlsUrl ?? this.hlsUrl,
      thumbnailUrl: thumbnailUrl ?? this.thumbnailUrl,
      vttUrl: vttUrl ?? this.vttUrl,
      username: username ?? this.username,
      caption: caption ?? this.caption,
      likeCount: likeCount ?? this.likeCount,
      commentCount: commentCount ?? this.commentCount,
      shareCount: shareCount ?? this.shareCount,
      saveCount: saveCount ?? this.saveCount,
      isResolved: isResolved ?? this.isResolved,
      error: error ?? this.error,
      visibility: visibility ?? this.visibility,
      videoStatus: videoStatus ?? this.videoStatus,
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
