import 'dart:ui' as ui;

import 'package:fixnum/fixnum.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart' as intl;
import 'package:vihi/core/network/media_token_provider.dart';
import 'package:vihi/core/router/app_routes.dart';
import 'package:vihi/core/router/chat_route_args.dart';
import 'package:vihi/features/notifications/presentation/providers/notification_providers.dart';
import 'package:vihi/features/notifications/presentation/screens/notifications_screen.dart';
import 'package:vihi/features/profile/presentation/providers/followers_following_provider.dart';
import 'package:vihi/l10n/app_localizations.dart';
import 'package:vihi_api/content/v1/content.pb.dart' as contentv1;
import 'package:vihi_api/gig/v1/gig.pb.dart' as gigv1;
import 'package:vihi_api/notification/v1/notification.pb.dart' as notification;
import 'package:vihi_api/user/v1/user.pb.dart';

import 'package:vihi/shared/providers/auth_state_provider.dart';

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

notification.NotificationTarget _target(
  notification.NotificationTargetType type,
  String id, {
  String parentId = '',
}) {
  return notification.NotificationTarget(
    type: type,
    id: id,
    parentId: parentId,
  );
}

notification.NotificationAction _action(
  notification.NotificationActionType type,
  String label, {
  notification.NotificationActionStyle style = notification
      .NotificationActionStyle
      .NOTIFICATION_ACTION_STYLE_UNSPECIFIED,
}) {
  return notification.NotificationAction(
    actionType: type,
    label: label,
    style: style,
  );
}

notification.NotificationPresentation _presentation({
  String headline = '',
  String messageKey = '',
  List<notification.NotificationActor> actorPreviews = const [],
  int additionalActorCount = 0,
  String? snippet,
  int groupedCount = 1,
  int lastActivityAt = 1730000001,
}) {
  return notification.NotificationPresentation(
    headline: headline,
    messageKey: messageKey,
    actorPreviews: actorPreviews,
    additionalActorCount: additionalActorCount,
    snippet: snippet,
    groupedCount: groupedCount,
    lastActivityAt: Int64(lastActivityAt),
  );
}

notification.NotificationThread _thread({
  required String id,
  required notification.NotificationKind kind,
  required notification.NotificationState state,
  required String actorId,
  required String actorName,
  required String targetId,
  required notification.NotificationTargetType targetType,
  String title = '',
  String body = '',
  String conversationId = '',
  String gigId = '',
  String quoteId = '',
  String videoId = '',
  Map<String, String> metadata = const {},
  notification.NotificationPresentation? presentation,
  notification.NotificationAction? primaryAction,
  notification.NotificationAction? secondaryAction,
}) {
  return notification.NotificationThread(
    id: id,
    sourceEventId: 'event-$id',
    kind: kind,
    state: state,
    title: title,
    body: body,
    metadata: metadata,
    actor: _actor(
      userId: actorId,
      username: actorName.toLowerCase().replaceAll(' ', '.'),
      displayName: actorName,
    ),
    target: _target(targetType, targetId),
    primaryAction: primaryAction,
    secondaryAction: secondaryAction,
    conversationId: conversationId,
    gigId: gigId,
    quoteId: quoteId,
    contentId: videoId,
    isRead: false,
    createdAt: Int64(1730000000),
    updatedAt: Int64(1730000001),
    presentation: presentation,
  );
}

