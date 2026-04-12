import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/cache/api_cache_policy.dart';
import '../../../../core/cache/sqlite_api_cache_service.dart';
import '../../../../shared/providers/auth_state_provider.dart';
import '../../../../shared/providers/session_teardown_provider.dart';
import '../../../profile/data/repositories/profile_repository.dart';
import '../../../profile/presentation/providers/current_user_profile_provider.dart';
import '../../../profile/presentation/providers/followers_following_provider.dart';
import '../../../profile/presentation/providers/viewer_profile_provider.dart';
import '../../data/search_cache.dart';
import '../../data/repositories/search_repository.dart';
import '../../domain/entities/discover_result_item.dart';
import '../../domain/entities/user_search_result.dart';

/// State for the discover screen (mixed user, video, hashtag results).
class UserSearchState {
  final String query;
  final bool isLoading;
  final String? error;
  final List<DiscoverResultItem> results;
  final bool hasSearched;
  final Set<String> followingIds;
  final Set<String> followLoadingIds;
  final List<String> autocompleteSuggestions;
  final bool autocompleteLoading;

  const UserSearchState({
    this.query = '',
    this.isLoading = false,
    this.error,
    this.results = const [],
    this.hasSearched = false,
    this.followingIds = const {},
    this.followLoadingIds = const {},
    this.autocompleteSuggestions = const [],
    this.autocompleteLoading = false,
  });

  UserSearchState copyWith({
    String? query,
    bool? isLoading,
    String? error,
    List<DiscoverResultItem>? results,
    bool? hasSearched,
    Set<String>? followingIds,
    Set<String>? followLoadingIds,
    List<String>? autocompleteSuggestions,
    bool? autocompleteLoading,
  }) {
    return UserSearchState(
      query: query ?? this.query,
      isLoading: isLoading ?? this.isLoading,
      error: error,
      results: results ?? this.results,
      hasSearched: hasSearched ?? this.hasSearched,
      followingIds: followingIds ?? this.followingIds,
      followLoadingIds: followLoadingIds ?? this.followLoadingIds,
      autocompleteSuggestions:
          autocompleteSuggestions ?? this.autocompleteSuggestions,
      autocompleteLoading: autocompleteLoading ?? this.autocompleteLoading,
    );
  }
}

/// Notifier for managing user search (Riverpod 3 Notifier).
/// Uses search service Search API for results; follow/unfollow via onboarding (user) service.
class UserSearchNotifier extends Notifier<UserSearchState> {
  int _generation = 0;
  String _sessionSignature = '';

  @override
  UserSearchState build() {
    final sessionEpoch = ref.watch(sessionTeardownEpochProvider);
    final isSessionTeardownInProgress = ref.watch(
      sessionTeardownInProgressProvider,
    );
    final authState = ref.watch(authStateProvider).value;
    final viewerId = authState?.status == AuthStatus.authenticated
        ? authState?.user?.id.trim() ?? ''
        : '';
    final sessionSignature =
        '$sessionEpoch|$viewerId|${isSessionTeardownInProgress ? 1 : 0}';
    if (_sessionSignature != sessionSignature) {
      _sessionSignature = sessionSignature;
      _generation++;
    }
    return const UserSearchState();
  }

  String get _viewerId {
    final authState = ref.read(authStateProvider).value;
    if (authState?.status != AuthStatus.authenticated) {
      return '';
    }
    return authState?.user?.id.trim() ?? '';
  }

  bool _isSessionCurrent({required int generation, required String viewerId}) {
    if (generation != _generation) return false;
    if (viewerId.isEmpty) return false;
    if (ref.read(sessionTeardownInProgressProvider)) return false;
    final authState = ref.read(authStateProvider).value;
    if (authState?.status != AuthStatus.authenticated) return false;
    return (authState?.user?.id.trim() ?? '') == viewerId;
  }

  Future<void> search(String query) async {
    final trimmed = query.trim();

    if (trimmed.isEmpty) {
      state = state.copyWith(
        query: '',
        results: const [],
        hasSearched: false,
        error: null,
      );
      return;
    }

    final generation = _generation;
    final viewerId = _viewerId;
    if (!_isSessionCurrent(generation: generation, viewerId: viewerId)) {
      return;
    }

    state = state.copyWith(
      query: trimmed,
      isLoading: true,
      error: null,
      hasSearched: true,
      autocompleteSuggestions: const [],
    );

    final cacheStore = ref.read(searchCacheStoreProvider);
    final cached = await cacheStore.getMixedResults(
      viewerId: viewerId,
      query: trimmed,
    );
    if (!_isSessionCurrent(generation: generation, viewerId: viewerId)) {
      return;
    }
    if (cached != null) {
      state = state.copyWith(
        isLoading: true,
        results: cached.value.items,
        error: null,
      );
    }

    final repository = ref.read(searchRepositoryProvider);
    final result = await repository.searchPage(query: trimmed);
    if (!_isSessionCurrent(generation: generation, viewerId: viewerId)) {
      return;
    }

    if (result.isSuccess && result.data != null) {
      await cacheStore.putMixedResults(
        viewerId: viewerId,
        query: trimmed,
        snapshot: SearchResultsCacheSnapshot(
          items: result.data!.items,
          summary: result.data!.summary,
          page: result.data!.page,
          hasMore: result.data!.hasNext,
        ),
      );
      if (!_isSessionCurrent(generation: generation, viewerId: viewerId)) {
        return;
      }
      state = state.copyWith(
        isLoading: false,
        results: result.data!.items,
        error: null,
      );
    } else {
      state = state.copyWith(
        isLoading: false,
        error: result.error ?? 'Something went wrong. Please try again.',
      );
    }
  }

