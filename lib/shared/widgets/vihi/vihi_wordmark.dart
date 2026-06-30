import 'package:flutter/material.dart';

import '../../../core/constants/app_typography.dart';

/// The ViHi serif wordmark ("ViHi" in Cormorant Garamond) with an optional
/// uppercase, wide-tracked tagline beneath it.
///
/// Designed to sit over imagery (e.g. the auth hero), so its colour is a fixed
/// cream rather than a theme token — it must stay legible over the dimmed photo
/// in both the light and dark app themes. The brand name itself is always
/// Cormorant (it does not localise); the tagline uses the locale body font.
class VihiWordmark extends StatelessWidget {
  const VihiWordmark({
    super.key,
    this.size = 48,
    this.tagline,
    this.color = const Color(0xFFF6EFE2),
  });

  /// Wordmark font size in logical pixels.
  final double size;

  /// Optional tagline shown (uppercased + tracked) below the wordmark.
  final String? tagline;

  /// Wordmark colour. Defaults to cream so it reads over the hero photo.
  final Color color;

  @override
  Widget build(BuildContext context) {
    final scheme = context.appFontScheme;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          'ViHi',
          style: TextStyle(
            fontFamily: AppFontFamilies.cormorantGaramond,
            fontVariations: const [FontVariation('wght', 600)],
            fontWeight: FontWeight.w600,
            fontSize: size,
            height: 1.0,
            letterSpacing: 0.5,
            color: color,
            shadows: const [
              Shadow(
                color: Color(0x73000000),
                offset: Offset(0, 1),
                blurRadius: 22,
              ),
            ],
          ),
        ),
        if (tagline != null && tagline!.isNotEmpty) ...[
          SizedBox(height: size * 0.13),
          Text(
            tagline!.toUpperCase(),
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: scheme.bodyFontFamily,
              fontFamilyFallback: scheme.fontFamilyFallback,
              fontWeight: FontWeight.w600,
              fontSize: 11,
              letterSpacing: 3.5,
              height: 1.0,
              color: color.withValues(alpha: 0.72),
              shadows: const [
                Shadow(
                  color: Color(0x4D000000),
                  offset: Offset(0, 1),
                  blurRadius: 12,
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}
