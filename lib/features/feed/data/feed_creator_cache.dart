import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../domain/feed_video.dart';

/// Cached creator summary for one creator (GetUserSummaries result).
class _CacheEntry {
  _CacheEntry({
    required this.id,
    required this.username,
    this.displayName,
    this.avatarUrl,
    required this.tsMs,
  });

  final String id;
  final String username;
  final String? displayName;
  final String? avatarUrl;
  final int tsMs;

  Map<String, dynamic> toJson() => {
        'id': id,
        'username': username,
        'displayName': displayName,
        'avatarUrl': avatarUrl,
        'tsMs': tsMs,
      };

  static _CacheEntry? fromJson(Map<String, dynamic>? json) {
    if (json == null) return null;
    return _CacheEntry(
      id: json['id'] as String? ?? '',
      username: json['username'] as String? ?? '',
      displayName: json['displayName'] as String?,
      avatarUrl: json['avatarUrl'] as String?,
      tsMs: (json['tsMs'] as num?)?.toInt() ?? 0,
    );
  }
}

/// Creator summary cache: GetUserSummaries result per creator ID.
/// TTL and max entries; LRU eviction. In-memory with disk persistence.
class FeedCreatorCache {
  FeedCreatorCache({
    this.ttl = const Duration(hours: 24),
    this.maxEntries = 200,
  });

  final Duration ttl;
  final int maxEntries;

  static const String _prefsKey = 'feed_creator_cache';

  final Map<String, _CacheEntry> _memory = {};
  bool _loaded = false;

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
        if (value != null && key.isNotEmpty) _memory[key] = value;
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

  /// Returns cached [CreatorSummary] for [creatorId] if present and not expired.
  Future<CreatorSummary?> get(String creatorId) async {
    if (creatorId.isEmpty) return null;
    await _loadFromDisk();
    final entry = _memory[creatorId];
    if (entry == null) return null;
    final age = DateTime.now().millisecondsSinceEpoch - entry.tsMs;
    if (age > ttl.inMilliseconds) {
      _memory.remove(creatorId);
      return null;
    }
    return CreatorSummary(
      id: entry.id,
      username: entry.username,
      displayName: entry.displayName,
      avatarUrl: entry.avatarUrl,
    );
  }

  /// Stores creator summary for [creatorId]. Evicts oldest entries if over [maxEntries].
  Future<void> put(CreatorSummary summary) async {
    if (summary.id.isEmpty) return;
    await _loadFromDisk();
    _memory[summary.id] = _CacheEntry(
      id: summary.id,
      username: summary.username,
      displayName: summary.displayName,
      avatarUrl: summary.avatarUrl,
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
    await _saveToDisk();
  }
}
