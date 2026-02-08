import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// Persists a minimal inbox snapshot for cold-start (show last list while API loads).
/// Clear on logout.
class InboxCachePreferences {
  InboxCachePreferences._();

  static const String _key = 'inbox_cache';
  static const int _maxItems = 50;
  static const int _maxJsonBytes = 200 * 1024;

  /// Saved item shape matches inbox list item: name, message, time, avatarUrl, conversationId, otherUserId, unreadCount.
  static Future<void> save(List<Map<String, dynamic>> items) async {
    if (items.isEmpty) return;
    final trimmed = items.take(_maxItems).toList();
    final json = jsonEncode(trimmed);
    if (json.length > _maxJsonBytes) return;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, json);
  }

  /// Returns the saved list or null if missing/invalid.
  static Future<List<Map<String, dynamic>>?> load() async {
    final prefs = await SharedPreferences.getInstance();
    final json = prefs.getString(_key);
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
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
  }
}
