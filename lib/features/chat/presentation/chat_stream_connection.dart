import 'dart:async';

import 'package:fixnum/fixnum.dart';
import 'package:flutter/foundation.dart';
import 'package:protobuf/protobuf.dart';
import 'package:vihi_api/chat/v1/chat.pb.dart' as chatv1;

import '../../../core/services/app_shutdown_coordinator.dart';
import '../../../core/services/realtime_bidi_session.dart';
import '../data/repositories/chat_repository.dart';
import '../domain/entities/chat_message.dart';

/// Connection state for the real-time message stream (for UI indicators).
enum ChatStreamConnectionState {
  connecting,
  connected,
  reconnecting,
  disconnected,
}

/// Event emitted when a message is received via the real-time stream.
class ChatStreamMessageEvent {
  final String conversationId;
  final chatv1.Message message;
  final bool isFromMe;

  /// True when the server updated an existing message payload in place.
  final bool isPayloadUpdate;

  const ChatStreamMessageEvent({
    required this.conversationId,
    required this.message,
    required this.isFromMe,
    this.isPayloadUpdate = false,
  });
}

class ChatStreamWorkflowViewEvent {
  const ChatStreamWorkflowViewEvent({required this.view});

  final chatv1.ConversationWorkflowView view;
}

enum ChatStreamReceiptKind { delivered, seen }

class ChatStreamReceiptEvent {
  const ChatStreamReceiptEvent({
    required this.conversationId,
    required this.messageId,
    required this.userId,
    required this.atMs,
    required this.kind,
  });

  final String conversationId;
  final String messageId;
  final String userId;
  final int atMs;
  final ChatStreamReceiptKind kind;
}

/// Event emitted when a UserPresence proto event arrives on the chat stream.
class ChatStreamPresenceEvent {
  /// User whose presence changed.
  final String userId;

  /// True if the user is currently connected.
  final bool isOnline;

  /// Milliseconds-since-epoch when the user was last seen online.
  /// Only meaningful when [isOnline] is false.
  final int lastSeenAtMs;

  const ChatStreamPresenceEvent({
    required this.userId,
    required this.isOnline,
    required this.lastSeenAtMs,
  });
}

/// Converts a stream Message to a domain ChatMessage.
String? _normalizeMediaUrl(String? url) {
  if (url == null || url.isEmpty) return url;
  if (url.startsWith('https://https://')) {
    return 'https://${url.substring('https://https://'.length)}';
  }
  if (url.startsWith('http://http://')) {
    return 'http://${url.substring('http://http://'.length)}';
  }
  return url;
}

String chatMessagePreviewFromProto(chatv1.Message m) {
  final content = m.content.trim();
  if (content.isNotEmpty) return content;
  switch (m.messageType) {
    case chatv1.MessageType.MESSAGE_TYPE_IMAGE:
      return 'sent a photo';
    case chatv1.MessageType.MESSAGE_TYPE_VIDEO:
    case chatv1.MessageType.MESSAGE_TYPE_CONTENT_SHARE:
      return 'sent a video';
    case chatv1.MessageType.MESSAGE_TYPE_PROFILE_SHARE:
      return 'shared a profile';
    case chatv1.MessageType.MESSAGE_TYPE_DOCUMENT:
      return 'sent a document';
    case chatv1.MessageType.MESSAGE_TYPE_LOCATION:
      return 'shared a location';
    case chatv1.MessageType.MESSAGE_TYPE_WORKFLOW_EVENT:
      if (m.hasWorkflowCardSnapshot()) {
        final title = m.workflowCardSnapshot.title.trim();
        if (title.isNotEmpty) return title;
        final body = m.workflowCardSnapshot.body.trim();
        if (body.isNotEmpty) return body;
        final stateLabel = m.workflowCardSnapshot.stateLabel.trim();
        if (stateLabel.isNotEmpty) return stateLabel;
      }
      return 'sent an update';
    default:
      return 'sent a message';
  }
}

