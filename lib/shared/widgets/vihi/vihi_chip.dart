import 'package:flutter/material.dart';

import '../../../core/constants/app_spacing.dart';
import '../../../core/constants/app_typography.dart';
import '../../../core/theme/vihi_colors.dart';

/// Pill selector chip. Active = gold fill / on-gold text; inactive = inset
/// surface fill / muted text with a hairline border. Mirrors `Chip`.
class VihiChip extends StatelessWidget {
  const VihiChip({
    super.key,
    required this.label,
    this.active = false,
    this.onTap,
  });

  final String label;
  final bool active;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = context.appFontScheme;
    final colors = context.colors;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSpacing.radiusFull),
        child: Container(
          height: AppSpacing.chipHeight,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: active ? colors.gold : colors.surface2,
            borderRadius: BorderRadius.circular(AppSpacing.radiusFull),
            border: active
                ? null
                : Border.all(color: colors.line, width: 1),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontFamily: scheme.bodyFontFamily,
              fontFamilyFallback: scheme.fontFamilyFallback,
              fontWeight: FontWeight.w600,
              fontSize: 14,
              letterSpacing: 0.2,
              color: active ? colors.onGold : colors.muted,
            ),
          ),
        ),
      ),
    );
  }
}
