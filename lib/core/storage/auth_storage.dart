import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../services/app_shutdown_coordinator.dart';

/// Keys for secure storage
class AuthStorageKeys {
  static const String accessToken = 'access_token';
  static const String refreshToken = 'refresh_token';
  static const String userId = 'user_id';
  static const String username = 'username';
  static const String displayName = 'display_name';
  static const String avatarUrl = 'avatar_url';
  static const String expiresAt = 'expires_at';
  static const String isNewUser = 'is_new_user';
  static const String onboardingCompleted = 'onboarding_completed';
  static const String deletionPending = 'deletion_pending';
  static const String deletionScheduledAt = 'deletion_scheduled_at';
  static const String mediaToken = 'media_token';
  static const String notificationDeviceId = 'notification_device_id';
  static const String installDeviceId = 'install_device_id';
  // Set ONLY when the user explicitly taps "Browse without logging in"; cleared
  // on login AND on logout/clearAll. Drives AuthStatus.guest, but a usable
  // session always wins (see AuthStateNotifier precedence).
  static const String guestOptIn = 'guest_opt_in';
  // A single-consume in-app route to resume after the guest logs in (the login
  // wall fires at add-to-cart, then we bring the user back to finish). Stored as
  // a go_router location string (path + query); read-then-cleared exactly once.
  static const String pendingResumeRoute = 'pending_resume_route';
}

/// Secure storage for auth tokens and user data
class AuthStorage {
  final FlutterSecureStorage _storage;

  AuthStorage(this._storage);

  bool get _shouldBlockPlatformStorage =>
      AppShutdownCoordinator.instance.isShuttingDown;

  Future<T> _readGuarded<T>(T fallback, Future<T> Function() action) async {
    if (_shouldBlockPlatformStorage) {
      return fallback;
    }
    try {
      return await action();
    } catch (_) {
      if (_shouldBlockPlatformStorage) {
        return fallback;
      }
      rethrow;
    }
  }

  Future<void> _writeGuarded(Future<void> Function() action) async {
    if (_shouldBlockPlatformStorage) {
      return;
    }
    try {
      await action();
    } catch (_) {
      if (!_shouldBlockPlatformStorage) {
        rethrow;
      }
    }
  }

  // Access Token
  Future<String?> getAccessToken() async {
    return _readGuarded(
      null,
      () => _storage.read(key: AuthStorageKeys.accessToken),
    );
  }

  Future<void> setAccessToken(String token) async {
    await _writeGuarded(
      () => _storage.write(key: AuthStorageKeys.accessToken, value: token),
    );
  }

  // Refresh Token
  Future<String?> getRefreshToken() async {
    return _readGuarded(
      null,
      () => _storage.read(key: AuthStorageKeys.refreshToken),
    );
  }

  Future<void> setRefreshToken(String token) async {
    await _writeGuarded(
      () => _storage.write(key: AuthStorageKeys.refreshToken, value: token),
    );
  }

  // User ID
  Future<String?> getUserId() async {
    return _readGuarded(null, () => _storage.read(key: AuthStorageKeys.userId));
  }

  Future<void> setUserId(String userId) async {
    await _writeGuarded(
      () => _storage.write(key: AuthStorageKeys.userId, value: userId),
    );
  }

  // Username
  Future<String?> getUsername() async {
    return _readGuarded(
      null,
      () => _storage.read(key: AuthStorageKeys.username),
    );
  }

  Future<void> setUsername(String username) async {
    await _writeGuarded(
      () => _storage.write(key: AuthStorageKeys.username, value: username),
    );
  }

  // Display Name
  Future<String?> getDisplayName() async {
    return _readGuarded(
      null,
      () => _storage.read(key: AuthStorageKeys.displayName),
    );
  }

  Future<void> setDisplayName(String displayName) async {
    await _writeGuarded(
      () =>
          _storage.write(key: AuthStorageKeys.displayName, value: displayName),
    );
  }

  // Avatar URL
  Future<String?> getAvatarUrl() async {
    return _readGuarded(
      null,
      () => _storage.read(key: AuthStorageKeys.avatarUrl),
    );
  }

  Future<void> setAvatarUrl(String avatarUrl) async {
    await _writeGuarded(
      () => _storage.write(key: AuthStorageKeys.avatarUrl, value: avatarUrl),
    );
  }

