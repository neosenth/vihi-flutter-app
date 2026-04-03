import 'package:connectrpc/connect.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vihi_api/user/v1/user.pb.dart' as userv1;
import 'package:vihi_api/user/v1/user.connect.client.dart';

import '../../../../core/network/api_client.dart';

class PresenceResult<T> {
  const PresenceResult.success(this.data) : error = null, isSuccess = true;

  const PresenceResult.failure(this.error) : data = null, isSuccess = false;

  final T? data;
  final String? error;
  final bool isSuccess;
}

class PresenceRepository {
  PresenceRepository(this._transport);

  final Transport _transport;

  UserServiceClient get _client => UserServiceClient(_transport);

  Future<PresenceResult<userv1.ActivityStatusSettings>>
  getActivityStatusSettings() async {
    try {
      final response = await _client.getActivityStatusSettings(
        userv1.GetActivityStatusSettingsRequest(),
      );
      return PresenceResult.success(response.settings);
    } on ConnectException catch (e) {
      return PresenceResult.failure(e.message);
    } catch (e) {
      return PresenceResult.failure(e.toString());
    }
  }

  Future<PresenceResult<userv1.ActivityStatusSettings>>
  updateActivityStatusSettings({required bool showActivityStatus}) async {
    try {
      final response = await _client.updateActivityStatusSettings(
        userv1.UpdateActivityStatusSettingsRequest(
          settings: userv1.ActivityStatusSettings(
            showActivityStatus: showActivityStatus,
          ),
        ),
      );
      return PresenceResult.success(response.settings);
    } on ConnectException catch (e) {
      return PresenceResult.failure(e.message);
    } catch (e) {
      return PresenceResult.failure(e.toString());
    }
  }

  Stream<userv1.PresenceEvent> presenceStream(
    Stream<userv1.PresenceCommand> input, {
    AbortSignal? signal,
  }) {
    return _client.presenceStream(input, signal: signal);
  }
}

final presenceRepositoryProvider = Provider<PresenceRepository>((ref) {
  final transport = ref.watch(transportProvider);
  return PresenceRepository(transport);
});
