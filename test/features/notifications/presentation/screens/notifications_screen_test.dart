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
  String parentId = '',
}) {
  return notification.AlertNavigationTarget(
    routeType: routeType,
    userId: userId,
    contentId: contentId,
    conversationId: conversationId,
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

  Widget mediaQueryBuilder(BuildContext context, Widget? child) {
    final media = MediaQuery.of(context);
    return MediaQuery(
      data: media.copyWith(
        disableAnimations: true,
        textScaler: textScaler ?? media.textScaler,
      ),
      child: child ?? const SizedBox.shrink(),
    );
  }

  final child = router == null
      ? MaterialApp(
          builder: mediaQueryBuilder,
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
          builder: mediaQueryBuilder,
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
}
