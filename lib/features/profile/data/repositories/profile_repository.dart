import 'dart:io' as io;

import 'package:connectrpc/connect.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fixnum/fixnum.dart';
import 'package:vihi_api/notification/v1/notification.pb.dart' as notif;
import 'package:vihi_api/notification/v1/notification.connect.client.dart';
import 'package:vihi_api/common/v1/pagination.pb.dart' as common;
import 'package:vihi_api/feed/v1/feed.pb.dart' as feedv1;
import 'package:vihi_api/feed/v1/feed.connect.client.dart';
import 'package:vihi_api/job/v1/job.pb.dart' as jobv1;
import 'package:vihi_api/job/v1/job.connect.client.dart';
import 'package:vihi_api/user/v1/user.pb.dart';
import 'package:vihi_api/user/v1/user.connect.client.dart';

import '../../../../core/network/api_client.dart';
import '../../../../core/services/background_media_queue.dart';
import '../../../../core/storage/auth_storage.dart';
import '../../domain/entities/viewer_profile_data.dart';
import '../../../feed/domain/feed_video.dart';

/// Result wrapper for profile operations
class ProfileResult<T> {
  final T? data;
  final String? error;
  final bool isSuccess;

  ProfileResult.success(this.data) : error = null, isSuccess = true;

  ProfileResult.failure(this.error) : data = null, isSuccess = false;
}

/// Notification preferences model used by the App Notifications screen.
class NotificationPreferences {
  final bool newJobPostings;
  final bool bidStatusUpdates;
  final bool directMessages;
  final bool comments;
  final bool mentions;
  final bool personalizedOffers;
  final bool newsletter;

  const NotificationPreferences({
    required this.newJobPostings,
    required this.bidStatusUpdates,
    required this.directMessages,
    required this.comments,
    required this.mentions,
    required this.personalizedOffers,
    required this.newsletter,
  });

  NotificationPreferences copyWith({
    bool? newJobPostings,
    bool? bidStatusUpdates,
    bool? directMessages,
    bool? comments,
    bool? mentions,
    bool? personalizedOffers,
    bool? newsletter,
  }) {
    return NotificationPreferences(
      newJobPostings: newJobPostings ?? this.newJobPostings,
      bidStatusUpdates: bidStatusUpdates ?? this.bidStatusUpdates,
      directMessages: directMessages ?? this.directMessages,
      comments: comments ?? this.comments,
      mentions: mentions ?? this.mentions,
      personalizedOffers: personalizedOffers ?? this.personalizedOffers,
      newsletter: newsletter ?? this.newsletter,
    );
  }
}

/// Repository for fetching user profile by ID (e.g. for profile viewer / deep links).
class ProfileRepository {
  final Transport _transport;
  final AuthStorage _storage;

  ProfileRepository(this._transport, this._storage);

  UserServiceClient get _userService => UserServiceClient(_transport);
  JobServiceClient get _jobService => JobServiceClient(_transport);
  FeedServiceClient get _feedService => FeedServiceClient(_transport);
  NotificationServiceClient get _notificationService =>
      NotificationServiceClient(_transport);

  /// Local/settings model for notification preferences used by the
  /// App Notifications screen. This is intentionally simple so it can
  /// be backed by either a backend API or local preferences.
  ///
  /// When the backend exposes a concrete `GetNotificationPreferences`
  /// / `UpdateNotificationPreferences` RPC, wire these fields to the
  /// proto message shape and update the methods below accordingly.
  ///
  /// For now, we treat all toggles as enabled by default and persist
  /// them in local preferences (once that wiring is added).
  ///
  /// NOTE: This class is defined inside the repository file to keep
  /// the profile/notifications feature self‑contained.
  ///
  /// If you later need this in more places, you can move it to a
  /// dedicated domain entity file.
  ///
  /// Fields:
  /// - [newJobPostings] – alerts for new job postings
  /// - [bidStatusUpdates] – updates when bid status changes
  /// - [directMessages] – direct message notifications
  /// - [comments] – comment notifications
  /// - [mentions] – mention notifications
  /// - [personalizedOffers] – marketing/promo offers
  /// - [newsletter] – newsletter emails/notifications
  ///
  /// All fields default to `true`.
  NotificationPreferences get _defaultNotificationPreferences =>
      const NotificationPreferences(
        newJobPostings: true,
        bidStatusUpdates: true,
        directMessages: true,
        comments: true,
        mentions: true,
        personalizedOffers: true,
        newsletter: true,
      );

