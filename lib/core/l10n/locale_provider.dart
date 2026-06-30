import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../db/app_database.dart';
import '../../features/profile/data/repositories/profile_repository.dart';
import 'locale_codes.dart';

export 'locale_codes.dart';

const _localeKey = 'app_locale';
const _defaultLocale = defaultAppLocale;

/// Locale state
class LocaleState {
  final Locale locale;
  final bool isLoading;

  const LocaleState({required this.locale, this.isLoading = false});

  LocaleState copyWith({Locale? locale, bool? isLoading}) {
    return LocaleState(
      locale: locale ?? this.locale,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}

/// Locale notifier (Riverpod 3 AsyncNotifier – loads saved locale in build())
class LocaleNotifier extends AsyncNotifier<LocaleState> {
  Locale? _normalizeLocale(Locale locale) {
    final canonical = canonicalLocaleTag(locale);
    for (final supportedLocale in supportedLocales) {
      if (canonicalLocaleTag(supportedLocale) == canonical) {
        return supportedLocale;
      }
    }
    return null;
  }

  /// The best supported locale for the device's preferred languages, or the
  /// default ([_defaultLocale], en-IN) when none of them is supported. Used only
  /// when the user has not made an explicit choice yet (no persisted
  /// `app_locale`), so the app follows the system language until they pick one.
  Locale _systemLocale() {
    for (final locale in WidgetsBinding.instance.platformDispatcher.locales) {
      // Gate on canonicalLocaleTagOrEmpty (returns '' for anything outside the
      // supported set) rather than _normalizeLocale: the latter's canonicalizer
      // collapses every unknown language to en-IN, so it could never reject an
      // unsupported language and the loop would always stop on the first OS
      // locale. This lets an unsupported primary fall through to a supported
      // lower-preference language before we default to English.
      final tag = canonicalLocaleTagOrEmpty(locale.toLanguageTag());
      if (tag.isNotEmpty) return localeFromCanonicalTag(tag);
    }
    return _defaultLocale;
  }

  @override
  Future<LocaleState> build() async {
    try {
      final row = await appDatabaseSingleton.preferencesDao.getEntry(
        _localeKey,
      );
      final code = row?.stringValue;
      if (code != null) {
        final locale = _normalizeLocale(localeFromCanonicalTag(code));
        if (locale != null) {
          return LocaleState(locale: locale, isLoading: false);
        }
      }
    } catch (_) {}
    // No explicit choice persisted yet → follow the system language (supported
    // match, else English). Not persisted here, so it keeps following the OS
    // until the user explicitly picks a language.
    return LocaleState(locale: _systemLocale(), isLoading: false);
  }

  Future<void> setLocale(Locale locale) async {
    final normalizedLocale = _normalizeLocale(locale);
    if (normalizedLocale == null) return;
    state = AsyncValue.data(state.value!.copyWith(locale: normalizedLocale));
    try {
      await appDatabaseSingleton.preferencesDao.setString(
        _localeKey,
        canonicalLocaleTag(normalizedLocale),
      );
      // Fire and forget RPC sync to Backend
      ref
          .read(profileRepositoryProvider)
          .updateNotificationLocale(canonicalLocaleTag(normalizedLocale));
    } catch (_) {}
  }

  void setLocaleByCode(String code) {
    setLocale(localeFromCanonicalTag(code));
  }

  /// Drops back to the no-explicit-choice state (called on logout, after the
  /// persisted `app_locale` is cleared). Re-detects the system language rather
  /// than hard-pinning English, so it matches [build]'s no-choice path and the
  /// post-logout UI doesn't flip to English then snap back on the next launch.
  void resetToDefault() {
    state = AsyncValue.data(
      LocaleState(locale: _systemLocale(), isLoading: false),
    );
  }
}

/// Provider for locale state (`AsyncValue<LocaleState>`)
final localeProvider = AsyncNotifierProvider<LocaleNotifier, LocaleState>(
  LocaleNotifier.new,
);

/// Convenience provider for just the locale (handles AsyncValue unwrap)
final currentLocaleProvider = Provider<Locale>((ref) {
  return ref.watch(localeProvider).value?.locale ?? _defaultLocale;
});
