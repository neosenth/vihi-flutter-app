import 'package:connectrpc/connect.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vihi_api/notification/v1/notification.pb.dart' as notification;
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

  NotificationServiceClient get _client =>
      NotificationServiceClient(_transport);

  Future<NotificationResult<notification.ListNotificationsResponse>>
  listNotifications({
    int pageSize = 20,
    String cursor = '',
    bool unreadOnly = false,
    notification.NotificationKind? kindFilter,
  }) async {
    try {
      final req = notification.ListNotificationsRequest(
        pageSize: pageSize,
        cursor: cursor,
        unreadOnly: unreadOnly,
        kindFilter:
            kindFilter ??
            notification.NotificationKind.NOTIFICATION_KIND_UNSPECIFIED,
      );
      final res = await _client.listNotifications(req);
      return NotificationResult.success(res);
    } on ConnectException catch (e) {
      return NotificationResult.failure(e.message);
    } catch (e) {
      return NotificationResult.failure(e.toString());
    }
  }

  Future<NotificationResult<notification.MarkNotificationReadResponse>>
  markNotificationRead(String notificationId) async {
    try {
      final res = await _client.markNotificationRead(
        notification.MarkNotificationReadRequest(
          notificationId: notificationId,
        ),
      );
      return NotificationResult.success(res);
    } on ConnectException catch (e) {
      return NotificationResult.failure(e.message);
    } catch (e) {
      return NotificationResult.failure(e.toString());
    }
  }

  Future<NotificationResult<notification.MarkAllNotificationsReadResponse>>
  markAllNotificationsRead() async {
    try {
      final res = await _client.markAllNotificationsRead(
        notification.MarkAllNotificationsReadRequest(),
      );
      return NotificationResult.success(res);
    } on ConnectException catch (e) {
      return NotificationResult.failure(e.message);
    } catch (e) {
      return NotificationResult.failure(e.toString());
    }
  }

  Future<NotificationResult<notification.GetUnreadNotificationCountResponse>>
  getUnreadNotificationCount() async {
    try {
      final res = await _client.getUnreadNotificationCount(
        notification.GetUnreadNotificationCountRequest(),
      );
      return NotificationResult.success(res);
    } on ConnectException catch (e) {
      return NotificationResult.failure(e.message);
    } catch (e) {
      return NotificationResult.failure(e.toString());
    }
  }

  Stream<notification.StreamNotificationsResponse> notificationStream(
    Stream<notification.NotificationStreamCommand> input, {
    AbortSignal? signal,
  }) {
    return _client.notificationStream(input, signal: signal);
  }
}

final notificationRepositoryProvider = Provider<NotificationRepository>((ref) {
  final transport = ref.watch(transportProvider);
  return NotificationRepository(transport);
});
