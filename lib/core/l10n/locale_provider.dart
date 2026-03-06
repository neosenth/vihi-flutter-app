import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _localeKey = 'app_locale';

/// Language option with display info
class LanguageOption {
  final String code;
  final String name;
  final String nativeName;
  final String script;
  final String displayName;
  final String region;
  final String flagEmoji;

  const LanguageOption({
    required this.code,
    required this.name,
    required this.nativeName,
    required this.script,
    required this.displayName,
    required this.region,
    required this.flagEmoji,
  });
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
    flagEmoji: '🇮🇳',
  ),
  LanguageOption(
    code: 'hi',
    name: 'Hindi',
    nativeName: 'हिन्दी',
    script: 'हि',
    displayName: 'हिन्दी',
    region: 'भारत',
    flagEmoji: '🇮🇳',
  ),
  LanguageOption(
    code: 'ta',
    name: 'Tamil',
    nativeName: 'தமிழ்',
    script: 'தமி',
    displayName: 'தமிழ்',
    region: 'இந்தியா',
    flagEmoji: '🇮🇳',
  ),
  LanguageOption(
    code: 'te',
    name: 'Telugu',
    nativeName: 'తెలుగు',
    script: 'తెలు',
    displayName: 'తెలుగు',
    region: 'భారతదేశం',
    flagEmoji: '🇮🇳',
  ),
  LanguageOption(
    code: 'bn',
    name: 'Bengali',
    nativeName: 'বাংলা',
    script: 'বাং',
    displayName: 'বাংলা',
    region: 'ভারত',
    flagEmoji: '🇮🇳',
  ),
  LanguageOption(
    code: 'mr',
    name: 'Marathi',
    nativeName: 'मराठी',
    script: 'मरा',
    displayName: 'मराठी',
    region: 'भारत',
    flagEmoji: '🇮🇳',
  ),
  LanguageOption(
    code: 'gu',
    name: 'Gujarati',
    nativeName: 'ગુજરાતી',
    script: 'ગુજ',
    displayName: 'ગુજરાતી',
    region: 'ભારત',
    flagEmoji: '🇮🇳',
  ),
  LanguageOption(
    code: 'kn',
    name: 'Kannada',
    nativeName: 'ಕನ್ನಡ',
    script: 'ಕನ್',
    displayName: 'ಕನ್ನಡ',
    region: 'ಭಾರತ',
    flagEmoji: '🇮🇳',
  ),
  LanguageOption(
    code: 'ml',
    name: 'Malayalam',
    nativeName: 'മലയാളം',
    script: 'മളാ',
    displayName: 'മലയാളം',
    region: 'ഇന്ത്യ',
    flagEmoji: '🇮🇳',
  ),
];

/// Supported locales for Flutter
const supportedLocales = [
  Locale('en'),
  Locale('hi'),
  Locale('ta'),
  Locale('te'),
  Locale('bn'),
  Locale('mr'),
  Locale('gu'),
  Locale('kn'),
  Locale('ml'),
];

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
  @override
  Future<LocaleState> build() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final code = prefs.getString(_localeKey);
      if (code != null && supportedLocales.any((l) => l.languageCode == code)) {
        return LocaleState(locale: Locale(code), isLoading: false);
      }
    } catch (_) {}
    return const LocaleState(locale: Locale('en'), isLoading: false);
  }

  Future<void> setLocale(Locale locale) async {
    if (!supportedLocales.contains(locale)) return;
    state = AsyncValue.data(state.value!.copyWith(locale: locale));
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_localeKey, locale.languageCode);
    } catch (_) {}
  }

  void setLocaleByCode(String code) {
    setLocale(Locale(code));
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
