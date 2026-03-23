import 'package:fixnum/fixnum.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:vihi/core/network/media_token_provider.dart';
import 'package:vihi/features/alerts/presentation/providers/notification_providers.dart';
import 'package:vihi/features/alerts/presentation/screens/alerts_screen.dart';
import 'package:vihi/l10n/app_localizations.dart';
import 'package:vihi_api/notification/v1/notification.pb.dart' as notif;

class _StaticAlertsNotifier extends AlertsNotifier {
  _StaticAlertsNotifier(this.initialState, {this.onMarkSeenOnView});

  final AlertsState initialState;
  final VoidCallback? onMarkSeenOnView;

  @override
  AlertsState build() => initialState;

  @override
  Future<void> markSeenOnView() async {
    onMarkSeenOnView?.call();
  }

  @override
  Future<void> markAsRead(String notificationId) async {}
}

class _StaticMediaTokenNotifier extends MediaTokenNotifier {
  _StaticMediaTokenNotifier(this.token);

  final String? token;

  @override
  String? build() => token;
}

Widget _buildHarness(
  AlertsState state, {
  VoidCallback? onMarkSeenOnView,
  String? mediaToken,
}) {
  return ProviderScope(
    overrides: [
      alertsNotifierProvider.overrideWith(
        () => _StaticAlertsNotifier(state, onMarkSeenOnView: onMarkSeenOnView),
      ),
      mediaTokenProvider.overrideWith(
        () => _StaticMediaTokenNotifier(mediaToken),
      ),
    ],
    child: MaterialApp(
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: const AlertsScreen(),
    ),
  );
}

notif.Notification _notification({
  required String id,
  required notif.NotificationType type,
  Map<String, String> data = const {},
}) {
  final n = notif.Notification()
    ..id = id
    ..type = type
    ..title = 'title'
    ..body = 'body'
    ..createdAt = Int64(1730000000);
  n.data.addAll(data);
  return n;
}

