import 'dart:io' as io;

import 'package:connectrpc/connect.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fixnum/fixnum.dart';
import 'package:vihi_api/notification/v1/notification.pb.dart' as notif;
import 'package:vihi_api/notification/v1/notification.connect.client.dart';
import 'package:vihi_api/common/v1/pagination.pb.dart' as common;
import 'package:vihi_api/feed/v1/feed.pb.dart' as feedv1;
import 'package:vihi_api/feed/v1/feed.connect.client.dart';
import 'package:vihi_api/interaction/v1/interaction.pb.dart' as iv1;
import 'package:vihi_api/interaction/v1/interaction.connect.client.dart';
import 'package:vihi_api/gig/v1/gig.pb.dart' as gigv1;
import 'package:vihi_api/gig/v1/gig.connect.client.dart';
import 'package:vihi_api/user/v1/user.pb.dart';
import 'package:vihi_api/user/v1/user.connect.client.dart';

import '../../../../core/l10n/locale_codes.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/util/user_display_name.dart';
import '../../../../core/services/background_media_queue.dart';
import '../../../../core/storage/auth_storage.dart';
import '../../domain/entities/viewer_profile_data.dart';
import '../../domain/entities/profile_review.dart';
import '../../../feed/domain/feed_content.dart';

/// Result wrapper for profile operations
class ProfileResult<T> {
  final T? data;
  final String? error;
  final bool isSuccess;

  ProfileResult.success(this.data) : error = null, isSuccess = true;

  ProfileResult.failure(this.error) : data = null, isSuccess = false;
}

class UserBlockStatus {
  final bool blocked;
  final bool requesterBlockedTarget;
  final bool targetBlockedRequester;

  const UserBlockStatus({
    required this.blocked,
    required this.requesterBlockedTarget,
    required this.targetBlockedRequester,
  });
}

/// Notification preferences model used by the App Notifications screen.
class NotificationPreferences {
  final bool pauseAll;
  final bool newGigPostings;
  final bool quoteStatusUpdates;
  final bool directMessages;
  final bool comments;
  final bool mentions;
  final bool personalizedOffers;
  final bool newsletter;
  final bool likes;
  final bool follows;
  final bool replies;
  final bool videoUpdates;

  const NotificationPreferences({
    required this.pauseAll,
    required this.newGigPostings,
    required this.quoteStatusUpdates,
    required this.directMessages,
    required this.comments,
    required this.mentions,
    required this.personalizedOffers,
    required this.newsletter,
    required this.likes,
    required this.follows,
    required this.replies,
    required this.videoUpdates,
  });

  NotificationPreferences copyWith({
    bool? pauseAll,
    bool? newGigPostings,
    bool? quoteStatusUpdates,
    bool? directMessages,
    bool? comments,
    bool? mentions,
    bool? personalizedOffers,
    bool? newsletter,
    bool? likes,
    bool? follows,
    bool? replies,
    bool? videoUpdates,
  }) {
    return NotificationPreferences(
      pauseAll: pauseAll ?? this.pauseAll,
      newGigPostings: newGigPostings ?? this.newGigPostings,
      quoteStatusUpdates: quoteStatusUpdates ?? this.quoteStatusUpdates,
      directMessages: directMessages ?? this.directMessages,
      comments: comments ?? this.comments,
      mentions: mentions ?? this.mentions,
      personalizedOffers: personalizedOffers ?? this.personalizedOffers,
      newsletter: newsletter ?? this.newsletter,
      likes: likes ?? this.likes,
      follows: follows ?? this.follows,
      replies: replies ?? this.replies,
      videoUpdates: videoUpdates ?? this.videoUpdates,
    );
  }
}

class FeedDiscoverySettingsPreference {
  final bool showOnlyNearbyGigs;
  final int gigRadiusKm;

  const FeedDiscoverySettingsPreference({
    required this.showOnlyNearbyGigs,
    required this.gigRadiusKm,
  });