ChatMessage chatMessageFromProto(
  chatv1.Message m,
  bool isMe, {
  required String currentUserId,
}) {
  final ms = m.createdAt.toInt();
  MessageType type = MessageType.text;
  if (m.messageType == chatv1.MessageType.MESSAGE_TYPE_IMAGE) {
    type = MessageType.image;
  } else if (m.messageType == chatv1.MessageType.MESSAGE_TYPE_VIDEO) {
    type = MessageType.video;
  } else if (m.messageType == chatv1.MessageType.MESSAGE_TYPE_CONTENT_SHARE) {
    type = MessageType.contentShare;
  } else if (m.messageType == chatv1.MessageType.MESSAGE_TYPE_PROFILE_SHARE) {
    type = MessageType.profileShare;
  } else if (m.messageType == chatv1.MessageType.MESSAGE_TYPE_LOCATION) {
    type = MessageType.location;
  } else if (m.messageType == chatv1.MessageType.MESSAGE_TYPE_DOCUMENT) {
    type = MessageType.file;
  } else if (m.messageType == chatv1.MessageType.MESSAGE_TYPE_WORKFLOW_EVENT) {
    type = MessageType.workflowEvent;
  }
  Map<String, dynamic>? data;
  final workflowCardSnapshot = m.hasWorkflowCardSnapshot()
      ? m.workflowCardSnapshot.deepCopy()
      : null;
  if (type == MessageType.contentShare && m.contentShareId.isNotEmpty) {
    data = {'content_share_id': m.contentShareId};
  } else if (type == MessageType.profileShare &&
      m.profileShareUserId.isNotEmpty) {
    data = {'profile_share_user_id': m.profileShareUserId};
  } else if (type == MessageType.location) {
    final geo = _normalizeMediaUrl(m.mediaUrl);
    double? lat;
    double? lon;
    String? label;
    if (geo != null && geo.startsWith('geo:')) {
      final noScheme = geo.substring('geo:'.length);
      final parts = noScheme.split('?');
      final coords = parts.first.split(',');
      if (coords.length >= 2) {
        lat = double.tryParse(coords[0]);
        lon = double.tryParse(coords[1]);
      }
      if (parts.length > 1) {
        final qp = Uri.splitQueryString(parts.sublist(1).join('?'));
        label = qp['q'];
      }
    }
    data = {
      'lat': lat,
      'lon': lon,
      'name': label,
      'address': m.content,
      'geo': geo,
      'thumbnail': _normalizeMediaUrl(m.mediaThumbnailUrl),
    };
  } else if (m.mediaUrl.isNotEmpty) {
    data = {
      'path': _normalizeMediaUrl(m.mediaUrl),
      'thumbnail': _normalizeMediaUrl(m.mediaThumbnailUrl),
    };
  }
  return ChatMessage(
    id: m.id.isEmpty ? null : m.id,
    text: m.content,
    isMe: isMe,
    time: DateTime.fromMillisecondsSinceEpoch(ms),
    type: type,
    data: data,
    mediaMetadata: m.mediaMetadata.isNotEmpty
        ? Map<String, String>.from(m.mediaMetadata)
        : null,
    readByMe: m.readBy.contains(currentUserId),
    readByUserIds: List<String>.from(m.readBy),
    deliveredByUserIds: List<String>.from(m.deliveredBy),
    workflowCardSnapshot: workflowCardSnapshot,
    workflowInstanceId: m.workflowInstanceId.isEmpty
        ? null
        : m.workflowInstanceId,
    workflowEventId: m.workflowEventId.isEmpty ? null : m.workflowEventId,
    workflowVersion: m.workflowVersion.toInt() == 0
        ? null
        : m.workflowVersion.toInt(),
    workflowEventType: m.workflowEventType.isEmpty ? null : m.workflowEventType,
    conversationSeq: m.conversationSeq.toInt() == 0
        ? null
        : m.conversationSeq.toInt(),
  );
}

