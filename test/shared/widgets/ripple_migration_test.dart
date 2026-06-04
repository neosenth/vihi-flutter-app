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
import 'package:vihi/features/feed/presentation/widgets/quotes_icon_badge.dart';
import 'package:vihi/features/gig/data/repositories/gig_repository.dart';
import 'package:vihi/features/gig/presentation/providers/gig_providers.dart';
import 'package:vihi/features/video_player/presentation/widgets/video_actions_column.dart';
import 'package:vihi/features/video_player/presentation/widgets/content_comment_bar.dart';
import 'package:vihi/l10n/app_localizations.dart';
import 'package:vihi/shared/widgets/bottom_nav_bar.dart';
import 'package:vihi_api/gig/v1/gig.pb.dart' as gigv1;

Widget _harness(Widget child) {
  return MaterialApp(
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(body: child),
  );
}

Widget _localizedHarness({required Widget child, Locale? locale}) {
  return MaterialApp(
    locale: locale,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(body: child),
  );
}

Widget _localizedProviderHarness({
  required Widget child,
  Locale? locale,
  required int notificationsUnread,
}) {
  return ProviderScope(
    overrides: [
      notificationsUnreadCountProvider.overrideWith(
        (ref) => notificationsUnread,
      ),
    ],
    child: _localizedHarness(locale: locale, child: child),
  );
}

Future<void> _pumpBottomNavBar(
  WidgetTester tester, {
  required int currentIndex,
  Locale? locale,
  int notificationsUnread = 0,
  bool useLightStyle = false,
  GlobalKey? addButtonKey,
}) async {
  await tester.pumpWidget(
    _localizedProviderHarness(
      locale: locale,
      notificationsUnread: notificationsUnread,
      child: BottomNavBar(
        currentIndex: currentIndex,
        useLightStyle: useLightStyle,
        addButtonKey: addButtonKey,
        onTabTap: (_) {},
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Rect _inkRectFor(WidgetTester tester, Finder descendant) {
  return tester.getRect(
    find.ancestor(of: descendant, matching: find.byType(Ink)).first,
  );
}

void _expectRectWithin(Rect inner, Rect outer) {
  expect(inner.left, greaterThanOrEqualTo(outer.left));
  expect(inner.top, greaterThanOrEqualTo(outer.top));
  expect(inner.right, lessThanOrEqualTo(outer.right));
  expect(inner.bottom, lessThanOrEqualTo(outer.bottom));
}

void _setNarrowViewport(WidgetTester tester) {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(320, 640);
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
        overrides: [inboxTotalUnreadProvider.overrideWith((ref) => 123)],
        child: _harness(const Center(child: InboxIconBadge())),
      ),
    );
    await tester.pumpAndSettle();

    final badgeFinder = find.text('99+');
    final buttonRect = _inkRectFor(tester, badgeFinder);
    final badgeRect = tester.getRect(badgeFinder);

    _expectRectWithin(badgeRect, buttonRect);
  });

  testWidgets('QuotesIconBadge keeps the quota badge inside the tap target', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          quoteQuotaProvider.overrideWith(
            (ref) async => GigResult.success(
              gigv1.GetMyQuoteQuotaResponse(
                quota: gigv1.QuoteQuota(usedToday: 123),
              ),
            ),
          ),
        ],
        child: _harness(const Center(child: QuotesIconBadge())),
      ),
    );
    await tester.pumpAndSettle();

    final badgeFinder = find.text('99+');
    final buttonRect = _inkRectFor(tester, badgeFinder);
    final badgeRect = tester.getRect(badgeFinder);

    _expectRectWithin(badgeRect, buttonRect);
  });

  testWidgets(
    'BottomNavBar keeps the selected notifications badge inside the nav item',
    (tester) async {
      _setNarrowViewport(tester);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await _pumpBottomNavBar(
        tester,
        currentIndex: 3,
        notificationsUnread: 123,
      );

      expect(tester.takeException(), isNull);

      final badgeFinder = find.text('99+');
      final labelFinder = find.text('Notifications');
      final buttonRect = _inkRectFor(tester, labelFinder);
      final badgeRect = tester.getRect(badgeFinder);
      final labelRect = tester.getRect(labelFinder);

      _expectRectWithin(badgeRect, buttonRect);
      _expectRectWithin(labelRect, buttonRect);
    },
  );

  testWidgets(
    'BottomNavBar keeps the selected notifications label inside the nav item in Telugu',
    (tester) async {
      _setNarrowViewport(tester);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await _pumpBottomNavBar(
        tester,
        currentIndex: 3,
        locale: const Locale('te'),
      );

      expect(tester.takeException(), isNull);

      final l10n = AppLocalizations.of(
        tester.element(find.byType(BottomNavBar)),
      )!;
      final labelFinder = find.text(l10n.notificationsTitle);
      final buttonRect = _inkRectFor(tester, labelFinder);
      final labelRect = tester.getRect(labelFinder);

      _expectRectWithin(labelRect, buttonRect);
    },
  );

  testWidgets('BottomNavBar keeps all five slots evenly spaced', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: BottomNavBar(
              currentIndex: 0,
              useLightStyle: true,
              onTabTap: (_) {},
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);

    final rowRect = tester.getRect(find.byType(Row).first);
    final homeRect = tester.getRect(
      find.ancestor(of: find.text('Home'), matching: find.byType(Ink)).first,
    );
    final discoverRect = tester.getRect(
      find
          .ancestor(of: find.text('Discover'), matching: find.byType(Ink))
          .first,
    );
    final addRect = tester.getRect(
      find
          .ancestor(
            of: find.byIcon(Iconsax.add_copy),
            matching: find.byType(Ink),
          )
          .first,
    );
    final notificationsRect = tester.getRect(
      find
          .ancestor(of: find.text('Notifications'), matching: find.byType(Ink))
          .first,
    );
    final profileRect = tester.getRect(
      find.ancestor(of: find.text('Profile'), matching: find.byType(Ink)).first,
    );

    final centers = [
      homeRect.center.dx,
      discoverRect.center.dx,
      addRect.center.dx,
      notificationsRect.center.dx,
      profileRect.center.dx,
    ];
    final expectedSpacing = rowRect.width / 5;

    expect(
      addRect.center.dx,
      moreOrLessEquals(rowRect.center.dx, epsilon: 0.1),
    );
    expect(
      centers[1] - centers[0],
      moreOrLessEquals(expectedSpacing, epsilon: 0.1),
    );
    expect(
      centers[2] - centers[1],
      moreOrLessEquals(expectedSpacing, epsilon: 0.1),
    );
    expect(
      centers[3] - centers[2],
      moreOrLessEquals(expectedSpacing, epsilon: 0.1),
    );
    expect(
      centers[4] - centers[3],
      moreOrLessEquals(expectedSpacing, epsilon: 0.1),
    );
  });

  testWidgets('BottomNavBar exposes a measurable coach target for add', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final addButtonKey = GlobalKey(debugLabel: 'bottomNavAddCoach');
    await _pumpBottomNavBar(
      tester,
      currentIndex: 0,
      addButtonKey: addButtonKey,
    );

    final addRect = tester.getRect(find.byKey(addButtonKey));
    expect(addRect.width, greaterThan(40));
    expect(addRect.height, greaterThan(32));
  });
}
