import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vihi_api/user/v1/user.pb.dart';

import '../../../onboarding/data/repositories/onboarding_repository.dart';

/// State for the user search screen
class UserSearchState {
  final String query;
  final bool isLoading;
  final String? error;
  final List<User> results;
  final bool hasSearched;
  final Set<String> followingIds;
  final Set<String> followLoadingIds;

  const UserSearchState({
    this.query = '',
    this.isLoading = false,
    this.error,
    this.results = const [],
    this.hasSearched = false,
    this.followingIds = const {},
    this.followLoadingIds = const {},
  });

  UserSearchState copyWith({
    String? query,
    bool? isLoading,
    String? error,
    List<User>? results,
    bool? hasSearched,
    Set<String>? followingIds,
    Set<String>? followLoadingIds,
  }) {
    return UserSearchState(
      query: query ?? this.query,
      isLoading: isLoading ?? this.isLoading,
      error: error,
      results: results ?? this.results,
      hasSearched: hasSearched ?? this.hasSearched,
      followingIds: followingIds ?? this.followingIds,
      followLoadingIds: followLoadingIds ?? this.followLoadingIds,
    );
  }
}

/// Notifier for managing user search
class UserSearchNotifier extends StateNotifier<UserSearchState> {
  final OnboardingRepository _repository;

  UserSearchNotifier(this._repository) : super(const UserSearchState());

  /// Perform a search for users.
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
    );

    final result = await _repository.searchUsers(trimmed);

    if (result.isSuccess && result.data != null) {
      // We expect SearchUsersResponse to expose a `users` list.
      final users = result.data!.users;
      
      // Debug: Print user data
      print('DEBUG: Search returned ${users.length} users');
      for (final u in users) {
        print('DEBUG: User - id: ${u.id}, username: ${u.username}, firstName: ${u.firstName}, lastName: ${u.lastName}');
      }
      
      state = state.copyWith(
        isLoading: false,
        results: users,
        error: null,
      );
    } else {
      print('DEBUG: Search failed - ${result.error}');
      state = state.copyWith(
        isLoading: false,
        error: result.error ?? 'Something went wrong. Please try again.',
      );
    }
  }

  /// Follow/unfollow a user and update local state.
  Future<void> toggleFollow(User user) async {
    final userId = user.id;
    final isCurrentlyFollowing = state.followingIds.contains(userId);

    state = state.copyWith(
      followLoadingIds: {
        ...state.followLoadingIds,
        userId,
      },
      error: null,
    );

    try {
      if (isCurrentlyFollowing) {
        final result = await _repository.unfollowUser(userId);
        if (result.isSuccess) {
          final updated = Set<String>.from(state.followingIds)..remove(userId);
          state = state.copyWith(followingIds: updated);
        } else {
          state = state.copyWith(error: result.error);
        }
      } else {
        final result = await _repository.followUser(userId);
        if (result.isSuccess) {
          final updated = Set<String>.from(state.followingIds)..add(userId);
          state = state.copyWith(followingIds: updated);
        } else {
          state = state.copyWith(error: result.error);
        }
      }
    } finally {
      final updatedLoading =
          Set<String>.from(state.followLoadingIds)..remove(userId);
      state = state.copyWith(followLoadingIds: updatedLoading);
    }
  }

  void clearError() {
    state = state.copyWith(error: null);
  }
}

/// Provider for the user search notifier
final userSearchProvider =
    StateNotifierProvider<UserSearchNotifier, UserSearchState>((ref) {
  final repository = ref.watch(onboardingRepositoryProvider);
  return UserSearchNotifier(repository);
});

