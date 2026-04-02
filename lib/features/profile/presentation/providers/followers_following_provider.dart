import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vihi_api/user/v1/user.pb.dart';

import '../../../../core/cache/api_cache_policy.dart';
import '../../../../core/cache/cache_key_builder.dart';
import '../../../../core/cache/sqlite_api_cache_service.dart';
import '../../../../shared/providers/auth_state_provider.dart';
import '../../../../shared/providers/session_teardown_provider.dart';
import '../../data/profile_cache_codecs.dart';
import '../../data/repositories/profile_repository.dart';

enum FollowersTab { followers, following }

class FollowersFollowingListQuery {
  const FollowersFollowingListQuery({
    required this.listUserId,
    required this.mode,
  });

  final String listUserId;
  final FollowersTab mode;

  @override
  bool operator ==(Object other) {
    return other is FollowersFollowingListQuery &&
        other.listUserId == listUserId &&
        other.mode == mode;
  }

  @override
  int get hashCode => Object.hash(listUserId, mode);
}

class FollowersFollowingListState {
  const FollowersFollowingListState({
    this.users = const [],
    this.isRefreshing = false,
    this.error,
    this.hasHydrated = false,
  });

  final List<PublicUser> users;
  final bool isRefreshing;
  final String? error;
  final bool hasHydrated;

  FollowersFollowingListState copyWith({
    List<PublicUser>? users,
    bool? isRefreshing,
    String? error,
    bool clearError = false,
    bool? hasHydrated,
  }) {
    return FollowersFollowingListState(
      users: users ?? this.users,
      isRefreshing: isRefreshing ?? this.isRefreshing,
      error: clearError ? null : (error ?? this.error),
      hasHydrated: hasHydrated ?? this.hasHydrated,
    );
  }
}

class _FollowersFollowingFetchResult {
  const _FollowersFollowingFetchResult({
    required this.users,
    required this.isSuccess,
    this.error,
  });

  final List<PublicUser> users;
  final bool isSuccess;
  final String? error;
}

class FollowersFollowingListController
    extends Notifier<FollowersFollowingListState> {
  FollowersFollowingListController(this.query);

  final FollowersFollowingListQuery query;

  bool _bootstrapped = false;
  bool _disposed = false;
  bool _disposeRegistered = false;
  int _generation = 0;
  String _sessionSignature = '';

  bool get _canUseRef => !_disposed && ref.mounted;

  String get _currentViewerId {
    final authState = ref.read(authStateProvider).value;
    if (authState?.status != AuthStatus.authenticated) {
      return '';
    }
    return authState?.user?.id.trim() ?? '';
  }

  ApiCachePolicy get _cachePolicy {
    return query.mode == FollowersTab.followers
        ? ApiCachePolicies.followersList
        : ApiCachePolicies.followingList;
  }

  @override
  FollowersFollowingListState build() {
    if (!_disposeRegistered) {
      _disposeRegistered = true;
      ref.onDispose(() => _disposed = true);
    }

    final sessionEpoch = ref.watch(sessionTeardownEpochProvider);
    final isSessionTeardownInProgress = ref.watch(
      sessionTeardownInProgressProvider,
    );
    final authState = ref.watch(authStateProvider).value;
    final currentViewerId = authState?.status == AuthStatus.authenticated
        ? authState?.user?.id.trim() ?? ''
        : '';
    final normalizedListUserId = query.listUserId.trim();
    final sessionSignature =
        '$sessionEpoch|$currentViewerId|$normalizedListUserId|${query.mode.name}|${isSessionTeardownInProgress ? 1 : 0}';
    if (_sessionSignature != sessionSignature) {
      _sessionSignature = sessionSignature;
      _generation++;
      _bootstrapped = false;
    }

    if (isSessionTeardownInProgress ||
        currentViewerId.isEmpty ||
        normalizedListUserId.isEmpty) {
      return const FollowersFollowingListState();
    }

    if (_bootstrapped) {
      return state;
    }

    _bootstrapped = true;
    Future<void>.microtask(
      () => _bootstrap(
        generation: _generation,
        viewerId: currentViewerId,
        listUserId: normalizedListUserId,
      ),
    );

    return const FollowersFollowingListState();
  }

  Future<void> refresh() async {
    final viewerId = _currentViewerId;
    final listUserId = query.listUserId.trim();
    if (viewerId.isEmpty || listUserId.isEmpty || !_canUseRef) {
      return;
    }
    if (state.isRefreshing) return;

    final generation = _generation;
    state = state.copyWith(
      isRefreshing: true,
      clearError: true,
      hasHydrated: state.hasHydrated || state.users.isNotEmpty,
    );

    final result = await _fetchUsers(listUserId);
    if (!_isSessionCurrent(generation: generation, viewerId: viewerId)) {
      return;
    }

    if (result.isSuccess) {
      await _persistCache(viewerId: viewerId, users: result.users);
      if (!_isSessionCurrent(generation: generation, viewerId: viewerId)) {
        return;
      }
      state = FollowersFollowingListState(
        users: result.users,
        isRefreshing: false,
        hasHydrated: true,
      );
      return;
    }

    state = state.copyWith(
      isRefreshing: false,
      hasHydrated: true,
      error: state.users.isEmpty ? result.error : null,
      clearError: state.users.isNotEmpty,
    );
  }

  Future<void> _bootstrap({
    required int generation,
    required String viewerId,
    required String listUserId,
  }) async {
    final cached = await ref
        .read(sqliteApiCacheServiceProvider)
        .get<List<PublicUser>>(
          cacheKey: _cacheKey(viewerId),
          namespace: _cachePolicy.namespace,
          userScope: viewerId,
          decode: decodePublicUserListFromCache,
        );
    if (!_isSessionCurrent(generation: generation, viewerId: viewerId)) {
      return;
    }

    if (cached != null) {
      state = FollowersFollowingListState(
        users: cached.value,
        isRefreshing: true,
        hasHydrated: true,
      );
    } else {
      state = const FollowersFollowingListState(isRefreshing: true);
    }

    final result = await _fetchUsers(listUserId);
    if (!_isSessionCurrent(generation: generation, viewerId: viewerId)) {
      return;
    }

    if (result.isSuccess) {
      await _persistCache(viewerId: viewerId, users: result.users);
      if (!_isSessionCurrent(generation: generation, viewerId: viewerId)) {
        return;
      }
      state = FollowersFollowingListState(
        users: result.users,
        isRefreshing: false,
        hasHydrated: true,
      );
      return;
    }

    if (cached != null) {
      state = state.copyWith(isRefreshing: false, hasHydrated: true);
      return;
    }

    state = FollowersFollowingListState(
      isRefreshing: false,
      error: result.error,
      hasHydrated: true,
    );
  }

  Future<_FollowersFollowingFetchResult> _fetchUsers(String listUserId) async {
    final repo = ref.read(profileRepositoryProvider);
    if (query.mode == FollowersTab.followers) {
      final result = await repo.getFollowers(listUserId);
      if (!result.isSuccess || result.data == null) {
        return _FollowersFollowingFetchResult(
          users: const [],
          isSuccess: false,
          error: result.error ?? 'Could not load followers',
        );
      }
      return _FollowersFollowingFetchResult(
        users: result.data!.followers,
        isSuccess: true,
      );
    }

    final result = await repo.getFollowing(listUserId);
    if (!result.isSuccess || result.data == null) {
      return _FollowersFollowingFetchResult(
        users: const [],
        isSuccess: false,
        error: result.error ?? 'Could not load following',
      );
    }
    return _FollowersFollowingFetchResult(
      users: result.data!.following,
      isSuccess: true,
    );
  }

  bool _isSessionCurrent({required int generation, required String viewerId}) {
    if (!_canUseRef) return false;
    if (generation != _generation) return false;
    if (viewerId.isEmpty) return false;
    if (ref.read(sessionTeardownInProgressProvider)) return false;
    final authState = ref.read(authStateProvider).value;
    if (authState?.status != AuthStatus.authenticated) return false;
    return (authState?.user?.id.trim() ?? '') == viewerId;
  }

  String _cacheKey(String viewerId) {
    return buildApiCacheKey(
      namespace: _cachePolicy.namespace,
      userScope: viewerId,
      args: {'listUserId': query.listUserId.trim(), 'mode': query.mode.name},
    );
  }

  Future<void> _persistCache({
    required String viewerId,
    required List<PublicUser> users,
  }) async {
    await ref
        .read(sqliteApiCacheServiceProvider)
        .put(
          cacheKey: _cacheKey(viewerId),
          namespace: _cachePolicy.namespace,
          userScope: viewerId,
          ttl: _cachePolicy.ttl,
          version: _cachePolicy.version,
          payload: encodePublicUserListForCache(users),
        );
  }
}

