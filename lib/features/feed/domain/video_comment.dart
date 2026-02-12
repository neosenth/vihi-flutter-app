/// Domain model for a single comment on a video.
/// Used by [VideoCommentsBottomSheet]. Backend comments API can be wired later.
class VideoComment {
  const VideoComment({
    required this.id,
    required this.authorUsername,
    required this.text,
    this.createdAt,
  });

  final String id;
  final String authorUsername;
  final String text;
  final DateTime? createdAt;
}
