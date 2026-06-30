import 'package:flutter/material.dart';

import '../../../core/constants/app_typography.dart';
import '../../../core/theme/vihi_colors.dart';

/// A single gold star glyph followed by the numeric rating. Mirrors the
/// design's `Stars` (one star + value, not a five-star row).
class VihiStars extends StatelessWidget {
  const VihiStars({
    super.key,
    required this.value,
    this.size = 13,
    this.showNumber = true,
  });

  final num value;
  final double size;
  final bool showNumber;

  String get _formatted =>
      value % 1 == 0 ? value.toInt().toString() : value.toStringAsFixed(1);

  @override
  Widget build(BuildContext context) {
    final scheme = context.appFontScheme;
    final colors = context.colors;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.star_rounded, size: size + 4, color: colors.gold),
        if (showNumber) ...[
          const SizedBox(width: 3),
          Text(
            _formatted,
            style: TextStyle(
              fontFamily: scheme.bodyFontFamily,
              fontFamilyFallback: scheme.fontFamilyFallback,
              fontWeight: FontWeight.w700,
              fontSize: size + 0.5,
              color: colors.text,
            ),
          ),
        ],
      ],
    );
  }
}
