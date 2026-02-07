import 'package:shared_preferences/shared_preferences.dart';

/// Persists "last denied at" timestamps per permission for 24h re-ask cooldown.
/// Uses string keys; callers map [PermissionKind] to keys (e.g. in PermissionService).
class PermissionPreferences {
  PermissionPreferences._();

  static const String _prefix = 'permission_';
  static const String _suffixDeniedAt = '_denied_at';

  static String keyFor(String permissionKey) =>
      '$_prefix$permissionKey$_suffixDeniedAt';

  /// Returns when the user last denied this permission, or null if never stored.
  static Future<DateTime?> getLastDeniedAt(String permissionKey) async {
    final prefs = await SharedPreferences.getInstance();
    final key = keyFor(permissionKey);
    final ms = prefs.getInt(key);
    if (ms == null) return null;
    return DateTime.fromMillisecondsSinceEpoch(ms);
  }

  /// Saves the current time as the last denied time for this permission.
  static Future<void> setLastDeniedAt(String permissionKey) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(
      keyFor(permissionKey),
      DateTime.now().millisecondsSinceEpoch,
    );
  }

  /// True if we have no stored denial or the stored time is older than [cooldown].
  static Future<bool> canAskAgain(
    String permissionKey, {
    Duration cooldown = const Duration(hours: 24),
  }) async {
    final last = await getLastDeniedAt(permissionKey);
    if (last == null) return true;
    return DateTime.now().difference(last) >= cooldown;
  }
}