  FeedDiscoverySettingsPreference copyWith({
    bool? showOnlyNearbyGigs,
    int? gigRadiusKm,
  }) {
    return FeedDiscoverySettingsPreference(
      showOnlyNearbyGigs: showOnlyNearbyGigs ?? this.showOnlyNearbyGigs,
      gigRadiusKm: gigRadiusKm ?? this.gigRadiusKm,
    );
  }
}

/// Repository for fetching user profile by ID (e.g. for profile viewer / deep links).
class ProfileRepository {
  final Transport _transport;
  final AuthStorage _storage;

  static const Spec<GetBlockStatusRequest, GetBlockStatusResponse>
  _getBlockStatusSpec = Spec(
    '/user.v1.UserService/GetBlockStatus',
    StreamType.unary,
    GetBlockStatusRequest.new,
    GetBlockStatusResponse.new,
  );

  ProfileRepository(this._transport, this._storage);

  UserServiceClient get _userService => UserServiceClient(_transport);
  GigServiceClient get _gigService => GigServiceClient(_transport);
  FeedServiceClient get _feedService => FeedServiceClient(_transport);
  InteractionServiceClient get _interactionService =>
      InteractionServiceClient(_transport);
  NotificationServiceClient get _notificationService =>
      NotificationServiceClient(_transport);

  NotificationPreferences get _defaultNotificationPreferences =>
      const NotificationPreferences(
        pauseAll: false,
        newGigPostings: true,
        quoteStatusUpdates: true,
        directMessages: true,
        comments: true,
        mentions: true,
        personalizedOffers: false,
        newsletter: false,
        likes: true,
        follows: true,
        replies: true,
        videoUpdates: true,
      );

  FeedDiscoverySettingsPreference get _defaultFeedDiscoverySettings =>
      const FeedDiscoverySettingsPreference(
        showOnlyNearbyGigs: false,
        gigRadiusKm: 15,
      );

  NotificationPreferences _mapNotificationPreferences(
    notif.NotificationPreferences? prefs,
  ) {
    if (prefs == null) {
      return _defaultNotificationPreferences;
    }

    return NotificationPreferences(
      pauseAll: prefs.pauseAll,
      newGigPostings: prefs.newGigPostings,
      quoteStatusUpdates: prefs.quoteStatusUpdates,
      directMessages: prefs.messages,
      comments: prefs.comments,
      mentions: prefs.mentions,
      personalizedOffers: prefs.marketing,
      newsletter: prefs.newsletter,
      likes: prefs.likes,
      follows: prefs.follows,
      replies: prefs.replies,
      videoUpdates: prefs.videoUpdates,
    );
  }

  notif.NotificationPreferences _mergeNotificationPreferences({
    required notif.NotificationPreferences current,
    required NotificationPreferences updated,
    String? locale,
  }) {
    return notif.NotificationPreferences(
      likes: updated.likes,
      comments: updated.comments,
      follows: updated.follows,
      mentions: updated.mentions,
      replies: updated.replies,
      messages: updated.directMessages,
      videoUpdates: updated.videoUpdates,
      marketing: updated.personalizedOffers,
      quietHoursStart: current.quietHoursStart,
      quietHoursEnd: current.quietHoursEnd,
      locale: canonicalLocaleTagFromString(locale ?? current.locale),
      pauseAll: updated.pauseAll,
      newGigPostings: updated.newGigPostings,
      quoteStatusUpdates: updated.quoteStatusUpdates,
      newsletter: updated.newsletter,
    );
  }

  FeedDiscoverySettingsPreference _mapFeedDiscoverySettings(
    FeedDiscoverySettings? settings,
  ) {
    if (settings == null) {
      return _defaultFeedDiscoverySettings;
    }
    return FeedDiscoverySettingsPreference(
      showOnlyNearbyGigs: settings.showOnlyNearbyGigs,
      gigRadiusKm: settings.gigRadiusKm,
    );
  }

