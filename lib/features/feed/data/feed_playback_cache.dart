import 'dart:async';
import 'dart:convert';

import '../../../core/db/app_database.dart';
import '../domain/feed_content.dart';

/// Cached playback metadata for one video (getPlaybackURLs result).
class _CacheEntry {
  _CacheEntry({
    required this.hlsUrl,
    required this.playbackUrlSource,
    required this.thumbnailUrl,
    required this.captionTracks,
    required this.tsMs,
  });

  final String? hlsUrl;
  final String? playbackUrlSource;
  final String? thumbnailUrl;
  final List<VideoCaptionTrack> captionTracks;
  final int tsMs;

  Map<String, dynamic> toJson() => {
    'hlsUrl': hlsUrl,
    'playbackUrlSource': playbackUrlSource,
    'thumbnailUrl': thumbnailUrl,
    'captionTracks': captionTracks.map((track) => track.toJson()).toList(),
    'tsMs': tsMs,
  };

  static _CacheEntry? fromJson(Map<String, dynamic>? json) {
    if (json == null) return null;
    return _CacheEntry(
      hlsUrl: json['hlsUrl'] as String?,
      playbackUrlSource: json['playbackUrlSource'] as String?,
      thumbnailUrl: json['thumbnailUrl'] as String?,
      captionTracks: ((json['captionTracks'] as List?) ?? const [])
          .whereType<Map>()
          .map(
            (value) =>
                VideoCaptionTrack.fromJson(value.cast<String, dynamic>()),
          )
          .whereType<VideoCaptionTrack>()
          .toList(growable: false),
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
    AppDatabase? database,
  }) : _database = database ?? appDatabaseSingleton;

  final Duration ttl;
  final int maxEntries;
  final AppDatabase _database;

  static const String _namespace = 'feed_playback';

  String _namespaceForViewer(String viewerId) {
    final normalizedViewerId = viewerId.trim();
    return '$_namespace|viewer:${Uri.encodeComponent(normalizedViewerId)}';
  }

  /// Returns cached playback data for [mediaAssetId] if present and not expired.
  /// Only playback URLs are from cache; other fields (username, caption, etc.)
  /// must be merged by the caller from the existing [FeedContent] if needed.
  Future<FeedContent?> get({
    required String viewerId,
    required String mediaAssetId,
  }) async {
    final normalizedViewerId = viewerId.trim();
    if (normalizedViewerId.isEmpty || mediaAssetId.isEmpty) return null;
    final row = await _database.featureCacheDao.getEntry(
      namespace: _namespaceForViewer(normalizedViewerId),
      entryKey: mediaAssetId,
    );
    if (row == null || row.payload.isEmpty) return null;
    final entry = _CacheEntry.fromJson(
      (jsonDecode(row.payload) as Map<String, dynamic>?)
          ?.cast<String, dynamic>(),
    );
    if (entry == null) return null;
    final age = DateTime.now().millisecondsSinceEpoch - entry.tsMs;
    if (age > ttl.inMilliseconds) {
      await _database.featureCacheDao.deleteEntry(
        namespace: _namespaceForViewer(normalizedViewerId),
        entryKey: mediaAssetId,
      );
      return null;
    }
    await _database.featureCacheDao.touch(
      namespace: _namespaceForViewer(normalizedViewerId),
      entryKey: mediaAssetId,
      nowMs: DateTime.now().millisecondsSinceEpoch,
    );
    return FeedContent(
      id: '',
      contentId: '',
      heroMediaAssetId: mediaAssetId,
      hlsUrl: entry.hlsUrl,
      playbackUrlSource: entry.playbackUrlSource,
      thumbnailUrl: entry.thumbnailUrl,
      captionTracks: entry.captionTracks,
      isResolved: true,
    );
  }

  /// Stores playback URLs for [video.heroMediaAssetId]. Evicts oldest entries if over [maxEntries].
  Future<void> put({
    required String viewerId,
    required FeedContent video,
  }) async {
    final normalizedViewerId = viewerId.trim();
    final mediaAssetId = video.playbackIdentity;
    if (normalizedViewerId.isEmpty ||
        !video.isResolved ||
        mediaAssetId.isEmpty) {
      return;
    }
    final entry = _CacheEntry(
      hlsUrl: video.hlsUrl,
      playbackUrlSource: video.playbackUrlSource,
      thumbnailUrl: video.thumbnailUrl,
      captionTracks: video.captionTracks,
      tsMs: DateTime.now().millisecondsSinceEpoch,
    );
    await _database.featureCacheDao.putEntry(
      namespace: _namespaceForViewer(normalizedViewerId),
      entryKey: mediaAssetId,
      payload: jsonEncode(entry.toJson()),
      savedAtMs: entry.tsMs,
      ttlMs: ttl.inMilliseconds,
    );
    await _database.featureCacheDao.pruneNamespace(
      namespace: _namespaceForViewer(normalizedViewerId),
      maxEntries: maxEntries,
    );
  }

  Future<void> evict({
    required String viewerId,
    required String mediaAssetId,
  }) async {
    final normalizedViewerId = viewerId.trim();
    if (normalizedViewerId.isEmpty || mediaAssetId.isEmpty) return;
    await _database.featureCacheDao.deleteEntry(
      namespace: _namespaceForViewer(normalizedViewerId),
      entryKey: mediaAssetId,
    );
  }

  Future<void> clearForViewer(String viewerId) async {
    final normalizedViewerId = viewerId.trim();
    if (normalizedViewerId.isEmpty) return;
    await _database.featureCacheDao.clearNamespace(
      _namespaceForViewer(normalizedViewerId),
    );
  }

  Future<void> clearAll() => _database.featureCacheDao.clearAll();
}
