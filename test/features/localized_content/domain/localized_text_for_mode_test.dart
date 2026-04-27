import 'package:flutter_test/flutter_test.dart';
import 'package:vihi/features/localized_content/domain/localized_content_display_mode.dart';
import 'package:vihi/features/localized_content/domain/localized_text_for_mode.dart';
import 'package:vihi_api/common/v1/localization.pb.dart' as localizationv1;

void main() {
  test('localizedTextForMode returns translated display text by default', () {
    final text = localizationv1.LocalizedText(
      sourceText: 'Original caption',
      displayText: 'Translated caption',
      isTranslated: true,
    );

    expect(
      localizedTextForMode(text, LocalizedContentDisplayMode.translated),
      'Translated caption',
    );
  });

  test('localizedTextForMode returns source text in original mode', () {
    final text = localizationv1.LocalizedText(
      sourceText: 'Original caption',
      displayText: 'Translated caption',
      isTranslated: true,
    );

    expect(
      localizedTextForMode(text, LocalizedContentDisplayMode.original),
      'Original caption',
    );
  });

  test(
    'localizedHasTranslatedText requires real source/display difference',
    () {
      final translated = localizationv1.LocalizedText(
        sourceText: 'Original caption',
        displayText: 'Translated caption',
        isTranslated: true,
      );
      final sameText = localizationv1.LocalizedText(
        sourceText: 'Same caption',
        displayText: 'Same caption',
        isTranslated: true,
      );

      expect(localizedHasTranslatedText(translated), isTrue);
      expect(localizedHasTranslatedText(sameText), isFalse);
    },
  );
}
