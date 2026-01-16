import 'package:connectrpc/connect.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vihi_api/user/v1/user.pb.dart';
import 'package:vihi_api/user/v1/user.connect.client.dart';

import '../../../../core/network/api_client.dart';
import '../../../../core/storage/auth_storage.dart';

/// Result wrapper for onboarding operations
class OnboardingResult<T> {
  final T? data;
  final String? error;
  final bool isSuccess;

  OnboardingResult.success(this.data)
      : error = null,
        isSuccess = true;

  OnboardingResult.failure(this.error)
      : data = null,
        isSuccess = false;
}

/// Onboarding repository for handling user profile updates
class OnboardingRepository {
  final Transport _transport;
  final AuthStorage _storage;

  OnboardingRepository(this._transport, this._storage);

  /// Create a new UserServiceClient for API calls
  UserServiceClient get _userService => UserServiceClient(_transport);

  /// Update user profile
  Future<OnboardingResult<UpdateUserResponse>> updateProfile({
    String? firstName,
    String? lastName,
    String? dateOfBirth,
    String? username,
    String? avatarUrl,
    String? bio,
    Gender? gender,
    String? country,
  }) async {
    try {
      final userId = await _storage.getUserId();
      if (userId == null) {
        return OnboardingResult.failure('User not logged in');
      }

      final request = UpdateUserRequest(
        id: userId,
        firstName: firstName,
        lastName: lastName,
        dateOfBirth: dateOfBirth,
        avatarUrl: avatarUrl,
        bio: bio,
        gender: gender,
        country: country,
      );

      final response = await _userService.updateUser(request);
      return OnboardingResult.success(response);
    } on ConnectException catch (e) {
      return OnboardingResult.failure(e.message);
    } catch (e) {
      return OnboardingResult.failure(_extractErrorMessage(e));
    }
  }

  /// Update username
  Future<OnboardingResult<UpdateUsernameResponse>> updateUsername(
    String username,
  ) async {
    try {
      final userId = await _storage.getUserId();
      if (userId == null) {
        return OnboardingResult.failure('User not logged in');
      }

      final request = UpdateUsernameRequest(
        userId: userId,
        newUsername: username,
      );

      final response = await _userService.updateUsername(request);
      return OnboardingResult.success(response);
    } on ConnectException catch (e) {
      return OnboardingResult.failure(e.message);
    } catch (e) {
      return OnboardingResult.failure(_extractErrorMessage(e));
    }
  }

  /// Check username availability
  Future<OnboardingResult<CheckUsernameAvailabilityResponse>>
      checkUsernameAvailability(String username) async {
    try {
      final request = CheckUsernameAvailabilityRequest(username: username);
      final response = await _userService.checkUsernameAvailability(request);
      return OnboardingResult.success(response);
    } on ConnectException catch (e) {
      return OnboardingResult.failure(e.message);
    } catch (e) {
      return OnboardingResult.failure(_extractErrorMessage(e));
    }
  }

  /// Get current user
  Future<OnboardingResult<GetMeResponse>> getMe() async {
    try {
      final response = await _userService.getMe(GetMeRequest());
      return OnboardingResult.success(response);
    } on ConnectException catch (e) {
      return OnboardingResult.failure(e.message);
    } catch (e) {
      return OnboardingResult.failure(_extractErrorMessage(e));
    }
  }

  /// Follow a user
  Future<OnboardingResult<FollowUserResponse>> followUser(
    String followingId,
  ) async {
    try {
      final userId = await _storage.getUserId();
      if (userId == null) {
        return OnboardingResult.failure('User not logged in');
      }

      final request = FollowUserRequest(
        followerId: userId,
        followingId: followingId,
      );

      final response = await _userService.followUser(request);
      return OnboardingResult.success(response);
    } on ConnectException catch (e) {
      return OnboardingResult.failure(e.message);
    } catch (e) {
      return OnboardingResult.failure(_extractErrorMessage(e));
    }
  }

  /// Unfollow a user
  Future<OnboardingResult<UnfollowUserResponse>> unfollowUser(
    String followingId,
  ) async {
    try {
      final userId = await _storage.getUserId();
      if (userId == null) {
        return OnboardingResult.failure('User not logged in');
      }

      final request = UnfollowUserRequest(
        followerId: userId,
        followingId: followingId,
      );

      final response = await _userService.unfollowUser(request);
      return OnboardingResult.success(response);
    } on ConnectException catch (e) {
      return OnboardingResult.failure(e.message);
    } catch (e) {
      return OnboardingResult.failure(_extractErrorMessage(e));
    }
  }

  /// Search users for follow suggestions
  Future<OnboardingResult<SearchUsersResponse>> searchUsers(String query) async {
    try {
      final request = SearchUsersRequest(query: query);
      final response = await _userService.searchUsers(request);
      return OnboardingResult.success(response);
    } on ConnectException catch (e) {
      return OnboardingResult.failure(e.message);
    } catch (e) {
      return OnboardingResult.failure(_extractErrorMessage(e));
    }
  }

  String _extractErrorMessage(dynamic error) {
    final errorStr = error.toString();
    if (errorStr.contains('ConnectException')) {
      return 'Connection error. Please try again.';
    }
    return errorStr;
  }
}

/// Provider for OnboardingRepository
final onboardingRepositoryProvider = Provider<OnboardingRepository>((ref) {
  final transport = ref.watch(transportProvider);
  final storage = ref.watch(authStorageProvider);
  return OnboardingRepository(transport, storage);
});