  /// Get notification preferences for the current user.
  Future<ProfileResult<NotificationPreferences>>
  getNotificationPreferences() async {
    try {
      final userId = await _storage.getUserId();
      if (userId == null) {
        return ProfileResult.failure('User not logged in');
      }

      final response = await _notificationService.getPreferences(
        notif.GetPreferencesRequest(),
      );
      return ProfileResult.success(
        _mapNotificationPreferences(response.preferences),
      );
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

      final currentResponse = await _notificationService.getPreferences(
        notif.GetPreferencesRequest(),
      );
      final mergedPreferences = _mergeNotificationPreferences(
        current: currentResponse.preferences,
        updated: preferences,
      );

      await _notificationService.updatePreferences(
        notif.UpdatePreferencesRequest(preferences: mergedPreferences),
      );

      return ProfileResult.success(null);
    } on ConnectException catch (e) {
      return ProfileResult.failure(e.message);
    } catch (e) {
      return ProfileResult.failure(_extractErrorMessage(e));
    }
  }

  Future<ProfileResult<FeedDiscoverySettingsPreference>>
  getFeedDiscoverySettings() async {
    try {
      final userId = await _storage.getUserId();
      if (userId == null) {
        return ProfileResult.failure('User not logged in');
      }

      final response = await _userService.getFeedDiscoverySettings(
        GetFeedDiscoverySettingsRequest(),
      );
      return ProfileResult.success(
        _mapFeedDiscoverySettings(response.settings),
      );
    } on ConnectException catch (e) {
      return ProfileResult.failure(e.message);
    } catch (e) {
      return ProfileResult.failure(_extractErrorMessage(e));
    }
  }

