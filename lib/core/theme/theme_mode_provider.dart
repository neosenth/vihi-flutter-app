import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../db/app_database.dart';

const _themeModeKey = 'app_theme_mode';

/// Persisted app [ThemeMode] (system / light / dark).
///
/// Defaults to [ThemeMode.system] so the app follows the OS appearance until
/// the user explicitly picks a mode from the account screen. Mirrors the
/// `LocaleNotifier` pattern: an [AsyncNotifier] that loads the saved value from
/// the Drift preferences table in [build].
class ThemeModeNotifier extends AsyncNotifier<ThemeMode> {
  static ThemeMode _decode(String? value) {
    switch (value) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      case 'system':
      default:
        return ThemeMode.system;
    }
  }

  static String _encode(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.light:
        return 'light';
      case ThemeMode.dark:
        return 'dark';
      case ThemeMode.system:
        return 'system';
    }
  }

  @override
  Future<ThemeMode> build() async {
    try {
      final row = await appDatabaseSingleton.preferencesDao.getEntry(
        _themeModeKey,
      );
      return _decode(row?.stringValue);
    } catch (_) {
      return ThemeMode.system;
    }
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    if (state.value == mode) return;
    state = AsyncValue.data(mode);
    try {
      await appDatabaseSingleton.preferencesDao.setString(
        _themeModeKey,
        _encode(mode),
      );
    } catch (_) {
      // Best-effort persistence; the in-memory state is already updated.
    }
  }
}

/// Provider for the persisted theme mode (`AsyncValue<ThemeMode>`).
final themeModeProvider = AsyncNotifierProvider<ThemeModeNotifier, ThemeMode>(
  ThemeModeNotifier.new,
);

/// Convenience provider that unwraps the [AsyncValue] to a plain [ThemeMode],
/// defaulting to [ThemeMode.system] while loading.
final currentThemeModeProvider = Provider<ThemeMode>((ref) {
  return ref.watch(themeModeProvider).value ?? ThemeMode.system;
});
