import 'package:connectrpc/connect.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vihi_api/common/v1/pagination.pb.dart' as common;
import 'package:vihi_api/notification/v1/notification.pb.dart' as notif;
import 'package:vihi_api/notification/v1/notification.connect.client.dart';

import '../../../../core/network/api_client.dart';

class NotificationResult<T> {
  final T? data;
  final String? error;
  final bool isSuccess;

  NotificationResult.success(this.data) : error = null, isSuccess = true;
  NotificationResult.failure(this.error) : data = null, isSuccess = false;
}

class NotificationRepository {
  NotificationRepository(this._transport);

  final Transport _transport;

  NotificationServiceClient get _client => NotificationServiceClient(_transport);

  Future<NotificationResult<notif.GetNotificationsResponse>> getNotifications({
    int page = 1,
    int pageSize = 20,
    bool unreadOnly = false,
    notif.NotificationType? typeFilter,
  }) async {
    try {
      final req = notif.GetNotificationsRequest(
        pagination: common.PaginationRequest(page: page, pageSize: pageSize),
        unreadOnly: unreadOnly,
        typeFilter:
            typeFilter ??
            notif.NotificationType.NOTIFICATION_TYPE_UNSPECIFIED,
      );
      final res = await _client.getNotifications(req);
      return NotificationResult.success(res);
    } on ConnectException catch (e) {
      return NotificationResult.failure(e.message);
    } catch (e) {
      return NotificationResult.failure(e.toString());
    }
  }

  Future<NotificationResult<notif.MarkAsReadResponse>> markAsRead(
    String notificationId,
  ) async {
    try {
      final res = await _client.markAsRead(
        notif.MarkAsReadRequest(notificationId: notificationId),
      );
      return NotificationResult.success(res);
    } on ConnectException catch (e) {
      return NotificationResult.failure(e.message);
    } catch (e) {
      return NotificationResult.failure(e.toString());
    }
  }

  Future<NotificationResult<notif.MarkAllAsReadResponse>> markAllAsRead() async {
    try {
      final res = await _client.markAllAsRead(notif.MarkAllAsReadRequest());
      return NotificationResult.success(res);
    } on ConnectException catch (e) {
      return NotificationResult.failure(e.message);
    } catch (e) {
      return NotificationResult.failure(e.toString());
    }
  }

  Future<NotificationResult<notif.GetUnreadCountResponse>> getUnreadCount() async {
    try {
      final res = await _client.getUnreadCount(notif.GetUnreadCountRequest());
      return NotificationResult.success(res);
    } on ConnectException catch (e) {
      return NotificationResult.failure(e.message);
    } catch (e) {
      return NotificationResult.failure(e.toString());
    }
  }

  Stream<notif.Notification> streamNotifications() {
    final req = notif.StreamNotificationsRequest();
    return _client.streamNotifications(req);
  }
}

final notificationRepositoryProvider = Provider<NotificationRepository>((ref) {
  final transport = ref.watch(transportProvider);
  return NotificationRepository(transport);
});
