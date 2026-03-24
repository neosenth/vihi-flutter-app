import 'dart:async';
import 'dart:convert';

import '../../../core/db/app_database.dart';
import '../domain/feed_video.dart';

/// Cached playback metadata for one video (getPlaybackURLs result).
class _CacheEntry {
  _CacheEntry({
    required this.hlsUrl,
    required this.playbackUrlSource,
    required this.thumbnailUrl,
    required this.tsMs,
  });

  final String? hlsUrl;
  final String? playbackUrlSource;
  final String? thumbnailUrl;
  final int tsMs;

  Map<String, dynamic> toJson() => {
    'hlsUrl': hlsUrl,
    'playbackUrlSource': playbackUrlSource,
    'thumbnailUrl': thumbnailUrl,
    'tsMs': tsMs,
  };

  static _CacheEntry? fromJson(Map<String, dynamic>? json) {
    if (json == null) return null;
    return _CacheEntry(
      hlsUrl: json['hlsUrl'] as String?,
      playbackUrlSource: json['playbackUrlSource'] as String?,
      thumbnailUrl: json['thumbnailUrl'] as String?,
      tsMs: (json['tsMs'] as num?)?.toInt() ?? 0,
    );
  }
}

/// Playback metadata cache: getPlaybackURLs result per video ID.
/// TTL and max entries; LRU eviction. In-memory with disk persistence.
class FeedPlaybackCache {
  FeedPlaybackCache({
    this.ttl = const Duration(hours: 24),
    this.maxEntries = 300,
  });

  final Duration ttl;
  final int maxEntries;

  static const String _namespace = 'feed_playback';

  /// Returns cached [FeedVideo] for [videoId] if present and not expired.
  /// Only playback URLs are from cache; other fields (username, caption, etc.)
  /// must be merged by the caller from the existing [FeedVideo] if needed.
  Future<FeedVideo?> get(String videoId) async {
    final row = await appDatabaseSingleton.featureCacheDao.getEntry(
      namespace: _namespace,
      entryKey: videoId,
    );
    if (row == null || row.payload.isEmpty) return null;
    final entry = _CacheEntry.fromJson(
      (jsonDecode(row.payload) as Map<String, dynamic>?)
          ?.cast<String, dynamic>(),
    );
    if (entry == null) return null;
    final age = DateTime.now().millisecondsSinceEpoch - entry.tsMs;
    if (age > ttl.inMilliseconds) {
      await appDatabaseSingleton.featureCacheDao.deleteEntry(
        namespace: _namespace,
        entryKey: videoId,
      );
      return null;
    }
    await appDatabaseSingleton.featureCacheDao.touch(
      namespace: _namespace,
      entryKey: videoId,
      nowMs: DateTime.now().millisecondsSinceEpoch,
    );
    return FeedVideo(
      id: videoId,
      hlsUrl: entry.hlsUrl,
      playbackUrlSource: entry.playbackUrlSource,
      thumbnailUrl: entry.thumbnailUrl,
      isResolved: true,
    );
  }

  /// Stores playback URLs for [videoId]. Evicts oldest entries if over [maxEntries].
  Future<void> put(FeedVideo video) async {
    if (!video.isResolved) return;
    final entry = _CacheEntry(
      hlsUrl: video.hlsUrl,
      playbackUrlSource: video.playbackUrlSource,
      thumbnailUrl: video.thumbnailUrl,
      tsMs: DateTime.now().millisecondsSinceEpoch,
    );
    await appDatabaseSingleton.featureCacheDao.putEntry(
      namespace: _namespace,
      entryKey: video.id,
      payload: jsonEncode(entry.toJson()),
      savedAtMs: entry.tsMs,
      ttlMs: ttl.inMilliseconds,
    );
    await appDatabaseSingleton.featureCacheDao.pruneNamespace(
      namespace: _namespace,
      maxEntries: maxEntries,
    );
  }
}
