import 'chat_stream_connection.dart';

/// Buffers [ChatStreamMessageEvent]s while a direct chat is opened by peer user id only
/// (conversation id not resolved yet). Bounded FIFO.
class ChatPendingStreamBuffer {
  ChatPendingStreamBuffer({this.maxSize = 64});

  final int maxSize;
  final List<ChatStreamMessageEvent> _events = [];

  /// Whether this event may belong to the chat we are opening (strict peer / self match).
  bool shouldAcceptWhileResolving(
    ChatStreamMessageEvent event, {
    required String peerUserId,
    required String currentUserId,
  }) {
    if (peerUserId.isEmpty) return false;
    final fromPeer = !event.isFromMe && event.message.senderId == peerUserId;
    final ownEcho =
        event.isFromMe &&
        currentUserId.isNotEmpty &&
        event.message.senderId == currentUserId;
    return fromPeer || ownEcho;
  }

  void enqueue(ChatStreamMessageEvent event) {
    if (_events.length >= maxSize) {
      _events.removeAt(0);
    }
    _events.add(event);
  }

  /// Removes and returns events for [resolvedConversationId] in arrival order.
  List<ChatStreamMessageEvent> drainMatching(String resolvedConversationId) {
    final matching = _events
        .where((e) => e.conversationId == resolvedConversationId)
        .toList();
    _events.removeWhere((e) => e.conversationId == resolvedConversationId);
    return matching;
  }
}
