import 'package:connectrpc/connect.dart';
import 'package:flutter/foundation.dart' show TargetPlatform;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vihi_api/notification/v1/notification.pb.dart' as notif;
import 'package:vihi_api/notification/v1/notification.connect.client.dart';
import 'package:vihi_api/user/v1/user.pb.dart';
import 'package:vihi_api/user/v1/user.connect.client.dart';

import '../../../../core/device/app_device_metadata.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/storage/auth_storage.dart';
import '../../../../core/services/telemetry_service.dart';

/// Result wrapper for auth operations
class AuthResult<T> {
  final T? data;
  final String? error;
  final bool isSuccess;

  AuthResult.success(this.data) : error = null, isSuccess = true;

  AuthResult.failure(this.error) : data = null, isSuccess = false;
}

/// Auth repository for handling authentication operations
class AuthRepository {
  final Transport _transport;
  final AuthStorage _storage;
  final AppDeviceMetadataService _deviceMetadata;

  AuthRepository(this._transport, this._storage, this._deviceMetadata);

  /// Create a new UserServiceClient for API calls
  UserServiceClient get _userService => UserServiceClient(_transport);

  NotificationServiceClient get _notificationService =>
      NotificationServiceClient(_transport);

  /// Register FCM token with notification service. Only runs when user is logged in.
  Future<AuthResult<void>> updateFcmToken(String token) async {
    try {
      final fcmToken = token.trim();
      if (fcmToken.isEmpty) {
        return AuthResult.success(null);
      }
      final userId = await _storage.getUserId();
      if (userId == null || userId.isEmpty) {
        return AuthResult.success(null);
      }
      final metadata = await _deviceMetadata.load();
      final deviceType = _notificationDeviceType(metadata.targetPlatform);
      final request = notif.RegisterDeviceRequest(
        fcmToken: fcmToken,
        deviceType: deviceType,
        deviceName: metadata.deviceName,
        appVersion: metadata.appVersion,
      );
      final response = await _notificationService.registerDevice(request);
      if (response.deviceId.isNotEmpty) {
        await _storage.setNotificationDeviceId(response.deviceId);
      }
      return AuthResult.success(null);
    } on ConnectException catch (e) {
      return AuthResult.failure(e.message);
    } catch (e) {
      return AuthResult.failure(e.toString());
    }
  }

  /// Send OTP to phone number
  Future<AuthResult<SendPhoneLoginOTPResponse>> sendPhoneLoginOTP(
    String phoneNumber,
  ) async {
    try {
      final request = SendPhoneLoginOTPRequest(phone: phoneNumber);
      final response = await _userService.sendPhoneLoginOTP(request);
      return AuthResult.success(response);
    } on ConnectException catch (e) {
      return AuthResult.failure(e.message);
    } catch (e) {
      return AuthResult.failure(_extractErrorMessage(e));
    }
  }

  /// Verify OTP and login/register
  Future<AuthResult<VerifyPhoneLoginOTPResponse>> verifyPhoneLoginOTP({
    required String phoneNumber,
    required String code,
  }) async {
    try {
      final metadata = await _deviceMetadata.load();

      final request = VerifyPhoneLoginOTPRequest(
        phone: phoneNumber,
        code: code,
        deviceId: metadata.installDeviceId,
        deviceName: metadata.deviceName,
      );

      final response = await _userService.verifyPhoneLoginOTP(request);

      // Build display name from first + last name
      final displayName = [
        response.user.firstName,
        response.user.lastName,
      ].where((s) => s.isNotEmpty).join(' ');

      // Save auth data including user profile
      await _storage.saveAuthData(
        accessToken: response.accessToken,
        refreshToken: response.refreshToken,
        userId: response.user.id,
        expiresAt: response.expiresAt.toInt(),
        isNewUser: response.isNewUser,
        username: response.user.username.isNotEmpty
            ? response.user.username
            : null,
        displayName: displayName.isNotEmpty ? displayName : null,
        avatarUrl: response.user.avatarUrl.isNotEmpty
            ? response.user.avatarUrl
            : null,
      );

      return AuthResult.success(response);
    } on ConnectException catch (e) {
      return AuthResult.failure(e.message);
    } catch (e) {
      return AuthResult.failure(_extractErrorMessage(e));
    }
  }

