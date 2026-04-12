import 'package:drift/drift.dart';

import '../app_database.dart';
import '../tables/api_cache_entries.dart';

part 'api_cache_dao.g.dart';

@DriftAccessor(tables: [ApiCacheEntries])
class ApiCacheDao extends DatabaseAccessor<AppDatabase>
    with _$ApiCacheDaoMixin {
  ApiCacheDao(super.db);

  Future<ApiCacheEntry?> findEntry({
    required String cacheKey,
    required String namespace,
    required String userScope,
  }) {
    return (select(apiCacheEntries)..where(
          (t) =>
              t.cacheKey.equals(cacheKey) &
              t.namespace.equals(namespace) &
              t.userScope.equals(userScope),
        ))
        .getSingleOrNull();
  }

  Future<void> upsertEntry({
    required String cacheKey,
    required String namespace,
    required String userScope,
    required String payload,
    required int savedAtMs,
    required int ttlMs,
    required int version,
    required int sizeBytes,
  }) async {
    await into(apiCacheEntries).insertOnConflictUpdate(
      ApiCacheEntriesCompanion.insert(
        cacheKey: cacheKey,
        namespace: namespace,
        userScope: userScope,
        payload: payload,
        savedAtMs: savedAtMs,
        ttlMs: ttlMs,
        version: version,
        sizeBytes: sizeBytes,
        lastAccessedMs: savedAtMs,
      ),
    );
  }

  Future<void> touch(String cacheKey, int nowMs) async {
    await (update(apiCacheEntries)..where((t) => t.cacheKey.equals(cacheKey)))
        .write(ApiCacheEntriesCompanion(lastAccessedMs: Value(nowMs)));
  }

  Future<void> deleteByNamespace(String namespace, {String? userScope}) async {
    final q = delete(apiCacheEntries)
      ..where((t) => t.namespace.equals(namespace));
    if (userScope != null) {
      q.where((t) => t.userScope.equals(userScope));
    }
    await q.go();
  }

  Future<void> clearForUser(String userScope) async {
    await (delete(
      apiCacheEntries,
    )..where((t) => t.userScope.equals(userScope))).go();
  }

  Future<void> clearAll() => delete(apiCacheEntries).go();

  Future<int> countEntries() async {
    final expr = apiCacheEntries.cacheKey.count();
    final row = await (selectOnly(
      apiCacheEntries,
    )..addColumns([expr])).getSingle();
    return row.read(expr) ?? 0;
  }

  Future<int> sumBytes() async {
    final expr = apiCacheEntries.sizeBytes.sum();
    final row = await (selectOnly(
      apiCacheEntries,
    )..addColumns([expr])).getSingle();
    return row.read(expr) ?? 0;
  }

  Future<List<ApiCacheEntry>> oldestByLastAccessed(int limit) {
    return (select(apiCacheEntries)
          ..orderBy([(t) => OrderingTerm.asc(t.lastAccessedMs)])
          ..limit(limit))
        .get();
  }

  Future<int> countByNamespace(String namespace, {String? userScope}) async {
    final expr = apiCacheEntries.cacheKey.count();
    final query = selectOnly(apiCacheEntries)
      ..addColumns([expr])
      ..where(apiCacheEntries.namespace.equals(namespace));
    if (userScope != null) {
      query.where(apiCacheEntries.userScope.equals(userScope));
    }
    final row = await query.getSingle();
    return row.read(expr) ?? 0;
  }

  Future<List<ApiCacheEntry>> oldestByNamespace(
    String namespace,
    int limit, {
    String? userScope,
  }) {
    final query = select(apiCacheEntries)
      ..where((t) => t.namespace.equals(namespace))
      ..orderBy([(t) => OrderingTerm.asc(t.lastAccessedMs)])
      ..limit(limit);
    if (userScope != null) {
      query.where((t) => t.userScope.equals(userScope));
    }
    return query.get();
  }

  Future<void> deleteByCacheKey(String cacheKey) async {
    await (delete(
      apiCacheEntries,
    )..where((t) => t.cacheKey.equals(cacheKey))).go();
  }
}
