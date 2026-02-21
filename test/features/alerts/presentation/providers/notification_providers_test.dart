import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vihi/features/alerts/data/repositories/notification_repository.dart';
import 'package:vihi/features/alerts/presentation/providers/notification_providers.dart';
import 'package:vihi_api/common/v1/pagination.pb.dart' as common;
import 'package:vihi_api/notification/v1/notification.pb.dart' as notif;

class _FakeNotificationRepository implements NotificationRepository {
  int markAllCalls = 0;
  NotificationResult<notif.MarkAllAsReadResponse> markAllResult =
      NotificationResult.success(notif.MarkAllAsReadResponse());

  @override
  Future<NotificationResult<notif.GetNotificationsResponse>> getNotifications({
    int page = 1,
    int pageSize = 20,
    bool unreadOnly = false,
    notif.NotificationType? typeFilter,
  }) async {
    return NotificationResult.success(
      notif.GetNotificationsResponse(
        notifications: const [],
        pagination: common.PaginationResponse(hasNext: false),
        unreadCount: 0,
      ),
    );
  }

  @override
  Future<NotificationResult<notif.GetUnreadCountResponse>>
  getUnreadCount() async {
    return NotificationResult.success(notif.GetUnreadCountResponse(count: 0));
  }

  @override
  Future<NotificationResult<notif.MarkAllAsReadResponse>>
  markAllAsRead() async {
    markAllCalls++;
    return markAllResult;
  }

  @override
  Future<NotificationResult<notif.MarkAsReadResponse>> markAsRead(
    String notificationId,
  ) async {
    return NotificationResult.success(notif.MarkAsReadResponse(success: true));
  }

  @override
  Stream<notif.Notification> streamNotifications() => const Stream.empty();
}

class _TestAlertsNotifier extends AlertsNotifier {
  _TestAlertsNotifier(this.initialState);

  final AlertsState initialState;

  @override
  AlertsState build() => initialState;
}

void main() {
  test('markSeenOnView clears unread count via markAllAsRead', () async {
    final fakeRepo = _FakeNotificationRepository();
    final unread = notif.Notification()
      ..id = 'n-1'
      ..isRead = false;
    final container = ProviderContainer(
      overrides: [
        notificationRepositoryProvider.overrideWithValue(fakeRepo),
        alertsNotifierProvider.overrideWith(
          () => _TestAlertsNotifier(
            AlertsState(
              notifications: [unread],
              unreadCount: 1,
              isLoading: false,
              hasMore: false,
            ),
          ),
        ),
      ],
    );
    addTearDown(container.dispose);

    await container.read(alertsNotifierProvider.notifier).markSeenOnView();
    final state = container.read(alertsNotifierProvider);

    expect(fakeRepo.markAllCalls, 1);
    expect(state.unreadCount, 0);
    expect(state.notifications.every((n) => n.isRead), isTrue);
  });
}
