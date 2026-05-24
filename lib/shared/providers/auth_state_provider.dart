import 'dart:async';

import 'package:fixnum/fixnum.dart' as fixnum;
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vihi_api/user/v1/user.pb.dart';

import '../../core/network/api_client.dart';
import '../../core/services/notification_service.dart';
import '../../core/storage/auth_storage.dart';

/// Authentication state
enum AuthStatus {
  initial,
  unauthenticated,
  authenticated,
  onboarding,
  deletionPending,
}

/// Authentication state class
class AuthState {
  final AuthStatus status;
  final User? user;
  final String? username;
  final String? displayName;
  final String? avatarUrl;
  final bool isNewUser;
  final bool onboardingCompleted;
  final String? errorMessage;

  const AuthState({
    this.status = AuthStatus.initial,
    this.user,
    this.username,
    this.displayName,
    this.avatarUrl,
    this.isNewUser = false,
    this.onboardingCompleted = false,
    this.errorMessage,
  });

  AuthState copyWith({
    AuthStatus? status,
    User? user,
    String? username,
    String? displayName,
    String? avatarUrl,
    bool? isNewUser,
    bool? onboardingCompleted,
    String? errorMessage,
  }) {
    return AuthState(
      status: status ?? this.status,
      user: user ?? this.user,
      username: username ?? this.username,
      displayName: displayName ?? this.displayName,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      isNewUser: isNewUser ?? this.isNewUser,
      onboardingCompleted: onboardingCompleted ?? this.onboardingCompleted,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }
}

/// Auth state notifier (Riverpod 3 AsyncNotifier – async initial load from storage)
class AuthStateNotifier extends AsyncNotifier<AuthState> {
  AuthStorage get _storage => ref.read(authStorageProvider);

  @override
  Future<AuthState> build() async {
    // If access token expired but refresh token exists, attempt refresh first
    final refreshToken = await _storage.getRefreshToken();
    final expiresAt = await _storage.getExpiresAt();
    final accessToken = await _storage.getAccessToken();

    final accessExpired =
        accessToken == null ||
        accessToken.isEmpty ||
        expiresAt == null ||
        expiresAt.isBefore(DateTime.now());

    if (refreshToken != null && refreshToken.isNotEmpty && accessExpired) {
      final tokenRefreshService = ref.read(tokenRefreshServiceProvider);
      final refreshed = await tokenRefreshService.refreshToken();
      if (!refreshed) {
        return const AuthState(status: AuthStatus.unauthenticated);
      }
    }

    // Keep logs non-sensitive.
    final isLoggedIn = await _storage.isLoggedIn();

    if (!isLoggedIn) {
      return const AuthState(status: AuthStatus.unauthenticated);
    }

    final onboardingCompleted = await _storage.getOnboardingCompleted();
    final isNewUser = await _storage.getIsNewUser();
    final userId = await _storage.getUserId();
    final username = await _storage.getUsername();
    final displayName = await _storage.getDisplayName();
    final avatarUrl = await _storage.getAvatarUrl();
    final deletionPending = await _storage.getDeletionPending();
    final deletionScheduledAt = await _storage.getDeletionScheduledAt();

    final user = userId != null
        ? User(id: userId, username: username ?? '', avatarUrl: avatarUrl ?? '')
        : null;
    if (user != null) {
      user.deletionPending = deletionPending;
      if (deletionScheduledAt != null) {
        user.deletionScheduledAt = fixnum.Int64(deletionScheduledAt);
      }
    }

    if (deletionPending) {
      return AuthState(
        status: AuthStatus.deletionPending,
        user: user,
        username: username,
        displayName: displayName,
        avatarUrl: avatarUrl,
        onboardingCompleted: onboardingCompleted,
        isNewUser: isNewUser,
      );
    }

    final hasIncompleteProfile =
        (displayName == null || displayName.isEmpty) ||
        (username == null || username.isEmpty);
    final needsOnboarding =
        (isNewUser || hasIncompleteProfile) && !onboardingCompleted;

    if (needsOnboarding) {
      return AuthState(
        status: AuthStatus.onboarding,
        isNewUser: true,
        user: user,
        onboardingCompleted: false,
        username: username,
        displayName: displayName,
        avatarUrl: avatarUrl,
      );
    } else {
      return AuthState(
        status: AuthStatus.authenticated,
        onboardingCompleted: true,
        user: user,
        username: username,
        displayName: displayName,
        avatarUrl: avatarUrl,
      );
    }
  }

