import 'dart:async';
import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../domain/feed_video.dart';

/// Cached playback metadata for one video (getPlaybackURLs result).
class _CacheEntry {
  _CacheEntry({
    required this.hlsUrl,
    required this.thumbnailUrl,
    required this.vttUrl,
    required this.tsMs,
  });

  final String? hlsUrl;
  final String? thumbnailUrl;
  final String? vttUrl;
  final int tsMs;

  Map<String, dynamic> toJson() => {
    'hlsUrl': hlsUrl,
    'thumbnailUrl': thumbnailUrl,
    'vttUrl': vttUrl,
    'tsMs': tsMs,
  };

  static _CacheEntry? fromJson(Map<String, dynamic>? json) {
    if (json == null) return null;
    return _CacheEntry(
      hlsUrl: json['hlsUrl'] as String?,
      thumbnailUrl: json['thumbnailUrl'] as String?,
      vttUrl: json['vttUrl'] as String?,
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

  static const String _prefsKey = 'feed_playback_cache';
  static const Duration _saveDebounce = Duration(seconds: 2);

  final Map<String, _CacheEntry> _memory = {};
  bool _loaded = false;
  Timer? _saveDebounceTimer;

  Future<void> _loadFromDisk() async {
    if (_loaded) return;
    _loaded = true;
    try {
      final prefs = await SharedPreferences.getInstance();
      final json = prefs.getString(_prefsKey);
      if (json == null || json.isEmpty) return;
      final decoded = jsonDecode(json) as Map<String, dynamic>?;
      if (decoded == null) return;
      for (final entry in decoded.entries) {
        final key = entry.key;
        final value = _CacheEntry.fromJson(
          (entry.value as Map<String, dynamic>?)?.cast<String, dynamic>(),
        );
        if (value != null) _memory[key] = value;
      }
    } catch (_) {
      // Ignore corrupt cache
    }
  }

  Future<void> _saveToDisk() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final encoded = jsonEncode(
        _memory.map((k, v) => MapEntry(k, v.toJson())),
      );
      await prefs.setString(_prefsKey, encoded);
    } catch (_) {
      // Best effort
    }
  }

  /// Returns cached [FeedVideo] for [videoId] if present and not expired.
  /// Only playback URLs are from cache; other fields (username, caption, etc.)
  /// must be merged by the caller from the existing [FeedVideo] if needed.
  Future<FeedVideo?> get(String videoId) async {
    await _loadFromDisk();
    final entry = _memory[videoId];
    if (entry == null) return null;
    final age = DateTime.now().millisecondsSinceEpoch - entry.tsMs;
    if (age > ttl.inMilliseconds) {
      _memory.remove(videoId);
      return null;
    }
    return FeedVideo(
      id: videoId,
      hlsUrl: entry.hlsUrl,
      thumbnailUrl: entry.thumbnailUrl,
      vttUrl: entry.vttUrl,
      isResolved: true,
    );
  }

  /// Stores playback URLs for [videoId]. Evicts oldest entries if over [maxEntries].
  Future<void> put(FeedVideo video) async {
    if (!video.isResolved) return;
    await _loadFromDisk();
    _memory[video.id] = _CacheEntry(
      hlsUrl: video.hlsUrl,
      thumbnailUrl: video.thumbnailUrl,
      vttUrl: video.vttUrl,
      tsMs: DateTime.now().millisecondsSinceEpoch,
    );
    while (_memory.length > maxEntries) {
      String? oldestKey;
      int oldestTs = 0;
      var first = true;
      for (final e in _memory.entries) {
        if (first || e.value.tsMs < oldestTs) {
          oldestTs = e.value.tsMs;
          oldestKey = e.key;
          first = false;
        }
      }
      if (oldestKey != null) _memory.remove(oldestKey);
    }
    _scheduleSaveToDisk();
  }

  void _scheduleSaveToDisk() {
    _saveDebounceTimer?.cancel();
    _saveDebounceTimer = Timer(_saveDebounce, () {
      _saveDebounceTimer = null;
      _saveToDisk();
    });
  }
}
