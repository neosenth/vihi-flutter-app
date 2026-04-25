import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vihi_api/user/v1/user.pb.dart';

import '../../data/repositories/onboarding_repository.dart';
import '../../../../shared/providers/auth_state_provider.dart';

/// Onboarding step (3 steps total)
enum OnboardingStep { name, dateOfBirth, profilePicture }

/// Onboarding state
class OnboardingState {
  final OnboardingStep currentStep;
  final bool isLoading;
  final String? error;

  final String? firstName;
  final String? lastName;
  final String? dateOfBirth;
  final String? username;
  final String? avatarUrl;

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

/// Onboarding notifier (Riverpod 3 Notifier)
class OnboardingNotifier extends Notifier<OnboardingState> {
  @override
  OnboardingState build() => const OnboardingState();

  Future<bool> saveName(String firstName, String lastName) async {
    state = state.copyWith(
      isLoading: false,
      error: null,
      firstName: firstName,
      lastName: lastName,
      currentStep: OnboardingStep.dateOfBirth,
    );
    return true;
  }

  Future<bool> saveDateOfBirth(String dob) async {
    state = state.copyWith(
      isLoading: false,
      error: null,
      dateOfBirth: dob,
      currentStep: OnboardingStep.profilePicture,
    );
    return true;
  }

  void setCurrentStep(OnboardingStep step) {
    state = state.copyWith(currentStep: step);
  }

  void saveUsernameDraft(String username) {
    state = state.copyWith(username: username);
  }

  Future<bool> saveProfilePicture({
    required String username,
    dynamic imageFile,
  }) async {
    return submitOnboarding(
      firstName: state.firstName ?? '',
      lastName: state.lastName ?? '',
      dateOfBirth: state.dateOfBirth ?? '',
      username: username,
      imageFile: imageFile,
    );
  }

  Future<bool> submitOnboarding({
    required String firstName,
    required String lastName,
    required String dateOfBirth,
    required String username,
    dynamic imageFile,
  }) async {
    if (state.isLoading) return false;

    state = state.copyWith(isLoading: true, error: null, username: username);

    final repository = ref.read(onboardingRepositoryProvider);
    final authStateNotifier = ref.read(authStateProvider.notifier);
    final displayName = '$firstName $lastName'.trim();

    final profileResult = await repository.updateProfile(
      firstName: firstName,
      lastName: lastName,
      dateOfBirth: dateOfBirth,
    );
    if (!profileResult.isSuccess) {
      state = state.copyWith(
        isLoading: false,
        error: profileResult.error,
        firstName: firstName,
        lastName: lastName,
        dateOfBirth: dateOfBirth,
      );
      return false;
    }

    String? newAvatarUrl = state.avatarUrl;

    if (imageFile != null) {
      final uploadResult = await repository.uploadAvatar(imageFile);
      if (!uploadResult.isSuccess) {
        state = state.copyWith(isLoading: false, error: uploadResult.error);
        return false;
      }
      newAvatarUrl = uploadResult.data!.avatarUrl;
      state = state.copyWith(avatarUrl: newAvatarUrl);
    }

    final usernameResult = await repository.updateUsername(username);
    if (!usernameResult.isSuccess) {
      state = state.copyWith(isLoading: false, error: usernameResult.error);
      return false;
    }

    await authStateNotifier.updateUserProfile(
      displayName: displayName,
      username: username,
      avatarUrl: newAvatarUrl,
    );

    await authStateNotifier.completeOnboarding();

    state = state.copyWith(isLoading: false);
    return true;
  }

  Future<bool> checkUsername(String username) async {
    final repository = ref.read(onboardingRepositoryProvider);
    final result = await repository.checkUsernameAvailability(username);
    return result.isSuccess && result.data?.available == true;
  }

  Future<void> completeOnboarding() async {
    await ref.read(authStateProvider.notifier).completeOnboarding();
  }

  void clearError() {
    state = state.copyWith(error: null);
  }
}

/// Provider for onboarding
final onboardingProvider =
    NotifierProvider<OnboardingNotifier, OnboardingState>(
      OnboardingNotifier.new,
    );
