import 'dart:async';

import 'package:fixnum/fixnum.dart' as fixnum;
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vihi_api/user/v1/user.pb.dart';

import '../../core/network/api_client.dart';
import '../../core/services/guest_funnel_service.dart';
import '../../core/services/notification_service.dart';
import '../../core/storage/auth_storage.dart';

/// Authentication state
enum AuthStatus {
  initial,
  unauthenticated,
  // Explicitly chose "Browse without logging in" — no account, but allowed to
  // browse the catalog. A usable session always outranks this (see precedence
  // in [AuthStateNotifier.build] / main._determineInitialAuthStatus).
  guest,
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
        return _loggedOutState();
      }
    }

    // Keep logs non-sensitive.
    final isLoggedIn = await _storage.isLoggedIn();

    if (!isLoggedIn) {
      return _loggedOutState();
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

  /// Resolves the no-usable-session state: guest if the user explicitly opted
  /// into browsing, else unauthenticated. A usable/refreshable session is
  /// resolved BEFORE this is ever called, so a real account always wins.
  Future<AuthState> _loggedOutState() async {
    final isGuest = await _storage.getGuestOptIn();
    return AuthState(
      status: isGuest ? AuthStatus.guest : AuthStatus.unauthenticated,
    );
  }

  /// Enter "browse without logging in" — persists the opt-in so it survives
  /// restarts, and flips to the guest state. Only call from the explicit
  /// "Browse without logging in" action.
  Future<void> enterGuestMode() async {
    await _storage.setGuestOptIn(true);
    state = const AsyncValue.data(AuthState(status: AuthStatus.guest));
    ref.read(guestFunnelProvider).trackStageOnce(GuestFunnelEvents.enter);
  }

  Future<void> setAuthenticated({
    required User user,
    required bool isNewUser,
  }) async {
    // Capture guest status before clearing it: a guest who authenticates is a
    // funnel conversion. Logging in always clears guest mode — account wins.
    final wasGuest = await _storage.getGuestOptIn();
    await _storage.setGuestOptIn(false);
    if (wasGuest) {
      // Fire-and-forget: stitch device->account + emit guest_signup. The auth
      // token is already stored by the time setAuthenticated runs, so the
      // authed LinkGuestDevice call is authorized.
      unawaited(ref.read(guestFunnelProvider).trackConversion());
    }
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
    // Clear the persisted opt-in so this drop to logged-out (session death /
    // logout) is a clean unauthenticated state, not a lingering guest session.
    // The app's entry model then re-enters guest mode at the splash so the user
    // still lands on Home (see SplashScreen._handleResolvedAuthState) — but only
    // after the redirect routes through the splash, i.e. not silently here.
    unawaited(_storage.setGuestOptIn(false));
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
