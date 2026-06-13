import 'dart:math';

import '../db/app_database.dart';

/// Persists "last dismissed at" timestamps for update prompts (5-min throttle).
/// Uses Drift PreferencesDao, same pattern as [PermissionPreferences].
class AppUpdatePreferences {
  AppUpdatePreferences._();

  static const String keyPlayStoreUpdateAvailableDismissedAt =
      'play_store_update_available_dismissed_at';
  static const String keyOptionalUpdateDismissedAt =
      'optional_update_dismissed_at';
  static const String keyRestartPromptDismissedAt =
      'restart_prompt_dismissed_at';
  static const String keyPatchRolloutBucket = 'shorebird_patch_rollout_bucket';
  static const String keyCachedPolicyJson = 'app_update_cached_policy_json';
  static const String keyStickyRequiredBuild =
      'app_update_sticky_required_build';

  static const Duration _defaultCooldown = Duration(minutes: 5);

  /// Returns when the user last dismissed this prompt, or null if never stored.
  static Future<DateTime?> getLastDismissedAt(String key) async {
    final row = await appDatabaseSingleton.preferencesDao.getEntry(key);
    final ms = row?.intValue;
    if (ms == null) return null;
    return DateTime.fromMillisecondsSinceEpoch(ms);
  }

  /// Saves the current time as the last dismissed time.
  static Future<void> setDismissedNow(String key) async {
    await appDatabaseSingleton.preferencesDao.setInt(
      key,
      DateTime.now().millisecondsSinceEpoch,
    );
  }

  /// True if we have no stored time or the stored time is older than [cooldown].
  static Future<bool> canShowPromptAgain(
    String key, {
    Duration cooldown = _defaultCooldown,
  }) async {
    final last = await getLastDismissedAt(key);
    if (last == null) return true;
    return DateTime.now().difference(last) >= cooldown;
  }

  /// Last backend update policy, serialized as JSON (for offline / cold start).
  static Future<String?> getCachedPolicyJson() async {
    final row = await appDatabaseSingleton.preferencesDao.getEntry(
      keyCachedPolicyJson,
    );
    return row?.stringValue;
  }

  static Future<void> setCachedPolicyJson(String json) async {
    await appDatabaseSingleton.preferencesDao.setString(
      keyCachedPolicyJson,
      json,
    );
  }

  /// Build number that the backend last marked REQUIRED. Returns null when no
  /// sticky verdict is set (stored 0 means cleared).
  static Future<int?> getStickyRequiredBuild() async {
    final row = await appDatabaseSingleton.preferencesDao.getEntry(
      keyStickyRequiredBuild,
    );
    final value = row?.intValue;
    if (value == null || value <= 0) return null;
    return value;
  }

  static Future<void> setStickyRequiredBuild(int build) async {
    await appDatabaseSingleton.preferencesDao.setInt(
      keyStickyRequiredBuild,
      build,
    );
  }

  static Future<void> clearStickyRequiredBuild() async {
    await appDatabaseSingleton.preferencesDao.setInt(keyStickyRequiredBuild, 0);
  }

  static Future<int> getOrCreatePatchRolloutBucket() async {
    final row = await appDatabaseSingleton.preferencesDao.getEntry(
      keyPatchRolloutBucket,
    );
    final existing = row?.intValue;
    if (existing != null && existing >= 1 && existing <= 100) {
      return existing;
    }

    final bucket = Random().nextInt(100) + 1;
    await appDatabaseSingleton.preferencesDao.setInt(
      keyPatchRolloutBucket,
      bucket,
    );
    return bucket;
  }
}
