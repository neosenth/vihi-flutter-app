import 'dart:async';

import 'package:connectrpc/connect.dart';
import 'package:fixnum/fixnum.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vihi_api/content/v1/content.pb.dart' as contentv1;
import 'package:vihi_api/gig/v1/gig.pb.dart' as gigv1;
import 'package:vihi/features/notifications/data/repositories/notification_hydration_repository.dart';
import 'package:vihi/features/notifications/data/repositories/notification_repository.dart';
import 'package:vihi/features/notifications/presentation/providers/notification_providers.dart';
import 'package:vihi/features/notifications/presentation/providers/notification_realtime_provider.dart';
import 'package:vihi/shared/providers/auth_state_provider.dart';
import 'package:vihi_api/notification/v1/notification.pb.dart' as notification;
import 'package:vihi_api/user/v1/user.pb.dart';

class _NoopTransport implements Transport {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _TestNotificationsNotifier extends NotificationsNotifier {
  _TestNotificationsNotifier(this.initialState);

  final NotificationsState initialState;
  int markAllCalls = 0;

  @override
  NotificationsState build() => initialState;

  @override
  Future<void> markAllAsRead() async {
    markAllCalls++;
    final updated = state.alerts
        .map((thread) {
          final next = notification.NotificationThread()
            ..mergeFromMessage(thread);
          next.isRead = true;
          return next;
        })
        .toList(growable: false);
    state = state.copyWith(alerts: updated, unreadCount: 0);
  }

  @override
  Future<void> markSeenOnView() async {
    if (state.unreadCount <= 0) return;
    await markAllAsRead();
  }
}

class _ExplodingNotificationsNotifier extends NotificationsNotifier {
  @override
  NotificationsState build() {
    throw StateError('notifications screen store should not be built');
  }
}

class _TestNotificationsRealtimeNotifier
    extends NotificationsRealtimeSessionNotifier {
  _TestNotificationsRealtimeNotifier(this.initialState);

  final NotificationsRealtimeState initialState;

  @override
  NotificationsRealtimeState build() => initialState;
}

class _FakeNotificationRepository extends NotificationRepository {
  _FakeNotificationRepository({
    required List<notification.ListNotificationsResponse> listResponses,
  }) : _listResponses = List<notification.ListNotificationsResponse>.from(
         listResponses,
       ),
       super(_NoopTransport());

  final List<notification.ListNotificationsResponse> _listResponses;
  int listCalls = 0;

  @override
  Future<NotificationResult<notification.ListNotificationsResponse>>
  listNotifications({
    int pageSize = 20,
    String cursor = '',
    bool unreadOnly = false,
    notification.NotificationKind? kindFilter,
  }) async {
    listCalls++;
    if (_listResponses.isEmpty) {
      return NotificationResult.failure('No queued list response');
    }
    return NotificationResult.success(_listResponses.removeAt(0));
  }
}

class _DelayedNotificationRepository extends NotificationRepository {
  _DelayedNotificationRepository({
    required List<notification.ListNotificationsResponse> immediateResponses,
    required this.delayedResponse,
  }) : _immediateResponses = List<notification.ListNotificationsResponse>.from(
         immediateResponses,
       ),
       super(_NoopTransport());

  final List<notification.ListNotificationsResponse> _immediateResponses;
  final Completer<notification.ListNotificationsResponse> delayedResponse;
  int listCalls = 0;

