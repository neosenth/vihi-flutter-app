import 'dart:convert';

import '../db/app_database.dart';

/// Persists a minimal inbox snapshot for cold-start (show last list while API loads).
/// Clear on logout.
class InboxCachePreferences {
  InboxCachePreferences._();

  static const String _namespace = 'inbox_snapshot';
  static const int _maxItems = 50;
  static const int _maxJsonBytes = 200 * 1024;

  static String _entryKeyForUser(String userId) => 'user:$userId';

  /// Saved item shape matches inbox list item: name, message, time, avatarUrl, conversationId, otherUserId, unreadCount.
  static Future<void> save({
    required String userId,
    required List<Map<String, dynamic>> items,
  }) async {
    final normalizedUserId = userId.trim();
    if (normalizedUserId.isEmpty) return;
    if (items.isEmpty) return;
    final trimmed = items.take(_maxItems).toList();
    final json = jsonEncode(trimmed);
    if (json.length > _maxJsonBytes) return;
    await appDatabaseSingleton.featureCacheDao.putEntry(
      namespace: _namespace,
      entryKey: _entryKeyForUser(normalizedUserId),
      payload: json,
      savedAtMs: DateTime.now().millisecondsSinceEpoch,
    );
  }

  /// Returns the saved list or null if missing/invalid.
  static Future<List<Map<String, dynamic>>?> load({
    required String userId,
  }) async {
    final normalizedUserId = userId.trim();
    if (normalizedUserId.isEmpty) return null;
    final row = await appDatabaseSingleton.featureCacheDao.getEntry(
      namespace: _namespace,
      entryKey: _entryKeyForUser(normalizedUserId),
    );
    final json = row?.payload;
    if (json == null || json.isEmpty) return null;
    try {
      final decoded = jsonDecode(json) as List<dynamic>;
      return decoded
          .map((e) => Map<String, dynamic>.from(e as Map<dynamic, dynamic>))
          .toList();
    } catch (_) {
      return null;
    }
  }

  /// Call on logout so next user doesn't see previous inbox.
  static Future<void> clearForUser(String userId) async {
    final normalizedUserId = userId.trim();
    if (normalizedUserId.isEmpty) return;
    await appDatabaseSingleton.featureCacheDao.deleteEntry(
      namespace: _namespace,
      entryKey: _entryKeyForUser(normalizedUserId),
    );
  }

  static Future<void> clearAll() async {
    await appDatabaseSingleton.featureCacheDao.clearNamespace(_namespace);
  }
}
