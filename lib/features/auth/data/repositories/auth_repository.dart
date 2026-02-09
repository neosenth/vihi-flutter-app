import 'package:connectrpc/connect.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vihi_api/user/v1/user.pb.dart';
import 'package:vihi_api/user/v1/user.connect.client.dart';
import 'package:uuid/uuid.dart';

import '../../../../core/network/api_client.dart';
import '../../../../core/storage/auth_storage.dart';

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

  AuthRepository(this._transport, this._storage);

  /// Create a new UserServiceClient for API calls
  UserServiceClient get _userService => UserServiceClient(_transport);

  /// Update FCM Token
  Future<AuthResult<void>> updateFcmToken(String token) async {
    try {
      // Avoid logging sensitive identifiers like device tokens.
      // TODO: Call actual API when available, e.g.:
      // await _userService.updateUser(UpdateUserRequest(fcmToken: token));
      return AuthResult.success(null);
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
      // Generate device ID if not exists
      final deviceId = const Uuid().v4();
      final deviceName = 'Flutter App'; // Could detect device info here

      final request = VerifyPhoneLoginOTPRequest(
        phone: phoneNumber,
        code: code,
        deviceId: deviceId,
        deviceName: deviceName,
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
      final deviceId = const Uuid().v4();
      final deviceName = 'Flutter App';

      final request = GoogleAuthRequest(
        idToken: idToken,
        deviceId: deviceId,
        deviceName: deviceName,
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

  /// Logout
  Future<AuthResult<bool>> logout() async {
    try {
      final refreshToken = await _storage.getRefreshToken();
      if (refreshToken != null) {
        await _userService.logout(LogoutRequest(refreshToken: refreshToken));
      }
      await _storage.clearAll();
      return AuthResult.success(true);
    } catch (e) {
      // Still clear local storage even if logout API fails
      await _storage.clearAll();
      return AuthResult.success(true);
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
  return AuthRepository(transport, storage);
});