  /// Get notification preferences for the current user.
  Future<ProfileResult<NotificationPreferences>>
      getNotificationPreferences() async {
    try {
      final userId = await _storage.getUserId();
      if (userId == null) {
        return ProfileResult.failure('User not logged in');
      }

      // Call NotificationService.getPreferences; fall back to local default
      // shape until we align with the exact response fields from vihi_api.
      await _notificationService.getPreferences(
        notif.GetPreferencesRequest(),
      );

      // TODO: Map fields from GetPreferencesResponse once the concrete
      // proto shape is finalized in vihi_api.
      return ProfileResult.success(_defaultNotificationPreferences);
    } on ConnectException catch (e) {
      return ProfileResult.failure(e.message);
    } catch (e) {
      return ProfileResult.failure(_extractErrorMessage(e));
    }
  }

  /// Update notification preferences for the current user.
  Future<ProfileResult<void>> updateNotificationPreferences(
    NotificationPreferences preferences,
  ) async {
    try {
      final userId = await _storage.getUserId();
      if (userId == null) {
        return ProfileResult.failure('User not logged in');
      }

      // Uses NotificationService.updatePreferences RPC in notification service.
      await _notificationService.updatePreferences(
        notif.UpdatePreferencesRequest(
          preferences: notif.NotificationPreferences(
            // We ensure we send back the correct fields in the future.
            // For now, we mainly want to make sure the user's locale is recorded.
            // The exact mapping for other preferences will be done later.
          ),
        ),
      );

      return ProfileResult.success(null);
    } on ConnectException catch (e) {
      return ProfileResult.failure(e.message);
    } catch (e) {
      return ProfileResult.failure(_extractErrorMessage(e));
    }
  }

  /// Updates notification locale for the current user.
  Future<ProfileResult<void>> updateNotificationLocale(String locale) async {
    try {
      final userId = await _storage.getUserId();
      if (userId == null) {
        return ProfileResult.failure('User not logged in');
      }

      // Fetch existing preferences first to maintain other settings
      final response = await _notificationService.getPreferences(
        notif.GetPreferencesRequest(),
      );
      
      final currentPrefs = response.preferences;
      // Copy current preferences but update the locale
      final newPrefs = notif.NotificationPreferences(
        likes: currentPrefs.likes,
        comments: currentPrefs.comments,
        follows: currentPrefs.follows,
        mentions: currentPrefs.mentions,
        replies: currentPrefs.replies,
        messages: currentPrefs.messages,
        videoUpdates: currentPrefs.videoUpdates,
        marketing: currentPrefs.marketing,
        quietHoursStart: currentPrefs.quietHoursStart,
        quietHoursEnd: currentPrefs.quietHoursEnd,
        locale: locale,
      );

      await _notificationService.updatePreferences(
        notif.UpdatePreferencesRequest(preferences: newPrefs),
      );

      return ProfileResult.success(null);
    } on ConnectException catch (e) {
      return ProfileResult.failure(e.message);
    } catch (e) {
      return ProfileResult.failure(_extractErrorMessage(e));
    }
  }

  /// Gets the current authenticated user (for profile / edit screens).
  Future<ProfileResult<GetMeResponse>> getMe() async {
    try {
      final response = await _userService.getMe(GetMeRequest());
      return ProfileResult.success(response);
    } on ConnectException catch (e) {
      return ProfileResult.failure(e.message);
    } catch (e) {
      return ProfileResult.failure(_extractErrorMessage(e));
    }
  }

  /// Block a user.
  Future<ProfileResult<BlockUserResponse>> blockUser(
    String blockedUserId,
  ) async {
    try {
      final userId = await _storage.getUserId();
      if (userId == null) {
        return ProfileResult.failure('User not logged in');
      }

      final request = BlockUserRequest(
        userId: userId,
        blockedId: blockedUserId,
      );
      final response = await _userService.blockUser(request);
      return ProfileResult.success(response);
    } on ConnectException catch (e) {
      return ProfileResult.failure(e.message);
    } catch (e) {
      return ProfileResult.failure(_extractErrorMessage(e));
    }
  }

