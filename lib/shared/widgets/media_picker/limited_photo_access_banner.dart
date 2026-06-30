import 'package:flutter/material.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

import '../../../app.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/theme/vihi_colors.dart';

class LimitedPhotoAccessBanner extends StatelessWidget {
  const LimitedPhotoAccessBanner({
    super.key,
    required this.onAddMore,
    this.dark = false,
    this.margin = EdgeInsets.zero,
  });

  final VoidCallback onAddMore;
  final bool dark;
  final EdgeInsetsGeometry margin;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final background = dark ? const Color(0xFF27272B) : colors.goldTint;
    final borderColor = dark
        ? Colors.white.withValues(alpha: 0.10)
        : colors.primary.withValues(alpha: 0.18);
    final titleColor = dark ? Colors.white : colors.textPrimary;
    final bodyColor = dark
        ? Colors.white.withValues(alpha: 0.70)
        : colors.textSecondary;

    return Container(
      margin: margin,
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: colors.primary.withValues(alpha: dark ? 0.18 : 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              Iconsax.gallery_add_copy,
              color: colors.primary,
              size: 21,
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.l10n.limitedPhotoAccessTitle,
                  style: TextStyle(
                    color: titleColor,
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  context.l10n.limitedPhotoAccessBody,
                  style: TextStyle(
                    color: bodyColor,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    height: 1.35,
                    letterSpacing: 0,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton(
                    onPressed: onAddMore,
                    style: TextButton.styleFrom(
                      minimumSize: Size.zero,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 0,
                        vertical: 6,
                      ),
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    child: Text(context.l10n.addMore),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
