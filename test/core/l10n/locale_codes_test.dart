import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vihi/core/l10n/locale_codes.dart';

void main() {
  test('canonicalizes supported India locale tags', () {
    const cases = <String, String>{
      'en': 'en-IN',
      'en-IN': 'en-IN',
      'en_IN': 'en-IN',
      'hi': 'hi-IN',
      'or': 'or-IN',
      'or-IN': 'or-IN',
      'or_IN': 'or-IN',
      'unsupported': defaultAppLocaleTag,
      '': defaultAppLocaleTag,
    };

    for (final entry in cases.entries) {
      expect(canonicalLocaleTagFromString(entry.key), entry.value);
    }
  });

  test(
    'canonicalLocaleTagOrEmpty resolves Odia and rejects unsupported tags',
    () {
      expect(canonicalLocaleTagOrEmpty('or'), 'or-IN');
      expect(canonicalLocaleTagOrEmpty('or_IN'), 'or-IN');
      expect(canonicalLocaleTagOrEmpty('unsupported'), isEmpty);
      expect(canonicalLocaleTagOrEmpty(''), isEmpty);
    },
  );

  test('Odia is exposed as a selectable supported language and locale', () {
    final language = getLanguageByCode('or');

    expect(language.code, 'or-IN');
    expect(language.name, 'Odia');
    expect(language.nativeName, 'ଓଡ଼ିଆ');
    expect(
      supportedLocales.any((locale) => locale == const Locale('or', 'IN')),
      isTrue,
    );
  });

  test('localizes language names into the selected app locale', () {
    expect(localizedLanguageNameForCode('hi-IN', 'en-IN'), 'Hindi');
    expect(localizedLanguageNameForCode('ta-IN', 'en-IN'), 'Tamil');
    expect(localizedLanguageNameForCode('or-IN', 'en-IN'), 'Odia');

    expect(localizedLanguageNameForCode('en-IN', 'hi-IN'), 'अंग्रेज़ी');
    expect(localizedLanguageNameForCode('ta-IN', 'hi-IN'), 'तमिल');
    expect(localizedLanguageNameForCode('or-IN', 'hi-IN'), 'ओड़िया');

    expect(
      localizedLanguageName(getLanguageByCode('or'), const Locale('or', 'IN')),
      'ଓଡ଼ିଆ',
    );
  });
}