/// Callback when a message is received: (conversationId, content, createdAtMs, isFromMe, senderId).
/// Used for optimized inbox updates (apply delta without refetch). [senderId] is the message sender for new-conversation resolution.
typedef OnMessageReceived =
    void Function(
      String conversationId,
      String content,
      int createdAtMs,
      bool isFromMe,
      String senderId,
    );

/// Callback when a UserPresence event is received: (userId, isOnline, lastSeenAtMs).
/// Used to update [PresenceStoreNotifier] in real time.
typedef OnPresenceReceived =
    void Function(String userId, bool isOnline, int lastSeenAtMs);

typedef OnWorkflowViewReceived =
    void Function(chatv1.ConversationWorkflowView view);

/// Holds the real-time message stream connection and broadcasts incoming
/// message_sent events. Calls [onMessageReceived] so the inbox can apply deltas in place (no refetch).
///
/// Reconnects automatically on any disconnect: network loss, server close, timeout, EOF, etc.
/// Uses exponential backoff with jitter; resets backoff after connection is stable.
class ChatStreamConnection {
  ChatStreamConnection({
    required this.currentUserId,
    required this.onMessageReceived,
    this.onWorkflowViewReceived,
    this.onPresenceReceived,
    this.onConnectivityRestored,
  });

  final String currentUserId;
  final OnMessageReceived onMessageReceived;
  final OnWorkflowViewReceived? onWorkflowViewReceived;

  /// Optional callback invoked whenever a UserPresence event arrives.
  /// Connect this to [PresenceStoreNotifier] to update UI in real time.
  final OnPresenceReceived? onPresenceReceived;

  /// When provided, emits when connectivity is restored. Used to break out of
  /// reconnection delay early instead of waiting for full backoff.
  final Stream<void>? onConnectivityRestored;
  final StreamController<ChatStreamMessageEvent> _eventController =
      StreamController<ChatStreamMessageEvent>.broadcast();
  final StreamController<ChatStreamWorkflowViewEvent> _workflowViewController =
      StreamController<ChatStreamWorkflowViewEvent>.broadcast();
  final StreamController<ChatStreamReceiptEvent> _receiptController =
      StreamController<ChatStreamReceiptEvent>.broadcast();
  final StreamController<void> _reconnectedController =
      StreamController<void>.broadcast();
  final StreamController<ChatStreamPresenceEvent> _presenceController =
      StreamController<ChatStreamPresenceEvent>.broadcast();

  bool _active = false;
  bool _disposed = false;
  bool _shouldEmitReconnectedSignal = false;
  static const Duration _connectAttemptTimeout = Duration(seconds: 20);
  ChatRepository? _repo;
  RealtimeBidiSession<chatv1.ChatEvent, chatv1.ChatEvent>? _session;

  final ValueNotifier<ChatStreamConnectionState> _connectionStateNotifier =
      ValueNotifier(ChatStreamConnectionState.disconnected);

  /// Stream of incoming message events (for the chat screen to subscribe by conversation).
  Stream<ChatStreamMessageEvent> get events => _eventController.stream;

  Stream<ChatStreamWorkflowViewEvent> get workflowViewEvents =>
      _workflowViewController.stream;

  Stream<ChatStreamReceiptEvent> get receiptEvents => _receiptController.stream;

  /// Stream of incoming presence events (consumed by [PresenceStoreNotifier]).
  Stream<ChatStreamPresenceEvent> get presenceEvents =>
      _presenceController.stream;

  /// Fires once each time the stream reconnects (e.g. after error/done). Chat screen can refetch messages.
  Stream<void> get reconnected => _reconnectedController.stream;

  /// Current connection state (for UI: show "Reconnecting…" when [ChatStreamConnectionState.reconnecting]).
  ValueListenable<ChatStreamConnectionState> get connectionState =>
      _connectionStateNotifier;

  /// Starts the MessageStream and listens for events. Calls [onMessageReceived]
  /// on each message_sent so the inbox can apply deltas in place.
  /// Reconnects automatically on disconnect (network, server close, etc.).
  void start(ChatRepository repo) {
    if (_disposed) return;
    _repo = repo;
    _ensureSession();
    if (_active) return;
    _active = true;
    _session?.start();
  }

