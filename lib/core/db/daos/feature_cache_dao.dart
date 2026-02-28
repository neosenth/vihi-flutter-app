import 'package:drift/drift.dart';

import '../app_database.dart';
import '../tables/feature_cache_entries.dart';

part 'feature_cache_dao.g.dart';

@DriftAccessor(tables: [FeatureCacheEntries])
class FeatureCacheDao extends DatabaseAccessor<AppDatabase>
    with _$FeatureCacheDaoMixin {
  FeatureCacheDao(super.db);

  Future<FeatureCacheEntry?> getEntry({
    required String namespace,
    required String entryKey,
  }) {
    return (select(featureCacheEntries)..where(
          (t) => t.namespace.equals(namespace) & t.entryKey.equals(entryKey),
        ))
        .getSingleOrNull();
  }

  Future<void> putEntry({
    required String namespace,
    required String entryKey,
    required String payload,
    required int savedAtMs,
    int? ttlMs,
  }) async {
    await into(featureCacheEntries).insertOnConflictUpdate(
      FeatureCacheEntriesCompanion.insert(
        namespace: namespace,
        entryKey: entryKey,
        payload: payload,
        savedAtMs: savedAtMs,
        ttlMs: Value(ttlMs),
        lastAccessedMs: savedAtMs,
      ),
    );
  }

  Future<void> touch({
    required String namespace,
    required String entryKey,
    required int nowMs,
  }) async {
    await (update(featureCacheEntries)..where(
          (t) => t.namespace.equals(namespace) & t.entryKey.equals(entryKey),
        ))
        .write(FeatureCacheEntriesCompanion(lastAccessedMs: Value(nowMs)));
  }

  Future<void> deleteEntry({
    required String namespace,
    required String entryKey,
  }) async {
    await (delete(featureCacheEntries)..where(
          (t) => t.namespace.equals(namespace) & t.entryKey.equals(entryKey),
        ))
        .go();
  }

  Future<void> clearNamespace(String namespace) async {
    await (delete(
      featureCacheEntries,
    )..where((t) => t.namespace.equals(namespace))).go();
  }

  Future<int> countByNamespace(String namespace) async {
    final expr = featureCacheEntries.entryKey.count();
    final row =
        await (selectOnly(featureCacheEntries)
              ..addColumns([expr])
              ..where(featureCacheEntries.namespace.equals(namespace)))
            .getSingle();
    return row.read(expr) ?? 0;
  }

  Future<List<FeatureCacheEntry>> oldestByNamespace(
    String namespace,
    int limit,
  ) {
    return (select(featureCacheEntries)
          ..where((t) => t.namespace.equals(namespace))
          ..orderBy([(t) => OrderingTerm.asc(t.lastAccessedMs)])
          ..limit(limit))
        .get();
  }

  Future<void> pruneNamespace({
    required String namespace,
    required int maxEntries,
  }) async {
    if (maxEntries <= 0) {
      await clearNamespace(namespace);
      return;
    }
    final count = await countByNamespace(namespace);
    if (count <= maxEntries) return;
    final overflow = count - maxEntries;
    final victims = await oldestByNamespace(namespace, overflow);
    for (final row in victims) {
      await deleteEntry(namespace: namespace, entryKey: row.entryKey);
    }
  }

  Future<void> clearAll() => delete(featureCacheEntries).go();
}
