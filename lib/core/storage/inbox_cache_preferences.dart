import 'dart:convert';

import '../db/app_database.dart';

/// Persists a minimal inbox snapshot for cold-start (show last list while API loads).
/// Clear on logout.
class InboxCachePreferences {
  InboxCachePreferences._();

  static const String _namespace = 'inbox_snapshot';
  static const String _key = 'main';
  static const int _maxItems = 50;
  static const int _maxJsonBytes = 200 * 1024;

  /// Saved item shape matches inbox list item: name, message, time, avatarUrl, conversationId, otherUserId, unreadCount.
  static Future<void> save(List<Map<String, dynamic>> items) async {
    if (items.isEmpty) return;
    final trimmed = items.take(_maxItems).toList();
    final json = jsonEncode(trimmed);
    if (json.length > _maxJsonBytes) return;
    await appDatabaseSingleton.featureCacheDao.putEntry(
      namespace: _namespace,
      entryKey: _key,
      payload: json,
      savedAtMs: DateTime.now().millisecondsSinceEpoch,
    );
  }

  /// Returns the saved list or null if missing/invalid.
  static Future<List<Map<String, dynamic>>?> load() async {
    final row = await appDatabaseSingleton.featureCacheDao.getEntry(
      namespace: _namespace,
      entryKey: _key,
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
  static Future<void> clear() async {
    await appDatabaseSingleton.featureCacheDao.deleteEntry(
      namespace: _namespace,
      entryKey: _key,
    );
  }
}
