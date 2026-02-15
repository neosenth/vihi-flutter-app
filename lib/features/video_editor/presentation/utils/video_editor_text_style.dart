import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Font options for text overlay: display label and font family name for [TextLayer].
const List<({String label, String? fontFamily})> kTextOverlayFonts = [
  (label: 'Roboto', fontFamily: 'Roboto'),
  (label: 'Open Sans', fontFamily: 'Open Sans'),
  (label: 'Lato', fontFamily: 'Lato'),
  (label: 'Oswald', fontFamily: 'Oswald'),
  (label: 'Montserrat', fontFamily: 'Montserrat'),
  (label: 'Playfair Display', fontFamily: 'Playfair Display'),
];

/// Returns a [TextStyle] for overlay text. Uses Google Fonts for [kTextOverlayFonts] families
/// so the font is loaded at runtime in preview and export.
TextStyle getOverlayTextStyle(
  String? fontFamily,
  double fontSize,
  Color color, {
  FontWeight? fontWeight,
  TextDecoration? decoration,
  String? stylePresetId,
}) {
  TextStyle base;
  switch (fontFamily) {
    case 'Roboto':
      base = GoogleFonts.roboto(fontSize: fontSize, color: color, fontWeight: fontWeight);
      break;
    case 'Open Sans':
      base = GoogleFonts.openSans(fontSize: fontSize, color: color, fontWeight: fontWeight);
      break;
    case 'Lato':
      base = GoogleFonts.lato(fontSize: fontSize, color: color, fontWeight: fontWeight);
      break;
    case 'Oswald':
      base = GoogleFonts.oswald(fontSize: fontSize, color: color, fontWeight: fontWeight);
      break;
    case 'Montserrat':
      base = GoogleFonts.montserrat(fontSize: fontSize, color: color, fontWeight: fontWeight);
      break;
    case 'Playfair Display':
      base = GoogleFonts.playfairDisplay(fontSize: fontSize, color: color, fontWeight: fontWeight);
      break;
    default:
      base = TextStyle(
        fontSize: fontSize,
        color: color,
        fontFamily: fontFamily,
        fontWeight: fontWeight,
      );
  }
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
  return _applyTextPreset(
    base,
    color: color,
    stylePresetId: stylePresetId,
  );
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
          Shadow(
            color: Colors.black87,
            offset: Offset(2, 2),
            blurRadius: 0,
          ),
        ],
      );
    case 'neon':
      return base.copyWith(
        shadows: [
          Shadow(
            color: color.withValues(alpha: 0.85),
            blurRadius: 6,
          ),
          Shadow(
            color: color.withValues(alpha: 0.65),
            blurRadius: 14,
          ),
          Shadow(
            color: color.withValues(alpha: 0.4),
            blurRadius: 24,
          ),
        ],
      );
    case 'shimmer':
      return base.copyWith(
        shadows: [
          const Shadow(
            color: Colors.white70,
            blurRadius: 1.5,
          ),
          Shadow(
            color: color.withValues(alpha: 0.45),
            blurRadius: 8,
          ),
        ],
      );
    case 'halo':
      return base.copyWith(
        shadows: const [
          Shadow(
            color: Colors.white,
            blurRadius: 10,
          ),
        ],
      );
    case 'blockOffset':
      return base.copyWith(
        shadows: const [
          Shadow(
            color: Colors.black87,
            offset: Offset(1, 1),
            blurRadius: 0,
          ),
          Shadow(
            color: Colors.black87,
            offset: Offset(2, 2),
            blurRadius: 0,
          ),
          Shadow(
            color: Colors.black87,
            offset: Offset(3, 3),
            blurRadius: 0,
          ),
        ],
      );
    default:
      return base;
  }
}
