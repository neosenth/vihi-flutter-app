import 'package:flutter_test/flutter_test.dart';
import 'package:vihi/features/chat/domain/inbox_unread_logic.dart';

void main() {
  group('shouldSuppressUnreadIncrementForOpenChat', () {
    test('never suppresses for outbound', () {
      expect(
        shouldSuppressUnreadIncrementForOpenChat(
          conversationId: 'c1',
          senderId: 'u2',
          isFromMe: true,
          openConversationId: 'c1',
          openOtherUserId: null,
        ),
        false,
      );
    });

    test('suppresses when open conversation id matches', () {
      expect(
        shouldSuppressUnreadIncrementForOpenChat(
          conversationId: 'c1',
          senderId: 'u2',
          isFromMe: false,
          openConversationId: 'c1',
          openOtherUserId: null,
        ),
        true,
      );
    });

    test('suppresses when open other user id matches sender', () {
      expect(
        shouldSuppressUnreadIncrementForOpenChat(
          conversationId: 'c1',
          senderId: 'peer',
          isFromMe: false,
          openConversationId: null,
          openOtherUserId: 'peer',
        ),
        true,
      );
    });

    test('does not suppress for different conversation', () {
      expect(
        shouldSuppressUnreadIncrementForOpenChat(
          conversationId: 'c1',
          senderId: 'u2',
          isFromMe: false,
          openConversationId: 'c2',
          openOtherUserId: null,
        ),
        false,
      );
    });
  });

  group('inboxMergedUnreadCount', () {
    test('optimistic clear wins', () {
      expect(
        inboxMergedUnreadCount(
          conversationId: 'c1',
          isStreamOnlyConversation: false,
          baseUnread: 5,
          unreadDelta: 3,
          optimisticClearedUnreadIds: {'c1'},
        ),
        0,
      );
    });

    test('base plus delta for normal row', () {
      expect(
        inboxMergedUnreadCount(
          conversationId: 'c1',
          isStreamOnlyConversation: false,
          baseUnread: 2,
          unreadDelta: 1,
          optimisticClearedUnreadIds: const {},
        ),
        3,
      );
    });

    test('stream-only uses delta only', () {
      expect(
        inboxMergedUnreadCount(
          conversationId: 'c1',
          isStreamOnlyConversation: true,
          baseUnread: 99,
          unreadDelta: 2,
          optimisticClearedUnreadIds: const {},
        ),
        2,
      );
    });
  });
}