  /// Pauses the stream (e.g. app backgrounded). Stops the loop until [resume].
  void pause() {
    if (_disposed || !_active) return;
    if (AppShutdownCoordinator.instance.isShuttingDown) {
      dispose();
      return;
    }
    _active = false;
    _shouldEmitReconnectedSignal = false;
    _session?.pause();
    _connectionStateNotifier.value = ChatStreamConnectionState.disconnected;
  }

  /// Resumes the stream after [pause] (e.g. app foregrounded).
  void resume() {
    if (_disposed || _repo == null || _active) return;
    _ensureSession();
    _active = true;
    _session?.resume();
  }

  void _setState(ChatStreamConnectionState state) {
    if (_connectionStateNotifier.value != state) {
      _connectionStateNotifier.value = state;
    }
  }

  void _ensureSession() {
    final repo = _repo;
    if (_session != null || repo == null) {
      return;
    }
    _session = RealtimeBidiSession<chatv1.ChatEvent, chatv1.ChatEvent>(
      debugLabel: 'ChatStream',
      connectAttemptTimeout: _connectAttemptTimeout,
      stableConnectionDelay: const Duration(milliseconds: 5000),
      onConnectivityRestored: onConnectivityRestored,
      openStream: (input, {signal}) =>
          repo.openMessageStream(input, signal: signal),
      buildInitialRequest: () => chatv1.ChatEvent(
        ping: chatv1.Ping(
          clientTimeMs: Int64(DateTime.now().millisecondsSinceEpoch),
        ),
      ),
      // Keep quiet streams alive past the edge proxy's per-stream idle timeout.
      heartbeatInterval: const Duration(minutes: 4),
      buildHeartbeatRequest: () => chatv1.ChatEvent(
        ping: chatv1.Ping(
          clientTimeMs: Int64(DateTime.now().millisecondsSinceEpoch),
        ),
      ),
      onAttemptStarted: (isReconnect) {
        _setState(
          isReconnect
              ? ChatStreamConnectionState.reconnecting
              : ChatStreamConnectionState.connecting,
        );
      },
      onConnected: (isReconnect) {
        _setState(ChatStreamConnectionState.connected);
        if (_shouldEmitReconnectedSignal && !_reconnectedController.isClosed) {
          _shouldEmitReconnectedSignal = false;
          try {
            _reconnectedController.add(null);
          } catch (e) {
            if (kDebugMode) {
              debugPrint('ChatStream reconnect signal error: $e');
            }
          }
        }
      },
      onReconnectScheduled: () {
        _setState(ChatStreamConnectionState.reconnecting);
        _shouldEmitReconnectedSignal = true;
      },
      onDisconnected: () {
        if (!_disposed && !_active) {
          _setState(ChatStreamConnectionState.disconnected);
        }
      },
      onError: (error, stackTrace) {
        if (!kDebugMode) return;
        debugPrint('ChatStream error: $error');
      },
      onEvent: _handleEvent,
    );
  }

  void _ackMessageDelivered({
    required String conversationId,
    required String messageId,
  }) {
    if (!_active) return;
    if (conversationId.trim().isEmpty || messageId.trim().isEmpty) return;
    _session?.send(
      chatv1.ChatEvent(
        messageDeliveredAck: chatv1.MessageDeliveredAck(
          conversationId: conversationId,
          messageId: messageId,
        ),
      ),
    );
  }

