import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../db/app_database.dart';

class CachedValue<T> {
  const CachedValue({
    required this.value,
    required this.savedAt,
    required this.isFresh,
  });

  final T value;
  final DateTime savedAt;
  final bool isFresh;
}

class ApiCacheStats {
  const ApiCacheStats({
    this.hits = 0,
    this.misses = 0,
    this.staleHits = 0,
    this.writes = 0,
    this.evictions = 0,
  });

  final int hits;
  final int misses;
  final int staleHits;
  final int writes;
  final int evictions;

  ApiCacheStats copyWith({
    int? hits,
    int? misses,
    int? staleHits,
    int? writes,
    int? evictions,
  }) {
    return ApiCacheStats(
      hits: hits ?? this.hits,
      misses: misses ?? this.misses,
      staleHits: staleHits ?? this.staleHits,
      writes: writes ?? this.writes,
      evictions: evictions ?? this.evictions,
    );
  }

  Map<String, int> toJson() {
    return {
      'hits': hits,
      'misses': misses,
      'staleHits': staleHits,
      'writes': writes,
      'evictions': evictions,
    };
  }
}

class SqliteApiCacheService {
  SqliteApiCacheService({
    this.maxEntries = 1500,
    this.maxBytes = 8 * 1024 * 1024,
    AppDatabase? database,
  }) : _database = database ?? appDatabaseSingleton;

  final int maxEntries;
  final int maxBytes;
  final AppDatabase _database;

  ApiCacheStats _stats = const ApiCacheStats();

  ApiCacheStats get stats => _stats;

  String debugStats() {
    return 'ApiCacheStats(hits=${_stats.hits}, misses=${_stats.misses}, '
        'stale=${_stats.staleHits}, writes=${_stats.writes}, evictions=${_stats.evictions})';
  }

  Future<CachedValue<T>?> get<T>({
    required String cacheKey,
    required String namespace,
    required String userScope,
    required T Function(Map<String, dynamic>) decode,
  }) async {
    try {
      final row = await _database.apiCacheDao.findEntry(
        cacheKey: cacheKey,
        namespace: namespace,
        userScope: userScope,
      );
      if (row == null) {
        _stats = _stats.copyWith(misses: _stats.misses + 1);
        return null;
      }
      final payloadRaw = row.payload;
      if (payloadRaw.isEmpty) {
        _stats = _stats.copyWith(misses: _stats.misses + 1);
        return null;
      }
      final savedAtMs = row.savedAtMs;
      final ttlMs = row.ttlMs;
      final nowMs = DateTime.now().millisecondsSinceEpoch;
      final isFresh = savedAtMs > 0 && (nowMs - savedAtMs) <= ttlMs;
      final payload = jsonDecode(payloadRaw) as Map<String, dynamic>;
      final value = decode(payload);
      await _database.apiCacheDao.touch(cacheKey, nowMs);
      _stats = isFresh
          ? _stats.copyWith(hits: _stats.hits + 1)
          : _stats.copyWith(staleHits: _stats.staleHits + 1);
      return CachedValue<T>(
        value: value,
        savedAt: DateTime.fromMillisecondsSinceEpoch(savedAtMs),
        isFresh: isFresh,
      );
    } catch (_) {
      _stats = _stats.copyWith(misses: _stats.misses + 1);
      return null;
    }
  }

  Future<void> put({
    required String cacheKey,
    required String namespace,
    required String userScope,
    required Duration ttl,
    required int version,
    required Map<String, dynamic> payload,
  }) async {
    try {
      final encoded = jsonEncode(payload);
      final nowMs = DateTime.now().millisecondsSinceEpoch;
      await _database.apiCacheDao.upsertEntry(
        cacheKey: cacheKey,
        namespace: namespace,
        userScope: userScope,
        payload: encoded,
        savedAtMs: nowMs,
        ttlMs: ttl.inMilliseconds,
        version: version,
        sizeBytes: utf8.encode(encoded).length,
      );
      _stats = _stats.copyWith(writes: _stats.writes + 1);
      unawaited(_enforceBudget());
    } catch (_) {
      // Best effort cache.
    }
  }

  Future<void> invalidate({
    required String namespace,
    String? userScope,
  }) async {
    try {
      await _database.apiCacheDao.deleteByNamespace(
        namespace,
        userScope: userScope,
      );
    } catch (_) {
      // Best effort clear.
    }
  }

  Future<void> clearForUser(String userScope) async {
    try {
      await _database.apiCacheDao.clearForUser(userScope);
    } catch (_) {
      // Best effort clear.
    }
  }

  Future<void> clearAll() async {
    try {
      await _database.apiCacheDao.clearAll();
    } catch (_) {
      // Best effort clear.
    }
  }

  Future<void> close() async {}

  Future<void> pruneNamespace({
    required String namespace,
    required int maxEntries,
    String? userScope,
  }) async {
    try {
      if (maxEntries <= 0) {
        await _database.apiCacheDao.deleteByNamespace(
          namespace,
          userScope: userScope,
        );
        return;
      }
      final count = await _database.apiCacheDao.countByNamespace(
        namespace,
        userScope: userScope,
      );
      if (count <= maxEntries) {
        return;
      }
      final overflow = count - maxEntries;
      final victims = await _database.apiCacheDao.oldestByNamespace(
        namespace,
        overflow,
        userScope: userScope,
      );
      for (final row in victims) {
        await _database.apiCacheDao.deleteByCacheKey(row.cacheKey);
      }
    } catch (_) {
      // Best effort prune.
    }
  }

  Future<void> _enforceBudget() async {
    try {
      final totalCount = await _database.apiCacheDao.countEntries();
      final totalBytes = await _database.apiCacheDao.sumBytes();
      if (totalCount <= maxEntries && totalBytes <= maxBytes) return;

      final overflowCount = (totalCount - maxEntries).clamp(0, totalCount);
      final overflowBytes = (totalBytes - maxBytes).clamp(0, totalBytes);
      final evictionTarget = (overflowCount > 0 ? overflowCount : 100).clamp(
        50,
        300,
      );
      final rows = await _database.apiCacheDao.oldestByLastAccessed(
        evictionTarget,
      );
      if (rows.isEmpty) return;
      var removedBytes = 0;
      for (final row in rows) {
        final key = row.cacheKey;
        if (key.isEmpty) continue;
        await _database.apiCacheDao.deleteByCacheKey(key);
        removedBytes += row.sizeBytes;
      }
      _stats = _stats.copyWith(evictions: _stats.evictions + rows.length);
      if (kDebugMode) {
        debugPrint(
          '[ApiCache] evicted=${rows.length} removedBytes=$removedBytes '
          'overflowCount=$overflowCount overflowBytes=$overflowBytes',
        );
      }
    } catch (_) {
      // Best effort prune.
    }
  }
}

final sqliteApiCacheServiceProvider = Provider<SqliteApiCacheService>((ref) {
  final service = SqliteApiCacheService(
    database: ref.read(appDatabaseProvider),
  );
  ref.onDispose(() {
    unawaited(service.close());
  });
  return service;
});
