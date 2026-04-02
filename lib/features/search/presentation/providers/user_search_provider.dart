import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/db/app_database.dart';
import '../../../../core/cache/api_cache_policy.dart';
import '../../../../core/cache/sqlite_api_cache_service.dart';
import '../../../../shared/providers/auth_state_provider.dart';
import '../../../../shared/providers/session_teardown_provider.dart';
import '../../../profile/data/repositories/profile_repository.dart';
import '../../../profile/presentation/providers/current_user_profile_provider.dart';
import '../../../profile/presentation/providers/followers_following_provider.dart';
import '../../../profile/presentation/providers/viewer_profile_provider.dart';
import '../../data/repositories/search_repository.dart';
import '../../domain/entities/discover_result_item.dart';
import '../../domain/entities/hashtag_search_result.dart';
import '../../domain/entities/user_search_result.dart';
import '../../domain/entities/content_search_result.dart';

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
  static const _resultsNamespace = 'search_results';
  static const _autocompleteNamespace = 'search_autocomplete';
  static const Duration _resultsTtl = Duration(minutes: 10);
  static const Duration _autocompleteTtl = Duration(minutes: 5);
  static const int _maxResultEntries = 400;
  static const int _maxAutocompleteEntries = 400;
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

    final resultsEntryKey = '$viewerId::q=${trimmed.toLowerCase()}';
    final cached = await appDatabaseSingleton.featureCacheDao.getEntry(
      namespace: _resultsNamespace,
      entryKey: resultsEntryKey,
    );
    if (!_isSessionCurrent(generation: generation, viewerId: viewerId)) {
      return;
    }
    if (cached != null) {
      final decoded = _decodeCachedResults(cached.payload, ttl: _resultsTtl);
      if (decoded != null && decoded.isNotEmpty) {
        state = state.copyWith(isLoading: true, results: decoded, error: null);
      }
    }

    final repository = ref.read(searchRepositoryProvider);
    final result = await repository.search(query: trimmed);
    if (!_isSessionCurrent(generation: generation, viewerId: viewerId)) {
      return;
    }

    if (result.isSuccess && result.data != null) {
      await appDatabaseSingleton.featureCacheDao.putEntry(
        namespace: _resultsNamespace,
        entryKey: resultsEntryKey,
        payload: _encodeCachedResults(result.data!),
        savedAtMs: DateTime.now().millisecondsSinceEpoch,
        ttlMs: _resultsTtl.inMilliseconds,
      );
      await appDatabaseSingleton.featureCacheDao.pruneNamespace(
        namespace: _resultsNamespace,
        maxEntries: _maxResultEntries,
      );
      if (!_isSessionCurrent(generation: generation, viewerId: viewerId)) {
        return;
      }
      state = state.copyWith(
        isLoading: false,
        results: result.data!,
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
    final entryKey = '$viewerId::q=${trimmed.toLowerCase()}';
    final cached = await appDatabaseSingleton.featureCacheDao.getEntry(
      namespace: _autocompleteNamespace,
      entryKey: entryKey,
    );
    if (!_isSessionCurrent(generation: generation, viewerId: viewerId)) {
      return;
    }
    if (cached != null) {
      final suggestions = _decodeCachedSuggestions(
        cached.payload,
        ttl: _autocompleteTtl,
      );
      if (suggestions != null && suggestions.isNotEmpty) {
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
      await appDatabaseSingleton.featureCacheDao.putEntry(
        namespace: _autocompleteNamespace,
        entryKey: entryKey,
        payload: jsonEncode({
          'savedAt': DateTime.now().millisecondsSinceEpoch,
          'suggestions': result.data,
        }),
        savedAtMs: DateTime.now().millisecondsSinceEpoch,
        ttlMs: _autocompleteTtl.inMilliseconds,
      );
      await appDatabaseSingleton.featureCacheDao.pruneNamespace(
        namespace: _autocompleteNamespace,
        maxEntries: _maxAutocompleteEntries,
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
        autocompleteSuggestions: const [],
        autocompleteLoading: false,
      );
    }
  }

  void clearSuggestions() {
    state = state.copyWith(autocompleteSuggestions: const []);
  }

  static String _encodeCachedResults(List<DiscoverResultItem> results) {
    return jsonEncode({
      'savedAt': DateTime.now().millisecondsSinceEpoch,
      'results': results.map(_encodeResultItem).toList(growable: false),
    });
  }

  static List<DiscoverResultItem>? _decodeCachedResults(
    String payload, {
    required Duration ttl,
  }) {
    try {
      final json = jsonDecode(payload) as Map<String, dynamic>;
      final savedAt = (json['savedAt'] as num?)?.toInt() ?? 0;
      final age = DateTime.now().millisecondsSinceEpoch - savedAt;
      if (savedAt <= 0 || age > ttl.inMilliseconds) return null;
      final list = (json['results'] as List<dynamic>? ?? const []);
      return list
          .whereType<Map>()
          .map((e) => _decodeResultItem(e.cast<String, dynamic>()))
          .whereType<DiscoverResultItem>()
          .toList(growable: false);
    } catch (_) {
      return null;
    }
  }

  static List<String>? _decodeCachedSuggestions(
    String payload, {
    required Duration ttl,
  }) {
    try {
      final json = jsonDecode(payload) as Map<String, dynamic>;
      final savedAt = (json['savedAt'] as num?)?.toInt() ?? 0;
      final age = DateTime.now().millisecondsSinceEpoch - savedAt;
      if (savedAt <= 0 || age > ttl.inMilliseconds) return null;
      return (json['suggestions'] as List<dynamic>? ?? const [])
          .whereType<String>()
          .toList(growable: false);
    } catch (_) {
      return null;
    }
  }

  static Map<String, dynamic> _encodeResultItem(DiscoverResultItem item) {
    if (item is DiscoverResultUser) {
      return {
        'type': 'user',
        'id': item.user.id,
        'username': item.user.username,
        'firstName': item.user.firstName,
        'lastName': item.user.lastName,
        'avatarUrl': item.user.avatarUrl,
      };
    }
    if (item is DiscoverResultVideo) {
      return {
        'type': 'video',
        'id': item.video.id,
        'heroMediaAssetId': item.video.heroMediaAssetId,
        'userId': item.video.userId,
        'caption': item.video.caption,
        'thumbnailUrl': item.video.thumbnailUrl,
        'viewCount': item.video.viewCount,
        'likeCount': item.video.likeCount,
        'creatorUsername': item.video.creatorUsername,
        'creatorAvatarUrl': item.video.creatorAvatarUrl,
        'publishedAtMs': item.video.publishedAtMs,
      };
    }
    final hashtag = (item as DiscoverResultHashtag).hashtag;
    return {
      'type': 'hashtag',
      'id': hashtag.id,
      'name': hashtag.name,
      'useCount': hashtag.useCount,
    };
  }

  static DiscoverResultItem? _decodeResultItem(Map<String, dynamic> json) {
    final type = json['type'] as String? ?? '';
    switch (type) {
      case 'user':
        return DiscoverResultUser(
          UserSearchResult(
            id: json['id'] as String? ?? '',
            username: json['username'] as String? ?? '',
            firstName: json['firstName'] as String? ?? '',
            lastName: json['lastName'] as String? ?? '',
            avatarUrl: json['avatarUrl'] as String?,
          ),
        );
      case 'video':
        return DiscoverResultVideo(
          ContentSearchResult(
            id: json['id'] as String? ?? '',
            heroMediaAssetId: json['heroMediaAssetId'] as String? ?? '',
            userId: json['userId'] as String? ?? '',
            caption: json['caption'] as String? ?? '',
            thumbnailUrl: json['thumbnailUrl'] as String?,
            viewCount: (json['viewCount'] as num?)?.toInt() ?? 0,
            likeCount: (json['likeCount'] as num?)?.toInt() ?? 0,
            creatorUsername: json['creatorUsername'] as String? ?? '',
            creatorAvatarUrl: json['creatorAvatarUrl'] as String?,
            publishedAtMs: (json['publishedAtMs'] as num?)?.toInt() ?? 0,
          ),
        );
      case 'hashtag':
        return DiscoverResultHashtag(
          HashtagSearchResult(
            id: json['id'] as String? ?? '',
            name: json['name'] as String? ?? '',
            useCount: (json['useCount'] as num?)?.toInt() ?? 0,
          ),
        );
      default:
        return null;
    }
  }
}

/// Provider for the user search notifier
final userSearchProvider =
    NotifierProvider<UserSearchNotifier, UserSearchState>(
      UserSearchNotifier.new,
    );
