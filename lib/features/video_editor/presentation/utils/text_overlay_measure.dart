import 'package:flutter/material.dart';

import 'video_editor_text_style.dart';

/// Measures text with the same style/padding as [TextLayer] preview for consistency.
/// Used when adding a text layer and when snapping text rect after resize.
/// Uses [getOverlayTextStyle] when [fontFamily] is provided so Google Fonts metrics match.
Size measureTextOverlaySize(
  String text,
  double fontSize,
  int color, [
  String? fontFamily,
  String? stylePresetId,
]) {
  if (text.isEmpty) {
    return Size(0, fontSize * 1.2);
  }
  final style = getOverlayTextStyle(
    fontFamily,
    fontSize,
    Color(color),
    stylePresetId: stylePresetId,
  );
  final painter = TextPainter(
    text: TextSpan(text: text, style: style),
    textDirection: TextDirection.ltr,
    maxLines: null,
  );
  painter.layout(minWidth: 0, maxWidth: 600.0);
  const paddingX = 8.0;
  const paddingY = 1.0;
  return Size(painter.width + paddingX * 2, painter.height + paddingY * 2);
}
