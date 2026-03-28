import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../../../core/db/app_database.dart';
import '../../video_player/core/feed_content_snapshot_codec.dart';
import '../domain/feed_content.dart';

/// Disk snapshot cache for first-page feed list.
/// Used for fast app resume/restart (stale-while-revalidate).
class FeedSnapshotCache {
  FeedSnapshotCache({
    this.ttl = const Duration(minutes: 20),
    AppDatabase? database,
  }) : _database = database ?? appDatabaseSingleton;

  final Duration ttl;
  final AppDatabase _database;

  static const _namespace = 'feed_snapshot';
  static const _forYouKey = 'for_you';
  static const _followingKey = 'following';
  static int _hitCount = 0;
  static int _missCount = 0;
  static int _staleCount = 0;
  static int _saveCount = 0;
  static const int _maxDecodedVideos = 300;

  static String debugStats() {
    return 'FeedSnapshotCache(hits=$_hitCount, misses=$_missCount, stale=$_staleCount, saves=$_saveCount)';
  }

  static String _keyForMode(String modeKey) {
    return modeKey == 'following' ? _followingKey : _forYouKey;
  }

  String _namespaceForViewer(String viewerId) {
    final normalizedViewerId = viewerId.trim();
    return '$_namespace|viewer:${Uri.encodeComponent(normalizedViewerId)}';
  }

  Future<List<FeedContent>> get({
    required String viewerId,
    required String modeKey,
  }) async {
    final normalizedViewerId = viewerId.trim();
    if (normalizedViewerId.isEmpty) return const [];
    try {
      final row = await _database.featureCacheDao.getEntry(
        namespace: _namespaceForViewer(normalizedViewerId),
        entryKey: _keyForMode(modeKey),
      );
      final raw = row?.payload;
      if (raw == null || raw.isEmpty) {
        _missCount++;
        if (kDebugMode) debugPrint('[FeedSnapshotCache] miss mode=$modeKey');
        return const [];
      }
      final decoded = jsonDecode(raw) as Map<String, dynamic>?;
      if (decoded == null) {
        _missCount++;
        if (kDebugMode) {
          debugPrint('[FeedSnapshotCache] decode miss mode=$modeKey');
        }
        return const [];
      }
      final savedAt = (decoded['savedAt'] as num?)?.toInt() ?? 0;
      final ageMs = DateTime.now().millisecondsSinceEpoch - savedAt;
      if (savedAt <= 0 || ageMs > ttl.inMilliseconds) {
        await _database.featureCacheDao.deleteEntry(
          namespace: _namespaceForViewer(normalizedViewerId),
          entryKey: _keyForMode(modeKey),
        );
        _staleCount++;
        if (kDebugMode) {
          debugPrint(
            '[FeedSnapshotCache] stale mode=$modeKey ageMs=$ageMs ttlMs=${ttl.inMilliseconds}',
          );
        }
        return const [];
      }
      final list = decoded['videos'] as List<dynamic>? ?? const [];
      final videos = list
          .take(_maxDecodedVideos)
          .whereType<Map>()
          .map((e) => decodeFeedContentSnapshot(e.cast<String, dynamic>()))
          .where((v) => v.id.isNotEmpty)
          .toList(growable: false);
      _hitCount++;
      if (kDebugMode) {
        debugPrint(
          '[FeedSnapshotCache] hit mode=$modeKey count=${videos.length}',
        );
      }
      return videos;
    } catch (_) {
      _missCount++;
      return const [];
    }
  }

  Future<void> put({
    required String viewerId,
    required String modeKey,
    required List<FeedContent> videos,
  }) async {
    final normalizedViewerId = viewerId.trim();
    if (normalizedViewerId.isEmpty) return;
    try {
      final payload = jsonEncode({
        'savedAt': DateTime.now().millisecondsSinceEpoch,
        'videos': videos.map(encodeFeedContentSnapshot).toList(growable: false),
      });
      await _database.featureCacheDao.putEntry(
        namespace: _namespaceForViewer(normalizedViewerId),
        entryKey: _keyForMode(modeKey),
        payload: payload,
        savedAtMs: DateTime.now().millisecondsSinceEpoch,
      );
      _saveCount++;
      if (kDebugMode) {
        debugPrint(
          '[FeedSnapshotCache] saved mode=$modeKey count=${videos.length}',
        );
      }
    } catch (_) {
      // Best effort cache
    }
  }

  Future<void> clearForViewer(String viewerId) async {
    final normalizedViewerId = viewerId.trim();
    if (normalizedViewerId.isEmpty) return;
    try {
      await _database.featureCacheDao.clearNamespace(
        _namespaceForViewer(normalizedViewerId),
      );
    } catch (_) {
      // Best effort clear
    }
  }

  Future<void> clearAll() async {
    try {
      await _database.featureCacheDao.clearAll();
    } catch (_) {
      // Best effort clear
    }
  }

  static Future<void> clearPersisted() async {
    try {
      await appDatabaseSingleton.featureCacheDao.clearAll();
      if (kDebugMode) {
        debugPrint('[FeedSnapshotCache] cleared persisted snapshots');
      }
    } catch (_) {
      // Best effort clear
    }
  }
}
