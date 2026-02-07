/// UI model for a video returned by discover search.
class VideoSearchResult {
  final String id;
  final String userId;
  final String description;
  final String? thumbnailUrl;
  final int viewCount;
  final int likeCount;
  final String creatorUsername;
  final String? creatorAvatarUrl;
  final int publishedAtMs;

  const VideoSearchResult({
    required this.id,
    required this.userId,
    this.description = '',
    this.thumbnailUrl,
    this.viewCount = 0,
    this.likeCount = 0,
    this.creatorUsername = '',
    this.creatorAvatarUrl,
    this.publishedAtMs = 0,
  });
}
