import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../onboarding/data/repositories/onboarding_repository.dart';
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
  @override
  UserSearchState build() => const UserSearchState();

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

    state = state.copyWith(
      query: trimmed,
      isLoading: true,
      error: null,
      hasSearched: true,
      autocompleteSuggestions: const [],
    );

    final repository = ref.read(searchRepositoryProvider);
    final result = await repository.search(query: trimmed);

    if (result.isSuccess && result.data != null) {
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
    final userId = user.id;
    final isCurrentlyFollowing = state.followingIds.contains(userId);

    state = state.copyWith(
      followLoadingIds: {...state.followLoadingIds, userId},
      error: null,
    );

    final repository = ref.read(onboardingRepositoryProvider);

    try {
      if (isCurrentlyFollowing) {
        final result = await repository.unfollowUser(userId);
        if (result.isSuccess) {
          final updated = Set<String>.from(state.followingIds)..remove(userId);
          state = state.copyWith(followingIds: updated);
        } else {
          state = state.copyWith(error: result.error);
        }
      } else {
        final result = await repository.followUser(userId);
        if (result.isSuccess) {
          final updated = Set<String>.from(state.followingIds)..add(userId);
          state = state.copyWith(followingIds: updated);
        } else {
          state = state.copyWith(error: result.error);
        }
      }
    } finally {
      final updatedLoading = Set<String>.from(state.followLoadingIds)
        ..remove(userId);
      state = state.copyWith(followLoadingIds: updatedLoading);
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
    state = state.copyWith(autocompleteLoading: true);
    final repository = ref.read(searchRepositoryProvider);
    final result = await repository.searchAutocomplete(
      query: trimmed,
      limit: 10,
    );
    if (result.isSuccess && result.data != null) {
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
}

/// Provider for the user search notifier
final userSearchProvider =
    NotifierProvider<UserSearchNotifier, UserSearchState>(
      UserSearchNotifier.new,
    );
