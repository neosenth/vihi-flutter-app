import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _localeKey = 'app_locale';

/// Language option with display info
class LanguageOption {
  final String code;
  final String name;
  final String nativeName;
  final String script; // The character to show in circle (e.g., 'E' for English, 'हि' for Hindi)

  const LanguageOption({
    required this.code,
    required this.name,
    required this.nativeName,
    required this.script,
  });
}

/// Supported languages
const supportedLanguages = [
  LanguageOption(
    code: 'en',
    name: 'English',
    nativeName: 'English',
    script: 'E',
  ),
  LanguageOption(
    code: 'hi',
    name: 'Hindi',
    nativeName: 'हिन्दी',
    script: 'हि',
  ),
];

/// Supported locales for Flutter
const supportedLocales = [
  Locale('en'),
  Locale('hi'),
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

  const LocaleState({
    required this.locale,
    this.isLoading = false,
  });

  LocaleState copyWith({Locale? locale, bool? isLoading}) {
    return LocaleState(
      locale: locale ?? this.locale,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}

/// Locale notifier with persistence
class LocaleNotifier extends StateNotifier<LocaleState> {
  LocaleNotifier() : super(const LocaleState(locale: Locale('en'))) {
    _loadSavedLocale();
  }

  Future<void> _loadSavedLocale() async {
    state = state.copyWith(isLoading: true);
    try {
      final prefs = await SharedPreferences.getInstance();
      final code = prefs.getString(_localeKey);
      if (code != null && supportedLocales.any((l) => l.languageCode == code)) {
        state = LocaleState(locale: Locale(code), isLoading: false);
      } else {
        state = state.copyWith(isLoading: false);
      }
    } catch (e) {
      state = state.copyWith(isLoading: false);
    }
  }

  Future<void> setLocale(Locale locale) async {
    if (!supportedLocales.contains(locale)) return;

    state = state.copyWith(locale: locale);

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_localeKey, locale.languageCode);
    } catch (e) {
      // Silently fail - locale is already updated in memory
    }
  }

  void setLocaleByCode(String code) {
    setLocale(Locale(code));
  }
}

/// Provider for locale state
final localeProvider = StateNotifierProvider<LocaleNotifier, LocaleState>((ref) {
  return LocaleNotifier();
});

/// Convenience provider for just the locale
final currentLocaleProvider = Provider<Locale>((ref) {
  return ref.watch(localeProvider).locale;
});

