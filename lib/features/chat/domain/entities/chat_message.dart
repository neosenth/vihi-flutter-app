enum MessageType {
  text,
  image,
  video,
  videoShare,
  location,
  file,
  schedule,
  happyCode,
  verificationSuccess,
  connectionRequest,
  hired,
  jobCompleted,
  smart, // Job smart message (server-sent: hire confirmation, bid accepted, etc.)
}

class ChatMessage {
  final String? id;
  final String? text;
  final bool isMe;
  final DateTime time;
  final MessageType type;
  final Map<String, dynamic>? data;
  final bool readByMe;

  ChatMessage({
    this.id,
    this.text,
    required this.isMe,
    required this.time,
    this.type = MessageType.text,
    this.data,
    this.readByMe = false,
  });

  factory ChatMessage.fromMap(Map<String, dynamic> map) {
    return ChatMessage(
      id: map['id'] as String?,
      text: map['text'] as String?,
      isMe: map['isMe'] as bool? ?? false,
      time: map['time'] as DateTime? ?? DateTime.now(),
      type: _typeFromString(map['type'] as String?),
      data: map['data'] as Map<String, dynamic>?,
      readByMe: map['readByMe'] as bool? ?? false,
    );
  }

  static MessageType _typeFromString(String? type) {
    switch (type) {
      case 'image':
        return MessageType.image;
      case 'video':
        return MessageType.video;
      case 'video_share':
        return MessageType.videoShare;
      case 'location':
        return MessageType.location;
      case 'file':
        return MessageType.file;
      case 'schedule':
        return MessageType.schedule;
      case 'happy_code':
        return MessageType.happyCode;
      case 'verification_success':
        return MessageType.verificationSuccess;
      case 'connection_request':
        return MessageType.connectionRequest;
      case 'hired':
        return MessageType.hired;
      case 'job_completed':
        return MessageType.jobCompleted;
      case 'smart':
        return MessageType.smart;
      default:
        return MessageType.text;
    }
  }
}
