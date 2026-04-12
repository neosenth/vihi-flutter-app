import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/cache/api_cache_policy.dart';
import '../../../core/cache/cache_key_builder.dart';
import '../../../core/cache/sqlite_api_cache_service.dart';

class InboxSnapshotCache {
  InboxSnapshotCache(this._cache);

  static const int _maxItems = 50;

  final SqliteApiCacheService _cache;

  Future<CachedValue<List<Map<String, dynamic>>>?> get({
    required String viewerId,
  }) {
    final userScope = viewerId.trim();
    if (userScope.isEmpty) {
      return Future.value(null);
    }
    final policy = ApiCachePolicies.inboxList;
    final cacheKey = buildApiCacheKey(
      namespace: policy.namespace,
      userScope: userScope,
      args: const {'filter': 'all'},
    );
    return _cache.get<List<Map<String, dynamic>>>(
      cacheKey: cacheKey,
      namespace: policy.namespace,
      userScope: userScope,
      decode: (payload) {
        final items = payload['items'] as List<dynamic>? ?? const [];
        return items
            .whereType<Map>()
            .map((entry) => entry.cast<String, dynamic>())
            .take(_maxItems)
            .toList(growable: false);
      },
    );
  }

  Future<void> put({
    required String viewerId,
    required List<Map<String, dynamic>> items,
  }) {
    final userScope = viewerId.trim();
    if (userScope.isEmpty) {
      return Future.value();
    }
    final policy = ApiCachePolicies.inboxList;
    final cacheKey = buildApiCacheKey(
      namespace: policy.namespace,
      userScope: userScope,
      args: const {'filter': 'all'},
    );
    return _cache.put(
      cacheKey: cacheKey,
      namespace: policy.namespace,
      userScope: userScope,
      ttl: policy.ttl,
      version: policy.version,
      payload: {'items': items.take(_maxItems).toList(growable: false)},
    );
  }

  Future<void> invalidate({required String viewerId}) {
    final userScope = viewerId.trim();
    if (userScope.isEmpty) {
      return Future.value();
    }
    return _cache.invalidate(
      namespace: ApiCachePolicies.inboxList.namespace,
      userScope: userScope,
    );
  }
}

final inboxSnapshotCacheProvider = Provider<InboxSnapshotCache>((ref) {
  return InboxSnapshotCache(ref.read(sqliteApiCacheServiceProvider));
});
