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

class _FakeNotificationHydrationRepository
    extends NotificationHydrationRepository {
  _FakeNotificationHydrationRepository({
    this.actorViews = const <NotificationActorView>[],
  }) : super(_NoopTransport());

  final List<NotificationActorView> actorViews;
  final List<List<String>> actorRequests = <List<String>>[];

  @override
  Future<NotificationHydrationResult<List<gigv1.QuoteNotificationView>>>
  batchGetQuoteNotificationViews(Iterable<String> quoteIds) async {
    return NotificationHydrationResult.success(
      const <gigv1.QuoteNotificationView>[],
    );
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
    return NotificationHydrationResult.success(
      const <contentv1.NotificationContentView>[],
    );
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
    sourceEventId: 'event-$id',
    kind: notification.NotificationKind.NOTIFICATION_KIND_FOLLOW_RECEIVED,
    state: notification.NotificationState.NOTIFICATION_STATE_INFO,
    actor: notification.NotificationActor(
      userId: actorId,
      username: actorId,
      displayName: actorId,
    ),
    target: notification.NotificationTarget(
      type: notification.NotificationTargetType.NOTIFICATION_TARGET_TYPE_USER,
      id: 'viewer-1',
    ),
    createdAt: Int64(createdAt),
    updatedAt: Int64(createdAt),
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
            actor: notification.NotificationActor(
              userId: 'u-1',
              displayName: 'Ava',
            ),
            target: notification.NotificationTarget(
              type: notification
                  .NotificationTargetType
                  .NOTIFICATION_TARGET_TYPE_USER,
              id: 'u-2',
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

  test('replaceThreadLocally keeps distinct immutable notifications by id', () {
    final initialState = NotificationsState(
      alerts: [
        notification.NotificationThread(
          id: 'comment-1',
          sourceEventId: 'event-comment-1',
          kind: notification.NotificationKind.NOTIFICATION_KIND_SOCIAL_COMMENT,
          state: notification.NotificationState.NOTIFICATION_STATE_INFO,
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
            sourceEventId: 'event-like-1',
            kind: notification.NotificationKind.NOTIFICATION_KIND_SOCIAL_LIKE,
            state: notification.NotificationState.NOTIFICATION_STATE_INFO,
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
              sourceEventId: 'event-like-1',
              kind: notification.NotificationKind.NOTIFICATION_KIND_SOCIAL_LIKE,
              state: notification.NotificationState.NOTIFICATION_STATE_INFO,
              actor: notification.NotificationActor(userId: 'actor-1'),
              target: notification.NotificationTarget(
                type: notification
                    .NotificationTargetType
                    .NOTIFICATION_TARGET_TYPE_VIDEO,
                id: 'video-1',
              ),
              createdAt: Int64(1730000000),
              updatedAt: Int64(1730000000),
              presentation: notification.NotificationPresentation(
                messageKey: 'social_like',
                groupedCount: 1,
                lastActivityAt: Int64(1730000000),
              ),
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
}
