/// Domain model for a single comment on a video.
/// Used by [ContentCommentsBottomSheet]. Backend comments API can be wired later.
class ContentComment {
  const ContentComment({
    required this.id,
    required this.authorUsername,
    required this.authorId,
    required this.text,
    this.authorAvatarUrl,
    this.createdAt,
    this.parentId,
    this.likeCount = 0,
    this.replyCount = 0,
    this.isLiked = false,
  });

  final String id;
  final String authorUsername;
  final String authorId;
  final String text;
  final String? authorAvatarUrl;
  final DateTime? createdAt;
  final String? parentId;
  final int likeCount;
  final int replyCount;
  final bool isLiked;

  ContentComment copyWith({
    String? id,
    String? authorUsername,
    String? authorId,
    String? text,
    String? authorAvatarUrl,
    DateTime? createdAt,
    String? parentId,
    int? likeCount,
    int? replyCount,
    bool? isLiked,
  }) {
    return ContentComment(
      id: id ?? this.id,
      authorUsername: authorUsername ?? this.authorUsername,
      authorId: authorId ?? this.authorId,
      text: text ?? this.text,
      authorAvatarUrl: authorAvatarUrl ?? this.authorAvatarUrl,
      createdAt: createdAt ?? this.createdAt,
      parentId: parentId ?? this.parentId,
      likeCount: likeCount ?? this.likeCount,
      replyCount: replyCount ?? this.replyCount,
      isLiked: isLiked ?? this.isLiked,
    );
  }
}