Future<void> invalidateFollowersFollowingListCaches({
  required SqliteApiCacheService cache,
  required String currentViewerId,
}) async {
  final normalizedViewerId = currentViewerId.trim();
  if (normalizedViewerId.isEmpty) return;

  await cache.invalidate(
    namespace: ApiCachePolicies.followersList.namespace,
    userScope: normalizedViewerId,
  );
  await cache.invalidate(
    namespace: ApiCachePolicies.followingList.namespace,
    userScope: normalizedViewerId,
  );
}

/// Fetches the list of users who follow [userId] (followers).
/// Returns empty list if [userId] is empty or API fails.
final followersProvider = FutureProvider.autoDispose
    .family<List<PublicUser>, String>((ref, userId) async {
      if (userId.isEmpty) return [];
      final repo = ref.read(profileRepositoryProvider);
      final result = await repo.getFollowers(userId);
      if (!result.isSuccess || result.data == null) return [];
      return result.data!.followers;
    });

/// Fetches the list of users that [userId] follows (following).
/// Returns empty list if [userId] is empty or API fails.
final followingProvider = FutureProvider.autoDispose
    .family<List<PublicUser>, String>((ref, userId) async {
      if (userId.isEmpty) return [];
      final repo = ref.read(profileRepositoryProvider);
      final result = await repo.getFollowing(userId);
      if (!result.isSuccess || result.data == null) return [];
      return result.data!.following;
    });

/// Whether the current user follows [viewedUserId]. Used to show correct
/// follow button state on viewer profile (e.g. "Following" if already following).
final doesCurrentUserFollowProvider = Provider.family<bool, String>((
  ref,
  viewedUserId,
) {
  final currentUserId = ref.watch(authStateProvider).value?.user?.id ?? '';
  if (currentUserId.isEmpty || viewedUserId.isEmpty) return false;
  final followingAsync = ref.watch(followingProvider(currentUserId));
  return followingAsync.when(
    data: (list) => list.any((u) => u.id == viewedUserId),
    loading: () => false,
    error: (_, _) => false,
  );
});

final followersFollowingListControllerProvider = NotifierProvider.autoDispose
    .family<
      FollowersFollowingListController,
      FollowersFollowingListState,
      FollowersFollowingListQuery
    >(FollowersFollowingListController.new);
