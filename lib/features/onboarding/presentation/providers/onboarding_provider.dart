import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vihi_api/user/v1/user.pb.dart';

import '../../data/repositories/onboarding_repository.dart';
import '../../../../shared/providers/auth_state_provider.dart';

/// Onboarding step (4 steps total)
enum OnboardingStep {
  name,
  dateOfBirth,
  profilePicture,
  permissions,
}

/// Onboarding state
class OnboardingState {
  final OnboardingStep currentStep;
  final bool isLoading;
  final String? error;
  
  // User data being collected
  final String? firstName;
  final String? lastName;
  final String? dateOfBirth;
  final String? username;
  final String? avatarUrl;
  
  // Follow suggestions
  final List<User> suggestions;
  final Set<String> followedIds;

  const OnboardingState({
    this.currentStep = OnboardingStep.name,
    this.isLoading = false,
    this.error,
    this.firstName,
    this.lastName,
    this.dateOfBirth,
    this.username,
    this.avatarUrl,
    this.suggestions = const [],
    this.followedIds = const {},
  });

  OnboardingState copyWith({
    OnboardingStep? currentStep,
    bool? isLoading,
    String? error,
    String? firstName,
    String? lastName,
    String? dateOfBirth,
    String? username,
    String? avatarUrl,
    List<User>? suggestions,
    Set<String>? followedIds,
  }) {
    return OnboardingState(
      currentStep: currentStep ?? this.currentStep,
      isLoading: isLoading ?? this.isLoading,
      error: error,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      dateOfBirth: dateOfBirth ?? this.dateOfBirth,
      username: username ?? this.username,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      suggestions: suggestions ?? this.suggestions,
      followedIds: followedIds ?? this.followedIds,
    );
  }

  int get currentStepIndex => currentStep.index;
  int get totalSteps => OnboardingStep.values.length;
}

/// Onboarding notifier
class OnboardingNotifier extends StateNotifier<OnboardingState> {
  final OnboardingRepository _repository;
  final AuthStateNotifier _authStateNotifier;

  OnboardingNotifier(this._repository, this._authStateNotifier)
      : super(const OnboardingState());

  /// Save name and proceed
  Future<bool> saveName(String firstName, String lastName) async {
    state = state.copyWith(
      isLoading: true,
      error: null,
      firstName: firstName,
      lastName: lastName,
    );

    final result = await _repository.updateProfile(
      firstName: firstName,
      lastName: lastName,
    );

    if (result.isSuccess) {
      // Update auth state with display name
      final displayName = '$firstName $lastName'.trim();
      await _authStateNotifier.updateUserProfile(displayName: displayName);

      state = state.copyWith(
        isLoading: false,
        currentStep: OnboardingStep.dateOfBirth,
      );
      return true;
    } else {
      state = state.copyWith(
        isLoading: false,
        error: result.error,
      );
      return false;
    }
  }

  /// Save date of birth and proceed
  Future<bool> saveDateOfBirth(String dob) async {
    state = state.copyWith(
      isLoading: true,
      error: null,
      dateOfBirth: dob,
    );

    final result = await _repository.updateProfile(dateOfBirth: dob);

    if (result.isSuccess) {
      state = state.copyWith(
        isLoading: false,
        currentStep: OnboardingStep.profilePicture,
      );
      return true;
    } else {
      state = state.copyWith(
        isLoading: false,
        error: result.error,
      );
      return false;
    }
  }

  /// Save profile picture and username
  Future<bool> saveProfilePicture({
    required String username,
    dynamic imageFile, // File from dart:io
  }) async {
    state = state.copyWith(
      isLoading: true,
      error: null,
      username: username,
    );

    String? newAvatarUrl;

    // 1. Upload avatar if provided
    if (imageFile != null) {
      final uploadResult = await _repository.uploadAvatar(imageFile);
      if (!uploadResult.isSuccess) {
        state = state.copyWith(
          isLoading: false,
          error: uploadResult.error,
        );
        return false;
      }
      newAvatarUrl = uploadResult.data!.avatarUrl;
      state = state.copyWith(avatarUrl: newAvatarUrl);
    }

    // 2. Update username
    final usernameResult = await _repository.updateUsername(username);
    if (!usernameResult.isSuccess) {
      state = state.copyWith(
        isLoading: false,
        error: usernameResult.error,
      );
      return false;
    }

    // Update auth state with username and avatar
    await _authStateNotifier.updateUserProfile(
      username: username,
      avatarUrl: newAvatarUrl,
    );

    state = state.copyWith(
      isLoading: false,
      currentStep: OnboardingStep.permissions,
    );
    return true;
  }


  // skipPermissions removed - permissions screen now completes onboarding

  /// Check username availability
  Future<bool> checkUsername(String username) async {
    final result = await _repository.checkUsernameAvailability(username);
    return result.isSuccess && result.data?.available == true;
  }

  /// Complete onboarding
  Future<void> completeOnboarding() async {
    await _authStateNotifier.completeOnboarding();
  }

  void clearError() {
    state = state.copyWith(error: null);
  }
}

/// Provider for onboarding
final onboardingProvider =
    StateNotifierProvider<OnboardingNotifier, OnboardingState>((ref) {
  final repository = ref.watch(onboardingRepositoryProvider);
  final authStateNotifier = ref.watch(authStateProvider.notifier);
  return OnboardingNotifier(repository, authStateNotifier);
});

