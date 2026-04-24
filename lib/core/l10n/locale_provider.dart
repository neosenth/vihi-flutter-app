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
    return const LocaleState(locale: _defaultLocale, isLoading: false);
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

  void resetToDefault() {
    state = const AsyncValue.data(
      LocaleState(locale: _defaultLocale, isLoading: false),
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
