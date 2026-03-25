import 'package:flutter/material.dart';

import '../../../../core/constants/app_typography.dart';

/// Font options for text overlay: local-only app font families for [TextLayer].
const List<({String label, String? fontFamily})> kTextOverlayFonts = [
  (label: 'Nunito Sans', fontFamily: AppTypography.bodyFontFamily),
  (label: 'Poppins', fontFamily: AppTypography.headingFontFamily),
];

/// Returns a [TextStyle] for overlay text using bundled local font assets only.
TextStyle getOverlayTextStyle(
  String? fontFamily,
  double fontSize,
  Color color, {
  FontWeight? fontWeight,
  FontStyle? fontStyle,
  TextDecoration? decoration,
  String? stylePresetId,
}) {
  var base = TextStyle(
    fontSize: fontSize,
    color: color,
    fontFamily: fontFamily ?? AppTypography.bodyFontFamily,
    fontWeight: fontWeight,
    fontStyle: fontStyle,
  );
  if (decoration != null) {
    base = base.copyWith(decoration: decoration);
  } else {
    // Keep export rasterization deterministic; never inherit underline from ambient text style.
    base = base.copyWith(decoration: TextDecoration.none);
  }
  base = base.copyWith(
    decorationColor: base.color,
    decorationStyle: TextDecorationStyle.solid,
  );
  return _applyTextPreset(base, color: color, stylePresetId: stylePresetId);
}

TextStyle _applyTextPreset(
  TextStyle base, {
  required Color color,
  String? stylePresetId,
}) {
  switch (stylePresetId) {
    case 'hardShadow':
      return base.copyWith(
        shadows: const [
          Shadow(color: Colors.black87, offset: Offset(2, 2), blurRadius: 0),
        ],
      );
    case 'neon':
      return base.copyWith(
        shadows: [
          Shadow(color: color.withValues(alpha: 0.85), blurRadius: 6),
          Shadow(color: color.withValues(alpha: 0.65), blurRadius: 14),
          Shadow(color: color.withValues(alpha: 0.4), blurRadius: 24),
        ],
      );
    case 'shimmer':
      return base.copyWith(
        shadows: [
          const Shadow(color: Colors.white70, blurRadius: 1.5),
          Shadow(color: color.withValues(alpha: 0.45), blurRadius: 8),
        ],
      );
    case 'halo':
      return base.copyWith(
        shadows: const [Shadow(color: Colors.white, blurRadius: 10)],
      );
    case 'blockOffset':
      return base.copyWith(
        shadows: const [
          Shadow(color: Colors.black87, offset: Offset(1, 1), blurRadius: 0),
          Shadow(color: Colors.black87, offset: Offset(2, 2), blurRadius: 0),
          Shadow(color: Colors.black87, offset: Offset(3, 3), blurRadius: 0),
        ],
      );
    default:
      return base;
  }
}
