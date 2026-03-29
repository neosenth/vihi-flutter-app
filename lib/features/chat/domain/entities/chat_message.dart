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
  workflowLiveAnchor,
  workflowEvent,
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
  final gigv1.WorkflowCard? workflowCardSnapshot;
  final String? workflowInstanceId;
  final String? workflowEventId;
  final int? workflowVersion;
  final String? workflowEventType;
  final String? workflowAnchorKey;
  final String? workflowAnchorKind;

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
    this.workflowCardSnapshot,
    this.workflowInstanceId,
    this.workflowEventId,
    this.workflowVersion,
    this.workflowEventType,
    this.workflowAnchorKey,
    this.workflowAnchorKind,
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
      workflowCardSnapshot: map['workflowCardSnapshot'] as gigv1.WorkflowCard?,
      workflowInstanceId: map['workflowInstanceId'] as String?,
      workflowEventId: map['workflowEventId'] as String?,
      workflowVersion: map['workflowVersion'] as int?,
      workflowEventType: map['workflowEventType'] as String?,
      workflowAnchorKey: map['workflowAnchorKey'] as String?,
      workflowAnchorKind: map['workflowAnchorKind'] as String?,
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
    gigv1.WorkflowCard? workflowCardSnapshot,
    bool clearWorkflowCardSnapshot = false,
    String? workflowInstanceId,
    bool clearWorkflowInstanceId = false,
    String? workflowEventId,
    bool clearWorkflowEventId = false,
    int? workflowVersion,
    bool clearWorkflowVersion = false,
    String? workflowEventType,
    bool clearWorkflowEventType = false,
    String? workflowAnchorKey,
    bool clearWorkflowAnchorKey = false,
    String? workflowAnchorKind,
    bool clearWorkflowAnchorKind = false,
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
      workflowCardSnapshot: clearWorkflowCardSnapshot
          ? null
          : (workflowCardSnapshot ?? this.workflowCardSnapshot),
      workflowInstanceId: clearWorkflowInstanceId
          ? null
          : (workflowInstanceId ?? this.workflowInstanceId),
      workflowEventId: clearWorkflowEventId
          ? null
          : (workflowEventId ?? this.workflowEventId),
      workflowVersion: clearWorkflowVersion
          ? null
          : (workflowVersion ?? this.workflowVersion),
      workflowEventType: clearWorkflowEventType
          ? null
          : (workflowEventType ?? this.workflowEventType),
      workflowAnchorKey: clearWorkflowAnchorKey
          ? null
          : (workflowAnchorKey ?? this.workflowAnchorKey),
      workflowAnchorKind: clearWorkflowAnchorKind
          ? null
          : (workflowAnchorKind ?? this.workflowAnchorKind),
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
      case 'workflow_live_anchor':
        return MessageType.workflowLiveAnchor;
      case 'workflow_event':
        return MessageType.workflowEvent;
      default:
        return MessageType.text;
    }
  }
}