  Future<void> toggleFollow(UserSearchResult user) async {
    final generation = _generation;
    final authUserId = _viewerId;
    if (!_isSessionCurrent(generation: generation, viewerId: authUserId)) {
      return;
    }
    final userId = user.id;
    final isCurrentlyFollowing = state.followingIds.contains(userId);
    var didToggle = false;

    state = state.copyWith(
      followLoadingIds: {...state.followLoadingIds, userId},
      error: null,
    );

    final repository = ref.read(profileRepositoryProvider);

    try {
      if (isCurrentlyFollowing) {
        final result = await repository.unfollowUser(userId);
        if (!_isSessionCurrent(generation: generation, viewerId: authUserId)) {
          return;
        }
        if (result.isSuccess) {
          didToggle = true;
          final updated = Set<String>.from(state.followingIds)..remove(userId);
          state = state.copyWith(followingIds: updated);
        } else {
          state = state.copyWith(error: result.error);
        }
      } else {
        final result = await repository.followUser(userId);
        if (!_isSessionCurrent(generation: generation, viewerId: authUserId)) {
          return;
        }
        if (result.isSuccess) {
          didToggle = true;
          final updated = Set<String>.from(state.followingIds)..add(userId);
          state = state.copyWith(followingIds: updated);
        } else {
          state = state.copyWith(error: result.error);
        }
      }
    } finally {
      if (_isSessionCurrent(generation: generation, viewerId: authUserId)) {
        // Ensure any opened profile screen for this user (or current user)
        // reflects updated follower/following counts + button state.
        if (didToggle && userId.isNotEmpty) {
          // Invalidate SQLite cached API responses so the next provider
          // fetch uses fresh follower counts/isFollowing.
          if (authUserId.isNotEmpty) {
            final cache = ref.read(sqliteApiCacheServiceProvider);
            await cache.invalidate(
              namespace: ApiCachePolicies.viewerProfile.namespace,
              userScope: '$authUserId::$userId',
            );
          }
          ref.invalidate(viewerProfileProvider(userId));
          ref.invalidate(followersProvider(userId));
        }
        if (didToggle && authUserId.isNotEmpty) {
          final cache = ref.read(sqliteApiCacheServiceProvider);
          await cache.invalidate(
            namespace: ApiCachePolicies.currentUserProfile.namespace,
            userScope: authUserId,
          );
          await invalidateFollowersFollowingListCaches(
            cache: cache,
            currentViewerId: authUserId,
          );
          ref.invalidate(currentUserProfileProvider);
          ref.invalidate(followingProvider(authUserId));
        }
        final updatedLoading = Set<String>.from(state.followLoadingIds)
          ..remove(userId);
        state = state.copyWith(followLoadingIds: updatedLoading);
      }
    }
  }

  void clearError() {
    state = state.copyWith(error: null);
  }

  /// Fetch autocomplete suggestions (debounce in UI; call when query.length >= 2).
  Future<void> fetchAutocomplete(String query) async {
    final trimmed = query.trim();
    if (trimmed.length < 2) {
      state = state.copyWith(
        autocompleteSuggestions: const [],
        autocompleteLoading: false,
      );
      return;
    }
    final generation = _generation;
    final viewerId = _viewerId;
    if (!_isSessionCurrent(generation: generation, viewerId: viewerId)) {
      return;
    }
    final cacheStore = ref.read(searchCacheStoreProvider);
    var hadCachedSuggestions = false;
    final cached = await cacheStore.getAutocomplete(
      viewerId: viewerId,
      query: trimmed,
    );
    if (!_isSessionCurrent(generation: generation, viewerId: viewerId)) {
      return;
    }
    if (cached != null) {
      final suggestions = cached.value;
      if (suggestions.isNotEmpty) {
        hadCachedSuggestions = true;
        state = state.copyWith(
          autocompleteSuggestions: suggestions,
          autocompleteLoading: true,
        );
      }
    }
    state = state.copyWith(autocompleteLoading: true);
    final repository = ref.read(searchRepositoryProvider);
    final result = await repository.searchAutocomplete(
      query: trimmed,
      limit: 10,
    );
    if (!_isSessionCurrent(generation: generation, viewerId: viewerId)) {
      return;
    }
    if (result.isSuccess && result.data != null) {
      await cacheStore.putAutocomplete(
        viewerId: viewerId,
        query: trimmed,
        suggestions: result.data!,
      );
      if (!_isSessionCurrent(generation: generation, viewerId: viewerId)) {
        return;
      }
      state = state.copyWith(
        autocompleteSuggestions: result.data!,
        autocompleteLoading: false,
      );
    } else {
      state = state.copyWith(
        autocompleteSuggestions: hadCachedSuggestions
            ? state.autocompleteSuggestions
            : const [],
        autocompleteLoading: false,
      );
    }
  }

  void clearSuggestions() {
    state = state.copyWith(autocompleteSuggestions: const []);
  }
}

/// Provider for the user search notifier
final userSearchProvider =
    NotifierProvider<UserSearchNotifier, UserSearchState>(
      UserSearchNotifier.new,
    );
