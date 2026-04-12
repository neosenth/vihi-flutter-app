import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/cache/api_cache_policy.dart';
import '../../../../core/cache/sqlite_api_cache_service.dart';
import '../../../profile/data/repositories/profile_repository.dart';
import '../../../profile/presentation/providers/current_user_profile_provider.dart';
import '../../../profile/presentation/providers/followers_following_provider.dart';
import '../../../profile/presentation/providers/viewer_profile_provider.dart';

Future<String?> executeDiscoverFollowMutation(
  Ref ref, {
  required String viewerId,
  required String userId,
  required bool isCurrentlyFollowing,
}) async {
  if (userId.trim().isEmpty) {
    return 'Invalid user';
  }

  final repository = ref.read(profileRepositoryProvider);
  final result = isCurrentlyFollowing
      ? await repository.unfollowUser(userId)
      : await repository.followUser(userId);
  if (!result.isSuccess) {
    return result.error ?? 'Something went wrong. Please try again.';
  }

  final cache = ref.read(sqliteApiCacheServiceProvider);
  if (viewerId.trim().isNotEmpty) {
    await cache.invalidate(
      namespace: ApiCachePolicies.viewerProfile.namespace,
      userScope: '$viewerId::$userId',
    );
    await cache.invalidate(
      namespace: ApiCachePolicies.currentUserProfile.namespace,
      userScope: viewerId,
    );
    await invalidateFollowersFollowingListCaches(
      cache: cache,
      currentViewerId: viewerId,
    );
  }

  ref.invalidate(viewerProfileProvider(userId));
  ref.invalidate(followersProvider(userId));
  if (viewerId.trim().isNotEmpty) {
    ref.invalidate(currentUserProfileProvider);
    ref.invalidate(followingProvider(viewerId));
  }

  return null;
}