  Future<ProfileResult<FeedDiscoverySettingsPreference>>
  updateFeedDiscoverySettings({
    required bool showOnlyNearbyGigs,
    required int gigRadiusKm,
  }) async {
    try {
      final userId = await _storage.getUserId();
      if (userId == null) {
        return ProfileResult.failure('User not logged in');
      }

      final response = await _userService.updateFeedDiscoverySettings(
        UpdateFeedDiscoverySettingsRequest(
          settings: FeedDiscoverySettings(
            showOnlyNearbyGigs: showOnlyNearbyGigs,
            gigRadiusKm: gigRadiusKm,
          ),
        ),
      );

      return ProfileResult.success(
        _mapFeedDiscoverySettings(response.settings),
      );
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
      final newPrefs = _mergeNotificationPreferences(
        current: currentPrefs,
        updated: _mapNotificationPreferences(currentPrefs),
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

  Future<ProfileResult<UserBlockStatus>> getBlockStatus(
    String targetUserId,
  ) async {
    try {
      final requesterId = await _storage.getUserId();
      if (requesterId == null) {
        return ProfileResult.failure('User not logged in');
      }
      if (targetUserId.trim().isEmpty) {
        return ProfileResult.failure('Target user is required');
      }

      final response = await Client(_transport).unary(
        _getBlockStatusSpec,
        GetBlockStatusRequest(
          requesterId: requesterId,
          targetUserId: targetUserId.trim(),
        ),
      );

      return ProfileResult.success(
        UserBlockStatus(
          blocked: response.blocked,
          requesterBlockedTarget: response.requesterBlockedTarget,
          targetBlockedRequester: response.targetBlockedRequester,
        ),
      );
    } on ConnectException catch (e) {
      return ProfileResult.failure(e.message);
    } catch (e) {
      return ProfileResult.failure(_extractErrorMessage(e));
    }
  }

  /// Report a user from the profile report bottom sheet.
  Future<ProfileResult<void>> reportUser(
    String reportedUserId, {
    required iv1.UserReportReason reason,
    String? details,
  }) async {
    try {
      if (await _storage.getUserId() == null) {
        return ProfileResult.failure('User not logged in');
      }

      if (reportedUserId.isEmpty ||
          reason == iv1.UserReportReason.USER_REPORT_REASON_UNSPECIFIED) {
        return ProfileResult.failure('Invalid report reason');
      }

      await _interactionService.reportUser(
        iv1.ReportUserRequest(
          userId: reportedUserId,
          reason: reason,
          details: details ?? '',
        ),
      );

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
        return ProfileResult.failure(completed.error ?? 'Upload failed');
      }

      final etag = (completed as UploadTask).etag?.replaceAll('"', '') ?? '';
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

  Future<ProfileResult<CreateSupportTicketResponse>> submitSupportTicket({
    required String title,
    required String description,
    required List<String> attachmentPaths,
    String appVersion = '',
    String platform = '',
    String locale = '',
    String entryPoint = '',
  }) async {
    try {
      final trimmedTitle = title.trim();
      final trimmedDescription = description.trim();
      if (trimmedTitle.isEmpty) {
        return ProfileResult.failure('Issue title is required');
      }
      if (trimmedTitle.length > 200) {
        return ProfileResult.failure(
          'Issue title must be 200 characters or fewer',
        );
      }
      if (trimmedDescription.isEmpty) {
        return ProfileResult.failure('Description is required');
      }
      if (attachmentPaths.length > 3) {
        return ProfileResult.failure('Up to 3 attachments are allowed');
      }
      if (attachmentPaths.toSet().length != attachmentPaths.length) {
        return ProfileResult.failure('Duplicate attachments are not allowed');
      }

      final userId = await _storage.getUserId();
      if (userId == null) {
        return ProfileResult.failure('User not logged in');
      }

      final attachments = <SupportAttachment>[];
      for (final path in attachmentPaths) {
        final file = io.File(path);
        if (!await file.exists()) {
          return ProfileResult.failure('Selected attachment was not found');
        }

        final filename = path.split('/').last;
        if (filename.isEmpty) {
          return ProfileResult.failure('Invalid attachment path');
        }

        final fileSize = await file.length();
        if (fileSize <= 0 || fileSize > 100 * 1024 * 1024) {
          return ProfileResult.failure(
            'Each attachment must be 100MB or smaller',
          );
        }

        final isVideo = _isVideoFilename(filename);
        final contentType = _getSupportAttachmentMimeType(filename);
        if (contentType == null) {
          return ProfileResult.failure('Unsupported attachment type');
        }
        final initResp = await _userService.initiateSupportAttachmentUpload(
          InitiateSupportAttachmentUploadRequest(
            filename: filename,
            fileSize: Int64(fileSize),
            contentType: contentType,
            mediaKind: isVideo
                ? SupportAttachmentKind.SUPPORT_ATTACHMENT_KIND_VIDEO
                : SupportAttachmentKind.SUPPORT_ATTACHMENT_KIND_IMAGE,
          ),
        );

        final queue = BackgroundMediaQueue.instance;
        final task = await queue.enqueueUpload(
          filePath: path,
          uploadUrl: initResp.uploadUrl,
          headers: Map<String, String>.from(initResp.headers),
          fileSize: fileSize,
          tag: 'support_ticket_media',
        );

        final completed = await queue.awaitTask(task.id);
        if (completed.status != MediaTaskStatus.completed) {
          return ProfileResult.failure(completed.error ?? 'Upload failed');
        }

        final etag = (completed as UploadTask).etag?.replaceAll('"', '') ?? '';
        if (etag.isEmpty) {
          return ProfileResult.failure('Upload response invalid');
        }

        final confirmResp = await _userService.confirmSupportAttachmentUpload(
          ConfirmSupportAttachmentUploadRequest(
            uploadId: initResp.uploadId,
            etag: etag,
          ),
        );
        if (!confirmResp.hasAttachment()) {
          return ProfileResult.failure('Attachment confirmation failed');
        }
        attachments.add(confirmResp.attachment);
      }

      final response = await _userService.createSupportTicket(
        CreateSupportTicketRequest(
          title: trimmedTitle,
          description: trimmedDescription,
          attachments: attachments,
          appVersion: appVersion,
          platform: platform,
          locale: canonicalLocaleTagFromString(locale),
          entryPoint: entryPoint,
        ),
      );
      return ProfileResult.success(response);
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

  static bool _isVideoFilename(String filename) {
    final ext = filename.split('.').last.toLowerCase();
    switch (ext) {
      case 'mp4':
      case 'mov':
      case 'qt':
      case 'webm':
      case 'avi':
        return true;
      default:
        return false;
    }
  }

  static String? _getSupportAttachmentMimeType(String filename) {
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
      case 'heic':
      case 'heif':
        return 'image/heic';
      case 'mp4':
        return 'video/mp4';
      case 'mov':
      case 'qt':
        return 'video/quicktime';
      case 'webm':
        return 'video/webm';
      case 'avi':
        return 'video/x-msvideo';
      default:
        return null;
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
        );
      }
      return ProfileResult.success(map);
    } on ConnectException catch (e) {
      return ProfileResult.failure(e.message);
    } catch (e) {
      return ProfileResult.failure(_extractErrorMessage(e));
    }
  }

  /// Get gig posted feed for a user (profile Gigs Posted tab). [userId] = current user for own profile, or viewed user for viewer.
  Future<ProfileResult<feedv1.GetGigPostedFeedResponse>> getGigPostedFeed({
    required String userId,
    int page = 1,
    int pageSize = 20,
  }) async {
    if (userId.isEmpty) {
      return ProfileResult.failure('User ID is required');
    }
    try {
      final request = feedv1.GetGigPostedFeedRequest(
        creatorId: userId,
        pagination: common.PaginationRequest(page: page, pageSize: pageSize),
      );
      final response = await _feedService.getGigPostedFeed(request);
      return ProfileResult.success(response);
    } on ConnectException catch (e) {
      return ProfileResult.failure(e.message);
    } catch (e) {
      return ProfileResult.failure(_extractErrorMessage(e));
    }
  }

  /// Get gig done feed for a user (profile Gigs Done tab). [userId] = current user for own profile, or viewed user for viewer.
  /// Returns gigs completed by the user as the hired pro.
  Future<ProfileResult<feedv1.GetGigDoneFeedResponse>> getGigDoneFeed({
    required String userId,
    int page = 1,
    int pageSize = 20,
  }) async {
    if (userId.isEmpty) {
      return ProfileResult.failure('User ID is required');
    }
    try {
      final request = feedv1.GetGigDoneFeedRequest(
        userId: userId,
        pagination: common.PaginationRequest(page: page, pageSize: pageSize),
      );
      final response = await _feedService.getGigDoneFeed(request);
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

  Future<ProfileResult<ReviewSummary>> getProfileReviewSummary(
    String userId,
  ) async {
    if (userId.isEmpty) {
      return ProfileResult.failure('User ID is required');
    }
    try {
      final response = await _gigService.getUserRatingSummary(
        gigv1.GetUserRatingSummaryRequest(userId: userId),
      );
      final summary = response.summary;
      final distribution = summary.distribution;
      return ProfileResult.success(
        ReviewSummary(
          userId: summary.userId,
          averageRating: summary.avgRating,
          totalRatings: summary.totalRatings,
          totalReviews: summary.totalReviews,
          completedGigsAsPro: summary.completedGigsAsPro,
          completedGigsAsClient: summary.completedGigsAsClient,
          cancellationCount: summary.cancellationCount,
          fiveStarCount: distribution.fiveStar,
          fourStarCount: distribution.fourStar,
          threeStarCount: distribution.threeStar,
          twoStarCount: distribution.twoStar,
          oneStarCount: distribution.oneStar,
        ),
      );
    } on ConnectException catch (e) {
      return ProfileResult.failure(e.message);
    } catch (e) {
      return ProfileResult.failure(_extractErrorMessage(e));
    }
  }

  Future<ProfileResult<gigv1.UserGigSummary>> getUserGigSummary(
    String userId,
  ) async {
    if (userId.isEmpty) {
      return ProfileResult.failure('User ID is required');
    }
    try {
      final response = await _gigService.getUserGigSummary(
        gigv1.GetUserGigSummaryRequest(userId: userId),
      );
      return ProfileResult.success(response.summary);
    } on ConnectException catch (e) {
      return ProfileResult.failure(e.message);
    } catch (e) {
      return ProfileResult.failure(_extractErrorMessage(e));
    }
  }

  Future<ProfileResult<ReviewPage>> getProfileReviews({
    required String userId,
    int page = 1,
    int pageSize = 10,
    bool reviewsOnly = true,
    ReviewSortOrder sortOrder = ReviewSortOrder.newest,
  }) async {
    if (userId.isEmpty) {
      return ProfileResult.failure('User ID is required');
    }
    try {
      final response = await _gigService.getUserRatings(
        gigv1.GetUserRatingsRequest(
          userId: userId,
          pagination: common.PaginationRequest(page: page, pageSize: pageSize),
          reviewsOnly: reviewsOnly,
          sortOrder: sortOrder == ReviewSortOrder.oldest
              ? gigv1.RatingSortOrder.RATING_SORT_ORDER_OLDEST
              : gigv1.RatingSortOrder.RATING_SORT_ORDER_NEWEST,
        ),
      );

      final reviews = response.ratings
          .map((rating) {
            final rater = rating.rater;
            final displayName = userFullNameOrUsername(
              displayName: rater.displayName,
              username: rater.username,
              fallback: 'Anonymous',
            );
            final media = rating.media
                .map(
                  (item) => ReviewMediaAttachment(
                    id: item.id,
                    type:
                        item.kind ==
                            gigv1.ReviewMediaKind.REVIEW_MEDIA_KIND_VIDEO
                        ? ReviewMediaType.video
                        : ReviewMediaType.image,
                    sourceUrl: item.sourceUrl.trim(),
                    thumbnailUrl: item.thumbnailUrl.trim(),
                    mimeType: item.mimeType.trim(),
                    width: item.width,
                    height: item.height,
                    durationMs: item.durationMs.toInt(),
                    sortOrder: item.sortOrder,
                  ),
                )
                .toList(growable: false);
            return Review(
              id: rating.id,
              gigId: rating.gigId,
              reviewerUserId: rater.userId.trim().isNotEmpty
                  ? rater.userId.trim()
                  : rating.raterId.trim(),
              ratedUserId: rating.ratedUserId.trim(),
              reviewerName: displayName,
              reviewerUsername: rater.username.trim().isEmpty
                  ? null
                  : rater.username.trim(),
              reviewerAvatarUrl: rater.avatarUrl.trim().isEmpty
                  ? null
                  : rater.avatarUrl.trim(),
              score: rating.score,
              createdAt: DateTime.fromMillisecondsSinceEpoch(
                rating.createdAt.toInt() * 1000,
                isUtc: true,
              ).toLocal(),
              updatedAt: DateTime.fromMillisecondsSinceEpoch(
                rating.updatedAt.toInt() * 1000,
                isUtc: true,
              ).toLocal(),
              reviewText: rating.reviewText.trim(),
              media: media,
              feedback: ReviewFeedback(
                helpfulCount: rating.feedback.helpfulCount,
                notHelpfulCount: rating.feedback.notHelpfulCount,
                viewerVote:
                    rating.feedback.viewerVote ==
                        gigv1.RatingFeedbackVote.RATING_FEEDBACK_VOTE_HELPFUL
                    ? ReviewFeedbackVote.helpful
                    : rating.feedback.viewerVote ==
                          gigv1
                              .RatingFeedbackVote
                              .RATING_FEEDBACK_VOTE_NOT_HELPFUL
                    ? ReviewFeedbackVote.notHelpful
                    : ReviewFeedbackVote.none,
              ),
              permissions: ReviewViewerPermissions(
                canEdit: rating.viewerPermissions.canEdit,
                canDelete: rating.viewerPermissions.canDelete,
                canVote: rating.viewerPermissions.canVote,
                canReport: rating.viewerPermissions.canReport,
              ),
            );
          })
          .toList(growable: false);

      return ProfileResult.success(
        ReviewPage(
          reviews: reviews,
          hasNext: response.pagination.hasNext,
          totalItems: response.pagination.totalItems.toInt(),
        ),
      );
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
      final futures = await Future.wait<Object>([
        _userService.getUser(GetUserRequest(id: userId)),
        () async {
          try {
            return await _feedService.getCreatorFeed(
              feedv1.GetCreatorFeedRequest(
                creatorId: userId,
                pagination: common.PaginationRequest(page: 1, pageSize: 1),
              ),
            );
          } catch (_) {
            return feedv1.GetCreatorFeedResponse();
          }
        }(),
        () async {
          try {
            return await _gigService.getUserRatingSummary(
              gigv1.GetUserRatingSummaryRequest(userId: userId),
            );
          } catch (_) {
            return gigv1.GetUserRatingSummaryResponse(
              summary: gigv1.UserRatingSummary(),
            );
          }
        }(),
        () async {
          try {
            return await _gigService.getUserGigSummary(
              gigv1.GetUserGigSummaryRequest(userId: userId),
            );
          } catch (_) {
            return gigv1.GetUserGigSummaryResponse(
              summary: gigv1.UserGigSummary(),
            );
          }
        }(),
      ]);
      final user = (futures[0] as GetUserResponse).user;
      final creatorFeed = futures[1] as feedv1.GetCreatorFeedResponse;
      final ratingSummary =
          (futures[2] as gigv1.GetUserRatingSummaryResponse).summary;
      final gigSummary =
          (futures[3] as gigv1.GetUserGigSummaryResponse).summary;
      final postsCount = creatorFeed.hasPagination()
          ? creatorFeed.pagination.totalItems.toInt()
          : creatorFeed.items.length;
      final displayName = [
        user.firstName,
        user.lastName,
      ].where((s) => s.isNotEmpty).join(' ').trim();
      final data = ViewerProfileData(
        userId: user.id,
        username: user.username,
        displayName: displayName.isEmpty ? user.username : displayName,
        bio: user.bio.isNotEmpty ? user.bio : null,
        avatarUrl: user.avatarUrl.isNotEmpty ? user.avatarUrl : null,
        followersCount: user.followerCount.toString(),
        postsCount: postsCount.toString(),
        rating: ratingSummary.avgRating.toStringAsFixed(1),
        gigsCount: gigSummary.gigsCount.toString(),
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
      if (await _storage.getUserId() == null) {
        return ProfileResult.failure('User not logged in');
      }

      final request = FollowUserRequest(targetUserId: followingId);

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
      if (await _storage.getUserId() == null) {
        return ProfileResult.failure('User not logged in');
      }

      final request = UnfollowUserRequest(targetUserId: followingId);

      final response = await _userService.unfollowUser(request);
      return ProfileResult.success(response);
    } on ConnectException catch (e) {
      return ProfileResult.failure(e.message);
    } catch (e) {
      return ProfileResult.failure(_extractErrorMessage(e));
    }
  }

  /// Search users
  Future<ProfileResult<SearchUsersResponse>> searchUsers(String query) async {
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

  Future<ProfileResult<GetUserByUsernameResponse>> getUserByUsername(
    String username,
  ) async {
    try {
      final normalized = username.trim();
      if (normalized.isEmpty) {
        return ProfileResult.failure('Username is required');
      }
      final response = await _userService.getUserByUsername(
        GetUserByUsernameRequest(username: normalized),
      );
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