  /// Google OAuth authentication
  Future<AuthResult<GoogleAuthResponse>> googleAuth(String idToken) async {
    try {
      final metadata = await _deviceMetadata.load();

      final request = GoogleAuthRequest(
        idToken: idToken,
        deviceId: metadata.installDeviceId,
        deviceName: metadata.deviceName,
      );

      final response = await _userService.googleAuth(request);

      // Build display name from first + last name
      final displayName = [
        response.user.firstName,
        response.user.lastName,
      ].where((s) => s.isNotEmpty).join(' ');

      // Save auth data including user profile
      await _storage.saveAuthData(
        accessToken: response.accessToken,
        refreshToken: response.refreshToken,
        userId: response.user.id,
        expiresAt: response.expiresAt.toInt(),
        isNewUser: response.isNewUser,
        username: response.user.username.isNotEmpty
            ? response.user.username
            : null,
        displayName: displayName.isNotEmpty ? displayName : null,
        avatarUrl: response.user.avatarUrl.isNotEmpty
            ? response.user.avatarUrl
            : null,
      );

      return AuthResult.success(response);
    } on ConnectException catch (e) {
      return AuthResult.failure(e.message);
    } catch (e) {
      return AuthResult.failure(_extractErrorMessage(e));
    }
  }

  /// Best-effort remote logout: unregister push device and revoke refresh token.
  ///
  /// Local storage and app state teardown are handled by the session teardown
  /// coordinator so both manual logout and forced logout use the same cleanup.
  Future<AuthResult<bool>> logout() async {
    try {
      final deviceId = await _storage.getNotificationDeviceId();
      final userId = await _storage.getUserId();
      if (deviceId != null &&
          deviceId.isNotEmpty &&
          userId != null &&
          userId.isNotEmpty) {
        try {
          await _notificationService.unregisterDevice(
            notif.UnregisterDeviceRequest(deviceId: deviceId),
          );
        } catch (e, st) {
          await TelemetryService.instance.recordNonFatal(
            e,
            st,
            reason: 'unregisterDevice failed during logout',
          );
          // Don't block logout; device may already be removed
        }
      }
      final refreshToken = await _storage.getRefreshToken();
      if (refreshToken != null && refreshToken.isNotEmpty) {
        await _userService.logout(LogoutRequest(refreshToken: refreshToken));
      }
      return AuthResult.success(true);
    } on ConnectException catch (e, st) {
      await TelemetryService.instance.recordNonFatal(
        e,
        st,
        reason: 'remote logout failed',
      );
      return AuthResult.failure(e.message);
    } catch (e, st) {
      await TelemetryService.instance.recordNonFatal(
        e,
        st,
        reason: 'remote logout failed',
      );
      return AuthResult.failure(_extractErrorMessage(e));
    }
  }

  /// Refresh token
  Future<AuthResult<RefreshTokenResponse>> refreshToken() async {
    try {
      final refreshToken = await _storage.getRefreshToken();
      if (refreshToken == null) {
        return AuthResult.failure('No refresh token available');
      }

      final request = RefreshTokenRequest(refreshToken: refreshToken);
      final response = await _userService.refreshToken(request);

      // Update stored tokens
      await _storage.setAccessToken(response.accessToken);
      await _storage.setRefreshToken(response.refreshToken);
      await _storage.setExpiresAt(
        DateTime.fromMillisecondsSinceEpoch(response.expiresAt.toInt() * 1000),
      );

      return AuthResult.success(response);
    } on ConnectException catch (e) {
      return AuthResult.failure(e.message);
    } catch (e) {
      return AuthResult.failure(_extractErrorMessage(e));
    }
  }

  /// Get current user
  Future<AuthResult<GetMeResponse>> getMe() async {
    try {
      final response = await _userService.getMe(GetMeRequest());
      return AuthResult.success(response);
    } on ConnectException catch (e) {
      return AuthResult.failure(e.message);
    } catch (e) {
      return AuthResult.failure(_extractErrorMessage(e));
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

/// Provider for AuthRepository
final authRepositoryProvider = Provider<AuthRepository>((ref) {
  final transport = ref.watch(transportProvider);
  final storage = ref.watch(authStorageProvider);
  final deviceMetadata = ref.watch(appDeviceMetadataProvider);
  return AuthRepository(transport, storage, deviceMetadata);
});

notif.DeviceType _notificationDeviceType(TargetPlatform platform) {
  return switch (platform) {
    TargetPlatform.android => notif.DeviceType.DEVICE_TYPE_ANDROID,
    TargetPlatform.iOS => notif.DeviceType.DEVICE_TYPE_IOS,
    _ => notif.DeviceType.DEVICE_TYPE_WEB,
  };
}
