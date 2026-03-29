import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/network_recovery_notifier.dart';
import '../../../../shared/providers/auth_state_provider.dart';
import '../../../chat/presentation/providers/presence_store.dart';
import '../../data/repositories/presence_repository.dart';
import '../global_presence_connection.dart';

const int kPresenceViewportBuffer = 6;
const Duration kPresenceViewportDebounce = Duration(milliseconds: 150);

Set<String> _normalizePresenceUserIds(Iterable<String> userIds) {
  return userIds
      .map((userId) => userId.trim())
      .where((userId) => userId.isNotEmpty)
      .toSet();
}

List<String> _normalizePresenceUserIdsOrdered(Iterable<String> userIds) {
  final seen = <String>{};
  final ordered = <String>[];
  for (final rawUserId in userIds) {
    final userId = rawUserId.trim();
    if (userId.isEmpty || !seen.add(userId)) continue;
    ordered.add(userId);
  }
  return ordered;
}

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

class PresenceDemandController extends Notifier<Map<String, Set<String>>> {
  @override
  Map<String, Set<String>> build() => const {};

  void replaceScope(String scopeId, Iterable<String> userIds) {
    final normalized = _normalizePresenceUserIds(userIds);
    if (normalized.isEmpty) {
      clearScope(scopeId);
      return;
    }
    final existing = state[scopeId];
    if (existing != null &&
        existing.length == normalized.length &&
        existing.containsAll(normalized)) {
      return;
    }
    state = {...state, scopeId: normalized};
  }

  void clearScope(String scopeId) {
    if (!state.containsKey(scopeId)) return;
    final next = Map<String, Set<String>>.from(state)..remove(scopeId);
    state = next;
  }
}

class PresenceStaticDemandArgs {
  PresenceStaticDemandArgs({
    required this.scopeId,
    required Iterable<String> userIds,
  }) : userIds = List.unmodifiable(_normalizePresenceUserIdsOrdered(userIds));

  final String scopeId;
  final List<String> userIds;

  @override
  bool operator ==(Object other) {
    return other is PresenceStaticDemandArgs &&
        other.scopeId == scopeId &&
        listEquals(other.userIds, userIds);
  }

  @override
  int get hashCode => Object.hash(scopeId, Object.hashAll(userIds));
}

class PresenceStaticDemandNotifier extends Notifier<Set<String>> {
  PresenceStaticDemandNotifier(this.args);

  final PresenceStaticDemandArgs args;

  @override
  Set<String> build() {
    final normalized = args.userIds.toSet();
    final controller = ref.read(presenceDemandControllerProvider.notifier);
    Future<void>.microtask(
      () => controller.replaceScope(args.scopeId, normalized),
    );
    ref.onDispose(() {
      Future<void>.microtask(() => controller.clearScope(args.scopeId));
    });
    return normalized;
  }
}

class PresenceViewportDemandState {
  const PresenceViewportDemandState({
    this.orderedUserIds = const <String>[],
    this.visibleIndices = const <int>{},
  });

  final List<String> orderedUserIds;
  final Set<int> visibleIndices;

  PresenceViewportDemandState copyWith({
    List<String>? orderedUserIds,
    Set<int>? visibleIndices,
  }) {
    return PresenceViewportDemandState(
      orderedUserIds: orderedUserIds ?? this.orderedUserIds,
      visibleIndices: visibleIndices ?? this.visibleIndices,
    );
  }

  Set<String> watchedUserIds({int buffer = kPresenceViewportBuffer}) {
    if (orderedUserIds.isEmpty || visibleIndices.isEmpty) return const {};
    final watched = <String>{};
    for (final index in visibleIndices) {
      final start = index - buffer < 0 ? 0 : index - buffer;
      final endCandidate = index + buffer + 1;
      final end = endCandidate > orderedUserIds.length
          ? orderedUserIds.length
          : endCandidate;
      for (var current = start; current < end; current++) {
        watched.add(orderedUserIds[current]);
      }
    }
    return watched;
  }
}

class PresenceViewportDemandNotifier extends Notifier<PresenceViewportDemandState> {
  PresenceViewportDemandNotifier(this.scopeId);

  final String scopeId;
  Timer? _syncTimer;

  @override
  PresenceViewportDemandState build() {
    final controller = ref.read(presenceDemandControllerProvider.notifier);
    ref.onDispose(() {
      _syncTimer?.cancel();
      Future<void>.microtask(() => controller.clearScope(scopeId));
    });
    return const PresenceViewportDemandState();
  }

  void setOrderedUserIds(Iterable<String> userIds) {
    final normalized = _normalizePresenceUserIdsOrdered(userIds);
    if (listEquals(state.orderedUserIds, normalized)) return;

    final filteredVisible = state.visibleIndices
        .where((index) => index >= 0 && index < normalized.length)
        .toSet();
    state = state.copyWith(
      orderedUserIds: normalized,
      visibleIndices: filteredVisible,
    );
    _scheduleSync();
  }

  void setIndexVisible(int index, bool isVisible) {
    if (index < 0) return;
    final nextVisible = Set<int>.from(state.visibleIndices);
    final changed = isVisible ? nextVisible.add(index) : nextVisible.remove(index);
    if (!changed) return;
    state = state.copyWith(visibleIndices: nextVisible);
    _scheduleSync();
  }

  void clearVisibility() {
    if (state.visibleIndices.isEmpty) return;
    state = state.copyWith(visibleIndices: <int>{});
    _scheduleSync();
  }

  void _scheduleSync() {
    _syncTimer?.cancel();
    _syncTimer = Timer(kPresenceViewportDebounce, _syncController);
  }

  void _syncController() {
    ref
        .read(presenceDemandControllerProvider.notifier)
        .replaceScope(scopeId, state.watchedUserIds());
  }
}

final activityStatusSettingsProvider =
    NotifierProvider<
      ActivityStatusSettingsNotifier,
      ActivityStatusSettingsState
    >(ActivityStatusSettingsNotifier.new);

final presenceDemandControllerProvider =
    NotifierProvider<PresenceDemandController, Map<String, Set<String>>>(
      PresenceDemandController.new,
    );

final presenceStaticDemandProvider =
    NotifierProvider.autoDispose
        .family<PresenceStaticDemandNotifier, Set<String>, PresenceStaticDemandArgs>(
          PresenceStaticDemandNotifier.new,
        );

final presenceViewportDemandProvider =
    NotifierProvider.autoDispose
        .family<
          PresenceViewportDemandNotifier,
          PresenceViewportDemandState,
          String
        >(PresenceViewportDemandNotifier.new);

final watchedPresenceUserIdsProvider = Provider<Set<String>>((ref) {
  final tokenMap = ref.watch(presenceDemandControllerProvider);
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
        onSnapshotReceived: store.applySnapshot,
        onDeltaReceived: (upserts, removedUserIds) {
          store.applyDeltaUpserts(upserts);
          store.removeUsers(removedUserIds);
        },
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
