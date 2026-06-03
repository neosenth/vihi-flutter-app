import 'package:fixnum/fixnum.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:vihi/core/network/media_token_provider.dart';
import 'package:vihi/core/router/app_routes.dart';
import 'package:vihi/core/router/chat_route_args.dart';
import 'package:vihi/core/router/shell_branch_index_scope.dart';
import 'package:vihi/core/services/permission_service.dart';
import 'package:vihi/core/theme/app_theme.dart';
import 'package:vihi/features/notifications/presentation/providers/notification_permission_provider.dart';
import 'package:vihi/features/notifications/presentation/providers/notification_providers.dart';
import 'package:vihi/features/notifications/presentation/screens/notifications_screen.dart';
import 'package:vihi/l10n/app_localizations.dart';
import 'package:vihi/shared/providers/auth_state_provider.dart';
import 'package:vihi_api/gig/v1/gig.pb.dart' as gigv1;
import 'package:vihi_api/notification/v1/notification.pb.dart' as notification;
import 'package:vihi_api/user/v1/user.pb.dart';

String _plainTextOfRichText(WidgetTester tester, String contains) {
  final richTexts = tester.widgetList<RichText>(find.byType(RichText));
  for (final richText in richTexts) {
    final plain = richText.text.toPlainText();
    if (plain.contains(contains)) {
      return plain;
    }
  }
  return '';
}

class _StaticNotificationsNotifier extends NotificationsNotifier {
  _StaticNotificationsNotifier(this.initialState);

  final NotificationsState initialState;

  @override
  NotificationsState build() => initialState;

  @override
  Future<void> markAsRead(String alertId) async {}

  @override
  Future<void> refresh() async {}

  @override
  Future<void> markSeenOnView() async {}
}

class _CountingNotificationsNotifier extends NotificationsNotifier {
  _CountingNotificationsNotifier(this.initialState);

  final NotificationsState initialState;
  int markSeenCalls = 0;

  @override
  NotificationsState build() => initialState;

  @override
  Future<void> markSeenOnView() async {
    markSeenCalls++;
    state = state.copyWith(unreadCount: 0);
  }
}

class _StaticMediaTokenNotifier extends MediaTokenNotifier {
  _StaticMediaTokenNotifier(this.token);

  final String? token;

  @override
  String? build() => token;
}

class _StaticAuthNotifier extends AuthStateNotifier {
  _StaticAuthNotifier(this._state);

  final AuthState _state;

  @override
  Future<AuthState> build() async => _state;
}

notification.NotificationActor _actor({
  required String userId,
  required String username,
  required String displayName,
  String avatarUrl = '',
}) {
  return notification.NotificationActor(
    userId: userId,
    username: username,
    displayName: displayName,
    avatarUrl: avatarUrl,
  );
}

notification.NotificationPresentation _presentation({
  required String messageKey,
  List<notification.NotificationActor> actorPreviews = const [],
  int additionalActorCount = 0,
  String snippet = '',
  int groupedCount = 1,
  required int lastActivityAt,
}) {
  return notification.NotificationPresentation(
    messageKey: messageKey,
    actorPreviews: actorPreviews,
    additionalActorCount: additionalActorCount,
    snippet: snippet,
    groupedCount: groupedCount,
    lastActivityAt: Int64(lastActivityAt),
  );
}

notification.AlertNavigationTarget _target({
  required notification.AlertRouteTargetType routeType,
  String userId = '',
  String contentId = '',
  String conversationId = '',
  String gigId = '',
  String quoteId = '',
  String parentId = '',
}) {
  return notification.AlertNavigationTarget(
    routeType: routeType,
    userId: userId,
    contentId: contentId,
    conversationId: conversationId,
    gigId: gigId,
    quoteId: quoteId,
    parentId: parentId,
  );
}

notification.NotificationThread _activityThread({
  required String id,
  required notification.NotificationKind kind,
  required notification.AlertNavigationTarget target,
  required notification.NotificationPresentation presentation,
  String thumbnailUrl = '',
  int? createdAt,
  int? updatedAt,
}) {
  final timestamp = createdAt ?? DateTime.now().millisecondsSinceEpoch ~/ 1000;
  final updated = updatedAt ?? timestamp;
  return notification.NotificationThread(
    id: id,
    kind: kind,
    state: notification.NotificationState.NOTIFICATION_STATE_INFO,
    isRead: false,
    createdAt: Int64(timestamp),
    updatedAt: Int64(updated),
    presentation: presentation,
    media: thumbnailUrl.isEmpty
        ? null
        : notification.AlertMedia(thumbnailUrl: thumbnailUrl),
    navigationTarget: target,
  );
}

notification.NotificationThread _quoteThread({
  required String id,
  required String quoteId,
  required String gigId,
  required notification.NotificationKind kind,
  required notification.NotificationState state,
  required notification.NotificationPresentation presentation,
  required List<gigv1.QuoteBadge> badges,
  required int price,
  String currency = 'INR',
  String actorId = '',
  String thumbnailUrl = '',
  int? createdAt,
  int? updatedAt,
}) {
  final timestamp = createdAt ?? DateTime.now().millisecondsSinceEpoch ~/ 1000;
  final updated = updatedAt ?? timestamp;
  return notification.NotificationThread(
    id: id,
    kind: kind,
    state: state,
    isRead: false,
    createdAt: Int64(timestamp),
    updatedAt: Int64(updated),
    presentation: presentation,
    media: thumbnailUrl.isEmpty
        ? null
        : notification.AlertMedia(thumbnailUrl: thumbnailUrl),
    navigationTarget: _target(
      routeType: notification
          .AlertRouteTargetType
          .ALERT_ROUTE_TARGET_TYPE_QUOTE_DETAIL,
      userId: actorId,
      gigId: gigId,
      quoteId: quoteId,
    ),
    quoteCard: notification.AlertQuoteCard(
      quoteId: quoteId,
      gigId: gigId,
      price: Int64(price),
      currency: currency,
      badges: badges,
      canOpenQuoteDetail: true,
    ),
  );
}

