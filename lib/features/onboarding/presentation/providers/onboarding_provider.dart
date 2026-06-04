import 'dart:math' as math;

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

  Future<bool> submitAccountSetup({
    required String displayName,
    required String dateOfBirth,
  }) async {
    if (state.isLoading) return false;

    final normalizedDisplayName = _normalizeDisplayName(displayName);
    if (normalizedDisplayName.length < 2) {
      state = state.copyWith(
        isLoading: false,
        error: 'onboarding_display_name_required',
      );
      return false;
    }

    state = state.copyWith(isLoading: true, error: null);

    final repository = ref.read(onboardingRepositoryProvider);
    final authStateNotifier = ref.read(authStateProvider.notifier);
    final splitName = _splitDisplayName(normalizedDisplayName);

    final profileResult = await repository.updateProfile(
      firstName: splitName.firstName,
      lastName: splitName.lastName,
      dateOfBirth: dateOfBirth,
    );
    if (!profileResult.isSuccess) {
      state = state.copyWith(
        isLoading: false,
        error: profileResult.error,
        firstName: splitName.firstName,
        lastName: splitName.lastName,
        dateOfBirth: dateOfBirth,
      );
      return false;
    }

    final username = await _generateAvailableUsername(normalizedDisplayName);
    if (username == null) {
      state = state.copyWith(
        isLoading: false,
        error: 'onboarding_username_auto_failed',
        firstName: splitName.firstName,
        lastName: splitName.lastName,
        dateOfBirth: dateOfBirth,
      );
      return false;
    }

    final usernameResult = await repository.updateUsername(username);
    if (!usernameResult.isSuccess) {
      state = state.copyWith(isLoading: false, error: usernameResult.error);
      return false;
    }

    await authStateNotifier.updateUserProfile(
      displayName: normalizedDisplayName,
      username: username,
    );

    await authStateNotifier.completeOnboarding();

    state = state.copyWith(
      isLoading: false,
      firstName: splitName.firstName,
      lastName: splitName.lastName,
      dateOfBirth: dateOfBirth,
      username: username,
    );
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

  String _normalizeDisplayName(String value) {
    return value.trim().replaceAll(RegExp(r'\s+'), ' ');
  }

  ({String firstName, String lastName}) _splitDisplayName(String displayName) {
    final parts = displayName
        .split(RegExp(r'\s+'))
        .where((part) => part.trim().isNotEmpty)
        .toList(growable: false);
    if (parts.isEmpty) return (firstName: displayName, lastName: '');
    if (parts.length == 1) return (firstName: parts.first, lastName: '');
    return (firstName: parts.first, lastName: parts.skip(1).join(' '));
  }

  String _usernameBaseFromDisplayName(String displayName) {
    final sanitized = displayName
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9]+'), '_')
        .replaceAll(RegExp(r'_+'), '_')
        .replaceAll(RegExp(r'^_+|_+$'), '');
    final base = sanitized.isEmpty ? 'vihi_user' : sanitized;
    final padded = base.length < 3 ? '${base}_vihi' : base;
    return padded.length > 24 ? padded.substring(0, 24) : padded;
  }

  Future<String?> _generateAvailableUsername(String displayName) async {
    final base = _usernameBaseFromDisplayName(displayName);
    final nowSuffix = DateTime.now().millisecondsSinceEpoch.toRadixString(36);
    final random = math.Random();
    final candidates = <String>[
      base,
      _withSuffix(base, nowSuffix.substring(math.max(0, nowSuffix.length - 4))),
      _withSuffix(base, '${random.nextInt(9000) + 1000}'),
      _withSuffix(base, '${random.nextInt(90000) + 10000}'),
      _withSuffix('vihi_user', nowSuffix),
    ];

    for (var i = 0; i < 6; i++) {
      candidates.add(_withSuffix(base, '${random.nextInt(900000) + 100000}'));
    }

    for (final candidate in candidates) {
      final available = await checkUsername(candidate);
      if (available) return candidate;
    }
    return null;
  }

  String _withSuffix(String base, String suffix) {
    final cleanSuffix = suffix.replaceAll(RegExp(r'[^a-z0-9]+'), '');
    final maxBaseLength = math.max(3, 29 - cleanSuffix.length);
    final trimmedBase = base.length > maxBaseLength
        ? base.substring(0, maxBaseLength).replaceAll(RegExp(r'_+$'), '')
        : base;
    return '${trimmedBase}_$cleanSuffix';
  }
}

/// Provider for onboarding
final onboardingProvider =
    NotifierProvider<OnboardingNotifier, OnboardingState>(
      OnboardingNotifier.new,
    );
