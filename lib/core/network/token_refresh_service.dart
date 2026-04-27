import 'dart:async';

import 'package:connectrpc/connect.dart';
import 'package:flutter/foundation.dart';
import 'package:vihi_api/user/v1/user.pb.dart';
import 'package:vihi_api/user/v1/user.connect.client.dart';

import '../services/app_shutdown_coordinator.dart';
import '../storage/auth_storage.dart';

const _tokenRefreshTimeout = Duration(seconds: 20);

/// Service responsible for handling token refresh operations.
/// This is separate from AuthRepository to avoid circular dependencies
/// with the interceptor.
class TokenRefreshService {
  final AuthStorage _storage;
  final Transport Function() _getTransport;
  final Future<void> Function() _onLogout;

  // Mutex to prevent concurrent refresh attempts
  Completer<bool>? _refreshCompleter;

  TokenRefreshService({
    required AuthStorage storage,
    required Transport Function() getTransport,
    required Future<void> Function() onLogout,
  }) : _storage = storage,
       _getTransport = getTransport,
       _onLogout = onLogout;

  /// Attempt to refresh the access token using the stored refresh token.
  /// Returns true if refresh was successful, false otherwise.
  /// This method is thread-safe and will serialize concurrent refresh attempts.
  Future<bool> refreshToken() async {
    if (AppShutdownCoordinator.instance.isShuttingDown) {
      return false;
    }
    // If already refreshing, wait for that to complete
    if (_refreshCompleter != null) {
      return await _refreshCompleter!.future;
    }

    _refreshCompleter = Completer<bool>();

    try {
      final refreshToken = await _storage.getRefreshToken();
      if (refreshToken == null || refreshToken.isEmpty) {
        _refreshCompleter!.complete(false);
        return false;
      }

      // Create a fresh transport without the auth interceptor for this call
      // to avoid infinite loops
      final transport = _getTransport();
      final userService = UserServiceClient(transport);

      final request = RefreshTokenRequest(refreshToken: refreshToken);
      final response = await userService
          .refreshToken(request)
          .timeout(_tokenRefreshTimeout);
      if (AppShutdownCoordinator.instance.isShuttingDown) {
        _refreshCompleter!.complete(false);
        return false;
      }

      // Save new tokens
      await _storage.setAccessToken(response.accessToken);
      await _storage.setRefreshToken(response.refreshToken);
      await _storage.setExpiresAt(
        DateTime.fromMillisecondsSinceEpoch(response.expiresAt.toInt() * 1000),
      );

      _refreshCompleter!.complete(true);
      return true;
    } on TimeoutException {
      debugPrint('DEBUG: TokenRefreshService refresh timed out');
      _refreshCompleter!.complete(false);
      return false;
    } on ConnectException catch (e) {
      // Refresh token is invalid/expired - need to logout
      if (e.code == Code.unauthenticated ||
          e.code == Code.permissionDenied ||
          e.code == Code.invalidArgument) {
        debugPrint(
          'DEBUG: TokenRefreshService triggering logout due to ${e.code}',
        );
        await logout();
      }
      _refreshCompleter!.complete(false);
      return false;
    } catch (e) {
      _refreshCompleter!.complete(false);
      return false;
    } finally {
      _refreshCompleter = null;
    }
  }

  /// Delegate logout to the shared teardown flow.
  Future<void> logout() async {
    if (AppShutdownCoordinator.instance.isShuttingDown) {
      return;
    }
    await _onLogout();
  }
}
