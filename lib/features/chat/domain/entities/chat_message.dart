import 'package:vihi_api/gig/v1/gig.pb.dart' as gigv1;

enum MessageType {
  text,
  image,
  video,
  contentShare,
  location,
  file,
  schedule,
  connectionRequest,
  smart, // Gig smart message (server-sent: hire confirmation, quote accepted, etc.)
}

class ChatMessage {
  final String? id;
  final String? text;
  final bool isMe;
  final DateTime time;
  final MessageType type;
  final Map<String, dynamic>? data;
  final Map<String, String>? mediaMetadata;
  final bool readByMe;
  final List<String> readByUserIds;
  final List<String> deliveredByUserIds;
  final gigv1.WorkflowCard? smartCard;
  final String? workflowInstanceId;
  final String? smartProjectionKey;
  final int? smartVersion;

  ChatMessage({
    this.id,
    this.text,
    required this.isMe,
    required this.time,
    this.type = MessageType.text,
    this.data,
    this.mediaMetadata,
    this.readByMe = false,
    this.readByUserIds = const [],
    this.deliveredByUserIds = const [],
    this.smartCard,
    this.workflowInstanceId,
    this.smartProjectionKey,
    this.smartVersion,
  });

  factory ChatMessage.fromMap(Map<String, dynamic> map) {
    final rawMediaMetadata = map['mediaMetadata'];
    return ChatMessage(
      id: map['id'] as String?,
      text: map['text'] as String?,
      isMe: map['isMe'] as bool? ?? false,
      time: map['time'] as DateTime? ?? DateTime.now(),
      type: _typeFromString(map['type'] as String?),
      data: map['data'] as Map<String, dynamic>?,
      mediaMetadata: rawMediaMetadata is Map
          ? rawMediaMetadata.map(
              (key, value) => MapEntry(key.toString(), value.toString()),
            )
          : null,
      readByMe: map['readByMe'] as bool? ?? false,
      readByUserIds: (map['readByUserIds'] as List<dynamic>? ?? const [])
          .map((value) => value.toString())
          .toList(growable: false),
      deliveredByUserIds:
          (map['deliveredByUserIds'] as List<dynamic>? ?? const [])
              .map((value) => value.toString())
              .toList(growable: false),
      smartCard: map['smartCard'] as gigv1.WorkflowCard?,
      workflowInstanceId: map['workflowInstanceId'] as String?,
      smartProjectionKey: map['smartProjectionKey'] as String?,
      smartVersion: map['smartVersion'] as int?,
    );
  }

  ChatMessage copyWith({
    String? id,
    String? text,
    bool? isMe,
    DateTime? time,
    MessageType? type,
    Map<String, dynamic>? data,
    bool clearData = false,
    Map<String, String>? mediaMetadata,
    bool clearMediaMetadata = false,
    bool? readByMe,
    List<String>? readByUserIds,
    bool clearReadByUserIds = false,
    List<String>? deliveredByUserIds,
    bool clearDeliveredByUserIds = false,
    gigv1.WorkflowCard? smartCard,
    bool clearSmartCard = false,
    String? workflowInstanceId,
    bool clearWorkflowInstanceId = false,
    String? smartProjectionKey,
    bool clearSmartProjectionKey = false,
    int? smartVersion,
    bool clearSmartVersion = false,
  }) {
    return ChatMessage(
      id: id ?? this.id,
      text: text ?? this.text,
      isMe: isMe ?? this.isMe,
      time: time ?? this.time,
      type: type ?? this.type,
      data: clearData ? null : (data ?? this.data),
      mediaMetadata: clearMediaMetadata
          ? null
          : (mediaMetadata ?? this.mediaMetadata),
      readByMe: readByMe ?? this.readByMe,
      readByUserIds: clearReadByUserIds
          ? const []
          : List<String>.from(readByUserIds ?? this.readByUserIds),
      deliveredByUserIds: clearDeliveredByUserIds
          ? const []
          : List<String>.from(deliveredByUserIds ?? this.deliveredByUserIds),
      smartCard: clearSmartCard ? null : (smartCard ?? this.smartCard),
      workflowInstanceId: clearWorkflowInstanceId
          ? null
          : (workflowInstanceId ?? this.workflowInstanceId),
      smartProjectionKey: clearSmartProjectionKey
          ? null
          : (smartProjectionKey ?? this.smartProjectionKey),
      smartVersion: clearSmartVersion
          ? null
          : (smartVersion ?? this.smartVersion),
    );
  }

  bool get isPersisted => id?.trim().isNotEmpty == true;

  bool isDeliveredToPeer(String currentUserId) =>
      deliveredByUserIds.any((userId) => userId != currentUserId);

  bool isSeenByPeer(String currentUserId) =>
      readByUserIds.any((userId) => userId != currentUserId);

  static MessageType _typeFromString(String? type) {
    switch (type) {
      case 'image':
        return MessageType.image;
      case 'video':
        return MessageType.video;
      case 'content_share':
        return MessageType.contentShare;
      case 'location':
        return MessageType.location;
      case 'file':
        return MessageType.file;
      case 'schedule':
        return MessageType.schedule;
      case 'connection_request':
        return MessageType.connectionRequest;
      case 'smart':
        return MessageType.smart;
      default:
        return MessageType.text;
    }
  }
}
