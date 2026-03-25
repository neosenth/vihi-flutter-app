import 'package:fixnum/fixnum.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vihi/features/chat/presentation/chat_pending_stream_buffer.dart';
import 'package:vihi/features/chat/presentation/chat_stream_connection.dart';
import 'package:vihi_api/chat/v1/chat.pb.dart' as chatv1;

ChatStreamMessageEvent _event({
  required String conversationId,
  required String senderId,
  required bool isFromMe,
}) {
  return ChatStreamMessageEvent(
    conversationId: conversationId,
    message: chatv1.Message()
      ..conversationId = conversationId
      ..senderId = senderId
      ..content = 'x'
      ..createdAt = Int64(1),
    isFromMe: isFromMe,
  );
}

void main() {
  group('ChatPendingStreamBuffer', () {
    test('accepts inbound from peer while resolving', () {
      final b = ChatPendingStreamBuffer(maxSize: 64);
      final e = _event(
        conversationId: 'convA',
        senderId: 'peer1',
        isFromMe: false,
      );
      expect(
        b.shouldAcceptWhileResolving(
          e,
          peerUserId: 'peer1',
          currentUserId: 'me',
        ),
        true,
      );
    });

    test('rejects inbound from non-peer', () {
      final b = ChatPendingStreamBuffer(maxSize: 64);
      final e = _event(
        conversationId: 'convA',
        senderId: 'other',
        isFromMe: false,
      );
      expect(
        b.shouldAcceptWhileResolving(
          e,
          peerUserId: 'peer1',
          currentUserId: 'me',
        ),
        false,
      );
    });

    test('accepts own echo with matching sender id', () {
      final b = ChatPendingStreamBuffer(maxSize: 64);
      final e = _event(
        conversationId: 'convA',
        senderId: 'me',
        isFromMe: true,
      );
      expect(
        b.shouldAcceptWhileResolving(
          e,
          peerUserId: 'peer1',
          currentUserId: 'me',
        ),
        true,
      );
    });

    test('FIFO evict when over maxSize', () {
      final b = ChatPendingStreamBuffer(maxSize: 3);
      b.enqueue(_event(conversationId: 'c', senderId: 'p', isFromMe: false));
      b.enqueue(_event(conversationId: 'c', senderId: 'p', isFromMe: false));
      b.enqueue(_event(conversationId: 'c', senderId: 'p', isFromMe: false));
      b.enqueue(_event(conversationId: 'c', senderId: 'p', isFromMe: false));
      final drained = b.drainMatching('c');
      expect(drained.length, 3);
    });

    test('drainMatching only removes matching conversation id', () {
      final b = ChatPendingStreamBuffer(maxSize: 64);
      b.enqueue(_event(conversationId: 'c1', senderId: 'p', isFromMe: false));
      b.enqueue(_event(conversationId: 'c2', senderId: 'p', isFromMe: false));
      final d1 = b.drainMatching('c1');
      expect(d1.length, 1);
      expect(d1.single.conversationId, 'c1');
      final d2 = b.drainMatching('c2');
      expect(d2.length, 1);
    });
  });
}
