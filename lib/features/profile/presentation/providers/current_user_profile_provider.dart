import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vihi_api/user/v1/user.pb.dart';

import '../../../../core/cache/api_cache_policy.dart';
import '../../../../core/cache/cache_key_builder.dart';
import '../../../../core/cache/sqlite_api_cache_service.dart';
import '../../../../shared/providers/auth_state_provider.dart';
import '../../../../shared/providers/session_teardown_provider.dart';
import '../../data/profile_cache_codecs.dart';
import '../../data/repositories/profile_repository.dart';

/// Forces the next [currentUserProfileProvider] read to hit the network: busts
/// its cache entry (the 20-minute TTL would otherwise short-circuit and hide a
/// just-made change) and then invalidates the provider. Use after a mutation
/// whose effect must surface immediately — e.g. a saved become-a-pro draft or a
/// verification completion — instead of a plain `ref.invalidate`.
/// Push/notification `type` values that indicate the current user's profile
/// (specifically its provider/verification facet) changed server-side. Any of
/// these arriving should trigger [revalidateCurrentUserProfile] so
/// status-driven UI (Become-a-Pro card, pro-mode gate) updates without a
/// manual refresh.
const Set<String> profileAffectingPushTypes = {
  'provider_approved',
  'provider_rejected',
  'selfie_verification',
  'government_id_verification',
};

/// Re-runs [currentUserProfileProvider]'s stale-while-revalidate read: the
/// cached profile stays on screen (invalidation keeps the previous AsyncData,
/// flagged isRefreshing — unlike a watched-dependency rebuild it never drops
/// to a data-less AsyncLoading, so the pro-mode clamp can't bounce), then
/// GetMe fetches and yields only if something changed. Cheap and safe to call
/// on resume/push signals; does NOT bust the cache.
void revalidateCurrentUserProfile(Ref ref) {
  ref.invalidate(currentUserProfileProvider);
}

Future<void> refreshCurrentUserProfile(WidgetRef ref) async {
  final userId = ref.read(authStateProvider).value?.user?.id.trim() ?? '';
  if (userId.isNotEmpty) {
    await ref.read(sqliteApiCacheServiceProvider).invalidate(
          namespace: ApiCachePolicies.currentUserProfile.namespace,
          userScope: userId,
        );
  }
  ref.invalidate(currentUserProfileProvider);
}

/// Current user profile from GetMe. Used by profile tab and edit profile screen.
/// Invalidate after updateUser, uploadAvatar, or updateUsername so UI refetches
/// (use [refreshCurrentUserProfile] to also bust the cache for an immediate
/// network refresh). When not authenticated, returns null without calling API.
final currentUserProfileProvider = StreamProvider.autoDispose<User?>((
  ref,
) async* {
  final sessionEpoch = ref.watch(sessionTeardownEpochProvider);
  final isSessionTeardownInProgress = ref.watch(
    sessionTeardownInProgressProvider,
  );
  if (isSessionTeardownInProgress) {
    yield null;
    return;
  }
  final auth = await ref.watch(authStateProvider.future);
  if (!ref.mounted) return;
  if (auth.status != AuthStatus.authenticated ||
      ref.read(sessionTeardownInProgressProvider) ||
      ref.read(sessionTeardownEpochProvider) != sessionEpoch) {
    yield null;
    return;
  }
  final userId = auth.user?.id.trim() ?? '';
  if (userId.isEmpty) {
    yield null;
    return;
  }
  final repo = ref.read(profileRepositoryProvider);
  final cache = ref.read(sqliteApiCacheServiceProvider);
  final policy = ApiCachePolicies.currentUserProfile;
  final cacheKey = buildApiCacheKey(
    namespace: policy.namespace,
    userScope: userId,
  );

  bool isSessionCurrent() {
    if (!ref.mounted) return false;
    if (ref.read(sessionTeardownInProgressProvider)) return false;
    if (ref.read(sessionTeardownEpochProvider) != sessionEpoch) return false;
    final authState = ref.read(authStateProvider).value;
    if (authState?.status != AuthStatus.authenticated) return false;
    return (authState?.user?.id.trim() ?? '') == userId;
  }

  final cached = await cache.get<User>(
    cacheKey: cacheKey,
    namespace: policy.namespace,
    userScope: userId,
    decode: decodeUserFromCache,
  );
  if (!isSessionCurrent()) return;
  // Stale-while-revalidate: paint the cached profile immediately (fresh or
  // stale), then ALWAYS revalidate against GetMe. Server-side changes (admin
  // approval, verification results) must never hide behind the cache TTL.
  if (cached != null) {
    yield cached.value;
  }

  final result = await repo.getMe();
  if (!isSessionCurrent()) return;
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
  if (!isSessionCurrent()) return;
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
      cached.value.followingCount != user.followingCount ||
      // The provider facet (status, categories, headline, service area) drives
      // the become-a-pro journey; without this, a saved draft never surfaces.
      cached.value.isProvider != user.isProvider ||
      !listEquals(
        cached.value.providerProfile.writeToBuffer(),
        user.providerProfile.writeToBuffer(),
      )) {
    yield user;
  }
});