gigv1.QuoteNotificationView _quoteView({
  required String quoteId,
  required String gigId,
  required gigv1.QuoteNotificationViewState state,
  required String quoterId,
  required String quoterName,
  required int price,
  String conversationId = '',
  String mediaUrl = '',
  String contentId = '',
  List<gigv1.QuoteBadge> badges = const [],
}) {
  return gigv1.QuoteNotificationView(
    quoteId: quoteId,
    gigId: gigId,
    viewerId: 'viewer-1',
    conversationId: conversationId,
    state: state,
    gigTitle: 'Sink Repair Job',
    price: Int64(price),
    currency: 'INR',
    mediaUrl: mediaUrl,
    contentId: contentId,
    quoter: gigv1.UserSummary(
      userId: quoterId,
      username: quoterName.toLowerCase().replaceAll(' ', '.'),
      displayName: quoterName,
      avatarUrl: '',
    ),
    badges: badges,
    canOpenQuoteDetail: true,
  );
}

NotificationActorView _actorView({
  required String userId,
  required String displayName,
  required bool isFollowing,
  String avatarUrl = '',
}) {
  return NotificationActorView(
    userId: userId,
    displayName: displayName,
    avatarUrl: avatarUrl,
    isFollowing: isFollowing,
  );
}

Widget _notificationsHarness(
  NotificationsState state, {
  String? mediaToken,
  GoRouter? router,
  NotificationsNotifier? notifier,
  int shellBranchIndex = 2,
  TextScaler? textScaler,
  PermissionAccessStatus notificationPermissionStatus =
      PermissionAccessStatus.granted,
  NotificationPermissionRequester? notificationPermissionRequester,
}) {
  final authState = AuthState(
    status: AuthStatus.authenticated,
    user: User(id: 'viewer-1', username: 'viewer'),
  );

  final child = router == null
      ? MaterialApp(
          builder: textScaler == null
              ? null
              : (context, child) => MediaQuery(
                  data: MediaQuery.of(context).copyWith(textScaler: textScaler),
                  child: child!,
                ),
          theme: AppTheme.lightTheme(const Locale('en', 'IN')),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          home: const NotificationsScreen(),
        )
      : MaterialApp.router(
          routerConfig: router,
          builder: textScaler == null
              ? null
              : (context, child) => MediaQuery(
                  data: MediaQuery.of(context).copyWith(textScaler: textScaler),
                  child: child!,
                ),
          theme: AppTheme.lightTheme(const Locale('en', 'IN')),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
        );

  return ProviderScope(
    overrides: [
      notificationsNotifierProvider.overrideWith(
        () => notifier ?? _StaticNotificationsNotifier(state),
      ),
      mediaTokenProvider.overrideWith(
        () => _StaticMediaTokenNotifier(mediaToken),
      ),
      authStateProvider.overrideWith(() => _StaticAuthNotifier(authState)),
      notificationPermissionStatusProvider.overrideWith(
        (ref) async => notificationPermissionStatus,
      ),
      notificationPermissionRequesterProvider.overrideWith((ref) {
        return notificationPermissionRequester ??
            (
              context, {
              deniedRationale,
              trigger = PermissionRequestTrigger.userInitiated,
            }) async => PermissionRequestOutcome.granted;
      }),
    ],
    child: ShellBranchIndexScope(currentIndex: shellBranchIndex, child: child),
  );
}

GoRouter _routerHarness({String initialLocation = '/'}) {
  return GoRouter(
    initialLocation: initialLocation,
    routes: [
      GoRoute(path: '/', builder: (_, state) => const NotificationsScreen()),
      GoRoute(
        path: AppRoutes.notifications,
        builder: (_, state) => const NotificationsScreen(),
      ),
      GoRoute(
        path: AppRoutes.chat,
        builder: (_, state) {
          final extra = state.extra;
          final args = extra as ChatRouteArgs;
          return Scaffold(
            body: Center(
              child: Text(
                'chat:${args.conversationId ?? ''}:${args.otherUserId ?? ''}:${args.hintDisplayName ?? ''}',
              ),
            ),
          );
        },
      ),
      GoRoute(
        path: AppRoutes.viewProfilePath,
        builder: (_, state) => Scaffold(
          body: Center(
            child: Text('profile:${state.pathParameters['userId'] ?? ''}'),
          ),
        ),
      ),
      GoRoute(
        path: AppRoutes.chatSharedVideoFeedPath,
        builder: (_, state) => Scaffold(
          body: Center(
            child: Text('video:${state.pathParameters['contentId'] ?? ''}'),
          ),
        ),
      ),
      GoRoute(
        path: AppRoutes.viewQuotePath,
        builder: (_, state) => Scaffold(
          body: Center(
            child: Text('quote:${state.pathParameters['quoteId'] ?? ''}'),
          ),
        ),
      ),
      GoRoute(
        path: AppRoutes.followersFollowing,
        builder: (_, state) =>
            const Scaffold(body: Center(child: Text('followers'))),
      ),
    ],
  );
}

