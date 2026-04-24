import 'package:vihi_api/common/v1/localization.pb.dart' as localizationv1;

import 'locale_codes.dart';

String localizedDisplayText(localizationv1.LocalizedText text) {
  final displayText = text.displayText.trim();
  if (displayText.isNotEmpty) {
    return text.displayText;
  }
  return text.sourceText;
}

String localizedSourceText(localizationv1.LocalizedText text) {
  final sourceText = text.sourceText.trim();
  if (sourceText.isNotEmpty) {
    return text.sourceText;
  }
  return text.displayText;
}

bool localizedIsTranslated(localizationv1.LocalizedText text) {
  final displayText = localizedDisplayText(text).trim();
  final sourceText = localizedSourceText(text).trim();
  return text.isTranslated &&
      displayText.isNotEmpty &&
      sourceText.isNotEmpty &&
      displayText != sourceText;
}

String localizedSourceLocale(localizationv1.LocalizedText text) {
  return canonicalLocaleTagOrEmpty(text.sourceLocale);
}

String localizedDisplayLocale(localizationv1.LocalizedText text) {
  final displayLocale = canonicalLocaleTagOrEmpty(text.displayLocale);
  if (displayLocale.isNotEmpty) {
    return displayLocale;
  }
  return canonicalLocaleTagOrEmpty(text.sourceLocale);
}

localizationv1.TranslationAvailability localizedAvailability(
  localizationv1.LocalizedText text,
) {
  return text.availability;
}
