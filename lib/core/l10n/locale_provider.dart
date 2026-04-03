import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../l10n/app_localizations.dart';
import '../db/app_database.dart';
import '../../features/profile/data/repositories/profile_repository.dart';

const _localeKey = 'app_locale';

/// Language option with display info
class LanguageOption {
  final String code;
  final String name;
  final String nativeName;
  final String script;
  final String displayName;
  final String region;

  const LanguageOption({
    required this.code,
    required this.name,
    required this.nativeName,
    required this.script,
    required this.displayName,
    required this.region,
  });

  /// First letter of the language in its native script (e.g., ह for Hindi, E for English)
  String get firstLetterInNative {
    final s = nativeName.isNotEmpty ? nativeName : name;
    if (s.isEmpty) return '';
    return String.fromCharCode(s.runes.first);
  }
}

/// Supported languages
const supportedLanguages = [
  LanguageOption(
    code: 'en',
    name: 'English',
    nativeName: 'English',
    script: 'E',
    displayName: 'English',
    region: 'India',
  ),
  LanguageOption(
    code: 'hi',
    name: 'Hindi',
    nativeName: 'हिन्दी',
    script: 'हि',
    displayName: 'हिन्दी',
    region: 'भारत',
  ),
  LanguageOption(
    code: 'ta',
    name: 'Tamil',
    nativeName: 'தமிழ்',
    script: 'த',
    displayName: 'தமிழ்',
    region: 'இந்தியா',
  ),
  LanguageOption(
    code: 'te',
    name: 'Telugu',
    nativeName: 'తెలుగు',
    script: 'త',
    displayName: 'తెలుగు',
    region: 'భారతదేశం',
  ),
  LanguageOption(
    code: 'bn',
    name: 'Bengali',
    nativeName: 'বাংলা',
    script: 'বা',
    displayName: 'বাংলা',
    region: 'ভারত',
  ),
  LanguageOption(
    code: 'mr',
    name: 'Marathi',
    nativeName: 'मराठी',
    script: 'म',
    displayName: 'मराठी',
    region: 'भारत',
  ),
  LanguageOption(
    code: 'gu',
    name: 'Gujarati',
    nativeName: 'ગુજરાતી',
    script: 'ગુ',
    displayName: 'ગુજરાતી',
    region: 'ભારત',
  ),
  LanguageOption(
    code: 'kn',
    name: 'Kannada',
    nativeName: 'ಕನ್ನಡ',
    script: 'ಕ',
    displayName: 'ಕನ್ನಡ',
    region: 'ಭಾರತ',
  ),
  LanguageOption(
    code: 'ml',
    name: 'Malayalam',
    nativeName: 'മലയാളം',
    script: 'മ',
    displayName: 'മലയാളം',
    region: 'ഇന്ത്യ',
  ),
];

/// Supported locales for Flutter
const supportedLocales = AppLocalizations.supportedLocales;

/// Get language option by code
LanguageOption getLanguageByCode(String code) {
  return supportedLanguages.firstWhere(
    (lang) => lang.code == code,
    orElse: () => supportedLanguages.first,
  );
}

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
    for (final supportedLocale in supportedLocales) {
      if (supportedLocale.languageCode == locale.languageCode) {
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
        final locale = _normalizeLocale(Locale(code));
        if (locale != null) {
          return LocaleState(locale: locale, isLoading: false);
        }
      }
    } catch (_) {}
    return const LocaleState(locale: Locale('en'), isLoading: false);
  }

  Future<void> setLocale(Locale locale) async {
    final normalizedLocale = _normalizeLocale(locale);
    if (normalizedLocale == null) return;
    state = AsyncValue.data(state.value!.copyWith(locale: normalizedLocale));
    try {
      await appDatabaseSingleton.preferencesDao.setString(
        _localeKey,
        normalizedLocale.languageCode,
      );
      // Fire and forget RPC sync to Backend
      ref
          .read(profileRepositoryProvider)
          .updateNotificationLocale(normalizedLocale.languageCode);
    } catch (_) {}
  }

  void setLocaleByCode(String code) {
    setLocale(Locale(code));
  }

  void resetToDefault() {
    state = const AsyncValue.data(
      LocaleState(locale: Locale('en'), isLoading: false),
    );
  }
}

/// Provider for locale state (`AsyncValue<LocaleState>`)
final localeProvider = AsyncNotifierProvider<LocaleNotifier, LocaleState>(
  LocaleNotifier.new,
);

/// Convenience provider for just the locale (handles AsyncValue unwrap)
final currentLocaleProvider = Provider<Locale>((ref) {
  return ref.watch(localeProvider).value?.locale ?? const Locale('en');
});
