import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vihi_api/user/v1/user.pb.dart';

import '../../../../core/cache/api_cache_policy.dart';
import '../../../../core/cache/cache_key_builder.dart';
import '../../../../core/cache/sqlite_api_cache_service.dart';
import '../../../../shared/providers/auth_state_provider.dart';
import '../../data/profile_cache_codecs.dart';
import '../../data/repositories/profile_repository.dart';

/// Current user profile from GetMe. Used by profile tab and edit profile screen.
/// Invalidate after updateUser, uploadAvatar, or updateUsername so UI refetches.
/// When not authenticated, returns null without calling API.
final currentUserProfileProvider = StreamProvider.autoDispose<User?>((
  ref,
) async* {
  final auth = await ref.watch(authStateProvider.future);
  if (auth.status != AuthStatus.authenticated) {
    yield null;
    return;
  }
  final userId = auth.user?.id ?? 'anonymous';
  final repo = ref.read(profileRepositoryProvider);
  final cache = ref.read(sqliteApiCacheServiceProvider);
  final policy = ApiCachePolicies.currentUserProfile;
  final cacheKey = buildApiCacheKey(
    namespace: policy.namespace,
    userScope: userId,
  );

  final cached = await cache.get<User>(
    cacheKey: cacheKey,
    namespace: policy.namespace,
    userScope: userId,
    decode: decodeUserFromCache,
  );
  if (cached != null) {
    yield cached.value;
    if (cached.isFresh) return;
  }

  final result = await repo.getMe();
  if (!result.isSuccess || result.data == null) {
    if (cached == null) yield null;
    return;
  }
  final user = result.data!.user;
  await cache.put(
    cacheKey: cacheKey,
    namespace: policy.namespace,
    userScope: userId,
    ttl: policy.ttl,
    version: policy.version,
    payload: encodeUserForCache(user),
  );
  if (cached == null || cached.value.id != user.id) {
    yield user;
    return;
  }
  if (cached.value.username != user.username ||
      cached.value.avatarUrl != user.avatarUrl ||
      cached.value.firstName != user.firstName ||
      cached.value.lastName != user.lastName ||
      cached.value.bio != user.bio ||
      cached.value.followerCount != user.followerCount ||
      cached.value.followingCount != user.followingCount) {
    yield user;
  }
});