  @override
  Future<NotificationResult<notification.ListNotificationsResponse>>
  listNotifications({
    int pageSize = 20,
    String cursor = '',
    bool unreadOnly = false,
    notification.NotificationKind? kindFilter,
  }) async {
    listCalls++;
    if (_immediateResponses.isNotEmpty) {
      return NotificationResult.success(_immediateResponses.removeAt(0));
    }
    return NotificationResult.success(await delayedResponse.future);
  }
}

class _FakeNotificationHydrationRepository
    extends NotificationHydrationRepository {
  _FakeNotificationHydrationRepository({
    this.quoteViews = const <gigv1.QuoteNotificationView>[],
    this.actorViews = const <NotificationActorView>[],
    this.contentViews = const <contentv1.NotificationContentView>[],
  }) : super(_NoopTransport());

  final List<gigv1.QuoteNotificationView> quoteViews;
  final List<NotificationActorView> actorViews;
  final List<contentv1.NotificationContentView> contentViews;
  final List<List<String>> actorRequests = <List<String>>[];
  final List<List<String>> quoteRequests = <List<String>>[];
  final List<List<String>> contentRequests = <List<String>>[];

  @override
  Future<NotificationHydrationResult<List<gigv1.QuoteNotificationView>>>
  batchGetQuoteNotificationViews(Iterable<String> quoteIds) async {
    quoteRequests.add(
      quoteIds
          .map((id) => id.trim())
          .where((id) => id.isNotEmpty)
          .toList(growable: false),
    );
    return NotificationHydrationResult.success(quoteViews);
  }

  @override
  Future<NotificationHydrationResult<List<NotificationActorView>>>
  batchGetNotificationActorViews(Iterable<String> userIds) async {
    actorRequests.add(
      userIds
          .map((id) => id.trim())
          .where((id) => id.isNotEmpty)
          .toList(growable: false),
    );
    return NotificationHydrationResult.success(actorViews);
  }

  @override
  Future<NotificationHydrationResult<List<contentv1.NotificationContentView>>>
  batchGetNotificationContentViews(Iterable<String> contentIds) async {
    contentRequests.add(
      contentIds
          .map((id) => id.trim())
          .where((id) => id.isNotEmpty)
          .toList(growable: false),
    );
    return NotificationHydrationResult.success(contentViews);
  }
}

class _StaticAuthNotifier extends AuthStateNotifier {
  _StaticAuthNotifier(this._state);

  final AuthState _state;

