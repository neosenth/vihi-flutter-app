import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:vihi/features/notifications/presentation/providers/notification_providers.dart';
import 'package:vihi/features/chat/domain/entities/chat_message.dart';
import 'package:vihi/features/chat/presentation/widgets/chat_action_sections.dart';
import 'package:vihi/features/chat/presentation/widgets/message_bubbles/file_message_bubble.dart';
import 'package:vihi/features/create_post/presentation/widgets/urgency_selection_widgets.dart';
import 'package:vihi/features/feed/presentation/providers/feed_providers.dart';
import 'package:vihi/features/feed/domain/feed_content.dart';
import 'package:vihi/features/feed/presentation/widgets/inbox_icon_badge.dart';
import 'package:vihi/features/video_player/presentation/widgets/video_actions_column.dart';
import 'package:vihi/features/video_player/presentation/widgets/content_comment_bar.dart';
import 'package:vihi/l10n/app_localizations.dart';
import 'package:vihi/shared/widgets/bottom_nav_bar.dart';

Widget _harness(Widget child) {
  return MaterialApp(home: Scaffold(body: child));
}

void main() {
  testWidgets('UrgencyButton stays tappable after ripple migration', (
    tester,
  ) async {
    var tapped = false;

    await tester.pumpWidget(
      _harness(
        Row(
          children: [
            UrgencyButton(
              label: 'Urgent',
              value: 'urgent',
              baseColor: Colors.red,
              isSelected: true,
              onTap: () => tapped = true,
            ),
          ],
        ),
      ),
    );

    await tester.tap(find.text('Urgent'));
    await tester.pumpAndSettle();

    expect(tapped, isTrue);
  });

  testWidgets('QuickChatSection sends canned messages via pressable rows', (
    tester,
  ) async {
    String? sentMessage;

    await tester.pumpWidget(
      _harness(
        QuickChatSection(
          isGigSeeker: true,
          onSendMessage: (value) => sentMessage = value,
        ),
      ),
    );

    await tester.tap(find.text('I have reached the location'));
    await tester.pumpAndSettle();

    expect(sentMessage, 'I have reached the location');
  });

  testWidgets('FileMessageBubble remains tappable after ripple migration', (
    tester,
  ) async {
    var tapped = false;

    await tester.pumpWidget(
      _harness(
        FileMessageBubble(
          message: ChatMessage(
            isMe: true,
            time: DateTime(2026, 1, 1),
            type: MessageType.file,
            data: const <String, dynamic>{},
            mediaMetadata: const {
              'original_filename': 'invoice.pdf',
              'file_size': '1024',
            },
          ),
          onTap: () => tapped = true,
        ),
      ),
    );

    await tester.tap(find.text('invoice.pdf'));
    await tester.pumpAndSettle();

    expect(tapped, isTrue);
  });

  testWidgets('VideoActionsColumn keeps dark-surface action buttons tappable', (
    tester,
  ) async {
    var liked = false;

    await tester.pumpWidget(
      _harness(
        Container(
          color: Colors.black,
          child: VideoActionsColumn(
            video: const FeedContent(id: 'video-1'),
            onLike: () => liked = true,
          ),
        ),
      ),
    );

    await tester.tap(find.byIcon(Iconsax.heart_copy));
    await tester.pumpAndSettle();

    expect(liked, isTrue);
  });

  testWidgets('ContentCommentBar keeps dark overlay comment row tappable', (
    tester,
  ) async {
    var opened = false;

    await tester.pumpWidget(
      _harness(
        ContentCommentBar(
          content: const FeedContent(id: 'video-2'),
          username: 'user',
          onTap: () => opened = true,
        ),
      ),
    );

    await tester.tap(find.text('Add a comment...'));
    await tester.pumpAndSettle();

    expect(opened, isTrue);
  });

  testWidgets('InboxIconBadge keeps the unread badge inside the tap target', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [inboxTotalUnreadProvider.overrideWith((ref) => 7)],
        child: _harness(const Center(child: InboxIconBadge())),
      ),
    );

    final buttonRect = tester.getRect(
      find.ancestor(of: find.text('7'), matching: find.byType(Ink)).first,
    );
    final badgeRect = tester.getRect(find.text('7'));

    expect(badgeRect.top, greaterThanOrEqualTo(buttonRect.top));
    expect(badgeRect.right, lessThanOrEqualTo(buttonRect.right));
    expect(badgeRect.bottom, lessThanOrEqualTo(buttonRect.bottom));
  });

  testWidgets(
    'BottomNavBar keeps the notifications badge inside the nav item',
    (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            notificationsUnreadCountProvider.overrideWith((ref) => 12),
          ],
          child: MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(
              body: BottomNavBar(
                currentIndex: 0,
                useLightStyle: false,
                onTabTap: (_) {},
              ),
            ),
          ),
        ),
      );

      final buttonRect = tester.getRect(
        find.ancestor(of: find.text('12'), matching: find.byType(Ink)).first,
      );
      final badgeRect = tester.getRect(find.text('12'));

      expect(badgeRect.top, greaterThanOrEqualTo(buttonRect.top));
      expect(badgeRect.right, lessThanOrEqualTo(buttonRect.right));
      expect(badgeRect.bottom, lessThanOrEqualTo(buttonRect.bottom));
    },
  );
}