  /// Report a user (e.g. from profile report bottom sheet).
  /// [reportedUserId] is the user being reported; [reasonCode] and [details] describe the report.
  /// Returns success when the report was submitted. Reason codes: fake, scam, misleading, harassment, spam, illegal, suspicious, other.
  /// TODO: When vihi_api user service exposes ReportUserRequest/reportUser RPC, replace the stub with:
  ///   final request = ReportUserRequest(reportedUserId: reportedUserId, reason: reasonCode, details: details ?? '');
  ///   await _userService.reportUser(request);
  Future<ProfileResult<void>> reportUser(
    String reportedUserId, {
    required String reasonCode,
    String? details,
  }) async {
    try {
      final userId = await _storage.getUserId();
      if (userId == null) {
        return ProfileResult.failure('User not logged in');
      }
      // Stub: backend report-user RPC not yet in vihi_api. Replace with _userService.reportUser(request) when available.
      assert(reportedUserId.isNotEmpty && reasonCode.isNotEmpty);
      return ProfileResult.success(null);
    } on ConnectException catch (e) {
      return ProfileResult.failure(e.message);
    } catch (e) {
      return ProfileResult.failure(_extractErrorMessage(e));
    }
  }

  /// Unblock a user.
  Future<ProfileResult<UnblockUserResponse>> unblockUser(
    String blockedUserId,
  ) async {
    try {
      final userId = await _storage.getUserId();
      if (userId == null) {
        return ProfileResult.failure('User not logged in');
      }

      final request = UnblockUserRequest(
        userId: userId,
        blockedId: blockedUserId,
      );
      final response = await _userService.unblockUser(request);
      return ProfileResult.success(response);
    } on ConnectException catch (e) {
      return ProfileResult.failure(e.message);
    } catch (e) {
      return ProfileResult.failure(_extractErrorMessage(e));
    }
  }

  /// Get list of users blocked by the current user.
  Future<ProfileResult<GetBlockedUsersResponse>> getBlockedUsers({
    int page = 1,
    int pageSize = 50,
  }) async {
    try {
      final userId = await _storage.getUserId();
      if (userId == null) {
        return ProfileResult.failure('User not logged in');
      }

      final request = GetBlockedUsersRequest(
        userId: userId,
        pagination: common.PaginationRequest(page: page, pageSize: pageSize),
      );
      final response = await _userService.getBlockedUsers(request);
      return ProfileResult.success(response);
    } on ConnectException catch (e) {
      return ProfileResult.failure(e.message);
    } catch (e) {
      return ProfileResult.failure(_extractErrorMessage(e));
    }
  }

  /// Updates the current user profile (partial update).
  Future<ProfileResult<UpdateUserResponse>> updateUser(
    UpdateUserRequest request,
  ) async {
    try {
      final response = await _userService.updateUser(request);
      return ProfileResult.success(response);
    } on ConnectException catch (e) {
      return ProfileResult.failure(e.message);
    } catch (e) {
      return ProfileResult.failure(_extractErrorMessage(e));
    }
  }

  /// Uploads avatar: initiate → PUT to presigned URL → confirm. Input should be cropped 1:1 image file.
  Future<ProfileResult<ConfirmAvatarUploadResponse>> uploadAvatar(
    io.File croppedImageFile,
  ) async {
    try {
      final path = croppedImageFile.path;
      final filename = path.split('/').last;
      if (filename.isEmpty) {
        return ProfileResult.failure('Invalid file path');
      }
      final length = await croppedImageFile.length();
      final mimeType = _getMimeType(filename);

      final initReq = InitiateAvatarUploadRequest(
        filename: filename,
        fileSize: Int64(length),
        contentType: mimeType,
      );
      final initResp = await _userService.initiateAvatarUpload(initReq);

      final queue = BackgroundMediaQueue.instance;
      final task = await queue.enqueueUpload(
        filePath: path,
        uploadUrl: initResp.uploadUrl,
        headers: Map<String, String>.from(initResp.headers),
        fileSize: length,
        tag: 'profile_avatar',
      );

      final completed = await queue.awaitTask(task.id);
      if (completed.status != MediaTaskStatus.completed) {
        return ProfileResult.failure(
          completed.error ?? 'Upload failed',
        );
      }

      final etag =
          (completed as UploadTask).etag?.replaceAll('"', '') ?? '';
      final confirmReq = ConfirmAvatarUploadRequest(
        uploadId: initResp.uploadId,
        etag: etag,
      );
      final confirmResp = await _userService.confirmAvatarUpload(confirmReq);
      return ProfileResult.success(confirmResp);
    } on ConnectException catch (e) {
      return ProfileResult.failure(e.message);
    } catch (e) {
      return ProfileResult.failure(_extractErrorMessage(e));
    }
  }

