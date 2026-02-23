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
];

/// Supported locales for Flutter
const supportedLocales = [Locale('en'), Locale('hi')];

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