  @override
  Future<AuthState> build() async => _state;
}

notification.NotificationThread _thread({
  required String id,
  required int createdAt,
  required String actorId,
}) {
  return notification.NotificationThread(
    id: id,
    kind: notification.NotificationKind.NOTIFICATION_KIND_FOLLOW_RECEIVED,
    state: notification.NotificationState.NOTIFICATION_STATE_INFO,
    isRead: false,
    createdAt: Int64(createdAt),
    updatedAt: Int64(createdAt),
    presentation: notification.NotificationPresentation(
      messageKey: 'follow_received',
      actorPreviews: [
        notification.NotificationActor(
          userId: actorId,
          username: actorId,
          displayName: actorId,
        ),
      ],
      groupedCount: 1,
      lastActivityAt: Int64(createdAt),
    ),
    navigationTarget: notification.AlertNavigationTarget(
      routeType:
          notification.AlertRouteTargetType.ALERT_ROUTE_TARGET_TYPE_PROFILE,
      userId: 'viewer-1',
    ),
  );
}

Future<void> _pumpAsync([int turns = 6]) async {
  for (var i = 0; i < turns; i++) {
    await Future<void>.delayed(Duration.zero);
  }
}

void main() {
  test('markSeenOnView clears unread count via markAllAsRead', () async {
    final notifier = _TestNotificationsNotifier(
      NotificationsState(
        alerts: [
          notification.NotificationThread(
            id: 'alert-1',
            kind: notification.NotificationKind.NOTIFICATION_KIND_SOCIAL_LIKE,
            state: notification.NotificationState.NOTIFICATION_STATE_INFO,
            presentation: notification.NotificationPresentation(
              messageKey: 'social_like',
              actorPreviews: [
                notification.NotificationActor(
                  userId: 'u-1',
                  displayName: 'Ava',
                ),
              ],
              groupedCount: 1,
              lastActivityAt: Int64(1730000001),
            ),
            navigationTarget: notification.AlertNavigationTarget(
              routeType: notification
                  .AlertRouteTargetType
                  .ALERT_ROUTE_TARGET_TYPE_PROFILE,
              userId: 'u-2',
            ),
            isRead: false,
            createdAt: Int64(1730000000),
            updatedAt: Int64(1730000001),
          ),
        ],
        unreadCount: 1,
        isLoading: false,
        hasMore: false,
      ),
    );

    final container = ProviderContainer(
      overrides: [notificationsNotifierProvider.overrideWith(() => notifier)],
    );
    addTearDown(container.dispose);

    await container
        .read(notificationsNotifierProvider.notifier)
        .markSeenOnView();

    final state = container.read(notificationsNotifierProvider);
    expect(notifier.markAllCalls, 1);
    expect(state.unreadCount, 0);
    expect(state.alerts.every((thread) => thread.isRead), isTrue);
  });

  test(
    'social notifications do not request quote hydration from bogus target ids',
    () async {
      final thread = notification.NotificationThread(
        id: 'like-1',
        kind: notification.NotificationKind.NOTIFICATION_KIND_SOCIAL_LIKE,
        state: notification.NotificationState.NOTIFICATION_STATE_INFO,
        isRead: false,
        createdAt: Int64(1730000000),
        updatedAt: Int64(1730000001),
        presentation: notification.NotificationPresentation(
          messageKey: 'social_like',
          actorPreviews: [
            notification.NotificationActor(
              userId: 'actor-1',
              username: 'codesark',
              displayName: 'CodeSark',
            ),
          ],
          groupedCount: 1,
          lastActivityAt: Int64(1730000001),
        ),
        navigationTarget: notification.AlertNavigationTarget(
          routeType:
              notification.AlertRouteTargetType.ALERT_ROUTE_TARGET_TYPE_VIDEO,
          userId: 'actor-1',
          contentId: 'content-1',
          quoteId: 'not-a-quote',
        ),
      );

      final repo = _FakeNotificationRepository(
        listResponses: [
          notification.ListNotificationsResponse(
            notifications: [thread],
            unreadCount: 1,
          ),
        ],
      );
      final hydrationRepo = _FakeNotificationHydrationRepository();
      final container = ProviderContainer(
        overrides: [
          notificationRepositoryProvider.overrideWithValue(repo),
          notificationHydrationRepositoryProvider.overrideWithValue(
            hydrationRepo,
          ),
          notificationsRealtimeSessionProvider.overrideWith(
            () => _TestNotificationsRealtimeNotifier(
              const NotificationsRealtimeState(
                streamConnected: true,
                unreadCount: 1,
              ),
            ),
          ),
          authStateProvider.overrideWith(
            () => _StaticAuthNotifier(
              AuthState(
                status: AuthStatus.authenticated,
                user: User(id: 'viewer-1'),
              ),
            ),
          ),
        ],
      );
      addTearDown(container.dispose);

      container.read(notificationsNotifierProvider);
      await _pumpAsync(10);

      expect(hydrationRepo.quoteRequests, everyElement(isEmpty));
      expect(
        hydrationRepo.contentRequests,
        contains(equals(<String>['content-1'])),
      );
    },
  );

  test(
    'quote notifications request content hydration when quote media is missing',
    () async {
      final thread = notification.NotificationThread(
        id: 'quote-1',
        kind:
            notification.NotificationKind.NOTIFICATION_KIND_GIG_QUOTE_RECEIVED,
        state: notification.NotificationState.NOTIFICATION_STATE_INFO,
        isRead: false,
        createdAt: Int64(1730000000),
        updatedAt: Int64(1730000001),
        presentation: notification.NotificationPresentation(
          messageKey: 'quote_received',
          actorPreviews: [
            notification.NotificationActor(
              userId: 'worker-1',
              username: 'savinay',
              displayName: 'Savinay',
            ),
          ],
          groupedCount: 1,
          lastActivityAt: Int64(1730000001),
        ),
        navigationTarget: notification.AlertNavigationTarget(
          routeType: notification
              .AlertRouteTargetType
              .ALERT_ROUTE_TARGET_TYPE_QUOTE_DETAIL,
          userId: 'worker-1',
          gigId: 'gig-1',
          quoteId: 'quote-1',
        ),
        quoteCard: notification.AlertQuoteCard(
          quoteId: 'quote-1',
          gigId: 'gig-1',
          price: Int64(10000),
          currency: 'INR',
          canOpenQuoteDetail: true,
        ),
      );

      final repo = _FakeNotificationRepository(
        listResponses: [
          notification.ListNotificationsResponse(
            notifications: [thread],
            unreadCount: 1,
          ),
        ],
      );
      final hydrationRepo = _FakeNotificationHydrationRepository(
        quoteViews: [
          gigv1.QuoteNotificationView(
            quoteId: 'quote-1',
            gigId: 'gig-1',
            viewerId: 'viewer-1',
            state: gigv1
                .QuoteNotificationViewState
                .QUOTE_NOTIFICATION_VIEW_STATE_PENDING,
            price: Int64(10000),
            currency: 'INR',
            contentId: 'content-quote-1',
            canOpenQuoteDetail: true,
          ),
        ],
        contentViews: const <contentv1.NotificationContentView>[],
      );
      final container = ProviderContainer(
        overrides: [
          notificationRepositoryProvider.overrideWithValue(repo),
          notificationHydrationRepositoryProvider.overrideWithValue(
            hydrationRepo,
          ),
          notificationsRealtimeSessionProvider.overrideWith(
            () => _TestNotificationsRealtimeNotifier(
              const NotificationsRealtimeState(
                streamConnected: true,
                unreadCount: 1,
              ),
            ),
          ),
          authStateProvider.overrideWith(
            () => _StaticAuthNotifier(
              AuthState(
                status: AuthStatus.authenticated,
                user: User(id: 'viewer-1'),
              ),
            ),
          ),
        ],
      );
      addTearDown(container.dispose);

      container.read(notificationsNotifierProvider);
      await _pumpAsync(12);

      expect(
        hydrationRepo.quoteRequests,
        contains(equals(<String>['quote-1'])),
      );
      expect(
        hydrationRepo.contentRequests,
        contains(equals(<String>['content-quote-1'])),
      );
    },
  );

  test('replaceThreadLocally keeps distinct immutable notifications by id', () {
    final initialState = NotificationsState(
      alerts: [
        notification.NotificationThread(
          id: 'comment-1',
          kind: notification.NotificationKind.NOTIFICATION_KIND_SOCIAL_COMMENT,
          state: notification.NotificationState.NOTIFICATION_STATE_INFO,
          presentation: notification.NotificationPresentation(
            messageKey: 'social_comment',
            groupedCount: 1,
            lastActivityAt: Int64(1730000001),
          ),
          createdAt: Int64(1730000000),
          updatedAt: Int64(1730000001),
        ),
      ],
      isLoading: false,
      hasMore: false,
    );
    final notifier = _TestNotificationsNotifier(initialState);
    final container = ProviderContainer(
      overrides: [notificationsNotifierProvider.overrideWith(() => notifier)],
    );
    addTearDown(container.dispose);

    container
        .read(notificationsNotifierProvider.notifier)
        .replaceThreadLocally(
          notification.NotificationThread(
            id: 'like-1',
            kind: notification.NotificationKind.NOTIFICATION_KIND_SOCIAL_LIKE,
            state: notification.NotificationState.NOTIFICATION_STATE_INFO,
            presentation: notification.NotificationPresentation(
              messageKey: 'social_like',
              groupedCount: 1,
              lastActivityAt: Int64(1730000002),
            ),
            createdAt: Int64(1730000002),
            updatedAt: Int64(1730000002),
          ),
        );

    expect(
      container
          .read(notificationsNotifierProvider)
          .alerts
          .map((item) => item.id),
      ['like-1', 'comment-1'],
    );
  });

  test('bootstrap hydrates missing social actor identity', () async {
    final repo = _FakeNotificationRepository(
      listResponses: [
        notification.ListNotificationsResponse(
          notifications: [
            notification.NotificationThread(
              id: 'like-1',
              kind: notification.NotificationKind.NOTIFICATION_KIND_SOCIAL_LIKE,
              state: notification.NotificationState.NOTIFICATION_STATE_INFO,
              presentation: notification.NotificationPresentation(
                messageKey: 'social_like',
                actorPreviews: [
                  notification.NotificationActor(userId: 'actor-1'),
                ],
                groupedCount: 1,
                lastActivityAt: Int64(1730000000),
              ),
              navigationTarget: notification.AlertNavigationTarget(
                routeType: notification
                    .AlertRouteTargetType
                    .ALERT_ROUTE_TARGET_TYPE_VIDEO,
                contentId: 'video-1',
              ),
              createdAt: Int64(1730000000),
              updatedAt: Int64(1730000000),
            ),
          ],
          unreadCount: 1,
        ),
      ],
    );
    final hydrationRepo = _FakeNotificationHydrationRepository(
      actorViews: [
        NotificationActorView(
          userId: 'actor-1',
          displayName: 'Anuj Upadhyay',
          avatarUrl: 'https://cdn.example.com/anuj.png',
        ),
      ],
    );

    final container = ProviderContainer(
      overrides: [
        authStateProvider.overrideWith(
          () => _StaticAuthNotifier(
            AuthState(
              status: AuthStatus.authenticated,
              user: User(id: 'viewer-1', username: 'viewer'),
            ),
          ),
        ),
        notificationsRealtimeSessionProvider.overrideWith(
          () => _TestNotificationsRealtimeNotifier(
            const NotificationsRealtimeState(),
          ),
        ),
        notificationRepositoryProvider.overrideWithValue(repo),
        notificationHydrationRepositoryProvider.overrideWithValue(
          hydrationRepo,
        ),
      ],
    );
    addTearDown(container.dispose);

    final subscription = container.listen<NotificationsState>(
      notificationsNotifierProvider,
      (previous, next) {},
      fireImmediately: true,
    );
    addTearDown(subscription.close);

    await _pumpAsync();

    final state = subscription.read();
    expect(repo.listCalls, 1);
    expect(hydrationRepo.actorRequests, [
      ['actor-1'],
    ]);
    expect(state.actorViews['actor-1']?.displayName, 'Anuj Upadhyay');
    expect(state.alerts.single.id, 'like-1');
  });

  test(
    'bootstrap includes identity verification system alerts in All',
    () async {
      final repo = _FakeNotificationRepository(
        listResponses: [
          notification.ListNotificationsResponse(
            notifications: [
              notification.NotificationThread(
                id: 'identity-1',
                kind: notification.NotificationKind.NOTIFICATION_KIND_SYSTEM,
                state: notification.NotificationState.NOTIFICATION_STATE_INFO,
                presentation: notification.NotificationPresentation(
                  messageKey: 'identity_verification',
                  headline: 'Congratulations, your selfie is verified',
                  snippet: 'You can now quote on gigs safely.',
                  groupedCount: 1,
                  lastActivityAt: Int64(1730000000),
                ),
                createdAt: Int64(1730000000),
                updatedAt: Int64(1730000000),
              ),
            ],
            unreadCount: 1,
          ),
        ],
      );

      final container = ProviderContainer(
        overrides: [
          authStateProvider.overrideWith(
            () => _StaticAuthNotifier(
              AuthState(
                status: AuthStatus.authenticated,
                user: User(id: 'viewer-1', username: 'viewer'),
              ),
            ),
          ),
          notificationsRealtimeSessionProvider.overrideWith(
            () => _TestNotificationsRealtimeNotifier(
              const NotificationsRealtimeState(),
            ),
          ),
          notificationRepositoryProvider.overrideWithValue(repo),
          notificationHydrationRepositoryProvider.overrideWithValue(
            _FakeNotificationHydrationRepository(),
          ),
        ],
      );
      addTearDown(container.dispose);

      final subscription = container.listen<NotificationsState>(
        notificationsNotifierProvider,
        (previous, next) {},
        fireImmediately: true,
      );
      addTearDown(subscription.close);

      await _pumpAsync();

      final state = subscription.read();
      expect(repo.listCalls, 1);
      expect(state.alerts.single.id, 'identity-1');
      expect(
        state.alerts.single.presentation.messageKey,
        'identity_verification',
      );
    },
  );

  test(
    'bootstrap refreshes follow actor relationship from hydration',
    () async {
      final repo = _FakeNotificationRepository(
        listResponses: [
          notification.ListNotificationsResponse(
            notifications: [
              notification.NotificationThread(
                id: 'follow-1',
                kind: notification
                    .NotificationKind
                    .NOTIFICATION_KIND_FOLLOW_RECEIVED,
                state: notification.NotificationState.NOTIFICATION_STATE_INFO,
                presentation: notification.NotificationPresentation(
                  messageKey: 'follow_received',
                  actorPreviews: [
                    notification.NotificationActor(
                      userId: 'actor-1',
                      username: 'maya.chen',
                      displayName: 'Maya Chen',
                      avatarUrl: 'https://cdn.example.com/maya.png',
                    ),
                  ],
                  groupedCount: 1,
                  lastActivityAt: Int64(1730000000),
                ),
                navigationTarget: notification.AlertNavigationTarget(
                  routeType: notification
                      .AlertRouteTargetType
                      .ALERT_ROUTE_TARGET_TYPE_PROFILE,
                  userId: 'actor-1',
                ),
                createdAt: Int64(1730000000),
                updatedAt: Int64(1730000000),
              ),
            ],
            unreadCount: 1,
          ),
        ],
      );
      final hydrationRepo = _FakeNotificationHydrationRepository(
        actorViews: [
          NotificationActorView(
            userId: 'actor-1',
            displayName: 'Maya Chen',
            avatarUrl: 'https://cdn.example.com/maya.png',
            isFollowing: true,
          ),
        ],
      );

      final container = ProviderContainer(
        overrides: [
          authStateProvider.overrideWith(
            () => _StaticAuthNotifier(
              AuthState(
                status: AuthStatus.authenticated,
                user: User(id: 'viewer-1', username: 'viewer'),
              ),
            ),
          ),
          notificationsRealtimeSessionProvider.overrideWith(
            () => _TestNotificationsRealtimeNotifier(
              const NotificationsRealtimeState(),
            ),
          ),
          notificationRepositoryProvider.overrideWithValue(repo),
          notificationHydrationRepositoryProvider.overrideWithValue(
            hydrationRepo,
          ),
        ],
      );
      addTearDown(container.dispose);

      final subscription = container.listen<NotificationsState>(
        notificationsNotifierProvider,
        (previous, next) {},
        fireImmediately: true,
      );
      addTearDown(subscription.close);

      await _pumpAsync();

      final state = subscription.read();
      expect(hydrationRepo.actorRequests, [
        ['actor-1'],
      ]);
      expect(state.actorViews['actor-1']?.isFollowing, isTrue);
    },
  );

  test('notificationsUnreadCountProvider reads realtime session only', () {
    final container = ProviderContainer(
      overrides: [
        notificationsRealtimeSessionProvider.overrideWith(
          () => _TestNotificationsRealtimeNotifier(
            const NotificationsRealtimeState(unreadCount: 7),
          ),
        ),
        notificationsNotifierProvider.overrideWith(
          _ExplodingNotificationsNotifier.new,
        ),
      ],
    );
    addTearDown(container.dispose);

    expect(container.read(notificationsUnreadCountProvider), 7);
  });

  test(
    'refresh replaces the first page instead of merging stale alerts',
    () async {
      final repository = _FakeNotificationRepository(
        listResponses: [
          notification.ListNotificationsResponse(
            notifications: [
              _thread(id: 'stale-1', createdAt: 100, actorId: 'actor-1'),
              _thread(id: 'keep-1', createdAt: 200, actorId: 'actor-2'),
            ],
            unreadCount: 2,
          ),
          notification.ListNotificationsResponse(
            notifications: [
              _thread(id: 'fresh-1', createdAt: 300, actorId: 'actor-3'),
            ],
            unreadCount: 1,
          ),
        ],
      );
      final hydrationRepository = _FakeNotificationHydrationRepository();
      final container = ProviderContainer(
        overrides: [
          authStateProvider.overrideWith(
            () => _StaticAuthNotifier(
              AuthState(
                status: AuthStatus.authenticated,
                user: User(id: 'viewer-1', username: 'viewer'),
              ),
            ),
          ),
          notificationRepositoryProvider.overrideWith((ref) => repository),
          notificationHydrationRepositoryProvider.overrideWith(
            (ref) => hydrationRepository,
          ),
          notificationsRealtimeSessionProvider.overrideWith(
            () => _TestNotificationsRealtimeNotifier(
              const NotificationsRealtimeState(unreadCount: 0),
            ),
          ),
        ],
      );
      addTearDown(container.dispose);

      final sub = container.listen(notificationsNotifierProvider, (_, _) {});
      addTearDown(sub.close);

      await _pumpAsync();
      expect(repository.listCalls, 1);
      expect(
        container
            .read(notificationsNotifierProvider)
            .alerts
            .map((item) => item.id),
        ['keep-1', 'stale-1'],
      );

      await container.read(notificationsNotifierProvider.notifier).refresh();

      expect(repository.listCalls, 2);
      expect(
        container
            .read(notificationsNotifierProvider)
            .alerts
            .map((item) => item.id),
        ['fresh-1'],
      );
      expect(container.read(notificationsNotifierProvider).unreadCount, 1);
    },
  );

  test(
    'filter switch keeps hydrated quote and content data while refresh is pending',
    () async {
      final quoteThread = notification.NotificationThread(
        id: 'quote-alert-1',
        kind:
            notification.NotificationKind.NOTIFICATION_KIND_GIG_QUOTE_RECEIVED,
        state: notification.NotificationState.NOTIFICATION_STATE_INFO,
        isRead: false,
        createdAt: Int64(1730000000),
        updatedAt: Int64(1730000001),
        presentation: notification.NotificationPresentation(
          messageKey: 'quote_received',
          actorPreviews: [
            notification.NotificationActor(
              userId: 'worker-1',
              username: 'anuj',
              displayName: 'Anuj',
            ),
          ],
          groupedCount: 1,
          lastActivityAt: Int64(1730000001),
        ),
        navigationTarget: notification.AlertNavigationTarget(
          routeType: notification
              .AlertRouteTargetType
              .ALERT_ROUTE_TARGET_TYPE_QUOTE_DETAIL,
          userId: 'worker-1',
          gigId: 'gig-1',
          quoteId: 'quote-1',
        ),
        quoteCard: notification.AlertQuoteCard(
          quoteId: 'quote-1',
          gigId: 'gig-1',
          canOpenQuoteDetail: true,
        ),
      );
      final delayedResponse =
          Completer<notification.ListNotificationsResponse>();
      final repository = _DelayedNotificationRepository(
        immediateResponses: [
          notification.ListNotificationsResponse(
            notifications: [quoteThread],
            unreadCount: 1,
          ),
        ],
        delayedResponse: delayedResponse,
      );
      final hydrationRepository = _FakeNotificationHydrationRepository(
        quoteViews: [
          gigv1.QuoteNotificationView(
            quoteId: 'quote-1',
            gigId: 'gig-1',
            viewerId: 'viewer-1',
            state: gigv1
                .QuoteNotificationViewState
                .QUOTE_NOTIFICATION_VIEW_STATE_PENDING,
            price: Int64(10000),
            currency: 'INR',
            contentId: 'content-1',
            canOpenQuoteDetail: true,
          ),
        ],
        contentViews: [
          contentv1.NotificationContentView(
            contentId: 'content-1',
            thumbnailUrl: 'https://cdn.example.com/thumb.jpg',
          ),
        ],
      );
      final container = ProviderContainer(
        overrides: [
          authStateProvider.overrideWith(
            () => _StaticAuthNotifier(
              AuthState(
                status: AuthStatus.authenticated,
                user: User(id: 'viewer-1', username: 'viewer'),
              ),
            ),
          ),
          notificationRepositoryProvider.overrideWith((ref) => repository),
          notificationHydrationRepositoryProvider.overrideWith(
            (ref) => hydrationRepository,
          ),
          notificationsRealtimeSessionProvider.overrideWith(
            () => _TestNotificationsRealtimeNotifier(
              const NotificationsRealtimeState(unreadCount: 0),
            ),
          ),
        ],
      );
      addTearDown(container.dispose);

      container.listen(notificationsNotifierProvider, (_, _) {});
      container.read(notificationsNotifierProvider);
      await _pumpAsync(12);

      expect(
        container.read(notificationsNotifierProvider).quoteViews['quote-1'],
        isNotNull,
      );
      expect(
        container.read(notificationsNotifierProvider).contentViews['content-1'],
        isNotNull,
      );

      final filterFuture = container
          .read(notificationsNotifierProvider.notifier)
          .setFilter(NotificationsFilter.quotes);
      await Future<void>.delayed(Duration.zero);

      final interim = container.read(notificationsNotifierProvider);
      expect(interim.filter, NotificationsFilter.quotes);
      expect(interim.alerts.map((item) => item.id), ['quote-alert-1']);
      expect(interim.quoteViews['quote-1']?.price.toInt(), 10000);
      expect(
        interim.contentViews['content-1']?.thumbnailUrl,
        'https://cdn.example.com/thumb.jpg',
      );

      delayedResponse.complete(
        notification.ListNotificationsResponse(
          notifications: [quoteThread],
          unreadCount: 1,
        ),
      );
      await filterFuture;
    },
  );
}
