import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/network_recovery_notifier.dart';
import '../../../../shared/providers/auth_state_provider.dart';
import '../../../chat/presentation/providers/presence_store.dart';
import '../../data/repositories/presence_repository.dart';
import '../global_presence_connection.dart';

class ActivityStatusSettingsState {
  const ActivityStatusSettingsState({
    this.showActivityStatus = true,
    this.isLoading = false,
    this.isSaving = false,
    this.error,
  });

  final bool showActivityStatus;
  final bool isLoading;
  final bool isSaving;
  final String? error;

  ActivityStatusSettingsState copyWith({
    bool? showActivityStatus,
    bool? isLoading,
    bool? isSaving,
    String? error,
    bool clearError = false,
  }) {
    return ActivityStatusSettingsState(
      showActivityStatus: showActivityStatus ?? this.showActivityStatus,
      isLoading: isLoading ?? this.isLoading,
      isSaving: isSaving ?? this.isSaving,
      error: clearError ? null : (error ?? this.error),
    );
  }
}

class ActivityStatusSettingsNotifier
    extends Notifier<ActivityStatusSettingsState> {
  String _currentUserId = '';
  int _generation = 0;

  PresenceRepository get _repo => ref.read(presenceRepositoryProvider);

  @override
  ActivityStatusSettingsState build() {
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
      return const ActivityStatusSettingsState(isLoading: true);
    }

    return const ActivityStatusSettingsState();
  }

  void reset() {
    _currentUserId = '';
    _generation++;
    state = const ActivityStatusSettingsState();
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
    final result = await _repo.getActivityStatusSettings();
    if (_currentUserId != userId || _generation != generation) return;
    if (!result.isSuccess || result.data == null) {
      state = state.copyWith(
        isLoading: false,
        error: result.error ?? 'Could not load activity status settings',
      );
      return;
    }
    state = state.copyWith(
      showActivityStatus: result.data!.showActivityStatus,
      isLoading: false,
      isSaving: false,
      clearError: true,
    );
  }

  Future<String?> setShowActivityStatus(bool value) async {
    if (_currentUserId.isEmpty || state.isSaving) return null;
    final previous = state.showActivityStatus;
    state = state.copyWith(
      showActivityStatus: value,
      isSaving: true,
      clearError: true,
    );
    final result = await _repo.updateActivityStatusSettings(
      showActivityStatus: value,
    );
    if (!result.isSuccess || result.data == null) {
      state = state.copyWith(
        showActivityStatus: previous,
        isSaving: false,
        error: result.error ?? 'Could not update activity status',
      );
      return state.error;
    }
    state = state.copyWith(
      showActivityStatus: result.data!.showActivityStatus,
      isSaving: false,
      clearError: true,
    );
    return null;
  }
}

class PresenceWatchRegistryNotifier extends Notifier<Map<String, Set<String>>> {
  @override
  Map<String, Set<String>> build() => const {};

  void register(String token, Iterable<String> userIds) {
    final normalized = userIds
        .map((userId) => userId.trim())
        .where((userId) => userId.isNotEmpty)
        .toSet();
    final existing = state[token];
    if (existing != null &&
        existing.length == normalized.length &&
        existing.containsAll(normalized)) {
      return;
    }
    state = {...state, token: normalized};
  }

  void unregister(String token) {
    if (!state.containsKey(token)) return;
    final next = Map<String, Set<String>>.from(state)..remove(token);
    state = next;
  }
}

final activityStatusSettingsProvider =
    NotifierProvider<
      ActivityStatusSettingsNotifier,
      ActivityStatusSettingsState
    >(ActivityStatusSettingsNotifier.new);

final presenceWatchRegistryProvider =
    NotifierProvider<PresenceWatchRegistryNotifier, Map<String, Set<String>>>(
      PresenceWatchRegistryNotifier.new,
    );

final watchedPresenceUserIdsProvider = Provider<Set<String>>((ref) {
  final tokenMap = ref.watch(presenceWatchRegistryProvider);
  final union = <String>{};
  for (final userIds in tokenMap.values) {
    union.addAll(userIds);
  }
  return union;
});

final _globalPresenceConnectionForUserProvider = Provider.autoDispose
    .family<GlobalPresenceConnection?, String>((ref, userId) {
      final normalizedUserId = userId.trim();
      if (normalizedUserId.isEmpty) return null;

      final repo = ref.watch(presenceRepositoryProvider);
      final recovery = ref.watch(networkRecoveryServiceProvider);
      final store = ref.read(presenceStoreProvider.notifier);

      final connection = GlobalPresenceConnection(
        currentUserId: normalizedUserId,
        onConnectivityRestored: recovery.onConnectivityRestored,
        onReconnectStarted: store.downgradeOnlineToUnknown,
        onSnapshotReceived: store.applyEntries,
      );

      connection.start(repo);

      final initialWatchSet = ref.read(watchedPresenceUserIdsProvider);
      store.retainOnly(initialWatchSet);
      connection.replaceWatchSet(initialWatchSet);

      ref.listen<Set<String>>(watchedPresenceUserIdsProvider, (_, next) {
        store.retainOnly(next);
        connection.replaceWatchSet(next);
      });

      ref.onDispose(connection.dispose);
      return connection;
    });

final globalPresenceConnectionProvider =
    Provider.autoDispose<GlobalPresenceConnection?>((ref) {
      final userId =
          ref
              .watch(authStateProvider)
              .whenOrNull(
                data: (AuthState authState) =>
                    authState.status == AuthStatus.authenticated
                    ? authState.user?.id
                    : null,
              )
              ?.trim() ??
          '';
      if (userId.isEmpty) return null;
      return ref.watch(_globalPresenceConnectionForUserProvider(userId));
    });
