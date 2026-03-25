import '../db/app_database.dart';

/// Persists the last time a cooldown-backed permission prompt was deferred or denied.
/// Uses string keys; callers map permission kinds to keys in PermissionService.
class PermissionPreferences {
  PermissionPreferences._();

  static const String _prefix = 'permission_';
  static const String _suffixDeniedAt = '_denied_at';

  static String keyFor(String permissionKey) =>
      '$_prefix$permissionKey$_suffixDeniedAt';

  /// Returns when the user last deferred or denied this permission for a cooldown-backed flow.
  static Future<DateTime?> getLastDeniedAt(String permissionKey) async {
    final key = keyFor(permissionKey);
    final row = await appDatabaseSingleton.preferencesDao.getEntry(key);
    final ms = row?.intValue;
    if (ms == null) return null;
    return DateTime.fromMillisecondsSinceEpoch(ms);
  }

  /// Saves the current time as the last deferred/denied time for this permission.
  static Future<void> setLastDeniedAt(String permissionKey) async {
    await appDatabaseSingleton.preferencesDao.setInt(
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
