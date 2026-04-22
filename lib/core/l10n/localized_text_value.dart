import 'package:vihi_api/common/v1/localization.pb.dart' as localizationv1;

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
