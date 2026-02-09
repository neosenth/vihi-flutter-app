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
    );
  }

  bool get hasPlayableUrl => (hlsUrl != null && hlsUrl!.isNotEmpty);
  bool get hasVttPreview => (vttUrl != null && vttUrl!.isNotEmpty);
}
