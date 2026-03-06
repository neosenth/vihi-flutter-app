import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../../../core/db/app_database.dart';
import '../../video_player/core/feed_video_snapshot_codec.dart';
import '../domain/feed_video.dart';

/// Disk snapshot cache for first-page feed list.
/// Used for fast app resume/restart (stale-while-revalidate).
class FeedSnapshotCache {
  FeedSnapshotCache({this.ttl = const Duration(minutes: 20)});

  final Duration ttl;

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

  Future<List<FeedVideo>> get(String modeKey) async {
    try {
      final row = await appDatabaseSingleton.featureCacheDao.getEntry(
        namespace: _namespace,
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
        await appDatabaseSingleton.featureCacheDao.deleteEntry(
          namespace: _namespace,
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
          .map((e) => decodeFeedVideoSnapshot(e.cast<String, dynamic>()))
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

  Future<void> put(String modeKey, List<FeedVideo> videos) async {
    try {
      final payload = jsonEncode({
        'savedAt': DateTime.now().millisecondsSinceEpoch,
        'videos': videos.map(encodeFeedVideoSnapshot).toList(growable: false),
      });
      await appDatabaseSingleton.featureCacheDao.putEntry(
        namespace: _namespace,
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

  static Future<void> clearPersisted() async {
    try {
      await appDatabaseSingleton.featureCacheDao.clearNamespace(_namespace);
      if (kDebugMode) {
        debugPrint('[FeedSnapshotCache] cleared persisted snapshots');
      }
    } catch (_) {
      // Best effort clear
    }
  }
}