  void _handleEvent(chatv1.ChatEvent event) {
    try {
      // ── Presence ─────────────────────────────────────────────────────────
      if (event.hasPresence()) {
        final p = event.presence;
        if (p.userId.isNotEmpty) {
          final presenceEvent = ChatStreamPresenceEvent(
            userId: p.userId,
            isOnline: p.isOnline,
            lastSeenAtMs: p.lastSeenAt.toInt(),
          );
          if (!_presenceController.isClosed) {
            _presenceController.add(presenceEvent);
          }
          onPresenceReceived?.call(p.userId, p.isOnline, p.lastSeenAt.toInt());
        }
        return;
      }

      if (event.hasPong()) {
        if (kDebugMode) {
          final nowMs = DateTime.now().millisecondsSinceEpoch;
          final clientTimeMs = event.pong.clientTimeMs.toInt();
          if (clientTimeMs > 0 &&
              clientTimeMs <= nowMs &&
              nowMs - clientTimeMs <
                  const Duration(minutes: 5).inMilliseconds) {
            final rttMs = nowMs - clientTimeMs;
            debugPrint('ChatStream pong RTT=${rttMs}ms');
          } else {
            debugPrint('ChatStream pong received');
          }
        }
        return;
      }

      if (event.hasPing()) {
        return;
      }

      if (event.hasWorkflowViewUpdated()) {
        final view = event.workflowViewUpdated.view;
        if (view.conversationId.isEmpty) return;
        onWorkflowViewReceived?.call(view);
        if (!_workflowViewController.isClosed) {
          _workflowViewController.add(ChatStreamWorkflowViewEvent(view: view));
        }
        return;
      }

      if (event.hasMessageDelivered()) {
        final delivered = event.messageDelivered;
        if (delivered.conversationId.isEmpty || delivered.messageId.isEmpty) {
          return;
        }
        if (!_receiptController.isClosed) {
          _receiptController.add(
            ChatStreamReceiptEvent(
              conversationId: delivered.conversationId,
              messageId: delivered.messageId,
              userId: delivered.userId,
              atMs: delivered.deliveredAt.toInt(),
              kind: ChatStreamReceiptKind.delivered,
            ),
          );
        }
        return;
      }

      if (event.hasMessageRead()) {
        final read = event.messageRead;
        if (read.conversationId.isEmpty || read.messageId.isEmpty) {
          return;
        }
        if (!_receiptController.isClosed) {
          _receiptController.add(
            ChatStreamReceiptEvent(
              conversationId: read.conversationId,
              messageId: read.messageId,
              userId: read.userId,
              atMs: read.readAt.toInt(),
              kind: ChatStreamReceiptKind.seen,
            ),
          );
        }
        return;
      }

      // ── Message sent / updated ────────────────────────────────────────────
      chatv1.Message? message;
      var isPayloadUpdate = false;
      if (event.hasMessageSent()) {
        message = event.messageSent.message;
      } else if (event.hasMessageUpdated()) {
        message = event.messageUpdated.message;
        isPayloadUpdate = true;
      }
      if (message == null) return;
      final conversationId = message.conversationId;
      if (conversationId.isEmpty) return;
      final isFromMe = message.senderId == currentUserId;

      if (!_eventController.isClosed) {
        _eventController.add(
          ChatStreamMessageEvent(
            conversationId: conversationId,
            message: message,
            isFromMe: isFromMe,
            isPayloadUpdate: isPayloadUpdate,
          ),
        );
      }

      if (!isPayloadUpdate && !isFromMe && message.id.isNotEmpty) {
        _ackMessageDelivered(
          conversationId: conversationId,
          messageId: message.id,
        );
      }

      if (!isPayloadUpdate) {
        final senderId = message.senderId;
        onMessageReceived(
          conversationId,
          chatMessagePreviewFromProto(message),
          message.createdAt.toInt(),
          isFromMe,
          senderId.isNotEmpty ? senderId : '',
        );
      }
    } catch (e, st) {
      if (kDebugMode) {
        debugPrint('ChatStream handle event error: $e $st');
      }
    }
  }

  void dispose() {
    if (_disposed) return;
    _disposed = true;
    _active = false;
    _shouldEmitReconnectedSignal = false;
    _session?.dispose();
    _session = null;
    _connectionStateNotifier.value = ChatStreamConnectionState.disconnected;
    _eventController.close();
    _workflowViewController.close();
    _receiptController.close();
    _presenceController.close();
    _reconnectedController.close();
  }
}