void main() {
  testWidgets('empty state shows no notifications copy', (tester) async {
    const state = NotificationsState(
      alerts: [],
      isLoading: false,
      hasMore: false,
    );

    await tester.pumpWidget(_notificationsHarness(state));
    await tester.pumpAndSettle();

    expect(find.text('No notifications yet'), findsOneWidget);
    expect(
      find.text("When you get notifications, they'll show up here."),
      findsOneWidget,
    );
    expect(find.text('You have a new update.'), findsNothing);
  });

  testWidgets('disabled notification banner requests permission when tapped', (
    tester,
  ) async {
    const state = NotificationsState(
      alerts: [],
      isLoading: false,
      hasMore: false,
    );
    var requestCalls = 0;

    await tester.pumpWidget(
      _notificationsHarness(
        state,
        notificationPermissionStatus: PermissionAccessStatus.denied,
        notificationPermissionRequester:
            (
              context, {
              deniedRationale,
              trigger = PermissionRequestTrigger.userInitiated,
            }) async {
              requestCalls++;
              expect(trigger, PermissionRequestTrigger.userInitiated);
              expect(deniedRationale, isNotNull);
              return PermissionRequestOutcome.granted;
            },
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Notifications Disabled'), findsOneWidget);
    expect(
      find.text('Turn them on for messages, quotes, and activity updates.'),
      findsOneWidget,
    );
    expect(find.text('Enable'), findsNothing);
    expect(find.text('Open Settings'), findsNothing);

    await tester.tap(
      find.byKey(const ValueKey<String>('notifications-permission-banner')),
    );
    await tester.pumpAndSettle();

    expect(requestCalls, 1);
  });

  testWidgets('blocked notification banner passes settings rationale on tap', (
    tester,
  ) async {
    const state = NotificationsState(
      alerts: [],
      isLoading: false,
      hasMore: false,
    );
    PermissionDeniedRationale? rationale;

    await tester.pumpWidget(
      _notificationsHarness(
        state,
        notificationPermissionStatus: PermissionAccessStatus.blocked,
        notificationPermissionRequester:
            (
              context, {
              deniedRationale,
              trigger = PermissionRequestTrigger.userInitiated,
            }) async {
              rationale = deniedRationale;
              expect(trigger, PermissionRequestTrigger.userInitiated);
              return PermissionRequestOutcome.openedSettings;
            },
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Notifications Disabled'), findsOneWidget);
    expect(find.text('Open Settings'), findsNothing);

    await tester.tap(
      find.byKey(const ValueKey<String>('notifications-permission-banner')),
    );
    await tester.pumpAndSettle();

    expect(rationale, isNotNull);
    expect(rationale!.allowOpenSettings, isTrue);
  });

  testWidgets('renders Notifications filters without followers chip', (
    tester,
  ) async {
    final now = DateTime.now().millisecondsSinceEpoch ~/ 1000;
    final state = NotificationsState(
      alerts: [
        _activityThread(
          id: 'like-1',
          kind: notification.NotificationKind.NOTIFICATION_KIND_SOCIAL_LIKE,
          target: _target(
            routeType:
                notification.AlertRouteTargetType.ALERT_ROUTE_TARGET_TYPE_VIDEO,
            contentId: 'video-1',
          ),
          presentation: _presentation(
            messageKey: 'social_like',
            actorPreviews: [
              _actor(
                userId: 'actor-1',
                username: 'ava.patel',
                displayName: 'Ava Patel',
              ),
            ],
            lastActivityAt: now - 60,
          ),
        ),
      ],
      isLoading: false,
      hasMore: false,
    );

    await tester.pumpWidget(_notificationsHarness(state));
    await tester.pumpAndSettle();

    expect(find.text('Notifications'), findsOneWidget);
    expect(find.text('All'), findsOneWidget);
    expect(find.text('Quotes'), findsOneWidget);
    expect(find.text('Likes'), findsOneWidget);
    expect(find.text('Comments'), findsOneWidget);
    expect(find.text('Followers'), findsNothing);
  });

  testWidgets(
    'does not mark notifications seen when notifications shell branch is hidden',
    (tester) async {
      final notifier = _CountingNotificationsNotifier(
        const NotificationsState(
          alerts: [],
          unreadCount: 1,
          isLoading: false,
          hasMore: false,
        ),
      );

      await tester.pumpWidget(
        _notificationsHarness(
          notifier.initialState,
          notifier: notifier,
          router: _routerHarness(initialLocation: AppRoutes.notifications),
          shellBranchIndex: 1,
        ),
      );
      await tester.pumpAndSettle();

      expect(notifier.markSeenCalls, 0);
    },
  );

  testWidgets(
    'marks notifications seen once when notifications route is visible',
    (tester) async {
      final notifier = _CountingNotificationsNotifier(
        const NotificationsState(
          alerts: [],
          unreadCount: 1,
          isLoading: false,
          hasMore: false,
        ),
      );

      await tester.pumpWidget(
        _notificationsHarness(
          notifier.initialState,
          notifier: notifier,
          router: _routerHarness(initialLocation: AppRoutes.notifications),
          shellBranchIndex: 2,
        ),
      );
      await tester.pumpAndSettle();

      expect(notifier.markSeenCalls, 1);
    },
  );

  testWidgets('single follow alert shows follow back when not followed', (
    tester,
  ) async {
    final now = DateTime.now().millisecondsSinceEpoch ~/ 1000;
    final state = NotificationsState(
      alerts: [
        _activityThread(
          id: 'follow-1',
          kind: notification.NotificationKind.NOTIFICATION_KIND_FOLLOW_RECEIVED,
          target: _target(
            routeType: notification
                .AlertRouteTargetType
                .ALERT_ROUTE_TARGET_TYPE_PROFILE,
            userId: 'actor-1',
          ),
          presentation: _presentation(
            messageKey: 'follow_received',
            actorPreviews: [
              _actor(
                userId: 'actor-1',
                username: 'maya.chen',
                displayName: 'Maya Chen',
              ),
            ],
            lastActivityAt: now - 180,
          ),
        ),
      ],
      actorViews: {
        'actor-1': _actorView(
          userId: 'actor-1',
          displayName: 'Maya Chen',
          isFollowing: false,
        ),
      },
      isLoading: false,
      hasMore: false,
    );

    await tester.pumpWidget(_notificationsHarness(state));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('Follow back'), findsOneWidget);
  });

  testWidgets('single follow alert shows message when already followed', (
    tester,
  ) async {
    final now = DateTime.now().millisecondsSinceEpoch ~/ 1000;
    final state = NotificationsState(
      alerts: [
        _activityThread(
          id: 'follow-1',
          kind: notification.NotificationKind.NOTIFICATION_KIND_FOLLOW_RECEIVED,
          target: _target(
            routeType: notification
                .AlertRouteTargetType
                .ALERT_ROUTE_TARGET_TYPE_PROFILE,
            userId: 'actor-1',
          ),
          presentation: _presentation(
            messageKey: 'follow_received',
            actorPreviews: [
              _actor(
                userId: 'actor-1',
                username: 'maya.chen',
                displayName: 'Maya Chen',
              ),
            ],
            lastActivityAt: now - 180,
          ),
        ),
      ],
      actorViews: {
        'actor-1': _actorView(
          userId: 'actor-1',
          displayName: 'Maya Chen',
          isFollowing: true,
        ),
      },
      isLoading: false,
      hasMore: false,
    );

    await tester.pumpWidget(_notificationsHarness(state));
    await tester.pumpAndSettle();

    expect(find.text('Message'), findsOneWidget);
  });

  testWidgets(
    'single follow alert shows skeleton until actor hydration exists',
    (tester) async {
      final now = DateTime.now().millisecondsSinceEpoch ~/ 1000;
      final state = NotificationsState(
        alerts: [
          _activityThread(
            id: 'follow-1',
            kind:
                notification.NotificationKind.NOTIFICATION_KIND_FOLLOW_RECEIVED,
            target: _target(
              routeType: notification
                  .AlertRouteTargetType
                  .ALERT_ROUTE_TARGET_TYPE_PROFILE,
              userId: 'actor-1',
            ),
            presentation: _presentation(
              messageKey: 'follow_received',
              actorPreviews: [
                _actor(
                  userId: 'actor-1',
                  username: 'maya.chen',
                  displayName: 'Maya Chen',
                ),
              ],
              lastActivityAt: now - 180,
            ),
          ),
        ],
        isLoading: false,
        hasMore: false,
      );

      await tester.pumpWidget(_notificationsHarness(state));
      await tester.pumpAndSettle();

      expect(
        find.byKey(
          const ValueKey<String>('notification-follow-action-skeleton'),
        ),
        findsOneWidget,
      );
      expect(find.text('Follow back'), findsNothing);
      expect(find.text('Message'), findsNothing);
    },
  );

  testWidgets('grouped follow alert does not render a trailing thumbnail', (
    tester,
  ) async {
    final state = NotificationsState(
      alerts: [
        _activityThread(
          id: 'follow-grouped-1',
          kind: notification.NotificationKind.NOTIFICATION_KIND_FOLLOW_RECEIVED,
          thumbnailUrl: 'https://cdn.example.com/follow-group-thumb.jpg',
          target: _target(
            routeType: notification
                .AlertRouteTargetType
                .ALERT_ROUTE_TARGET_TYPE_PROFILE,
            userId: 'actor-1',
          ),
          presentation: _presentation(
            messageKey: 'follow_received',
            actorPreviews: [
              _actor(
                userId: 'actor-1',
                username: 'anuj',
                displayName: 'Anuj Upadhyay',
              ),
            ],
            groupedCount: 2,
            additionalActorCount: 1,
            lastActivityAt: DateTime.now().millisecondsSinceEpoch ~/ 1000,
          ),
        ),
      ],
      actorViews: {
        'actor-1': _actorView(
          userId: 'actor-1',
          displayName: 'Anuj Upadhyay',
          isFollowing: false,
        ),
      },
      isLoading: false,
      hasMore: false,
    );

    await tester.pumpWidget(_notificationsHarness(state));
    await tester.pumpAndSettle();

    expect(
      find.byKey(
        const ValueKey<String>(
          'notification-trailing-thumbnail:follow-grouped-1',
        ),
      ),
      findsNothing,
    );
    expect(
      _plainTextOfRichText(tester, 'started following you'),
      contains('Anuj and 1 others started following you'),
    );
  });

  testWidgets(
    'system alerts use system leading icon and never render media thumbnail',
    (tester) async {
      final now = DateTime.now().millisecondsSinceEpoch ~/ 1000;
      final state = NotificationsState(
        alerts: [
          _activityThread(
            id: 'identity-system-1',
            kind: notification.NotificationKind.NOTIFICATION_KIND_SYSTEM,
            thumbnailUrl:
                'https://media.dev.vihi.neosenth.com/system/thumb.jpg',
            target: _target(
              routeType: notification
                  .AlertRouteTargetType
                  .ALERT_ROUTE_TARGET_TYPE_UNSPECIFIED,
            ),
            presentation: _presentation(
              messageKey: 'identity_verification',
              lastActivityAt: now - 120,
            ),
          ),
        ],
        isLoading: false,
        hasMore: false,
      );

      await tester.pumpWidget(_notificationsHarness(state));
      await tester.pumpAndSettle();

      expect(
        find.byKey(
          const ValueKey<String>(
            'notification-system-leading:identity-system-1',
          ),
        ),
        findsOneWidget,
      );
      expect(
        find.byKey(
          const ValueKey<String>(
            'notification-trailing-thumbnail:identity-system-1',
          ),
        ),
        findsNothing,
      );
      expect(find.byIcon(Icons.person_outline), findsNothing);
    },
  );

  testWidgets('content alerts still render their media thumbnail', (
    tester,
  ) async {
    final now = DateTime.now().millisecondsSinceEpoch ~/ 1000;
    final state = NotificationsState(
      alerts: [
        _activityThread(
          id: 'content-thumb-1',
          kind: notification.NotificationKind.NOTIFICATION_KIND_SOCIAL_LIKE,
          thumbnailUrl: 'https://media.dev.vihi.neosenth.com/videos/thumb.jpg',
          target: _target(
            routeType:
                notification.AlertRouteTargetType.ALERT_ROUTE_TARGET_TYPE_VIDEO,
            contentId: 'video-1',
          ),
          presentation: _presentation(
            messageKey: 'social_like',
            actorPreviews: [
              _actor(
                userId: 'actor-1',
                username: 'ava.patel',
                displayName: 'Ava Patel',
              ),
            ],
            lastActivityAt: now - 90,
          ),
        ),
      ],
      isLoading: false,
      hasMore: false,
    );

    await tester.pumpWidget(_notificationsHarness(state));
    await tester.pumpAndSettle();

    expect(
      find.byKey(
        const ValueKey<String>(
          'notification-trailing-thumbnail:content-thumb-1',
        ),
      ),
      findsOneWidget,
    );
  });

  testWidgets('notification sentence falls back to username when needed', (
    tester,
  ) async {
    final now = DateTime.now().millisecondsSinceEpoch ~/ 1000;
    final state = NotificationsState(
      alerts: [
        _activityThread(
          id: 'follow-username-1',
          kind: notification.NotificationKind.NOTIFICATION_KIND_FOLLOW_RECEIVED,
          target: _target(
            routeType: notification
                .AlertRouteTargetType
                .ALERT_ROUTE_TARGET_TYPE_PROFILE,
            userId: 'actor-1',
          ),
          presentation: _presentation(
            messageKey: 'follow_received',
            actorPreviews: [
              _actor(userId: 'actor-1', username: 'maya.chen', displayName: ''),
            ],
            lastActivityAt: now - 180,
          ),
        ),
      ],
      isLoading: false,
      hasMore: false,
    );

    await tester.pumpWidget(_notificationsHarness(state));
    await tester.pumpAndSettle();

    final plain = _plainTextOfRichText(tester, 'started following you');
    expect(plain, contains('maya.chen started following you'));
  });

  testWidgets('notification opens chat with full-name hint', (tester) async {
    final now = DateTime.now().millisecondsSinceEpoch ~/ 1000;
    final state = NotificationsState(
      alerts: [
        _activityThread(
          id: 'follow-chat-1',
          kind: notification.NotificationKind.NOTIFICATION_KIND_FOLLOW_RECEIVED,
          target: _target(
            routeType:
                notification.AlertRouteTargetType.ALERT_ROUTE_TARGET_TYPE_CHAT,
            userId: 'actor-1',
          ),
          presentation: _presentation(
            messageKey: 'follow_received',
            actorPreviews: [
              _actor(
                userId: 'actor-1',
                username: 'maya.chen',
                displayName: 'Maya Chen',
              ),
            ],
            lastActivityAt: now - 120,
          ),
        ),
      ],
      actorViews: {
        'actor-1': _actorView(
          userId: 'actor-1',
          displayName: 'Maya Chen',
          isFollowing: true,
        ),
      },
      isLoading: false,
      hasMore: false,
    );

    await tester.pumpWidget(
      _notificationsHarness(state, router: _routerHarness()),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Message'));
    await tester.pumpAndSettle();

    expect(find.text('chat::actor-1:Maya Chen'), findsOneWidget);
  });

  testWidgets('grouped like renders grouped actor copy with inline time', (
    tester,
  ) async {
    final now = DateTime.now().millisecondsSinceEpoch ~/ 1000;
    final state = NotificationsState(
      alerts: [
        _activityThread(
          id: 'like-group-1',
          kind: notification.NotificationKind.NOTIFICATION_KIND_SOCIAL_LIKE,
          target: _target(
            routeType:
                notification.AlertRouteTargetType.ALERT_ROUTE_TARGET_TYPE_VIDEO,
            contentId: 'video-1',
          ),
          thumbnailUrl: 'https://cdn.example.com/thumb.jpg',
          presentation: _presentation(
            messageKey: 'social_like',
            actorPreviews: [
              _actor(
                userId: 'actor-1',
                username: 'ava.patel',
                displayName: 'Ava Patel',
              ),
              _actor(
                userId: 'actor-2',
                username: 'maya.chen',
                displayName: 'Maya Chen',
              ),
            ],
            additionalActorCount: 5,
            groupedCount: 7,
            lastActivityAt: now - 2100,
          ),
        ),
      ],
      isLoading: false,
      hasMore: false,
    );

    await tester.pumpWidget(_notificationsHarness(state));
    await tester.pumpAndSettle();

    final plain = _plainTextOfRichText(tester, 'liked your video');
    expect(plain, contains('Ava, Maya and 5 others liked your video'));
    expect(plain, contains('35m'));
  });

  testWidgets('single comment shows actor, snippet, and inline time', (
    tester,
  ) async {
    final now = DateTime.now().millisecondsSinceEpoch ~/ 1000;
    final state = NotificationsState(
      alerts: [
        _activityThread(
          id: 'comment-1',
          kind: notification.NotificationKind.NOTIFICATION_KIND_SOCIAL_COMMENT,
          target: _target(
            routeType:
                notification.AlertRouteTargetType.ALERT_ROUTE_TARGET_TYPE_VIDEO,
            contentId: 'video-1',
          ),
          thumbnailUrl: 'https://cdn.example.com/thumb.jpg',
          presentation: _presentation(
            messageKey: 'social_comment',
            actorPreviews: [
              _actor(
                userId: 'actor-9',
                username: 'anuj.upadhyay',
                displayName: 'Anuj Upadhyay',
              ),
            ],
            snippet: 'nice fan',
            lastActivityAt: now - 180,
          ),
        ),
      ],
      isLoading: false,
      hasMore: false,
    );

    await tester.pumpWidget(_notificationsHarness(state));
    await tester.pumpAndSettle();

    final primary = _plainTextOfRichText(tester, 'commented:');
    final secondary = _plainTextOfRichText(tester, 'nice fan');
    expect(primary, contains('Anuj commented:'));
    expect(secondary, contains('“nice fan”'));
    expect(secondary, contains('3m'));
  });

  testWidgets('quote alert renders badges and routes to View Quote', (
    tester,
  ) async {
    final now = DateTime.now().millisecondsSinceEpoch ~/ 1000;
    final state = NotificationsState(
      alerts: [
        _quoteThread(
          id: 'quote-1',
          quoteId: 'quote-1',
          gigId: 'gig-1',
          kind: notification
              .NotificationKind
              .NOTIFICATION_KIND_GIG_QUOTE_RECEIVED,
          state: notification.NotificationState.NOTIFICATION_STATE_INFO,
          actorId: 'worker-1',
          presentation: _presentation(
            messageKey: 'quote_received',
            actorPreviews: [
              _actor(
                userId: 'worker-1',
                username: 'moreca',
                displayName: 'Moreca Sharma',
              ),
            ],
            lastActivityAt: now - 120,
          ),
          badges: const [
            gigv1.QuoteBadge.QUOTE_BADGE_BEST_MATCH,
            gigv1.QuoteBadge.QUOTE_BADGE_HIGHLY_RATED,
          ],
          price: 1000,
          thumbnailUrl: 'https://cdn.example.com/thumb.jpg',
        ),
      ],
      quoteViews: {
        'quote-1': _quoteView(
          quoteId: 'quote-1',
          gigId: 'gig-1',
          state: gigv1
              .QuoteNotificationViewState
              .QUOTE_NOTIFICATION_VIEW_STATE_PENDING,
          quoterId: 'worker-1',
          quoterName: 'Moreca Sharma',
          price: 1000,
          badges: const [
            gigv1.QuoteBadge.QUOTE_BADGE_BEST_MATCH,
            gigv1.QuoteBadge.QUOTE_BADGE_HIGHLY_RATED,
          ],
          mediaUrl: 'https://cdn.example.com/thumb.jpg',
        ),
      },
      isLoading: false,
      hasMore: false,
    );

    await tester.pumpWidget(
      _notificationsHarness(state, router: _routerHarness()),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('Quote alert'), findsOneWidget);
    final quoteLine = _plainTextOfRichText(tester, 'Moreca sent a quote.');
    expect(quoteLine, contains('Moreca sent a quote.'));
    expect(find.text('Best match'), findsOneWidget);
    expect(find.text('Highly Rated'), findsOneWidget);
    expect(find.text('₹10'), findsOneWidget);
    expect(
      find.byKey(const ValueKey<String>('notification-time-dot')),
      findsOneWidget,
    );

    await tester.tap(find.widgetWithText(FilledButton, 'View Quote'));
    await tester.pumpAndSettle();

    expect(find.text('quote:quote-1'), findsOneWidget);
  });

  testWidgets(
    'notification compact actions stay layout-safe on narrow screens',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(320, 800));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final now = DateTime.now().millisecondsSinceEpoch ~/ 1000;
      final state = NotificationsState(
        alerts: [
          _activityThread(
            id: 'follow-safe-1',
            kind:
                notification.NotificationKind.NOTIFICATION_KIND_FOLLOW_RECEIVED,
            target: _target(
              routeType: notification
                  .AlertRouteTargetType
                  .ALERT_ROUTE_TARGET_TYPE_PROFILE,
              userId: 'actor-1',
            ),
            presentation: _presentation(
              messageKey: 'follow_received',
              actorPreviews: [
                _actor(
                  userId: 'actor-1',
                  username: 'maya.chen',
                  displayName: 'Maya Chen',
                ),
              ],
              lastActivityAt: now - 180,
            ),
          ),
          _quoteThread(
            id: 'quote-safe-1',
            quoteId: 'quote-safe-1',
            gigId: 'gig-safe-1',
            kind: notification
                .NotificationKind
                .NOTIFICATION_KIND_GIG_QUOTE_RECEIVED,
            state: notification.NotificationState.NOTIFICATION_STATE_INFO,
            actorId: 'worker-1',
            presentation: _presentation(
              messageKey: 'quote_received',
              actorPreviews: [
                _actor(
                  userId: 'worker-1',
                  username: 'moreca',
                  displayName: 'Moreca Sharma',
                ),
              ],
              lastActivityAt: now - 120,
            ),
            badges: const [],
            price: 1000,
          ),
        ],
        actorViews: {
          'actor-1': _actorView(
            userId: 'actor-1',
            displayName: 'Maya Chen',
            isFollowing: false,
          ),
        },
        quoteViews: {
          'quote-safe-1': _quoteView(
            quoteId: 'quote-safe-1',
            gigId: 'gig-safe-1',
            state: gigv1
                .QuoteNotificationViewState
                .QUOTE_NOTIFICATION_VIEW_STATE_PENDING,
            quoterId: 'worker-1',
            quoterName: 'Moreca Sharma',
            price: 1000,
          ),
        },
        isLoading: false,
        hasMore: false,
      );

      await tester.pumpWidget(_notificationsHarness(state));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('Follow back'), findsOneWidget);
      expect(find.text('View Quote'), findsOneWidget);
    },
  );

  testWidgets(
    'notification compact actions stay layout-safe with large text on narrow screens',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(280, 800));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final now = DateTime.now().millisecondsSinceEpoch ~/ 1000;
      final state = NotificationsState(
        alerts: [
          _activityThread(
            id: 'follow-safe-large-text',
            kind:
                notification.NotificationKind.NOTIFICATION_KIND_FOLLOW_RECEIVED,
            target: _target(
              routeType: notification
                  .AlertRouteTargetType
                  .ALERT_ROUTE_TARGET_TYPE_PROFILE,
              userId: 'actor-1',
            ),
            presentation: _presentation(
              messageKey: 'follow_received',
              actorPreviews: [
                _actor(
                  userId: 'actor-1',
                  username: 'maya.chen',
                  displayName: 'Maya Chen',
                ),
              ],
              lastActivityAt: now - 180,
            ),
          ),
          _quoteThread(
            id: 'quote-safe-large-text',
            quoteId: 'quote-safe-large-text',
            gigId: 'gig-safe-large-text',
            kind: notification
                .NotificationKind
                .NOTIFICATION_KIND_GIG_QUOTE_RECEIVED,
            state: notification.NotificationState.NOTIFICATION_STATE_INFO,
            actorId: 'worker-1',
            presentation: _presentation(
              messageKey: 'quote_received',
              actorPreviews: [
                _actor(
                  userId: 'worker-1',
                  username: 'moreca',
                  displayName: 'Moreca Sharma',
                ),
              ],
              lastActivityAt: now - 120,
            ),
            badges: const [],
            price: 1000,
          ),
        ],
        actorViews: {
          'actor-1': _actorView(
            userId: 'actor-1',
            displayName: 'Maya Chen',
            isFollowing: false,
          ),
        },
        quoteViews: {
          'quote-safe-large-text': _quoteView(
            quoteId: 'quote-safe-large-text',
            gigId: 'gig-safe-large-text',
            state: gigv1
                .QuoteNotificationViewState
                .QUOTE_NOTIFICATION_VIEW_STATE_PENDING,
            quoterId: 'worker-1',
            quoterName: 'Moreca Sharma',
            price: 1000,
          ),
        },
        isLoading: false,
        hasMore: false,
      );

      await tester.pumpWidget(
        _notificationsHarness(state, textScaler: const TextScaler.linear(1.5)),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('Follow back'), findsOneWidget);
      expect(find.text('View Quote'), findsOneWidget);
    },
  );

  testWidgets('quote alert expands price pill for large amounts', (
    tester,
  ) async {
    final now = DateTime.now().millisecondsSinceEpoch ~/ 1000;
    final state = NotificationsState(
      alerts: [
        _quoteThread(
          id: 'quote-2',
          quoteId: 'quote-2',
          gigId: 'gig-2',
          kind: notification
              .NotificationKind
              .NOTIFICATION_KIND_GIG_QUOTE_RECEIVED,
          state: notification.NotificationState.NOTIFICATION_STATE_INFO,
          actorId: 'worker-2',
          presentation: _presentation(
            messageKey: 'quote_received',
            actorPreviews: [
              _actor(
                userId: 'worker-2',
                username: 'savinay',
                displayName: 'Savinay',
              ),
            ],
            lastActivityAt: now - 300,
          ),
          badges: const [],
          price: 10000,
        ),
      ],
      quoteViews: {
        'quote-2': _quoteView(
          quoteId: 'quote-2',
          gigId: 'gig-2',
          state: gigv1
              .QuoteNotificationViewState
              .QUOTE_NOTIFICATION_VIEW_STATE_PENDING,
          quoterId: 'worker-2',
          quoterName: 'Savinay',
          price: 0,
        ),
      },
      isLoading: false,
      hasMore: false,
    );

    await tester.pumpWidget(_notificationsHarness(state));
    await tester.pumpAndSettle();

    expect(find.text('₹100'), findsOneWidget);
    final pricePillSize = tester.getSize(
      find.byKey(const ValueKey<String>('notification-quote-price-pill')),
    );
    expect(pricePillSize.width, greaterThan(72));
  });

  testWidgets(
    'quote alert shows skeletons while amount and thumbnail hydration are pending',
    (tester) async {
      final now = DateTime.now().millisecondsSinceEpoch ~/ 1000;
      final state = NotificationsState(
        alerts: [
          _quoteThread(
            id: 'quote-pending-1',
            quoteId: 'quote-pending-1',
            gigId: 'gig-pending-1',
            kind: notification
                .NotificationKind
                .NOTIFICATION_KIND_GIG_QUOTE_RECEIVED,
            state: notification.NotificationState.NOTIFICATION_STATE_INFO,
            actorId: 'worker-2',
            presentation: _presentation(
              messageKey: 'quote_received',
              actorPreviews: [
                _actor(
                  userId: 'worker-2',
                  username: 'savinay',
                  displayName: 'Savinay',
                ),
              ],
              lastActivityAt: now - 300,
            ),
            badges: const [],
            price: 0,
          ),
        ],
        quoteViews: {
          'quote-pending-1': _quoteView(
            quoteId: 'quote-pending-1',
            gigId: 'gig-pending-1',
            state: gigv1
                .QuoteNotificationViewState
                .QUOTE_NOTIFICATION_VIEW_STATE_PENDING,
            quoterId: 'worker-2',
            quoterName: 'Savinay',
            price: 0,
            contentId: 'content-pending-1',
          ),
        },
        isLoading: false,
        hasMore: false,
      );

      await tester.pumpWidget(_notificationsHarness(state));
      await tester.pumpAndSettle();

      expect(find.text('—'), findsNothing);
      expect(
        find.byKey(
          const ValueKey<String>('notification-quote-price-pill-skeleton'),
        ),
        findsOneWidget,
      );
      expect(
        find.byKey(
          const ValueKey<String>(
            'notification-trailing-thumbnail-skeleton:quote-pending-1',
          ),
        ),
        findsOneWidget,
      );
    },
  );

  testWidgets('activity card tap opens video and quote avatar opens profile', (
    tester,
  ) async {
    final now = DateTime.now().millisecondsSinceEpoch ~/ 1000;
    final state = NotificationsState(
      alerts: [
        _activityThread(
          id: 'comment-video-1',
          kind: notification.NotificationKind.NOTIFICATION_KIND_SOCIAL_COMMENT,
          target: _target(
            routeType:
                notification.AlertRouteTargetType.ALERT_ROUTE_TARGET_TYPE_VIDEO,
            contentId: 'video-123',
            userId: 'actor-1',
          ),
          thumbnailUrl: 'https://cdn.example.com/video-thumb.jpg',
          presentation: _presentation(
            messageKey: 'social_comment',
            actorPreviews: [
              _actor(
                userId: 'actor-1',
                username: 'anuj',
                displayName: 'Anuj Upadhyay',
              ),
            ],
            snippet: 'Looks good',
            lastActivityAt: now - 90,
          ),
        ),
        _quoteThread(
          id: 'quote-profile-1',
          quoteId: 'quote-profile-1',
          gigId: 'gig-9',
          kind: notification
              .NotificationKind
              .NOTIFICATION_KIND_GIG_QUOTE_RECEIVED,
          state: notification.NotificationState.NOTIFICATION_STATE_INFO,
          actorId: 'worker-42',
          presentation: _presentation(
            messageKey: 'quote_received',
            actorPreviews: [
              _actor(
                userId: 'worker-42',
                username: 'riya.sharma',
                displayName: 'Riya Sharma',
              ),
            ],
            lastActivityAt: now - 60,
          ),
          badges: const [],
          price: 800,
        ),
      ],
      quoteViews: {
        'quote-profile-1': _quoteView(
          quoteId: 'quote-profile-1',
          gigId: 'gig-9',
          state: gigv1
              .QuoteNotificationViewState
              .QUOTE_NOTIFICATION_VIEW_STATE_PENDING,
          quoterId: 'worker-42',
          quoterName: 'Riya Sharma',
          price: 800,
        ),
      },
      isLoading: false,
      hasMore: false,
    );

    await tester.pumpWidget(
      _notificationsHarness(state, router: _routerHarness()),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.textContaining('Looks good'));
    await tester.pumpAndSettle();
    expect(find.text('video:video-123'), findsOneWidget);

    final router = _routerHarness();
    await tester.pumpWidget(_notificationsHarness(state, router: router));
    await tester.pumpAndSettle();

    await tester.tap(find.byType(CircleAvatar).first);
    await tester.pumpAndSettle();
    expect(find.text('profile:actor-1'), findsOneWidget);
  });
}
