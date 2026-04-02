import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:protobuf/protobuf.dart';
import 'package:vihi_api/chat/v1/chat.pb.dart' as chatv1;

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

bool _isExpectedPeerStreamClose(Object error) {
  final message = error.toString().toLowerCase();
  return (message.contains('stream was terminated by peer') &&
          message.contains('errorcode: 0')) ||
      message.contains('http/2 stream closed with error code no_error');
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

/// Holds the real-time message stream connection and broadcasts incoming
/// message_sent events. Calls [onMessageReceived] so the inbox can apply deltas in place (no refetch).
///
/// Reconnects automatically on any disconnect: network loss, server close, timeout, EOF, etc.
/// Uses exponential backoff with jitter; resets backoff after connection is stable.
class ChatStreamConnection {
  ChatStreamConnection({
    required this.currentUserId,
    required this.onMessageReceived,
    this.onPresenceReceived,
    this.onConnectivityRestored,
  });

  final String currentUserId;
  final OnMessageReceived onMessageReceived;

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

  StreamSubscription<chatv1.ChatEvent>? _subscription;
  StreamController<chatv1.ChatEvent>? _requestController;
  Completer<void>? _attemptDoneCompleter;
  Timer? _connectAttemptTimer;
  Timer? _stableConnectionTimer;
  Future<void>? _runTask;
  bool _active = false;
  bool _disposed = false;
  bool _shouldEmitReconnectedSignal = false;
  int _loopGeneration = 0;
  int _backoffMs = 1000;
  static const int _maxBackoffMs = 30000;
  static const int _stableConnectionDelayMs = 5000;
  static const double _backoffJitterFraction = 0.2;
  static const Duration _connectAttemptTimeout = Duration(seconds: 20);
  ChatRepository? _repo;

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
    if (_active) return;
    _active = true;
    _ensureLoopRunning();
  }

  /// Pauses the stream (e.g. app backgrounded). Stops the loop until [resume].
  void pause() {
    if (_disposed || !_active) return;
    _active = false;
    _loopGeneration++;
    _shouldEmitReconnectedSignal = false;
    _cancelLiveWork();
    _connectionStateNotifier.value = ChatStreamConnectionState.disconnected;
  }

  /// Resumes the stream after [pause] (e.g. app foregrounded).
  void resume() {
    if (_disposed || _repo == null || _active) return;
    _active = true;
    _ensureLoopRunning();
  }

  void _setState(ChatStreamConnectionState state) {
    if (_connectionStateNotifier.value != state) {
      _connectionStateNotifier.value = state;
    }
  }

  /// Backoff delay with jitter to avoid thundering herd on reconnect.
  int _backoffDelayMs() {
    final jitter =
        _backoffMs * _backoffJitterFraction * (Random().nextDouble() - 0.5) * 2;
    return (_backoffMs + jitter.round()).clamp(500, _maxBackoffMs + 5000);
  }

  bool _isCurrentGeneration(int generation) {
    return !_disposed && _loopGeneration == generation;
  }

  void _cancelLiveWork() {
    final done = _attemptDoneCompleter;
    if (done != null && !done.isCompleted) {
      done.complete();
    }
    _attemptDoneCompleter = null;
    _connectAttemptTimer?.cancel();
    _connectAttemptTimer = null;
    _stableConnectionTimer?.cancel();
    _stableConnectionTimer = null;
    unawaited(_subscription?.cancel());
    _subscription = null;
    final controller = _requestController;
    _requestController = null;
    if (controller != null && !controller.isClosed) {
      unawaited(controller.close());
    }
  }

  void _ensureLoopRunning() {
    final repo = _repo;
    if (!_active || _disposed || repo == null || _runTask != null) {
      return;
    }
    final generation = _loopGeneration;
    _runTask = _runLoop(repo, generation).whenComplete(() {
      _runTask = null;
      if (_active && !_disposed && _repo != null) {
        _ensureLoopRunning();
      }
    });
  }

  void _ackMessageDelivered({
    required String conversationId,
    required String messageId,
  }) {
    if (!_active) return;
    if (conversationId.trim().isEmpty || messageId.trim().isEmpty) return;
    final controller = _requestController;
    if (controller == null || controller.isClosed) return;
    try {
      controller.add(
        chatv1.ChatEvent(
          messageDeliveredAck: chatv1.MessageDeliveredAck(
            conversationId: conversationId,
            messageId: messageId,
          ),
        ),
      );
    } catch (e) {
      if (kDebugMode) {
        debugPrint('ChatStream delivery ack send error: $e');
      }
    }
  }

  void _markStreamEstablished() {
    _connectAttemptTimer?.cancel();
    _connectAttemptTimer = null;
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
  }

  /// Waits for [delayMs] or until [onConnectivityRestored] emits.
  /// Returns true if connectivity restored (reconnect immediately), false if delay completed.
  Future<bool> _waitForDelayOrConnectivityRestored(int delayMs) async {
    final stream = onConnectivityRestored;
    if (stream == null) {
      await Future<void>.delayed(Duration(milliseconds: delayMs));
      return false;
    }
    final completer = Completer<bool>();
    StreamSubscription<void>? sub;
    sub = stream.listen((_) {
      if (!completer.isCompleted) {
        completer.complete(true);
        sub?.cancel();
      }
    });
    Future<void>.delayed(Duration(milliseconds: delayMs)).then((_) {
      if (!completer.isCompleted) completer.complete(false);
    });
    final result = await completer.future;
    await sub.cancel();
    return result;
  }

  Future<void> _runLoop(ChatRepository repo, int generation) async {
    while (_active && _isCurrentGeneration(generation)) {
      _setState(ChatStreamConnectionState.connecting);
      _cancelLiveWork();
      // Keep request stream open so the server stays in Receive() loop. Using
      // Stream.empty() would close the request immediately and cause server EOF.
      _requestController = StreamController<chatv1.ChatEvent>();
      try {
        final done = Completer<void>();
        _attemptDoneCompleter = done;
        var firstFrameReceived = false;
        _connectAttemptTimer = Timer(_connectAttemptTimeout, () {
          if (!_active ||
              !_isCurrentGeneration(generation) ||
              firstFrameReceived) {
            return;
          }
          if (kDebugMode) {
            debugPrint(
              'ChatStream connect timed out after ${_connectAttemptTimeout.inSeconds}s',
            );
          }
          _cancelLiveWork();
          if (!done.isCompleted) {
            done.complete();
          }
        });
        final responseStream = repo.openMessageStream(
          _requestController!.stream,
        );
        _subscription = responseStream.listen(
          (event) {
            if (!_active || !_isCurrentGeneration(generation)) {
              return;
            }
            if (!firstFrameReceived) {
              firstFrameReceived = true;
              _markStreamEstablished();
            }
            _handleEvent(event);
          },
          onError: (Object e, StackTrace st) {
            if (kDebugMode) {
              if (_isExpectedPeerStreamClose(e)) {
                debugPrint('ChatStream peer closed gracefully: $e');
              } else {
                debugPrint('ChatStream error: $e');
              }
            }
            if (!done.isCompleted) done.complete();
          },
          onDone: () {
            if (_active) {
              if (kDebugMode) {
                debugPrint('ChatStream done, reconnecting in ${_backoffMs}ms');
              }
            }
            if (!done.isCompleted) done.complete();
          },
          cancelOnError: true,
        );
        // Consider connection stable after a delay; reset backoff so next disconnect doesn't use long delay.
        _stableConnectionTimer = Timer(
          const Duration(milliseconds: _stableConnectionDelayMs),
          () {
            if (_active &&
                _isCurrentGeneration(generation) &&
                _subscription != null &&
                firstFrameReceived) {
              _setState(ChatStreamConnectionState.connected);
              _backoffMs = 1000;
            }
            _stableConnectionTimer = null;
          },
        );
        await done.future;
      } catch (e, st) {
        if (kDebugMode) {
          if (_isExpectedPeerStreamClose(e)) {
            debugPrint('ChatStream reconnect trigger: $e');
          } else {
            debugPrint('ChatStream exception: $e $st');
          }
        }
      }
      _attemptDoneCompleter = null;
      _cancelLiveWork();
      if (!_active || !_isCurrentGeneration(generation)) break;

      _setState(ChatStreamConnectionState.reconnecting);
      final delayMs = _backoffDelayMs();
      if (kDebugMode) {
        debugPrint(
          'ChatStream reconnecting in ${delayMs}ms (backoff ${_backoffMs}ms)',
        );
      }
      _shouldEmitReconnectedSignal = true;
      final connectivityRestored = await _waitForDelayOrConnectivityRestored(
        delayMs,
      );
      if (!_active) break;
      if (connectivityRestored) {
        _backoffMs = 1000;
        if (kDebugMode) {
          debugPrint(
            'ChatStream reconnecting immediately (connectivity restored)',
          );
        }
      }
      if (!connectivityRestored && _backoffMs < _maxBackoffMs) {
        _backoffMs = (_backoffMs * 2).clamp(0, _maxBackoffMs);
      }
    }
    if (_isCurrentGeneration(generation)) {
      _setState(ChatStreamConnectionState.disconnected);
    }
  }

  void _handleEvent(chatv1.ChatEvent event) {
    try {
      // ── Presence ─────────────────────────────────────────────────────────
      if (event.hasPresence()) {
        final p = event.presence;
        if (p.userId.isNotEmpty) {
          _markStreamEstablished();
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
        _markStreamEstablished();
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
        _markStreamEstablished();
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
        _markStreamEstablished();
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
        _markStreamEstablished();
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
      _markStreamEstablished();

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
    _loopGeneration++;
    _shouldEmitReconnectedSignal = false;
    _cancelLiveWork();
    _connectionStateNotifier.value = ChatStreamConnectionState.disconnected;
    _eventController.close();
    _workflowViewController.close();
    _receiptController.close();
    _presenceController.close();
    _reconnectedController.close();
  }
}