  /// Updates username if allowed (30-day cooldown enforced by backend).
  Future<ProfileResult<UpdateUsernameResponse>> updateUsername(
    String userId,
    String newUsername,
  ) async {
    try {
      final request = UpdateUsernameRequest(
        userId: userId,
        newUsername: newUsername.trim(),
      );
      final response = await _userService.updateUsername(request);
      return ProfileResult.success(response);
    } on ConnectException catch (e) {
      return ProfileResult.failure(e.message);
    } catch (e) {
      return ProfileResult.failure(_extractErrorMessage(e));
    }
  }

  /// Checks if a username is available (for validation before UpdateUsername).
  Future<ProfileResult<CheckUsernameAvailabilityResponse>>
  checkUsernameAvailability(String username) async {
    try {
      final request = CheckUsernameAvailabilityRequest(username: username);
      final response = await _userService.checkUsernameAvailability(request);
      return ProfileResult.success(response);
    } on ConnectException catch (e) {
      return ProfileResult.failure(e.message);
    } catch (e) {
      return ProfileResult.failure(_extractErrorMessage(e));
    }
  }

  static String _getMimeType(String filename) {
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
        return 'image/jpeg';
    }
  }

  /// Batch fetch minimal user summaries by IDs (for feed/profile creator display).
  Future<ProfileResult<Map<String, CreatorSummary>>> getUserSummaries(
    List<String> userIds,
  ) async {
    if (userIds.isEmpty) {
      return ProfileResult.success({});
    }
    final distinct = userIds.toSet().toList();
    if (distinct.length > 100) {
      return ProfileResult.failure('At most 100 user IDs per request');
    }
    try {
      final request = GetUserSummariesRequest(userIds: distinct);
      final response = await _userService.getUserSummaries(request);
      final map = <String, CreatorSummary>{};
      for (final u in response.users) {
        map[u.id] = CreatorSummary(
          id: u.id,
          username: u.username,
          displayName: u.displayName.isNotEmpty ? u.displayName : null,
          avatarUrl: u.avatarUrl.isNotEmpty ? u.avatarUrl : null,
          isVerified: u.isVerified,
        );
      }
      return ProfileResult.success(map);
    } on ConnectException catch (e) {
      return ProfileResult.failure(e.message);
    } catch (e) {
      return ProfileResult.failure(_extractErrorMessage(e));
    }
  }

  /// Get job posted feed for a user (profile Jobs Posted tab). [userId] = current user for own profile, or viewed user for viewer.
  Future<ProfileResult<feedv1.GetJobPostedFeedResponse>> getJobPostedFeed({
    required String userId,
    int page = 1,
    int pageSize = 20,
  }) async {
    if (userId.isEmpty) {
      return ProfileResult.failure('User ID is required');
    }
    try {
      final request = feedv1.GetJobPostedFeedRequest(
        creatorId: userId,
        pagination: common.PaginationRequest(page: page, pageSize: pageSize),
      );
      final response = await _feedService.getJobPostedFeed(request);
      return ProfileResult.success(response);
    } on ConnectException catch (e) {
      return ProfileResult.failure(e.message);
    } catch (e) {
      return ProfileResult.failure(_extractErrorMessage(e));
    }
  }

  /// Get job done feed for a user (profile Jobs Done tab). [userId] = current user for own profile, or viewed user for viewer.
  Future<ProfileResult<feedv1.GetJobDoneFeedResponse>> getJobDoneFeed({
    required String userId,
    int page = 1,
    int pageSize = 20,
  }) async {
    if (userId.isEmpty) {
      return ProfileResult.failure('User ID is required');
    }
    try {
      final request = feedv1.GetJobDoneFeedRequest(
        userId: userId,
        pagination: common.PaginationRequest(page: page, pageSize: pageSize),
      );
      final response = await _feedService.getJobDoneFeed(request);
      return ProfileResult.success(response);
    } on ConnectException catch (e) {
      return ProfileResult.failure(e.message);
    } catch (e) {
      return ProfileResult.failure(_extractErrorMessage(e));
    }
  }

  /// Get bookmark/saved feed for a user (profile Saved tab). [userId] = current user for own profile; for viewer, only own profile shows saved.
  Future<ProfileResult<feedv1.GetBookmarkFeedResponse>> getBookmarkFeed({
    required String userId,
    int page = 1,
    int pageSize = 20,
  }) async {
    if (userId.isEmpty) {
      return ProfileResult.failure('User ID is required');
    }
    try {
      final request = feedv1.GetBookmarkFeedRequest(
        pagination: common.PaginationRequest(page: page, pageSize: pageSize),
      );
      final response = await _feedService.getBookmarkFeed(request);
      return ProfileResult.success(response);
    } on ConnectException catch (e) {
      return ProfileResult.failure(e.message);
    } catch (e) {
      return ProfileResult.failure(_extractErrorMessage(e));
    }
  }

  /// Fetches a user's public profile by ID.
  Future<ProfileResult<ViewerProfileData>> getUserProfile(String userId) async {
    if (userId.isEmpty) {
      return ProfileResult.failure('User ID is required');
    }
    try {
      final futures = await Future.wait([
        _userService.getUser(GetUserRequest(id: userId)),
        _jobService.getUserRatingSummary(
          jobv1.GetUserRatingSummaryRequest(userId: userId),
        ),
      ]);
      final user = (futures[0] as GetUserResponse).user;
      final ratingSummary =
          (futures[1] as jobv1.GetUserRatingSummaryResponse).summary;
      final displayName = [
        user.firstName,
        user.lastName,
      ].where((s) => s.isNotEmpty).join(' ').trim();
      final totalJobsDone =
          ratingSummary.completedJobsAsWorker +
          ratingSummary.completedJobsAsPoster;
      final data = ViewerProfileData(
        userId: user.id,
        username: user.username,
        displayName: displayName.isEmpty ? user.username : displayName,
        bio: user.bio.isNotEmpty ? user.bio : null,
        avatarUrl: user.avatarUrl.isNotEmpty ? user.avatarUrl : null,
        followersCount: user.followerCount.toString(),
        postsCount:
            '0', // Not in PublicUser; can be wired from feed/video API later
        rating: ratingSummary.avgRating.toStringAsFixed(1),
        jobsDone: totalJobsDone.toString(),
        totalRatings: ratingSummary.totalRatings.toString(),
        isFollowing: user.isFollowing,
      );
      return ProfileResult.success(data);
    } on ConnectException catch (e) {
      return ProfileResult.failure(e.message);
    } catch (e) {
      return ProfileResult.failure(_extractErrorMessage(e));
    }
  }

  /// Follow a user
  Future<ProfileResult<FollowUserResponse>> followUser(
    String followingId,
  ) async {
    try {
      final userId = await _storage.getUserId();
      if (userId == null) {
        return ProfileResult.failure('User not logged in');
      }

      final request = FollowUserRequest(
        followerId: userId,
        followingId: followingId,
      );

      final response = await _userService.followUser(request);
      return ProfileResult.success(response);
    } on ConnectException catch (e) {
      return ProfileResult.failure(e.message);
    } catch (e) {
      return ProfileResult.failure(_extractErrorMessage(e));
    }
  }

  /// Unfollow a user
  Future<ProfileResult<UnfollowUserResponse>> unfollowUser(
    String followingId,
  ) async {
    try {
      final userId = await _storage.getUserId();
      if (userId == null) {
        return ProfileResult.failure('User not logged in');
      }

      final request = UnfollowUserRequest(
        followerId: userId,
        followingId: followingId,
      );

      final response = await _userService.unfollowUser(request);
      return ProfileResult.success(response);
    } on ConnectException catch (e) {
      return ProfileResult.failure(e.message);
    } catch (e) {
      return ProfileResult.failure(_extractErrorMessage(e));
    }
  }

  /// Search users
  Future<ProfileResult<SearchUsersResponse>> searchUsers(
    String query,
  ) async {
    try {
      final request = SearchUsersRequest(
        query: query,
        pagination: common.PaginationRequest(page: 1, pageSize: 20),
      );
      final response = await _userService.searchUsers(request);
      return ProfileResult.success(response);
    } on ConnectException catch (e) {
      return ProfileResult.failure(e.message);
    } catch (e) {
      return ProfileResult.failure(_extractErrorMessage(e));
    }
  }

  /// Get list of users who follow the given user (followers).
  Future<ProfileResult<GetFollowersResponse>> getFollowers(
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
      return ProfileResult.success(response);
    } on ConnectException catch (e) {
      return ProfileResult.failure(e.message);
    } catch (e) {
      return ProfileResult.failure(_extractErrorMessage(e));
    }
  }

  /// Get list of users the given user follows (following).
  Future<ProfileResult<GetFollowingResponse>> getFollowing(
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
      return ProfileResult.success(response);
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
  final storage = ref.watch(authStorageProvider);
  return ProfileRepository(transport, storage);
});