contentv1.NotificationContentView _contentView({
  required String contentId,
  required String thumbnailUrl,
}) {
  return contentv1.NotificationContentView(
    contentId: contentId,
    thumbnailUrl: thumbnailUrl,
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

gigv1.QuoteNotificationAction _quoteAction(
  gigv1.QuoteNotificationActionType type,
  String label, {
  gigv1.QuoteNotificationActionStyle style = gigv1
      .QuoteNotificationActionStyle
      .QUOTE_NOTIFICATION_ACTION_STYLE_UNSPECIFIED,
}) {
  return gigv1.QuoteNotificationAction(
    actionType: type,
    label: label,
    style: style,
    enabled: true,
  );
}

gigv1.QuoteNotificationView _quoteView({
  required String quoteId,
  required String gigId,
  required gigv1.QuoteNotificationViewState state,
  String title = '',
  String body = '',
  String conversationId = '',
  String gigTitle = '',
  int price = 0,
  List<gigv1.QuoteNotificationAction> actions = const [],
  String contentId = '',
  String mediaUrl = '',
}) {
  return gigv1.QuoteNotificationView(
    quoteId: quoteId,
    gigId: gigId,
    viewerId: 'viewer-1',
    conversationId: conversationId,
    state: state,
    title: title,
    body: body,
    gigTitle: gigTitle,
    price: Int64(price),
    currency: 'INR',
    mediaUrl: mediaUrl,
    actions: actions,
    contentId: contentId,
  );
}

Widget _alertsHarness(
  NotificationsState state, {
  Set<String> followedUserIds = const {},
  String? mediaToken,
}) {
  const currentUserId = 'viewer-1';
  final followingUsers = followedUserIds
      .map((userId) => PublicUser(id: userId, username: userId))
      .toList(growable: false);
  return ProviderScope(
    overrides: [
      notificationsNotifierProvider.overrideWith(
        () => _StaticNotificationsNotifier(state),
      ),
      mediaTokenProvider.overrideWith(
        () => _StaticMediaTokenNotifier(mediaToken),
      ),
      authStateProvider.overrideWith(
        () => _StaticAuthNotifier(
          AuthState(
            status: AuthStatus.authenticated,
            user: User(id: currentUserId, username: 'viewer'),
          ),
        ),
      ),
      followingProvider(
        currentUserId,
      ).overrideWith((ref) async => followingUsers),
    ],
    child: MaterialApp(
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: const NotificationsScreen(),
    ),
  );
}

Widget _alertsRouterHarness(
  NotificationsState state, {
  Set<String> followedUserIds = const {},
}) {
  final router = GoRouter(
    initialLocation: '/',
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) => const NotificationsScreen(),
      ),
      GoRoute(
        path: AppRoutes.chat,
        builder: (_, routeState) {
          final extra = routeState.extra;
          final ChatRouteArgs args;
          if (extra is ChatRouteArgs) {
            args = extra;
          } else if (extra is Map<String, Object?>) {
            args = ChatRouteArgs(
              conversationId: extra['conversationId'] as String?,
              otherUserId: extra['otherUserId'] as String?,
              hintDisplayName: extra['userName'] as String?,
              hintAvatarUrl: extra['userAvatar'] as String?,
            );
          } else {
            throw StateError('Expected ChatRouteArgs or Map extra');
          }
          return Scaffold(
            body: Center(
              child: Text(
                'chat:${args.conversationId ?? ''}:${args.otherUserId ?? ''}',
                textDirection: ui.TextDirection.ltr,
              ),
            ),
          );
        },
      ),
      GoRoute(
        path: AppRoutes.viewProfilePath,
        builder: (_, routeState) {
          final userId = routeState.pathParameters['userId'] ?? '';
          return Scaffold(
            body: Center(
              child: Text(
                'profile:$userId',
                textDirection: ui.TextDirection.ltr,
              ),
            ),
          );
        },
      ),
      GoRoute(
        path: AppRoutes.chatSharedVideoFeedPath,
        builder: (_, routeState) {
          final contentId = routeState.pathParameters['contentId'] ?? '';
          return Scaffold(
            body: Center(
              child: Text(
                'video:$contentId',
                textDirection: ui.TextDirection.ltr,
              ),
            ),
          );
        },
      ),
    ],
  );

  return ProviderScope(
    overrides: [
      notificationsNotifierProvider.overrideWith(
        () => _StaticNotificationsNotifier(state),
      ),
      mediaTokenProvider.overrideWith(() => _StaticMediaTokenNotifier(null)),
      for (final userId in followedUserIds)
        doesCurrentUserFollowProvider(userId).overrideWith((ref) => true),
    ],
    child: MaterialApp.router(
      routerConfig: router,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
    ),
  );
}

