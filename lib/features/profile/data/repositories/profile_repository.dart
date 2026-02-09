import 'package:connectrpc/connect.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vihi_api/user/v1/user.pb.dart';
import 'package:vihi_api/user/v1/user.connect.client.dart';

import '../../../../core/network/api_client.dart';
import '../../domain/entities/viewer_profile_data.dart';

/// Result wrapper for profile operations
class ProfileResult<T> {
  final T? data;
  final String? error;
  final bool isSuccess;

  ProfileResult.success(this.data) : error = null, isSuccess = true;

  ProfileResult.failure(this.error) : data = null, isSuccess = false;
}

/// Repository for fetching user profile by ID (e.g. for profile viewer / deep links).
class ProfileRepository {
  final Transport _transport;

  ProfileRepository(this._transport);

  UserServiceClient get _userService => UserServiceClient(_transport);

  /// Fetches a user's public profile by ID.
  Future<ProfileResult<ViewerProfileData>> getUserProfile(String userId) async {
    if (userId.isEmpty) {
      return ProfileResult.failure('User ID is required');
    }
    try {
      final request = GetUserRequest(id: userId);
      final response = await _userService.getUser(request);
      final user = response.user;
      final displayName = [
        user.firstName,
        user.lastName,
      ].where((s) => s.isNotEmpty).join(' ').trim();
      final data = ViewerProfileData(
        userId: user.id,
        displayName: displayName.isEmpty ? user.username : displayName,
        bio: user.bio.isNotEmpty ? user.bio : null,
        avatarUrl: user.avatarUrl.isNotEmpty ? user.avatarUrl : null,
        followersCount: user.followerCount.toString(),
        postsCount:
            '0', // Not in PublicUser; can be wired from feed/video API later
        rating: '0',
        jobsDone: '0',
      );
      return ProfileResult.success(data);
    } on ConnectException catch (e) {
      return ProfileResult.failure(e.message);
    } catch (e) {
      return ProfileResult.failure(_extractErrorMessage(e));
    }
  }

  static String _extractErrorMessage(Object e) {
    final errorStr = e.toString();
    if (errorStr.contains('ConnectException')) {
      return 'Connection error. Please try again.';
    }
    return errorStr;
  }
}

/// Provider for ProfileRepository
final profileRepositoryProvider = Provider<ProfileRepository>((ref) {
  final transport = ref.watch(transportProvider);
  return ProfileRepository(transport);
});
