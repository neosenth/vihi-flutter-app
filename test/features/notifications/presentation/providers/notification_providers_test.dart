import 'package:fixnum/fixnum.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vihi/features/notifications/presentation/providers/notification_providers.dart';
import 'package:vihi/features/notifications/presentation/providers/notification_realtime_provider.dart';
import 'package:vihi_api/notification/v1/notification.pb.dart' as notification;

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
}
