import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../shared/providers/auth_state_provider.dart';
import '../../data/repositories/profile_repository.dart';

const int kDefaultGigRadiusKm = 15;
const List<int> kGigRadiusOptions = <int>[1, 5, 10, 15, 25, 50];

int normalizeGigRadiusKm(int gigRadiusKm) {
  if (gigRadiusKm <= 0) return kDefaultGigRadiusKm;
  return kGigRadiusOptions.reduce((closest, option) {
    final closestDistance = (closest - gigRadiusKm).abs();
    final optionDistance = (option - gigRadiusKm).abs();
    if (optionDistance < closestDistance) return option;
    if (optionDistance == closestDistance && option > closest) return option;
    return closest;
  });
}

class FeedDiscoverySettingsState {
  const FeedDiscoverySettingsState({
    this.showOnlyNearbyGigs = false,
    this.gigRadiusKm = kDefaultGigRadiusKm,
    this.isLoading = false,
    this.isSaving = false,
    this.error,
  });

  final bool showOnlyNearbyGigs;
  final int gigRadiusKm;
  final bool isLoading;
  final bool isSaving;
  final String? error;

  FeedDiscoverySettingsState copyWith({
    bool? showOnlyNearbyGigs,
    int? gigRadiusKm,
    bool? isLoading,
    bool? isSaving,
    String? error,
    bool clearError = false,
  }) {
    return FeedDiscoverySettingsState(
      showOnlyNearbyGigs: showOnlyNearbyGigs ?? this.showOnlyNearbyGigs,
      gigRadiusKm: gigRadiusKm ?? this.gigRadiusKm,
      isLoading: isLoading ?? this.isLoading,
      isSaving: isSaving ?? this.isSaving,
      error: clearError ? null : (error ?? this.error),
    );
  }
}

