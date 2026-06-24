import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vihi/core/constants/app_typography.dart';

void main() {
  test('font scheme resolves correctly for every supported locale', () {
    const expectedFamilies = <String, String>{
      'en': AppFontFamilies.cormorantGaramond,
      'hi': AppFontFamilies.notoSansDevanagari,
      'mr': AppFontFamilies.notoSansDevanagari,
      'ta': AppFontFamilies.notoSansTamil,
      'te': AppFontFamilies.notoSansTelugu,
      'bn': AppFontFamilies.notoSansBengali,
      'or': AppFontFamilies.notoSansOriya,
      'gu': AppFontFamilies.notoSansGujarati,
      'kn': AppFontFamilies.notoSansKannada,
      'ml': AppFontFamilies.notoSansMalayalam,
    };

    for (final entry in expectedFamilies.entries) {
      final scheme = AppTypography.resolveFontScheme(Locale(entry.key));
      expect(
        scheme.headingFontFamily,
        entry.value,
        reason: 'Unexpected heading font for ${entry.key}',
      );
      if (entry.key == 'en') {
        expect(scheme.bodyFontFamily, AppFontFamilies.hankenGrotesk);
      } else {
        expect(
          scheme.bodyFontFamily,
          entry.value,
          reason: 'Unexpected body font for ${entry.key}',
        );
      }
    }

    final regionalEnglish = AppTypography.resolveFontScheme(
      const Locale.fromSubtags(languageCode: 'en', countryCode: 'GB'),
    );
    expect(regionalEnglish.headingFontFamily, AppFontFamilies.cormorantGaramond);
    expect(regionalEnglish.bodyFontFamily, AppFontFamilies.hankenGrotesk);
  });
}
