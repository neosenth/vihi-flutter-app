import 'dart:io' as io;
import 'package:connectrpc/connect.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fixnum/fixnum.dart';
import 'package:vihi_api/common/v1/pagination.pb.dart' as common;
import 'package:vihi_api/user/v1/user.pb.dart';
import 'package:vihi_api/user/v1/user.connect.client.dart';

import '../../../../core/network/api_client.dart';
import '../../../../core/storage/auth_storage.dart';

/// Result wrapper for onboarding operations
class OnboardingResult<T> {
  final T? data;
  final String? error;
  final bool isSuccess;

  OnboardingResult.success(this.data) : error = null, isSuccess = true;

  OnboardingResult.failure(this.error) : data = null, isSuccess = false;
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
  Future<OnboardingResult<SearchUsersResponse>> searchUsers(
    String query,
  ) async {
    try {
      final request = SearchUsersRequest(
        query: query,
        pagination: common.PaginationRequest(page: 1, pageSize: 20),
      );
      final response = await _userService.searchUsers(request);
      return OnboardingResult.success(response);
    } on ConnectException catch (e) {
      return OnboardingResult.failure(e.message);
    } catch (e) {
      return OnboardingResult.failure(_extractErrorMessage(e));
    }
  }

  /// Get list of users who follow the given user (followers).
  Future<OnboardingResult<GetFollowersResponse>> getFollowers(
    String userId, {
    int page = 1,
    int pageSize = 50,
  }) async {
    try {
      final request = GetFollowersRequest(
        userId: userId,
        pagination: common.PaginationRequest(page: page, pageSize: pageSize),
      );
      final response = await _userService.getFollowers(request);
      return OnboardingResult.success(response);
    } on ConnectException catch (e) {
      return OnboardingResult.failure(e.message);
    } catch (e) {
      return OnboardingResult.failure(_extractErrorMessage(e));
    }
  }

  /// Get list of users the given user follows (following).
  Future<OnboardingResult<GetFollowingResponse>> getFollowing(
    String userId, {
    int page = 1,
    int pageSize = 50,
  }) async {
    try {
      final request = GetFollowingRequest(
        userId: userId,
        pagination: common.PaginationRequest(page: page, pageSize: pageSize),
      );
      final response = await _userService.getFollowing(request);
      return OnboardingResult.success(response);
    } on ConnectException catch (e) {
      return OnboardingResult.failure(e.message);
    } catch (e) {
      return OnboardingResult.failure(_extractErrorMessage(e));
    }
  }

  /// Block a user.
  Future<OnboardingResult<BlockUserResponse>> blockUser(
    String blockedUserId,
  ) async {
    try {
      final userId = await _storage.getUserId();
      if (userId == null) {
        return OnboardingResult.failure('User not logged in');
      }

      final request = BlockUserRequest(
        userId: userId,
        blockedId: blockedUserId,
      );
      final response = await _userService.blockUser(request);
      return OnboardingResult.success(response);
    } on ConnectException catch (e) {
      return OnboardingResult.failure(e.message);
    } catch (e) {
      return OnboardingResult.failure(_extractErrorMessage(e));
    }
  }

  /// Unblock a user.
  Future<OnboardingResult<UnblockUserResponse>> unblockUser(
    String blockedUserId,
  ) async {
    try {
      final userId = await _storage.getUserId();
      if (userId == null) {
        return OnboardingResult.failure('User not logged in');
      }

      final request = UnblockUserRequest(
        userId: userId,
        blockedId: blockedUserId,
      );
      final response = await _userService.unblockUser(request);
      return OnboardingResult.success(response);
    } on ConnectException catch (e) {
      return OnboardingResult.failure(e.message);
    } catch (e) {
      return OnboardingResult.failure(_extractErrorMessage(e));
    }
  }

  /// Get list of users blocked by the current user.
  Future<OnboardingResult<GetBlockedUsersResponse>> getBlockedUsers({
    int page = 1,
    int pageSize = 50,
  }) async {
    try {
      final userId = await _storage.getUserId();
      if (userId == null) {
        return OnboardingResult.failure('User not logged in');
      }

      final request = GetBlockedUsersRequest(
        userId: userId,
        pagination: common.PaginationRequest(page: page, pageSize: pageSize),
      );
      final response = await _userService.getBlockedUsers(request);
      return OnboardingResult.success(response);
    } on ConnectException catch (e) {
      return OnboardingResult.failure(e.message);
    } catch (e) {
      return OnboardingResult.failure(_extractErrorMessage(e));
    }
  }

  /// Upload avatar image
  Future<OnboardingResult<ConfirmAvatarUploadResponse>> uploadAvatar(
    dynamic imageFile, // File from dart:io
  ) async {
    try {
      final file = imageFile as io.File;
      final String path = file.path;
      final String filename = path.split('/').last;

      // 1. Read file bytes
      final bytes = await file.readAsBytes();
      final length = bytes.length;
      final mimeType = _getMimeType(filename);

      // 2. Initiate Upload
      final initReq = InitiateAvatarUploadRequest(
        filename: filename,
        fileSize: Int64(length),
        contentType: mimeType,
      );

      final initResp = await _userService.initiateAvatarUpload(initReq);

      // 3. Upload to S3 (using dart:io HttpClient to avoid extra dependencies)
      final client = io.HttpClient();
      final request = await client.putUrl(Uri.parse(initResp.uploadUrl));

      // Add required headers (including Content-Type etc)
      initResp.headers.forEach((key, value) {
        request.headers.set(key, value);
      });

      // Write body
      request.add(bytes);

      final uploadResponse = await request.close();

      if (uploadResponse.statusCode < 200 || uploadResponse.statusCode >= 300) {
        return OnboardingResult.failure(
          'Upload failed with status: ${uploadResponse.statusCode}',
        );
      }

      // Get ETag
      final etag =
          uploadResponse.headers.value('etag')?.replaceAll('"', '') ?? '';

      // 4. Confirm Upload
      final confirmReq = ConfirmAvatarUploadRequest(
        uploadId: initResp.uploadId,
        etag: etag,
      );

      final confirmResp = await _userService.confirmAvatarUpload(confirmReq);
      return OnboardingResult.success(confirmResp);
    } on ConnectException catch (e) {
      return OnboardingResult.failure(e.message);
    } catch (e) {
      return OnboardingResult.failure(_extractErrorMessage(e));
    }
  }

  String _getMimeType(String filename) {
    // Simple mimetype detection
    final ext = filename.split('.').last.toLowerCase();
    switch (ext) {
      case 'jpg':
      case 'jpeg':
        return 'image/jpeg';
      case 'png':
        return 'image/png';
      case 'webp':
        return 'image/webp';
      case 'gif':
        return 'image/gif';
      default:
        return 'application/octet-stream';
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
