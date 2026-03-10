import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/cache/api_cache_policy.dart';
import '../../../../core/cache/cache_key_builder.dart';
import '../../../../core/cache/sqlite_api_cache_service.dart';
import '../../../../shared/providers/auth_state_provider.dart';
import '../../data/profile_cache_codecs.dart';
import '../../data/repositories/profile_repository.dart';
import '../../domain/entities/viewer_profile_data.dart';

/// Fetches a user's profile by ID for the profile viewer screen.
/// Returns null while loading or on error (caller should check AsyncValue).
final viewerProfileProvider = StreamProvider.family<ViewerProfileData?, String>(
  (ref, userId) async* {
    if (userId.isEmpty) {
      yield null;
      return;
    }
    final auth = await ref.watch(authStateProvider.future);
    final currentUserId = auth.user?.id ?? 'anonymous';
    final userScope = '$currentUserId::$userId';
    final repo = ref.read(profileRepositoryProvider);
    final cache = ref.read(sqliteApiCacheServiceProvider);
    final policy = ApiCachePolicies.viewerProfile;
    final cacheKey = buildApiCacheKey(
      namespace: policy.namespace,
      userScope: userScope,
      args: {'userId': userId},
    );

    final cached = await cache.get<ViewerProfileData>(
      cacheKey: cacheKey,
      namespace: policy.namespace,
      userScope: userScope,
      decode: decodeViewerProfileFromCache,
    );
    if (cached != null) {
      yield cached.value;
      if (cached.isFresh) return;
    }

    final result = await repo.getUserProfile(userId);
    if (!result.isSuccess || result.data == null) {
      if (cached == null) yield null;
      return;
    }
    await cache.put(
      cacheKey: cacheKey,
      namespace: policy.namespace,
      userScope: userScope,
      ttl: policy.ttl,
      version: policy.version,
      payload: encodeViewerProfileForCache(result.data!),
    );
    yield result.data;
  },
);
