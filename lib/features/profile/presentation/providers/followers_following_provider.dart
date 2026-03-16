import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vihi_api/user/v1/user.pb.dart';

import '../../../../shared/providers/auth_state_provider.dart';
import '../../../onboarding/data/repositories/onboarding_repository.dart';

/// Fetches the list of users who follow [userId] (followers).
/// Returns empty list if [userId] is empty or API fails.
final followersProvider = FutureProvider.autoDispose
    .family<List<PublicUser>, String>((ref, userId) async {
      if (userId.isEmpty) return [];
      final repo = ref.read(onboardingRepositoryProvider);
      final result = await repo.getFollowers(userId);
      if (!result.isSuccess || result.data == null) return [];
      return result.data!.followers;
    });

/// Fetches the list of users that [userId] follows (following).
/// Returns empty list if [userId] is empty or API fails.
final followingProvider = FutureProvider.autoDispose
    .family<List<PublicUser>, String>((ref, userId) async {
      if (userId.isEmpty) return [];
      final repo = ref.read(onboardingRepositoryProvider);
      final result = await repo.getFollowing(userId);
      if (!result.isSuccess || result.data == null) return [];
      return result.data!.following;
    });

/// Whether the current user follows [viewedUserId]. Used to show correct
/// follow button state on viewer profile (e.g. "Following" if already following).
final doesCurrentUserFollowProvider = Provider.family<bool, String>(
  (ref, viewedUserId) {
    final currentUserId =
        ref.watch(authStateProvider).value?.user?.id ?? '';
    if (currentUserId.isEmpty || viewedUserId.isEmpty) return false;
    final followingAsync = ref.watch(followingProvider(currentUserId));
    return followingAsync.when(
      data: (list) => list.any((u) => u.id == viewedUserId),
      loading: () => false,
      error: (_, __) => false,
    );
  },
);
