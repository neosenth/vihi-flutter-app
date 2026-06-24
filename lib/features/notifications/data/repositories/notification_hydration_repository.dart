import 'package:connectrpc/connect.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vihi_api/content/v1/content.connect.client.dart';
import 'package:vihi_api/content/v1/content.pb.dart' as contentv1;
import 'package:vihi_api/user/v1/user.connect.client.dart';
import 'package:vihi_api/user/v1/user.pb.dart' as userv1;

import '../../../../core/network/api_client.dart';

class NotificationHydrationResult<T> {
  final T? data;
  final String? error;
  final bool isSuccess;

  NotificationHydrationResult.success(this.data)
    : error = null,
      isSuccess = true;

  NotificationHydrationResult.failure(this.error)
    : data = null,
      isSuccess = false;
}

class NotificationHydrationRepository {
  NotificationHydrationRepository(this._transport);

  final Transport _transport;

  ContentServiceClient get _contentClient => ContentServiceClient(_transport);
  UserServiceClient get _userClient => UserServiceClient(_transport);

  Future<NotificationHydrationResult<List<userv1.NotificationActorView>>>
  batchGetNotificationActorViews(Iterable<String> userIds) async {
    final ids = userIds
        .map((id) => id.trim())
        .where((id) => id.isNotEmpty)
        .toSet()
        .toList(growable: false);
    if (ids.isEmpty) {
      return NotificationHydrationResult.success(const []);
    }
    try {
      final response = await _userClient.batchGetNotificationActorViews(
        userv1.BatchGetNotificationActorViewsRequest(userIds: ids),
      );
      return NotificationHydrationResult.success(response.views);
    } on ConnectException catch (e) {
      return NotificationHydrationResult.failure(e.message);
    } catch (e) {
      return NotificationHydrationResult.failure(e.toString());
    }
  }

  Future<NotificationHydrationResult<List<contentv1.NotificationContentView>>>
  batchGetNotificationContentViews(Iterable<String> contentIds) async {
    final ids = contentIds
        .map((id) => id.trim())
        .where((id) => id.isNotEmpty)
        .toSet()
        .toList(growable: false);
    if (ids.isEmpty) {
      return NotificationHydrationResult.success(const []);
    }
    try {
      final response = await _contentClient.batchGetNotificationContentViews(
        contentv1.BatchGetNotificationContentViewsRequest(contentIds: ids),
      );
      return NotificationHydrationResult.success(response.items);
    } on ConnectException catch (e) {
      return NotificationHydrationResult.failure(e.message);
    } catch (e) {
      return NotificationHydrationResult.failure(e.toString());
    }
  }
}

final notificationHydrationRepositoryProvider =
    Provider<NotificationHydrationRepository>((ref) {
      final transport = ref.watch(transportProvider);
      return NotificationHydrationRepository(transport);
    });
