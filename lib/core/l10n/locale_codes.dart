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
    code: 'or-IN',
    name: 'Odia',
    nativeName: 'ଓଡ଼ିଆ',
    script: 'ଓ',
    displayName: 'ଓଡ଼ିଆ',
    region: 'ଭାରତ',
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
  Locale('or', 'IN'),
  Locale('mr', 'IN'),
  Locale('gu', 'IN'),
  Locale('kn', 'IN'),
  Locale('ml', 'IN'),
];

const _localizedLanguageNames = <String, Map<String, String>>{
  'en-IN': {
    'en-IN': 'English',
    'hi-IN': 'Hindi',
    'ta-IN': 'Tamil',
    'te-IN': 'Telugu',
    'bn-IN': 'Bengali',
    'or-IN': 'Odia',
    'mr-IN': 'Marathi',
    'gu-IN': 'Gujarati',
    'kn-IN': 'Kannada',
    'ml-IN': 'Malayalam',
  },
  'hi-IN': {
    'en-IN': 'अंग्रेज़ी',
    'hi-IN': 'हिन्दी',
    'ta-IN': 'तमिल',
    'te-IN': 'तेलुगु',
    'bn-IN': 'बंगाली',
    'or-IN': 'ओड़िया',
    'mr-IN': 'मराठी',
    'gu-IN': 'गुजराती',
    'kn-IN': 'कन्नड़',
    'ml-IN': 'मलयालम',
  },
  'ta-IN': {
    'en-IN': 'ஆங்கிலம்',
    'hi-IN': 'இந்தி',
    'ta-IN': 'தமிழ்',
    'te-IN': 'தெலுங்கு',
    'bn-IN': 'பெங்காலி',
    'or-IN': 'ஒடியா',
    'mr-IN': 'மராத்தி',
    'gu-IN': 'குஜராத்தி',
    'kn-IN': 'கன்னடம்',
    'ml-IN': 'மலையாளம்',
  },
  'te-IN': {
    'en-IN': 'ఇంగ్లీష్',
    'hi-IN': 'హిందీ',
    'ta-IN': 'తమిళం',
    'te-IN': 'తెలుగు',
    'bn-IN': 'బెంగాలీ',
    'or-IN': 'ఒడియా',
    'mr-IN': 'మరాఠీ',
    'gu-IN': 'గుజరాతీ',
    'kn-IN': 'కన్నడ',
    'ml-IN': 'మలయాళం',
  },
  'bn-IN': {
    'en-IN': 'ইংরেজি',
    'hi-IN': 'হিন্দি',
    'ta-IN': 'তামিল',
    'te-IN': 'তেলুগু',
    'bn-IN': 'বাংলা',
    'or-IN': 'ওড়িয়া',
    'mr-IN': 'মারাঠি',
    'gu-IN': 'গুজরাটি',
    'kn-IN': 'কন্নড়',
    'ml-IN': 'মালায়ালাম',
  },
  'or-IN': {
    'en-IN': 'ଇଂରାଜୀ',
    'hi-IN': 'ହିନ୍ଦୀ',
    'ta-IN': 'ତାମିଲ୍',
    'te-IN': 'ତେଲୁଗୁ',
    'bn-IN': 'ବଙ୍ଗାଳୀ',
    'or-IN': 'ଓଡ଼ିଆ',
    'mr-IN': 'ମରାଠୀ',
    'gu-IN': 'ଗୁଜରାଟୀ',
    'kn-IN': 'କନ୍ନଡ',
    'ml-IN': 'ମଲୟାଳମ୍',
  },
  'mr-IN': {
    'en-IN': 'इंग्रजी',
    'hi-IN': 'हिंदी',
    'ta-IN': 'तमिळ',
    'te-IN': 'तेलुगू',
    'bn-IN': 'बंगाली',
    'or-IN': 'ओडिया',
    'mr-IN': 'मराठी',
    'gu-IN': 'गुजराती',
    'kn-IN': 'कन्नड',
    'ml-IN': 'मल्याळम',
  },
  'gu-IN': {
    'en-IN': 'અંગ્રેજી',
    'hi-IN': 'હિન્દી',
    'ta-IN': 'તમિલ',
    'te-IN': 'તેલુગુ',
    'bn-IN': 'બંગાળી',
    'or-IN': 'ઓડિયા',
    'mr-IN': 'મરાઠી',
    'gu-IN': 'ગુજરાતી',
    'kn-IN': 'કન્નડ',
    'ml-IN': 'મલયાલમ',
  },
  'kn-IN': {
    'en-IN': 'ಇಂಗ್ಲಿಷ್',
    'hi-IN': 'ಹಿಂದಿ',
    'ta-IN': 'ತಮಿಳು',
    'te-IN': 'ತೆಲುಗು',
    'bn-IN': 'ಬೆಂಗಾಲಿ',
    'or-IN': 'ಒಡಿಯಾ',
    'mr-IN': 'ಮರಾಠಿ',
    'gu-IN': 'ಗುಜರಾತಿ',
    'kn-IN': 'ಕನ್ನಡ',
    'ml-IN': 'ಮಲಯಾಳಂ',
  },
  'ml-IN': {
    'en-IN': 'ഇംഗ്ലീഷ്',
    'hi-IN': 'ഹിന്ദി',
    'ta-IN': 'തമിഴ്',
    'te-IN': 'തെലുങ്ക്',
    'bn-IN': 'ബംഗാളി',
    'or-IN': 'ഒഡിയ',
    'mr-IN': 'മറാത്തി',
    'gu-IN': 'ഗുജറാത്തി',
    'kn-IN': 'കന്നഡ',
    'ml-IN': 'മലയാളം',
  },
};

LanguageOption getLanguageByCode(String code) {
  final canonicalCode = canonicalLocaleTagFromString(code);
  return supportedLanguages.firstWhere(
    (lang) => lang.code == canonicalCode,
    orElse: () => supportedLanguages.first,
  );
}

String localizedLanguageName(LanguageOption language, Locale locale) {
  return localizedLanguageNameForCode(
    language.code,
    canonicalLocaleTag(locale),
  );
}

String localizedLanguageNameForCode(String languageCode, String localeCode) {
  final canonicalLanguageCode = canonicalLocaleTagFromString(languageCode);
  final canonicalLocaleCode = canonicalLocaleTagFromString(localeCode);
  return _localizedLanguageNames[canonicalLocaleCode]?[canonicalLanguageCode] ??
      getLanguageByCode(canonicalLanguageCode).name;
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
    case 'or':
      return 'or-IN';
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
