/// One image or video in the chat media gallery (for WhatsApp-like preview).
class ChatMediaItem {
  final String path;
  final bool isVideo;
  final String? thumbnailPath;

  const ChatMediaItem({
    required this.path,
    required this.isVideo,
    this.thumbnailPath,
  });

  Map<String, dynamic> toJson() => {
        'path': path,
        'isVideo': isVideo,
        if (thumbnailPath != null) 'thumbnailPath': thumbnailPath,
      };

  static ChatMediaItem fromJson(Map<String, dynamic> json) {
    return ChatMediaItem(
      path: json['path'] as String? ?? '',
      isVideo: json['isVideo'] as bool? ?? false,
      thumbnailPath: json['thumbnailPath'] as String?,
    );
  }

  static List<ChatMediaItem> listFromJson(List<dynamic> list) {
    return list.map((e) => fromJson(e as Map<String, dynamic>)).toList();
  }
}
