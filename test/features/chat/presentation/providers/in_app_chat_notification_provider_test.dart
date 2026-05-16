import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vihi/features/chat/presentation/providers/in_app_chat_notification_provider.dart';

void main() {
  group('CurrentOpenChatNotifier', () {
    late ProviderContainer container;

    setUp(() {
      container = ProviderContainer();
      addTearDown(container.dispose);
    });

    test('clearIfOpenedBy ignores stale chat screen owners', () {
      final firstOwner = Object();
      final secondOwner = Object();
      final notifier = container.read(currentOpenChatNotifierProvider.notifier);

      notifier.setOpenChat(
        conversationId: 'conversation-a',
        otherUserId: 'user-a',
        ownerToken: firstOwner,
      );
      notifier.setOpenChat(
        conversationId: 'conversation-b',
        otherUserId: 'user-b',
        ownerToken: secondOwner,
      );

      notifier.clearIfOpenedBy(firstOwner);

      final current = container.read(currentOpenChatNotifierProvider);
      expect(current.conversationId, 'conversation-b');
      expect(current.otherUserId, 'user-b');
    });

    test('clearIfOpenedBy clears the matching chat screen owner', () {
      final owner = Object();
      final notifier = container.read(currentOpenChatNotifierProvider.notifier);

      notifier.setOpenChat(
        conversationId: 'conversation-a',
        otherUserId: 'user-a',
        ownerToken: owner,
      );

      notifier.clearIfOpenedBy(owner);

      expect(container.read(currentOpenChatNotifierProvider).isNone, isTrue);
    });

    test('setOpenChat normalizes blank route ids', () {
      final notifier = container.read(currentOpenChatNotifierProvider.notifier);

      notifier.setOpenChat(conversationId: '  ', otherUserId: ' user-a ');

      final current = container.read(currentOpenChatNotifierProvider);
      expect(current.conversationId, isNull);
      expect(current.otherUserId, 'user-a');
    });
  });
}