  // Token Expiry
  Future<DateTime?> getExpiresAt() async {
    final value = await _readGuarded(
      null,
      () => _storage.read(key: AuthStorageKeys.expiresAt),
    );
    if (value == null) return null;
    return DateTime.fromMillisecondsSinceEpoch(int.parse(value));
  }

  Future<void> setExpiresAt(DateTime expiresAt) async {
    await _writeGuarded(
      () => _storage.write(
        key: AuthStorageKeys.expiresAt,
        value: expiresAt.millisecondsSinceEpoch.toString(),
      ),
    );
  }

  // Is New User flag
  Future<bool> getIsNewUser() async {
    final value = await _readGuarded(
      null,
      () => _storage.read(key: AuthStorageKeys.isNewUser),
    );
    return value == 'true';
  }

  Future<void> setIsNewUser(bool isNewUser) async {
    await _writeGuarded(
      () => _storage.write(
        key: AuthStorageKeys.isNewUser,
        value: isNewUser.toString(),
      ),
    );
  }

  // Onboarding completed flag
  Future<bool> getOnboardingCompleted() async {
    final value = await _readGuarded(
      null,
      () => _storage.read(key: AuthStorageKeys.onboardingCompleted),
    );
    return value == 'true';
  }

  Future<void> setOnboardingCompleted(bool completed) async {
    await _writeGuarded(
      () => _storage.write(
        key: AuthStorageKeys.onboardingCompleted,
        value: completed.toString(),
      ),
    );
  }

  // "Browse without logging in" opt-in. Persisted so a guest stays a guest
  // across restarts; cleared on login and on logout (clearAll).
  Future<bool> getGuestOptIn() async {
    final value = await _readGuarded(
      null,
      () => _storage.read(key: AuthStorageKeys.guestOptIn),
    );
    return value == 'true';
  }

  Future<void> setGuestOptIn(bool optedIn) async {
    await _writeGuarded(
      () => _storage.write(
        key: AuthStorageKeys.guestOptIn,
        value: optedIn.toString(),
      ),
    );
  }

  // Single-consume "resume after login" route. The guest login wall persists the
  // route to come back to (e.g. re-open a pro's slot picker); the shell consumes
  // it once after the user authenticates and lands on Home.
  Future<String?> getPendingResumeRoute() async {
    return _readGuarded(
      null,
      () => _storage.read(key: AuthStorageKeys.pendingResumeRoute),
    );
  }

  Future<void> setPendingResumeRoute(String route) async {
    await _writeGuarded(
      () => _storage.write(
        key: AuthStorageKeys.pendingResumeRoute,
        value: route,
      ),
    );
  }

  Future<void> clearPendingResumeRoute() async {
    await _writeGuarded(
      () => _storage.delete(key: AuthStorageKeys.pendingResumeRoute),
    );
  }

  // Account deletion grace-period state
  Future<bool> getDeletionPending() async {
    final value = await _readGuarded(
      null,
      () => _storage.read(key: AuthStorageKeys.deletionPending),
    );
    return value == 'true';
  }

  Future<void> setDeletionPending(bool pending) async {
    await _writeGuarded(
      () => _storage.write(
        key: AuthStorageKeys.deletionPending,
        value: pending.toString(),
      ),
    );
  }

  Future<int?> getDeletionScheduledAt() async {
    final value = await _readGuarded(
      null,
      () => _storage.read(key: AuthStorageKeys.deletionScheduledAt),
    );
    if (value == null || value.isEmpty) return null;
    return int.tryParse(value);
  }

  Future<void> setDeletionScheduledAt(int? scheduledAt) async {
    await _writeGuarded(() async {
      if (scheduledAt == null || scheduledAt <= 0) {
        await _storage.delete(key: AuthStorageKeys.deletionScheduledAt);
      } else {
        await _storage.write(
          key: AuthStorageKeys.deletionScheduledAt,
          value: scheduledAt.toString(),
        );
      }
    });
  }

  // Media Playback Token (vihi_media_token)
  Future<String?> getMediaToken() async {
    return _readGuarded(
      null,
      () => _storage.read(key: AuthStorageKeys.mediaToken),
    );
  }

  Future<void> setMediaToken(String token) async {
    await _writeGuarded(
      () => _storage.write(key: AuthStorageKeys.mediaToken, value: token),
    );
  }

