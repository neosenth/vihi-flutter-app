import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../video_player/core/feed_video_snapshot_codec.dart';
import '../domain/feed_video.dart';

/// Disk snapshot cache for first-page feed list.
/// Used for fast app resume/restart (stale-while-revalidate).
class FeedSnapshotCache {
  FeedSnapshotCache({this.ttl = const Duration(minutes: 20)});

  final Duration ttl;

  static const _forYouKey = 'feed_snapshot_cache_v1_for_you';
  static const _followingKey = 'feed_snapshot_cache_v1_following';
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
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_keyForMode(modeKey));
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
        await prefs.remove(_keyForMode(modeKey));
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
      final prefs = await SharedPreferences.getInstance();
      final payload = jsonEncode({
        'savedAt': DateTime.now().millisecondsSinceEpoch,
        'videos': videos.map(encodeFeedVideoSnapshot).toList(growable: false),
      });
      await prefs.setString(_keyForMode(modeKey), payload);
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
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_forYouKey);
      await prefs.remove(_followingKey);
      if (kDebugMode) {
        debugPrint('[FeedSnapshotCache] cleared persisted snapshots');
      }
    } catch (_) {
      // Best effort clear
    }
  }
}