class FeedDiscoverySettingsNotifier
    extends Notifier<FeedDiscoverySettingsState> {
  String _currentUserId = '';
  int _generation = 0;
  bool _persistedShowOnlyNearbyGigs = false;
  int _persistedGigRadiusKm = kDefaultGigRadiusKm;

  ProfileRepository get _repo => ref.read(profileRepositoryProvider);

  @override
  FeedDiscoverySettingsState build() {
    ref.listen<AsyncValue<AuthState>>(authStateProvider, (previous, next) {
      final userId =
          next
              .whenOrNull(
                data: (AuthState authState) =>
                    authState.status == AuthStatus.authenticated
                    ? authState.user?.id
                    : null,
              )
              ?.trim() ??
          '';
      if (userId.isEmpty) {
        reset();
        return;
      }
      if (userId != _currentUserId) {
        _startSession(userId);
      }
    });

    final initialUserId =
        ref
            .read(authStateProvider)
            .whenOrNull(
              data: (AuthState authState) =>
                  authState.status == AuthStatus.authenticated
                  ? authState.user?.id
                  : null,
            )
            ?.trim() ??
        '';

    if (initialUserId.isNotEmpty) {
      _currentUserId = initialUserId;
      _generation++;
      final generation = _generation;
      Future<void>.microtask(
        () => _loadSettings(userId: initialUserId, generation: generation),
      );
      return const FeedDiscoverySettingsState(isLoading: true);
    }

    return const FeedDiscoverySettingsState();
  }

  void reset() {
    _currentUserId = '';
    _generation++;
    _persistedShowOnlyNearbyGigs = false;
    _persistedGigRadiusKm = kDefaultGigRadiusKm;
    state = const FeedDiscoverySettingsState();
  }

  void _startSession(String userId) {
    final normalized = userId.trim();
    if (normalized.isEmpty) {
      reset();
      return;
    }
    _currentUserId = normalized;
    _generation++;
    state = state.copyWith(isLoading: true, isSaving: false, clearError: true);
    final generation = _generation;
    Future<void>.microtask(
      () => _loadSettings(userId: normalized, generation: generation),
    );
  }

  Future<void> _loadSettings({
    required String userId,
    required int generation,
  }) async {
    final result = await _repo.getFeedDiscoverySettings();
    if (!_isSessionCurrent(userId: userId, generation: generation)) return;
    if (!result.isSuccess || result.data == null) {
      state = state.copyWith(
        isLoading: false,
        error: result.error ?? 'Could not load gig radius settings',
      );
      return;
    }

    final settings = result.data!;
    final normalizedGigRadiusKm = normalizeGigRadiusKm(settings.gigRadiusKm);

    _persistedShowOnlyNearbyGigs = settings.showOnlyNearbyGigs;
    _persistedGigRadiusKm = normalizedGigRadiusKm;
    state = state.copyWith(
      showOnlyNearbyGigs: settings.showOnlyNearbyGigs,
      gigRadiusKm: normalizedGigRadiusKm,
      isLoading: false,
      isSaving: false,
      clearError: true,
    );
  }

  void setGigRadiusPreview(int gigRadiusKm) {
    if (state.isSaving || !kGigRadiusOptions.contains(gigRadiusKm)) return;
    state = state.copyWith(gigRadiusKm: gigRadiusKm, clearError: true);
  }

  Future<String?> setShowOnlyNearbyGigs(bool value) async {
    if (_currentUserId.isEmpty || state.isSaving) return null;
    final userId = _currentUserId;
    final generation = _generation;
    final previousShowOnlyNearbyGigs = state.showOnlyNearbyGigs;
    state = state.copyWith(
      showOnlyNearbyGigs: value,
      isSaving: true,
      clearError: true,
    );
    final result = await _repo.updateFeedDiscoverySettings(
      showOnlyNearbyGigs: value,
      gigRadiusKm: state.gigRadiusKm,
    );
    if (!_isSessionCurrent(userId: userId, generation: generation)) return null;
    if (!result.isSuccess || result.data == null) {
      state = state.copyWith(
        showOnlyNearbyGigs: previousShowOnlyNearbyGigs,
        gigRadiusKm: _persistedGigRadiusKm,
        isSaving: false,
        error: result.error ?? 'Could not update gig radius settings',
      );
      return state.error;
    }

    final settings = result.data!;
    final normalizedGigRadiusKm = normalizeGigRadiusKm(settings.gigRadiusKm);

    _persistedShowOnlyNearbyGigs = settings.showOnlyNearbyGigs;
    _persistedGigRadiusKm = normalizedGigRadiusKm;
    state = state.copyWith(
      showOnlyNearbyGigs: settings.showOnlyNearbyGigs,
      gigRadiusKm: normalizedGigRadiusKm,
      isSaving: false,
      clearError: true,
    );
    return null;
  }

  Future<String?> saveGigRadius() async {
    if (_currentUserId.isEmpty || state.isSaving) return null;
    if (state.gigRadiusKm == _persistedGigRadiusKm) return null;
    final userId = _currentUserId;
    final generation = _generation;

    state = state.copyWith(isSaving: true, clearError: true);
    final result = await _repo.updateFeedDiscoverySettings(
      showOnlyNearbyGigs: state.showOnlyNearbyGigs,
      gigRadiusKm: state.gigRadiusKm,
    );
    if (!_isSessionCurrent(userId: userId, generation: generation)) return null;
    if (!result.isSuccess || result.data == null) {
      state = state.copyWith(
        showOnlyNearbyGigs: _persistedShowOnlyNearbyGigs,
        gigRadiusKm: _persistedGigRadiusKm,
        isSaving: false,
        error: result.error ?? 'Could not update gig radius settings',
      );
      return state.error;
    }

    final settings = result.data!;
    final normalizedGigRadiusKm = normalizeGigRadiusKm(settings.gigRadiusKm);

    _persistedShowOnlyNearbyGigs = settings.showOnlyNearbyGigs;
    _persistedGigRadiusKm = normalizedGigRadiusKm;
    state = state.copyWith(
      showOnlyNearbyGigs: settings.showOnlyNearbyGigs,
      gigRadiusKm: normalizedGigRadiusKm,
      isSaving: false,
      clearError: true,
    );
    return null;
  }

  bool _isSessionCurrent({required String userId, required int generation}) {
    return ref.mounted &&
        _currentUserId == userId &&
        _generation == generation &&
        userId.isNotEmpty;
  }
}

final feedDiscoverySettingsProvider =
    NotifierProvider<FeedDiscoverySettingsNotifier, FeedDiscoverySettingsState>(
      FeedDiscoverySettingsNotifier.new,
    );
