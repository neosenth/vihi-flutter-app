import 'package:vihi_api/common/v1/localization.pb.dart' as localizationv1;

import '../../../core/l10n/localized_text_value.dart';
import 'localized_content_display_mode.dart';

String localizedTextForMode(
  localizationv1.LocalizedText text,
  LocalizedContentDisplayMode mode,
) {
  return mode.showOriginal
      ? localizedSourceText(text)
      : localizedDisplayText(text);
}

bool localizedHasTranslatedText(localizationv1.LocalizedText text) {
  return localizedIsTranslated(text);
}
