import 'package:fixnum/fixnum.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vihi/features/chat/domain/direct_conversation_dedupe.dart';
import 'package:vihi_api/chat/v1/chat.pb.dart' as chatpb;

chatpb.Conversation _conversation({
  required String id,
  required String selfUserId,
  required String otherUserId,
  int updatedAtMs = 0,
  int createdAtMs = 0,
  int lastMessageAtMs = 0,
  int unreadCount = 0,
}) {
  return chatpb.Conversation(
    id: id,
    type: chatpb.ConversationType.CONVERSATION_TYPE_DIRECT,
    participants: [
      chatpb.Participant(userId: selfUserId, username: selfUserId),
      chatpb.Participant(userId: otherUserId, username: otherUserId),
    ],
    lastMessage: chatpb.Message(createdAt: Int64(lastMessageAtMs)),
    updatedAt: Int64(updatedAtMs),
    createdAt: Int64(createdAtMs),
    unreadCount: unreadCount,
  );
}

void main() {
  group('direct conversation dedupe', () {
    test(
      'findExistingDirectConversationForUser prefers the most active thread',
      () {
        final older = _conversation(
          id: 'conv-1',
          selfUserId: 'me',
          otherUserId: 'them',
          updatedAtMs: 1000,
          createdAtMs: 1000,
          lastMessageAtMs: 1000,
        );
        final newer = _conversation(
          id: 'conv-2',
          selfUserId: 'me',
          otherUserId: 'them',
          updatedAtMs: 3000,
          createdAtMs: 2000,
          lastMessageAtMs: 3000,
        );

        final selected = findExistingDirectConversationForUser(
          currentUserId: 'me',
          otherUserId: 'them',
          conversations: [older, newer],
        );

        expect(selected?.id, 'conv-2');
      },
    );

    test('dedupeDirectConversations collapses duplicate directs by peer', () {
      final first = _conversation(
        id: 'conv-1',
        selfUserId: 'me',
        otherUserId: 'peer-a',
        updatedAtMs: 1000,
        createdAtMs: 1000,
        lastMessageAtMs: 1000,
      );
      final duplicate = _conversation(
        id: 'conv-2',
        selfUserId: 'me',
        otherUserId: 'peer-a',
        updatedAtMs: 4000,
        createdAtMs: 2000,
        lastMessageAtMs: 4000,
        unreadCount: 2,
      );
      final other = _conversation(
        id: 'conv-3',
        selfUserId: 'me',
        otherUserId: 'peer-b',
        updatedAtMs: 2000,
        createdAtMs: 2000,
        lastMessageAtMs: 2000,
      );

      final deduped = dedupeDirectConversations(
        currentUserId: 'me',
        conversations: [first, duplicate, other],
      );

      expect(deduped.conversations.map((c) => c.id), ['conv-2', 'conv-3']);
      expect(
        deduped.canonicalConversationIdByConversationId['conv-1'],
        'conv-2',
      );
      expect(
        deduped.canonicalConversationIdByConversationId['conv-2'],
        'conv-2',
      );
    });
  });
}