  Future<void> setAuthenticated({
    required User user,
    required bool isNewUser,
  }) async {
    final displayName = [
      user.firstName,
      user.lastName,
    ].where((s) => s.isNotEmpty).join(' ');

    await _storage.setDeletionPending(user.deletionPending);
    await _storage.setDeletionScheduledAt(user.deletionScheduledAt.toInt());

    if (user.deletionPending) {
      state = AsyncValue.data(
        state.value!.copyWith(
          status: AuthStatus.deletionPending,
          user: user,
          username: user.username,
          displayName: displayName.isNotEmpty ? displayName : null,
          avatarUrl: user.avatarUrl.isNotEmpty ? user.avatarUrl : null,
          isNewUser: false,
          onboardingCompleted: true,
        ),
      );
      return;
    }

    final needsOnboarding =
        isNewUser || user.firstName.isEmpty || user.username.isEmpty;

    if (needsOnboarding) {
      if (!isNewUser) {
        await _storage.setIsNewUser(true);
      }
      state = AsyncValue.data(
        state.value!.copyWith(
          status: AuthStatus.onboarding,
          user: user,
          username: user.username,
          displayName: displayName.isNotEmpty ? displayName : null,
          avatarUrl: user.avatarUrl.isNotEmpty ? user.avatarUrl : null,
          isNewUser: true,
          onboardingCompleted: false,
        ),
      );
    } else {
      if (isNewUser) {
        await _storage.setIsNewUser(false);
      }
      state = AsyncValue.data(
        state.value!.copyWith(
          status: AuthStatus.authenticated,
          user: user,
          username: user.username,
          displayName: displayName.isNotEmpty ? displayName : null,
          avatarUrl: user.avatarUrl.isNotEmpty ? user.avatarUrl : null,
          isNewUser: false,
          onboardingCompleted: true,
        ),
      );
    }

    unawaited(NotificationService().requestPermissionAndRefreshToken());
  }

  Future<void> updateUserProfile({
    String? username,
    String? displayName,
    String? avatarUrl,
  }) async {
    await _storage.updateUserProfile(
      username: username,
      displayName: displayName,
      avatarUrl: avatarUrl,
    );
    state = AsyncValue.data(
      state.value!.copyWith(
        username: username,
        displayName: displayName,
        avatarUrl: avatarUrl,
      ),
    );
  }

  Future<void> completeOnboarding() async {
    await _storage.setOnboardingCompleted(true);
    await _storage.setIsNewUser(false);
    state = AsyncValue.data(
      state.value!.copyWith(
        status: AuthStatus.authenticated,
        onboardingCompleted: true,
        isNewUser: false,
      ),
    );
  }

  void setUnauthenticated() {
    debugPrint('DEBUG: AuthStateNotifier.setUnauthenticated called');
    state = const AsyncValue.data(
      AuthState(status: AuthStatus.unauthenticated),
    );
  }

  void setError(String message) {
    state = AsyncValue.data(state.value!.copyWith(errorMessage: message));
  }

  void clearError() {
    state = AsyncValue.data(state.value!.copyWith(errorMessage: null));
  }
}

/// Provider for auth state (exposes AsyncValue of AuthState)
final authStateProvider = AsyncNotifierProvider<AuthStateNotifier, AuthState>(
  AuthStateNotifier.new,
);
