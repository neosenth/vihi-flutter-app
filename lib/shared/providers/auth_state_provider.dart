import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vihi_api/user/v1/user.pb.dart';

import '../../core/storage/auth_storage.dart';

/// Authentication state
enum AuthStatus {
  initial,
  unauthenticated,
  authenticated,
  onboarding,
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

/// Auth state notifier
class AuthStateNotifier extends StateNotifier<AuthState> {
  final AuthStorage _storage;

  AuthStateNotifier(this._storage) : super(const AuthState()) {
    print('DEBUG: AuthStateNotifier CONSTRUCTED');
    _checkAuthStatus();
  }

  Future<void> _checkAuthStatus() async {
    final isLoggedIn = await _storage.isLoggedIn();

    if (!isLoggedIn) {
      state = state.copyWith(status: AuthStatus.unauthenticated);
      return;
    }

    final onboardingCompleted = await _storage.getOnboardingCompleted();
    final isNewUser = await _storage.getIsNewUser();
    final userId = await _storage.getUserId();
    final username = await _storage.getUsername();
    final displayName = await _storage.getDisplayName();
    final avatarUrl = await _storage.getAvatarUrl();

    print('DEBUG: AuthState stored userId: $userId');

    final user = userId != null
        ? User(id: userId, username: username ?? '', avatarUrl: avatarUrl ?? '')
        : null;
    print('DEBUG: AuthState user object: $user');

    // Check if user needs onboarding (new user OR incomplete profile)
    // We use display name OR username emptiness as proxy for incomplete profile
    final hasIncompleteProfile = (displayName == null || displayName.isEmpty) || 
        (username == null || username.isEmpty);
    final needsOnboarding = (isNewUser || hasIncompleteProfile) && !onboardingCompleted;

    if (needsOnboarding) {
      state = state.copyWith(
        status: AuthStatus.onboarding,
        isNewUser: true,
        user: user,
        onboardingCompleted: false,
        username: username,
        displayName: displayName,
        avatarUrl: avatarUrl,
      );
    } else {
      state = state.copyWith(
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
    // Build display name from first + last name
    final displayName = [user.firstName, user.lastName]
        .where((s) => s.isNotEmpty)
        .join(' ');

    // Check if user needs onboarding (new user OR incomplete profile)
    // We consider profile incomplete if first name OR username is missing
    final needsOnboarding = isNewUser || user.firstName.isEmpty || user.username.isEmpty;

    if (needsOnboarding) {
      // Ensure storage reflects "new user" status so next launch works correctly
      if (!isNewUser) {
        await _storage.setIsNewUser(true);
      }

      state = state.copyWith(
        status: AuthStatus.onboarding,
        user: user,
        username: user.username,
        displayName: displayName.isNotEmpty ? displayName : null,
        avatarUrl: user.avatarUrl.isNotEmpty ? user.avatarUrl : null,
        isNewUser: true,
        onboardingCompleted: false,
      );
    } else {
      // Ensure storage reflects "not new user" status
      if (isNewUser) {
        await _storage.setIsNewUser(false);
      }

      state = state.copyWith(
        status: AuthStatus.authenticated,
        user: user,
        username: user.username,
        displayName: displayName.isNotEmpty ? displayName : null,
        avatarUrl: user.avatarUrl.isNotEmpty ? user.avatarUrl : null,
        isNewUser: false,
        onboardingCompleted: true,
      );
    }
  }

  /// Update user profile after onboarding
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
    state = state.copyWith(
      username: username,
      displayName: displayName,
      avatarUrl: avatarUrl,
    );
  }

  Future<void> completeOnboarding() async {
    await _storage.setOnboardingCompleted(true);
    await _storage.setIsNewUser(false);
    state = state.copyWith(
      status: AuthStatus.authenticated,
      onboardingCompleted: true,
      isNewUser: false,
    );
  }

  Future<void> logout() async {
    print('DEBUG: AuthStateNotifier.logout called');
    await _storage.clearAll();
    state = const AuthState(status: AuthStatus.unauthenticated);
  }

  @override
  void dispose() {
    print('DEBUG: AuthStateNotifier DISPOSED');
    super.dispose();
  }

  void setError(String message) {
    state = state.copyWith(errorMessage: message);
  }

  void clearError() {
    state = state.copyWith(errorMessage: null);
  }
}

/// Provider for auth state
final authStateProvider = StateNotifierProvider<AuthStateNotifier, AuthState>((ref) {
  final storage = ref.watch(authStorageProvider);
  return AuthStateNotifier(storage);
});

