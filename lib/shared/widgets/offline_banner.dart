import 'package:flutter/material.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

import '../../core/constants/app_spacing.dart';
import '../../core/constants/app_typography.dart';
import '../../core/theme/vihi_colors.dart';
import '../../l10n/app_localizations.dart';

/// Slim banner shown at the top of the shell when the device is offline.
/// Informs users that some features may be limited until connectivity returns.
class OfflineBanner extends StatelessWidget {
  const OfflineBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      color: colors.warning,
      child: SafeArea(
        top: true,
        bottom: false,
        child: Row(
          children: [
            Icon(
              Iconsax.cloud_cross,
              size: AppSpacing.iconMd,
              color: colors.textPrimary,
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Text(
                l10n.offlineBannerMessage,
                style: context.appTypography.bodySmall.copyWith(
                  color: colors.textPrimary,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
