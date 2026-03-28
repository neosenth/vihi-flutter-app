import 'dart:convert';

import '../../../core/db/app_database.dart';
import '../domain/feed_content.dart';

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
    AppDatabase? database,
  }) : _database = database ?? appDatabaseSingleton;

  final Duration ttl;
  final int maxEntries;
  final AppDatabase _database;

  static const String _namespace = 'feed_creator';

  String _namespaceForViewer(String viewerId) {
    final normalizedViewerId = viewerId.trim();
    return '$_namespace|viewer:${Uri.encodeComponent(normalizedViewerId)}';
  }

  /// Returns cached [CreatorSummary] for [creatorId] if present and not expired.
  Future<CreatorSummary?> get({
    required String viewerId,
    required String creatorId,
  }) async {
    final normalizedViewerId = viewerId.trim();
    if (normalizedViewerId.isEmpty || creatorId.isEmpty) return null;
    final row = await _database.featureCacheDao.getEntry(
      namespace: _namespaceForViewer(normalizedViewerId),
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
      await _database.featureCacheDao.deleteEntry(
        namespace: _namespaceForViewer(normalizedViewerId),
        entryKey: creatorId,
      );
      return null;
    }
    await _database.featureCacheDao.touch(
      namespace: _namespaceForViewer(normalizedViewerId),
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
  Future<void> put({
    required String viewerId,
    required CreatorSummary summary,
  }) async {
    final normalizedViewerId = viewerId.trim();
    if (normalizedViewerId.isEmpty || summary.id.isEmpty) return;
    final entry = _CacheEntry(
      id: summary.id,
      username: summary.username,
      displayName: summary.displayName,
      avatarUrl: summary.avatarUrl,
      tsMs: DateTime.now().millisecondsSinceEpoch,
    );
    await _database.featureCacheDao.putEntry(
      namespace: _namespaceForViewer(normalizedViewerId),
      entryKey: summary.id,
      payload: jsonEncode(entry.toJson()),
      savedAtMs: entry.tsMs,
      ttlMs: ttl.inMilliseconds,
    );
    await _database.featureCacheDao.pruneNamespace(
      namespace: _namespaceForViewer(normalizedViewerId),
      maxEntries: maxEntries,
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