void main() {
  testWidgets('bid cards render accepted state with chat action', (
    tester,
  ) async {
    final state = AlertsState(
      notifications: [
        _notification(
          id: 'bid-1',
          type: notif.NotificationType.NOTIFICATION_TYPE_NEW_BID,
          data: {
            'bid_id': 'bid-1',
            'interaction_state': 'accepted',
            'client_actions':
                '[{"key":"OPEN_CHAT","label":"Chat","style":"primary"}]',
          },
        ),
      ],
      unreadCount: 0,
      isLoading: false,
      hasMore: false,
    );

    await tester.pumpWidget(_buildHarness(state));
    await tester.pumpAndSettle();

    expect(find.text('Accepted'), findsOneWidget);
    expect(find.text('Chat'), findsOneWidget);
  });

  testWidgets('bid cards render denied state from action metadata', (
    tester,
  ) async {
    final state = AlertsState(
      notifications: [
        _notification(
          id: 'bid-2',
          type: notif.NotificationType.NOTIFICATION_TYPE_NEW_BID,
          data: {'bid_id': 'bid-2', 'interaction_state': 'denied'},
        ),
      ],
      unreadCount: 0,
      isLoading: false,
      hasMore: false,
    );

    await tester.pumpWidget(_buildHarness(state));
    await tester.pumpAndSettle();

    expect(find.text('Denied'), findsOneWidget);
    expect(find.text('Accept'), findsNothing);
  });

  testWidgets('smart message cards render server-driven action buttons', (
    tester,
  ) async {
    final state = AlertsState(
      notifications: [
        _notification(
          id: 'smart-1',
          type: notif.NotificationType.NOTIFICATION_TYPE_SMART_MESSAGE,
          data: {
            'interaction_state': 'pending',
            'client_actions':
                '[{"key":"ACCEPT_BID","label":"Approve","style":"primary"},{"key":"DENY_BID","label":"Decline","style":"destructive"}]',
          },
        ),
      ],
      unreadCount: 0,
      isLoading: false,
      hasMore: false,
    );

    await tester.pumpWidget(_buildHarness(state));
    await tester.pumpAndSettle();

    expect(find.text('Approve'), findsOneWidget);
    expect(find.text('Decline'), findsOneWidget);
    expect(find.byType(Wrap), findsWidgets);
  });

  testWidgets('smart rating action opens rating dialog from alerts', (
    tester,
  ) async {
    final state = AlertsState(
      notifications: [
        _notification(
          id: 'smart-rate',
          type: notif.NotificationType.NOTIFICATION_TYPE_SMART_MESSAGE,
          data: const {
            'interaction_state': 'pending',
            'job_id': 'job-1',
            'client_actions':
                '[{"key":"OPEN_RATING_SHEET","label":"Rate now","style":"primary"}]',
          },
        ),
      ],
      unreadCount: 0,
      isLoading: false,
      hasMore: false,
    );

    await tester.pumpWidget(_buildHarness(state));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Rate now'));
    await tester.pumpAndSettle();

    expect(find.text('Rate your experience !'), findsOneWidget);
  });

  testWidgets('smart complete-with-code action opens happy code dialog', (
    tester,
  ) async {
    final state = AlertsState(
      notifications: [
        _notification(
          id: 'smart-code',
          type: notif.NotificationType.NOTIFICATION_TYPE_SMART_MESSAGE,
          data: const {
            'interaction_state': 'pending',
            'job_id': 'job-2',
            'client_actions':
                '[{"key":"OPEN_COMPLETE_JOB_WITH_CODE_SHEET","label":"Enter code","style":"primary"}]',
          },
        ),
      ],
      unreadCount: 0,
      isLoading: false,
      hasMore: false,
    );

    await tester.pumpWidget(_buildHarness(state));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Enter code'));
    await tester.pumpAndSettle();

    expect(find.text('Enter Happy Code'), findsOneWidget);
  });

  testWidgets('smart message title uses smart_message_type formatting', (
    tester,
  ) async {
    final state = AlertsState(
      notifications: [
        (_notification(
          id: 'smart-2',
          type: notif.NotificationType.NOTIFICATION_TYPE_SMART_MESSAGE,
          data: const {'smart_message_type': 'HIRE_CONFIRMATION'},
        )..title = ''),
      ],
      unreadCount: 0,
      isLoading: false,
      hasMore: false,
    );

    await tester.pumpWidget(_buildHarness(state));
    await tester.pumpAndSettle();

    expect(find.text('Hire Confirmation'), findsOneWidget);
  });

  testWidgets('avatar falls back to icon when url is unsafe or empty', (
    tester,
  ) async {
    final state = AlertsState(
      notifications: [
        _notification(
          id: 'no-avatar',
          type: notif.NotificationType.NOTIFICATION_TYPE_COMMENT,
          data: const {'actor_avatar_url': 'http://invalid.local/avatar.png'},
        ),
      ],
      unreadCount: 0,
      isLoading: false,
      hasMore: false,
    );

    await tester.pumpWidget(_buildHarness(state));
    await tester.pumpAndSettle();

    expect(find.byIcon(Iconsax.user_copy), findsOneWidget);
  });

  testWidgets('cdn avatar and thumbnail fallback when media token missing', (
    tester,
  ) async {
    final state = AlertsState(
      notifications: [
        _notification(
          id: 'cdn-no-token',
          type: notif.NotificationType.NOTIFICATION_TYPE_COMMENT,
          data: const {
            'actor_avatar_url':
                'https://media.vihi.neosenth.com/avatars/u1.png',
            'thumbnail_url': 'https://media.vihi.neosenth.com/thumbs/t1.jpg',
          },
        ),
      ],
      unreadCount: 0,
      isLoading: false,
      hasMore: false,
    );

    await tester.pumpWidget(_buildHarness(state, mediaToken: null));
    await tester.pumpAndSettle();

    expect(find.byIcon(Iconsax.user_copy), findsOneWidget);
    expect(find.byIcon(Iconsax.gallery_slash_copy), findsOneWidget);
    expect(find.byType(CachedNetworkImage), findsNothing);
  });

  testWidgets('cdn avatar and thumbnail append media token when available', (
    tester,
  ) async {
    final state = AlertsState(
      notifications: [
        _notification(
          id: 'cdn-with-token',
          type: notif.NotificationType.NOTIFICATION_TYPE_COMMENT,
          data: const {
            'actor_avatar_url':
                'https://media.vihi.neosenth.com/avatars/u2.png',
            'thumbnail_url': 'https://media.vihi.neosenth.com/thumbs/t2.jpg',
          },
        ),
      ],
      unreadCount: 0,
      isLoading: false,
      hasMore: false,
    );

    await tester.pumpWidget(_buildHarness(state, mediaToken: 'abc123'));
    await tester.pumpAndSettle();

    final thumbnailWidget = tester.widget<CachedNetworkImage>(
      find.byType(CachedNetworkImage).first,
    );
    expect(thumbnailWidget.imageUrl, contains('token=abc123'));

    final avatarWidget = tester
        .widgetList<CircleAvatar>(find.byType(CircleAvatar))
        .firstWhere((widget) => widget.backgroundImage != null);
    final backgroundImage = avatarWidget.backgroundImage;
    expect(backgroundImage, isA<CachedNetworkImageProvider>());
    expect(
      (backgroundImage! as CachedNetworkImageProvider).url,
      contains('token=abc123'),
    );
  });

  testWidgets('viewed policy triggers markSeenOnView only once', (
    tester,
  ) async {
    var markSeenCalls = 0;
    final state = AlertsState(
      notifications: [
        _notification(
          id: 'n-1',
          type: notif.NotificationType.NOTIFICATION_TYPE_LIKE,
        ),
      ],
      unreadCount: 3,
      isLoading: false,
      hasMore: false,
    );

    await tester.pumpWidget(
      _buildHarness(
        state,
        onMarkSeenOnView: () {
          markSeenCalls++;
        },
      ),
    );
    await tester.pump();
    await tester.pump();

    expect(markSeenCalls, 1);
  });

  testWidgets(
    'bid action does not optimistic-complete when bid_id is missing',
    (tester) async {
      final state = AlertsState(
        notifications: [
          _notification(
            id: 'bid-missing-id',
            type: notif.NotificationType.NOTIFICATION_TYPE_NEW_BID,
            data: const {'amount': '1200'},
          ),
        ],
        unreadCount: 0,
        isLoading: false,
        hasMore: false,
      );

      await tester.pumpWidget(_buildHarness(state));
      await tester.pumpAndSettle();

      expect(find.text('Accept'), findsOneWidget);
      await tester.tap(find.text('Accept').first);
      await tester.pumpAndSettle();

      expect(find.text('Accepted'), findsNothing);
      expect(find.text('Accept'), findsOneWidget);
    },
  );
}
