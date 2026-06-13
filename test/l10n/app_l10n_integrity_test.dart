import 'dart:convert';
import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vihi/l10n/app_localizations.dart';

const _locales = <String>[
  'en',
  'hi',
  'ta',
  'te',
  'bn',
  'or',
  'mr',
  'gu',
  'kn',
  'ml',
];

// Terms that must stay byte-for-byte English in every locale: brand/proper
// nouns, acronyms, and store names. Business/app-domain nouns (gig, quote,
// post, chat, review, rating, code, …) are intentionally transliterated to each
// locale's native script per the glossary ("business terms in native script,
// never romanized"), so they are deliberately NOT locked here.
const _lockedGlossaryTerms = <String>[
  'ViHi',
  'OTP',
  'profile',
  'feed',
  'Discover',
  'message',
  'messages',
  'Aadhaar',
  'DigiLocker',
  'AI',
  'INR',
  'Play Store',
  'App Store',
];

Map<String, dynamic> _readArb(String locale) {
  final file = File('lib/l10n/app_$locale.arb');
  expect(file.existsSync(), isTrue, reason: 'missing ARB for $locale');
  return json.decode(file.readAsStringSync()) as Map<String, dynamic>;
}

Set<String> _stringKeys(Map<String, dynamic> arb) {
  return arb.keys.where((key) => !key.startsWith('@')).toSet();
}

Set<String> _metadataKeys(Map<String, dynamic> arb) {
  return arb.keys.where((key) => key.startsWith('@')).toSet();
}

Set<String> _placeholderKeys(Map<String, dynamic>? metadata) {
  final placeholders = metadata?['placeholders'];
  if (placeholders is! Map<String, dynamic>) return const {};
  return placeholders.keys.toSet();
}

bool _containsPlaceholder(String value, String placeholder) {
  final escaped = RegExp.escape(placeholder);
  return RegExp('\\{\\s*$escaped\\s*(?:[},])').hasMatch(value);
}

bool _containsLockedTerm(String value, String term) {
  final escaped = RegExp.escape(term);
  return RegExp(
    '(?<![A-Za-z])$escaped(?![A-Za-z])',
    caseSensitive: false,
  ).hasMatch(value);
}

void main() {
  test('ARBs have key parity, non-empty values, and valid metadata', () {
    final template = _readArb('en');
    final templateStringKeys = _stringKeys(template);
    final templateMetadataKeys = _metadataKeys(template);

    for (final locale in _locales) {
      final arb = _readArb(locale);
      expect(arb['@@locale'], locale);
      expect(
        _stringKeys(arb),
        templateStringKeys,
        reason: 'string key mismatch in $locale',
      );
      expect(
        _metadataKeys(arb),
        templateMetadataKeys,
        reason: 'metadata key mismatch in $locale',
      );

      for (final key in templateStringKeys) {
        final value = arb[key];
        expect(value, isA<String>(), reason: '$locale.$key is not a string');
        expect(
          (value as String).trim(),
          isNotEmpty,
          reason: '$locale.$key is empty',
        );
      }

      for (final key in templateMetadataKeys.where(
        (key) => key != '@@locale',
      )) {
        expect(
          arb[key],
          isA<Map<String, dynamic>>(),
          reason: '$locale.$key metadata is not an object',
        );
      }
    }
  });

  test('placeholder metadata and values stay in sync for every locale', () {
    final template = _readArb('en');

    for (final locale in _locales) {
      final arb = _readArb(locale);
      for (final key in _stringKeys(template)) {
        final metadataKey = '@$key';
        final expectedPlaceholders = _placeholderKeys(
          template[metadataKey] as Map<String, dynamic>?,
        );
        final actualPlaceholders = _placeholderKeys(
          arb[metadataKey] as Map<String, dynamic>?,
        );
        expect(
          actualPlaceholders,
          expectedPlaceholders,
          reason: '$locale.$key placeholder metadata mismatch',
        );
        final value = arb[key] as String;
        for (final placeholder in expectedPlaceholders) {
          expect(
            _containsPlaceholder(value, placeholder),
            isTrue,
            reason: '$locale.$key is missing placeholder {$placeholder}',
          );
        }
      }
    }
  });

  test('only one regionless ARB source file per language is checked in', () {
    final arbFiles = Directory('lib/l10n')
        .listSync()
        .whereType<File>()
        .map((file) => file.uri.pathSegments.last)
        .where((name) => name.startsWith('app_') && name.endsWith('.arb'))
        .toSet();

    final expectedFiles = _locales.map((locale) => 'app_$locale.arb').toSet();

    expect(arbFiles, expectedFiles);
  });

  test(
    'generated locales stay regionless and India requests resolve',
    () async {
      final expectedLocales = _locales.map(Locale.new).toList();

      expect(AppLocalizations.supportedLocales, expectedLocales);

      for (final locale in expectedLocales) {
        final resolved = basicLocaleListResolution([
          Locale(locale.languageCode, 'IN'),
        ], AppLocalizations.supportedLocales);
        expect(
          resolved,
          locale,
          reason: '${locale.languageCode} should resolve',
        );

        final l10n = await AppLocalizations.delegate.load(
          Locale(locale.languageCode, 'IN'),
        );
        expect(l10n.localeName, locale.languageCode);
      }
    },
  );

  test('locked business glossary terms remain English-identical', () {
    final english = _readArb('en');
    for (final locale in _locales.where((locale) => locale != 'en')) {
      final arb = _readArb(locale);
      for (final key in _stringKeys(english)) {
        final source = english[key] as String;
        final localized = arb[key] as String;
        for (final term in _lockedGlossaryTerms) {
          if (!_containsLockedTerm(source, term)) continue;
          expect(
            _containsLockedTerm(localized, term),
            isTrue,
            reason: '$locale.$key must preserve "$term": $localized',
          );
        }
      }
    }
  });
}
