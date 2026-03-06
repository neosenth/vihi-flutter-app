import 'dart:convert';

import '../../../core/db/app_database.dart';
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

  static const String _namespace = 'feed_creator';

  /// Returns cached [CreatorSummary] for [creatorId] if present and not expired.
  Future<CreatorSummary?> get(String creatorId) async {
    if (creatorId.isEmpty) return null;
    final row = await appDatabaseSingleton.featureCacheDao.getEntry(
      namespace: _namespace,
      entryKey: creatorId,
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
        entryKey: creatorId,
      );
      return null;
    }
    await appDatabaseSingleton.featureCacheDao.touch(
      namespace: _namespace,
      entryKey: creatorId,
      nowMs: DateTime.now().millisecondsSinceEpoch,
    );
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
    final entry = _CacheEntry(
      id: summary.id,
      username: summary.username,
      displayName: summary.displayName,
      avatarUrl: summary.avatarUrl,
      tsMs: DateTime.now().millisecondsSinceEpoch,
    );
    await appDatabaseSingleton.featureCacheDao.putEntry(
      namespace: _namespace,
      entryKey: summary.id,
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