  // Notification device ID (from RegisterDevice); cleared on logout so we can UnregisterDevice before clearAll.
  Future<String?> getNotificationDeviceId() async {
    return _readGuarded(
      null,
      () => _storage.read(key: AuthStorageKeys.notificationDeviceId),
    );
  }

  Future<void> setNotificationDeviceId(String deviceId) async {
    await _writeGuarded(
      () => _storage.write(
        key: AuthStorageKeys.notificationDeviceId,
        value: deviceId,
      ),
    );
  }

  // Stable app-install device ID. Preserved across logout; reset only on app data clear/reinstall.
  Future<String?> getInstallDeviceId() async {
    return _readGuarded(
      null,
      () => _storage.read(key: AuthStorageKeys.installDeviceId),
    );
  }

  Future<void> setInstallDeviceId(String deviceId) async {
    await _writeGuarded(
      () =>
          _storage.write(key: AuthStorageKeys.installDeviceId, value: deviceId),
    );
  }

  // Save all auth data at once
  Future<void> saveAuthData({
    required String accessToken,
    required String refreshToken,
    required String userId,
    required int expiresAt,
    required bool isNewUser,
    String? username,
    String? displayName,
    String? avatarUrl,
    bool deletionPending = false,
    int? deletionScheduledAt,
  }) async {
    await Future.wait([
      setAccessToken(accessToken),
      setRefreshToken(refreshToken),
      setUserId(userId),
      setExpiresAt(DateTime.fromMillisecondsSinceEpoch(expiresAt * 1000)),
      setIsNewUser(isNewUser),
      if (username != null) setUsername(username),
      if (displayName != null) setDisplayName(displayName),
      if (avatarUrl != null) setAvatarUrl(avatarUrl),
      setDeletionPending(deletionPending),
      setDeletionScheduledAt(deletionScheduledAt),
    ]);
  }

  // Update user profile data
  Future<void> updateUserProfile({
    String? username,
    String? displayName,
    String? avatarUrl,
  }) async {
    await Future.wait([
      if (username != null) setUsername(username),
      if (displayName != null) setDisplayName(displayName),
      if (avatarUrl != null) setAvatarUrl(avatarUrl),
    ]);
  }

  // Check if user is logged in
  Future<bool> isLoggedIn() async {
    final token = await getAccessToken();
    if (token == null) return false;

    final expiresAt = await getExpiresAt();
    if (expiresAt == null) return false;

    // Check if token is expired
    return expiresAt.isAfter(DateTime.now());
  }

  // Clear all auth data. Keep installDeviceId so future sessions on the same
  // app install can be correlated without creating a fresh login device ID.
  Future<void> clearAll() async {
    await _writeGuarded(
      () => Future.wait([
        _storage.delete(key: AuthStorageKeys.accessToken),
        _storage.delete(key: AuthStorageKeys.refreshToken),
        _storage.delete(key: AuthStorageKeys.userId),
        _storage.delete(key: AuthStorageKeys.username),
        _storage.delete(key: AuthStorageKeys.displayName),
        _storage.delete(key: AuthStorageKeys.avatarUrl),
        _storage.delete(key: AuthStorageKeys.expiresAt),
        _storage.delete(key: AuthStorageKeys.isNewUser),
        _storage.delete(key: AuthStorageKeys.onboardingCompleted),
        _storage.delete(key: AuthStorageKeys.deletionPending),
        _storage.delete(key: AuthStorageKeys.deletionScheduledAt),
        _storage.delete(key: AuthStorageKeys.mediaToken),
        _storage.delete(key: AuthStorageKeys.notificationDeviceId),
        // Explicit logout drops guest mode too — a returning user lands on the
        // login screen, not silently back in guest browsing.
        _storage.delete(key: AuthStorageKeys.guestOptIn),
        // Never resume a stale deferred action across a full logout.
        _storage.delete(key: AuthStorageKeys.pendingResumeRoute),
      ]),
    );
  }
}

/// Provider for FlutterSecureStorage
final secureStorageProvider = Provider<FlutterSecureStorage>((ref) {
  return const FlutterSecureStorage(
    aOptions: AndroidOptions(),
    iOptions: IOSOptions(
      accessibility: KeychainAccessibility.unlocked_this_device,
    ),
  );
});

/// Provider for AuthStorage
final authStorageProvider = Provider<AuthStorage>((ref) {
  final storage = ref.watch(secureStorageProvider);
  return AuthStorage(storage);
});