void main() {
  testWidgets('renders server-driven alert actions', (tester) async {
    final state = NotificationsState(
      alerts: [
        _thread(
          id: 'alert-1',
          kind: notification.NotificationKind.NOTIFICATION_KIND_SYSTEM,
          state: notification.NotificationState.NOTIFICATION_STATE_INFO,
          actorId: 'user-1',
          actorName: 'Taylor Swift',
          targetId: 'user-2',
          targetType:
              notification.NotificationTargetType.NOTIFICATION_TARGET_TYPE_USER,
          primaryAction: _action(
            notification
                .NotificationActionType
                .NOTIFICATION_ACTION_TYPE_OPEN_PROFILE,
            'View profile',
            style: notification
                .NotificationActionStyle
                .NOTIFICATION_ACTION_STYLE_PRIMARY,
          ),
          secondaryAction: _action(
            notification
                .NotificationActionType
                .NOTIFICATION_ACTION_TYPE_DISMISS,
            'Dismiss',
            style: notification
                .NotificationActionStyle
                .NOTIFICATION_ACTION_STYLE_SUBTLE,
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
      unreadCount: 0,
      isLoading: false,
      hasMore: false,
    );

    await tester.pumpWidget(_alertsHarness(state));
    await tester.pumpAndSettle();

    expect(find.text('View profile'), findsOneWidget);
    expect(find.text('Dismiss'), findsOneWidget);
  });

  testWidgets('follower alert chip shows follow back when not followed', (
    tester,
  ) async {
    final state = NotificationsState(
      alerts: [
        _thread(
          id: 'follow-1',
          kind: notification.NotificationKind.NOTIFICATION_KIND_FOLLOW_RECEIVED,
          state: notification.NotificationState.NOTIFICATION_STATE_INFO,
          actorId: 'actor-1',
          actorName: 'Maya Chen',
          targetId: 'actor-1',
          targetType:
              notification.NotificationTargetType.NOTIFICATION_TARGET_TYPE_USER,
          primaryAction: _action(
            notification
                .NotificationActionType
                .NOTIFICATION_ACTION_TYPE_FOLLOW_BACK,
            'Follow back',
            style: notification
                .NotificationActionStyle
                .NOTIFICATION_ACTION_STYLE_PRIMARY,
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
      unreadCount: 0,
      isLoading: false,
      hasMore: false,
    );

    await tester.pumpWidget(_alertsHarness(state));
    await tester.pumpAndSettle();
    expect(find.text('Follow back'), findsOneWidget);
    expect(find.text('Message'), findsNothing);
  });

  testWidgets('follower alert chip switches to message when followed', (
    tester,
  ) async {
    final state = NotificationsState(
      alerts: [
        _thread(
          id: 'follow-1',
          kind: notification.NotificationKind.NOTIFICATION_KIND_FOLLOW_RECEIVED,
          state: notification.NotificationState.NOTIFICATION_STATE_INFO,
          actorId: 'actor-1',
          actorName: 'Maya Chen',
          targetId: 'actor-1',
          targetType:
              notification.NotificationTargetType.NOTIFICATION_TARGET_TYPE_USER,
          primaryAction: _action(
            notification
                .NotificationActionType
                .NOTIFICATION_ACTION_TYPE_OPEN_CHAT,
            'Message',
            style: notification
                .NotificationActionStyle
                .NOTIFICATION_ACTION_STYLE_PRIMARY,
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
      unreadCount: 0,
      isLoading: false,
      hasMore: false,
    );

    await tester.pumpWidget(_alertsHarness(state));
    await tester.pumpAndSettle();
    expect(find.text('Message'), findsOneWidget);
  });

  testWidgets('accepted quote card tap routes by conversation id', (
    tester,
  ) async {
    final state = NotificationsState(
      alerts: [
        _thread(
          id: 'quote-1',
          kind:
              notification.NotificationKind.NOTIFICATION_KIND_GIG_QUOTE_OUTCOME,
          state: notification.NotificationState.NOTIFICATION_STATE_ACCEPTED,
          actorId: 'freelancer-1',
          actorName: 'Ava Patel',
          targetId: 'gig-1',
          targetType: notification
              .NotificationTargetType
              .NOTIFICATION_TARGET_TYPE_CONVERSATION,
          conversationId: 'conversation-123',
          gigId: 'gig-1',
          quoteId: 'quote-1',
        ),
      ],
      quoteViews: {
        'quote-1': _quoteView(
          quoteId: 'quote-1',
          gigId: 'gig-1',
          conversationId: 'conversation-123',
          state: gigv1
              .QuoteNotificationViewState
              .QUOTE_NOTIFICATION_VIEW_STATE_ACCEPTED,
          title: 'Quote accepted',
          body: 'Open chat to continue.',
          actions: [
            _quoteAction(
              gigv1
                  .QuoteNotificationActionType
                  .QUOTE_NOTIFICATION_ACTION_TYPE_OPEN_CHAT,
              'Chat',
              style: gigv1
                  .QuoteNotificationActionStyle
                  .QUOTE_NOTIFICATION_ACTION_STYLE_PRIMARY,
            ),
          ],
        ),
      },
      unreadCount: 0,
      isLoading: false,
      hasMore: false,
    );

    await tester.pumpWidget(_alertsRouterHarness(state));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Quote accepted'));
    await tester.pumpAndSettle();

    expect(find.text('chat:conversation-123:freelancer-1'), findsOneWidget);
  });

  testWidgets('pending quote card shows only View Quote CTA', (tester) async {
    final state = NotificationsState(
      alerts: [
        _thread(
          id: 'quote-pending-1',
          kind: notification
              .NotificationKind
              .NOTIFICATION_KIND_GIG_QUOTE_RECEIVED,
          state: notification.NotificationState.NOTIFICATION_STATE_INFO,
          actorId: 'freelancer-1',
          actorName: 'Ava Patel',
          targetId: 'gig-1',
          targetType:
              notification.NotificationTargetType.NOTIFICATION_TARGET_TYPE_GIG,
          gigId: 'gig-1',
          quoteId: 'quote-pending-1',
          title: 'Quote alert',
          body: 'Ava sent a quote.',
        ),
      ],
      quoteViews: {
        'quote-pending-1': _quoteView(
          quoteId: 'quote-pending-1',
          gigId: 'gig-1',
          state: gigv1
              .QuoteNotificationViewState
              .QUOTE_NOTIFICATION_VIEW_STATE_PENDING,
          title: 'Quote alert',
          body: 'A quote was placed on your gig',
          actions: [
            _quoteAction(
              gigv1
                  .QuoteNotificationActionType
                  .QUOTE_NOTIFICATION_ACTION_TYPE_ACCEPT_QUOTE,
              'Accept',
            ),
            _quoteAction(
              gigv1
                  .QuoteNotificationActionType
                  .QUOTE_NOTIFICATION_ACTION_TYPE_REJECT_QUOTE,
              'Reject',
            ),
          ],
        ),
      },
      unreadCount: 0,
      isLoading: false,
      hasMore: false,
    );

    await tester.pumpWidget(_alertsHarness(state));
    await tester.pumpAndSettle();

    expect(find.text('View Quote'), findsOneWidget);
    expect(find.text('Accept'), findsNothing);
    expect(find.text('Reject'), findsNothing);
  });

  testWidgets('grouped like renders grouped actor copy', (tester) async {
    final state = NotificationsState(
      alerts: [
        _thread(
          id: 'like-group-1',
          kind: notification.NotificationKind.NOTIFICATION_KIND_SOCIAL_LIKE,
          state: notification.NotificationState.NOTIFICATION_STATE_INFO,
          actorId: 'actor-1',
          actorName: 'Ava Patel',
          targetId: 'video-1',
          targetType: notification
              .NotificationTargetType
              .NOTIFICATION_TARGET_TYPE_VIDEO,
          videoId: 'video-1',
          body: 'Ava Patel, Maya Chen and 5 others liked your video',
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
          ),
        ),
      ],
      unreadCount: 0,
      isLoading: false,
      hasMore: false,
    );

    await tester.pumpWidget(_alertsHarness(state));
    await tester.pumpAndSettle();

    expect(find.textContaining('liked your video'), findsOneWidget);
    expect(find.text('New like'), findsNothing);
  });

  testWidgets('single like keeps actor name and inline time in one sentence', (
    tester,
  ) async {
    final nowSeconds = DateTime.now().millisecondsSinceEpoch ~/ 1000;
    final state = NotificationsState(
      alerts: [
        _thread(
          id: 'like-single-1',
          kind: notification.NotificationKind.NOTIFICATION_KIND_SOCIAL_LIKE,
          state: notification.NotificationState.NOTIFICATION_STATE_INFO,
          actorId: '',
          actorName: '',
          targetId: 'video-1',
          targetType: notification
              .NotificationTargetType
              .NOTIFICATION_TARGET_TYPE_VIDEO,
          videoId: 'video-1',
          metadata: const {
            'actor_display_name': 'Anuj Upadhyay',
            'thumbnail_url':
                'https://media.dev.vihi.neosenth.com/videos/test/thumb.jpg',
          },
          presentation: _presentation(
            messageKey: 'social_like',
            lastActivityAt: nowSeconds - 120,
          ),
        ),
      ],
      unreadCount: 0,
      isLoading: false,
      hasMore: false,
    );

    await tester.pumpWidget(_alertsHarness(state));
    await tester.pumpAndSettle();

    final plain = _plainTextOfRichText(tester, 'liked your video');
    expect(plain, contains('Anuj liked your video'));
    expect(plain, contains('2m'));
  });

  testWidgets('hydrated actor view supplies missing social actor name', (
    tester,
  ) async {
    final nowSeconds = DateTime.now().millisecondsSinceEpoch ~/ 1000;
    final state = NotificationsState(
      alerts: [
        _thread(
          id: 'like-hydrated-1',
          kind: notification.NotificationKind.NOTIFICATION_KIND_SOCIAL_LIKE,
          state: notification.NotificationState.NOTIFICATION_STATE_INFO,
          actorId: 'actor-42',
          actorName: '',
          targetId: 'video-1',
          targetType: notification
              .NotificationTargetType
              .NOTIFICATION_TARGET_TYPE_VIDEO,
          videoId: 'video-1',
          metadata: const {
            'thumbnail_url':
                'https://media.dev.vihi.neosenth.com/videos/test/thumb.jpg',
          },
          presentation: _presentation(
            messageKey: 'social_like',
            lastActivityAt: nowSeconds - 480,
          ),
        ),
      ],
      actorViews: {
        'actor-42': _actorView(
          userId: 'actor-42',
          displayName: 'Anuj Upadhyay',
          isFollowing: false,
          avatarUrl: 'https://cdn.example.com/anuj.png',
        ),
      },
      unreadCount: 0,
      isLoading: false,
      hasMore: false,
    );

    await tester.pumpWidget(_alertsHarness(state));
    await tester.pumpAndSettle();

    final plain = _plainTextOfRichText(tester, 'liked your video');
    expect(plain, contains('Anuj liked your video'));
    expect(find.byType(CircleAvatar), findsWidgets);
  });

  testWidgets('single comment shows actor name, snippet, and inline time', (
    tester,
  ) async {
    final nowSeconds = DateTime.now().millisecondsSinceEpoch ~/ 1000;
    final state = NotificationsState(
      alerts: [
        _thread(
          id: 'comment-single-1',
          kind: notification.NotificationKind.NOTIFICATION_KIND_SOCIAL_COMMENT,
          state: notification.NotificationState.NOTIFICATION_STATE_INFO,
          actorId: 'actor-9',
          actorName: 'Anuj Upadhyay',
          targetId: 'video-1',
          targetType: notification
              .NotificationTargetType
              .NOTIFICATION_TARGET_TYPE_VIDEO,
          videoId: 'video-1',
          metadata: const {
            'thumbnail_url':
                'https://media.dev.vihi.neosenth.com/videos/test/thumb.jpg',
          },
          presentation: _presentation(
            messageKey: 'social_comment',
            actorPreviews: [
              _actor(
                userId: 'actor-9',
                username: 'anuj.upadhyay',
                displayName: '',
              ),
            ],
            snippet: 'nice fan',
            lastActivityAt: nowSeconds - 180,
          ),
        ),
      ],
      unreadCount: 0,
      isLoading: false,
      hasMore: false,
    );

    await tester.pumpWidget(_alertsHarness(state));
    await tester.pumpAndSettle();

    final plain = _plainTextOfRichText(tester, 'commented:');
    expect(plain, contains('Anuj commented:'));
    expect(plain, contains('“nice fan”'));
    expect(plain, contains('3m'));
  });

  testWidgets('quote received uses first-name subtitle copy', (tester) async {
    final state = NotificationsState(
      alerts: [
        _thread(
          id: 'quote-copy-1',
          kind: notification
              .NotificationKind
              .NOTIFICATION_KIND_GIG_QUOTE_RECEIVED,
          state: notification.NotificationState.NOTIFICATION_STATE_INFO,
          actorId: 'freelancer-1',
          actorName: 'Moreca Sharma',
          targetId: 'gig-1',
          targetType:
              notification.NotificationTargetType.NOTIFICATION_TARGET_TYPE_GIG,
          gigId: 'gig-1',
          quoteId: 'quote-copy-1',
          presentation: _presentation(
            headline: 'Quote alert',
            messageKey: 'quote_received',
            actorPreviews: [
              _actor(
                userId: 'freelancer-1',
                username: 'moreca',
                displayName: 'Moreca Sharma',
              ),
            ],
          ),
        ),
      ],
      unreadCount: 0,
      isLoading: false,
      hasMore: false,
    );

    await tester.pumpWidget(_alertsHarness(state));
    await tester.pumpAndSettle();

    expect(find.text('Moreca sent a quote.'), findsOneWidget);
  });

  testWidgets('older activity switches to an absolute date', (tester) async {
    final oldDate = DateTime.now().subtract(const Duration(days: 8));
    final now = DateTime.now();
    final expectedDate = oldDate.year == now.year
        ? intl.DateFormat('MMM d', 'en').format(oldDate)
        : intl.DateFormat('MMM d, y', 'en').format(oldDate);

    final state = NotificationsState(
      alerts: [
        _thread(
          id: 'comment-older-1',
          kind: notification.NotificationKind.NOTIFICATION_KIND_SOCIAL_COMMENT,
          state: notification.NotificationState.NOTIFICATION_STATE_INFO,
          actorId: 'actor-7',
          actorName: 'Ava Patel',
          targetId: 'video-1',
          targetType: notification
              .NotificationTargetType
              .NOTIFICATION_TARGET_TYPE_VIDEO,
          videoId: 'video-1',
          presentation: _presentation(
            messageKey: 'social_comment',
            snippet: 'old note',
            lastActivityAt: oldDate.millisecondsSinceEpoch ~/ 1000,
          ),
        ),
      ],
      unreadCount: 0,
      isLoading: false,
      hasMore: false,
    );

    await tester.pumpWidget(_alertsHarness(state));
    await tester.pumpAndSettle();

    final plain = _plainTextOfRichText(tester, 'commented:');
    expect(plain, contains(expectedDate));
  });

  testWidgets('grouped follow card hides single-user follow action', (
    tester,
  ) async {
    final state = NotificationsState(
      alerts: [
        _thread(
          id: 'follow-group-1',
          kind: notification.NotificationKind.NOTIFICATION_KIND_FOLLOW_RECEIVED,
          state: notification.NotificationState.NOTIFICATION_STATE_INFO,
          actorId: 'actor-1',
          actorName: 'Ava Patel',
          targetId: 'viewer-1',
          targetType:
              notification.NotificationTargetType.NOTIFICATION_TARGET_TYPE_USER,
          body: 'Ava Patel, Maya Chen and 2 others started following you',
          presentation: _presentation(
            messageKey: 'follow_received',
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
            additionalActorCount: 2,
            groupedCount: 4,
          ),
        ),
      ],
      unreadCount: 0,
      isLoading: false,
      hasMore: false,
    );

    await tester.pumpWidget(_alertsHarness(state));
    await tester.pumpAndSettle();

    expect(find.textContaining('started following you'), findsOneWidget);
    expect(find.text('Follow back'), findsNothing);
    expect(find.text('Message'), findsNothing);
  });

  testWidgets(
    'follow message routes by other user id when conversation is absent',
    (tester) async {
      final state = NotificationsState(
        alerts: [
          _thread(
            id: 'follow-2',
            kind:
                notification.NotificationKind.NOTIFICATION_KIND_FOLLOW_RECEIVED,
            state: notification.NotificationState.NOTIFICATION_STATE_INFO,
            actorId: 'actor-2',
            actorName: 'Savinay Kumar',
            targetId: 'actor-2',
            targetType: notification
                .NotificationTargetType
                .NOTIFICATION_TARGET_TYPE_USER,
          ),
        ],
        actorViews: {
          'actor-2': _actorView(
            userId: 'actor-2',
            displayName: 'Savinay Kumar',
            isFollowing: true,
          ),
        },
        unreadCount: 0,
        isLoading: false,
        hasMore: false,
      );

      await tester.pumpWidget(_alertsRouterHarness(state));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Message'));
      await tester.pumpAndSettle();

      expect(find.text('chat::actor-2'), findsOneWidget);
    },
  );

  testWidgets('quote avatar routes to actor profile, not target id', (
    tester,
  ) async {
    final state = NotificationsState(
      alerts: [
        _thread(
          id: 'quote-avatar-1',
          kind: notification
              .NotificationKind
              .NOTIFICATION_KIND_GIG_QUOTE_RECEIVED,
          state: notification.NotificationState.NOTIFICATION_STATE_INFO,
          actorId: 'worker-42',
          actorName: 'Riya Sharma',
          targetId: 'gig-abc',
          targetType:
              notification.NotificationTargetType.NOTIFICATION_TARGET_TYPE_GIG,
          gigId: 'gig-abc',
          quoteId: 'quote-avatar-1',
        ),
      ],
      quoteViews: {
        'quote-avatar-1': _quoteView(
          quoteId: 'quote-avatar-1',
          gigId: 'gig-abc',
          state: gigv1
              .QuoteNotificationViewState
              .QUOTE_NOTIFICATION_VIEW_STATE_PENDING,
          title: 'Quote alert',
          body: 'A quote was placed on your gig',
        ),
      },
      unreadCount: 0,
      isLoading: false,
      hasMore: false,
    );

    await tester.pumpWidget(_alertsRouterHarness(state));
    await tester.pumpAndSettle();

    await tester.tap(find.byType(CircleAvatar).first);
    await tester.pumpAndSettle();

    expect(find.text('profile:worker-42'), findsOneWidget);
  });

  testWidgets('social video notification hides actions and opens video', (
    tester,
  ) async {
    final state = NotificationsState(
      alerts: [
        _thread(
          id: 'social-video-1',
          kind: notification.NotificationKind.NOTIFICATION_KIND_SOCIAL_COMMENT,
          state: notification.NotificationState.NOTIFICATION_STATE_INFO,
          actorId: 'commenter-1',
          actorName: 'Aarav Singh',
          targetId: 'commenter-1',
          targetType:
              notification.NotificationTargetType.NOTIFICATION_TARGET_TYPE_USER,
          title: 'New comment',
          body: 'Great work on this video',
          videoId: 'video-123',
          metadata: const {
            'thumbnail_url':
                'https://media.dev.vihi.neosenth.com/videos/test/thumb.jpg',
          },
          primaryAction: _action(
            notification
                .NotificationActionType
                .NOTIFICATION_ACTION_TYPE_OPEN_PROFILE,
            'View profile',
          ),
          secondaryAction: _action(
            notification
                .NotificationActionType
                .NOTIFICATION_ACTION_TYPE_DISMISS,
            'Dismiss',
          ),
        ),
      ],
      actorViews: {
        'commenter-1': _actorView(
          userId: 'commenter-1',
          displayName: 'Aarav Singh',
          isFollowing: false,
        ),
      },
      contentViews: {
        'video-123': _contentView(
          contentId: 'video-123',
          thumbnailUrl:
              'https://media.dev.vihi.neosenth.com/videos/test/hydrated-thumb.jpg',
        ),
      },
      unreadCount: 0,
      isLoading: false,
      hasMore: false,
    );

    await tester.pumpWidget(_alertsRouterHarness(state));
    await tester.pumpAndSettle();

    expect(find.text('View profile'), findsNothing);
    expect(find.text('Dismiss'), findsNothing);

    await tester.tap(find.textContaining('Great work on this video'));
    await tester.pumpAndSettle();

    expect(find.text('video:video-123'), findsOneWidget);
  });

  testWidgets('social video notification avatar routes to actor profile', (
    tester,
  ) async {
    final state = NotificationsState(
      alerts: [
        _thread(
          id: 'social-avatar-1',
          kind: notification.NotificationKind.NOTIFICATION_KIND_SOCIAL_REPLY,
          state: notification.NotificationState.NOTIFICATION_STATE_INFO,
          actorId: 'actor-77',
          actorName: 'Neha Kapoor',
          targetId: 'content-owner-1',
          targetType:
              notification.NotificationTargetType.NOTIFICATION_TARGET_TYPE_USER,
          title: 'New reply',
          body: 'Thanks for sharing',
          videoId: 'video-777',
        ),
      ],
      actorViews: {
        'actor-77': _actorView(
          userId: 'actor-77',
          displayName: 'Neha Kapoor',
          isFollowing: false,
        ),
      },
      contentViews: {
        'video-777': _contentView(
          contentId: 'video-777',
          thumbnailUrl:
              'https://media.dev.vihi.neosenth.com/videos/test/reply-thumb.jpg',
        ),
      },
      unreadCount: 0,
      isLoading: false,
      hasMore: false,
    );

    await tester.pumpWidget(_alertsRouterHarness(state));
    await tester.pumpAndSettle();

    await tester.tap(find.byType(CircleAvatar).first);
    await tester.pumpAndSettle();

    expect(find.text('profile:actor-77'), findsOneWidget);
  });
}
