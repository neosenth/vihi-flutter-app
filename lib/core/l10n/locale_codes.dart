import 'package:flutter/material.dart';

const defaultAppLocale = Locale('en', 'IN');
const defaultAppLocaleTag = 'en-IN';

/// Language option with display info.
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

  /// First letter of the language in its native script.
  String get firstLetterInNative {
    final s = nativeName.isNotEmpty ? nativeName : name;
    if (s.isEmpty) return '';
    return String.fromCharCode(s.runes.first);
  }
}

/// Canonical BCP-47 India locales supported by the app and backend.
const supportedLanguages = [
  LanguageOption(
    code: 'en-IN',
    name: 'English',
    nativeName: 'English',
    script: 'E',
    displayName: 'English',
    region: 'India',
  ),
  LanguageOption(
    code: 'hi-IN',
    name: 'Hindi',
    nativeName: 'हिन्दी',
    script: 'हि',
    displayName: 'हिन्दी',
    region: 'भारत',
  ),
  LanguageOption(
    code: 'ta-IN',
    name: 'Tamil',
    nativeName: 'தமிழ்',
    script: 'த',
    displayName: 'தமிழ்',
    region: 'இந்தியா',
  ),
  LanguageOption(
    code: 'te-IN',
    name: 'Telugu',
    nativeName: 'తెలుగు',
    script: 'త',
    displayName: 'తెలుగు',
    region: 'భారతదేశం',
  ),
  LanguageOption(
    code: 'bn-IN',
    name: 'Bengali',
    nativeName: 'বাংলা',
    script: 'বা',
    displayName: 'বাংলা',
    region: 'ভারত',
  ),
  LanguageOption(
    code: 'mr-IN',
    name: 'Marathi',
    nativeName: 'मराठी',
    script: 'म',
    displayName: 'मराठी',
    region: 'भारत',
  ),
  LanguageOption(
    code: 'gu-IN',
    name: 'Gujarati',
    nativeName: 'ગુજરાતી',
    script: 'ગુ',
    displayName: 'ગુજરાતી',
    region: 'ભારત',
  ),
  LanguageOption(
    code: 'kn-IN',
    name: 'Kannada',
    nativeName: 'ಕನ್ನಡ',
    script: 'ಕ',
    displayName: 'ಕನ್ನಡ',
    region: 'ಭಾರತ',
  ),
  LanguageOption(
    code: 'ml-IN',
    name: 'Malayalam',
    nativeName: 'മലയാളം',
    script: 'മ',
    displayName: 'മലയാളം',
    region: 'ഇന്ത്യ',
  ),
];

const supportedLocales = <Locale>[
  Locale('en', 'IN'),
  Locale('hi', 'IN'),
  Locale('ta', 'IN'),
  Locale('te', 'IN'),
  Locale('bn', 'IN'),
  Locale('mr', 'IN'),
  Locale('gu', 'IN'),
  Locale('kn', 'IN'),
  Locale('ml', 'IN'),
];

LanguageOption getLanguageByCode(String code) {
  final canonicalCode = canonicalLocaleTagFromString(code);
  return supportedLanguages.firstWhere(
    (lang) => lang.code == canonicalCode,
    orElse: () => supportedLanguages.first,
  );
}

String canonicalLocaleTag(Locale locale) {
  return canonicalLocaleTagFromString(locale.toLanguageTag());
}

String canonicalLocaleTagFromString(String value) {
  final normalized = value.trim().replaceAll('_', '-').toLowerCase();
  if (normalized.isEmpty) return defaultAppLocaleTag;
  final language = normalized.split('-').first;
  switch (language) {
    case 'en':
      return 'en-IN';
    case 'hi':
      return 'hi-IN';
    case 'ta':
      return 'ta-IN';
    case 'te':
      return 'te-IN';
    case 'bn':
      return 'bn-IN';
    case 'mr':
      return 'mr-IN';
    case 'gu':
      return 'gu-IN';
    case 'kn':
      return 'kn-IN';
    case 'ml':
      return 'ml-IN';
    default:
      return defaultAppLocaleTag;
  }
}

String canonicalLocaleTagOrEmpty(String value) {
  final normalized = value.trim().replaceAll('_', '-').toLowerCase();
  if (normalized.isEmpty) return '';
  final language = normalized.split('-').first;
  for (final option in supportedLanguages) {
    if (option.code.toLowerCase().split('-').first == language) {
      return option.code;
    }
  }
  return '';
}

Locale localeFromCanonicalTag(String value) {
  final canonical = canonicalLocaleTagFromString(value);
  final parts = canonical.split('-');
  return Locale(parts[0], parts[1]);
}
