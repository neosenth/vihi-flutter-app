import 'package:flutter/material.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

import '../../../core/constants/app_animations.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/constants/app_typography.dart';
import '../vihi_button.dart';

enum PermissionPrimerVariant { compact, spotlight }

class PermissionPrimerDialogConfig {
  const PermissionPrimerDialogConfig({
    required this.title,
    required this.message,
    required this.confirmLabel,
    required this.cancelLabel,
    required this.icon,
    this.footer,
    this.variant = PermissionPrimerVariant.compact,
    this.accentColor = AppColors.primary,
  });

  final String title;
  final String message;
  final String confirmLabel;
  final String cancelLabel;
  final IconData icon;
  final String? footer;
  final PermissionPrimerVariant variant;
  final Color accentColor;
}

class PermissionPrimerDialog extends StatelessWidget {
  const PermissionPrimerDialog({super.key, required this.config});

  final PermissionPrimerDialogConfig config;

  static Future<bool> show(
    BuildContext context, {
    required PermissionPrimerDialogConfig config,
    bool barrierDismissible = false,
  }) async {
    final result = await showGeneralDialog<bool>(
      context: context,
      barrierDismissible: barrierDismissible,
      barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
      barrierColor: AppColors.overlay,
      transitionDuration: AppAnimations.dialogTransition,
      transitionBuilder: (context, animation, secondaryAnimation, child) {
        final curveAnimation = CurvedAnimation(
          parent: animation,
          curve: AppAnimations.dialogCurve,
          reverseCurve: Curves.easeInCubic,
        );
        return FadeTransition(
          opacity: curveAnimation,
          child: ScaleTransition(
            scale: Tween<double>(begin: 0.95, end: 1.0).animate(curveAnimation),
            child: child,
          ),
        );
      },
      pageBuilder: (context, animation, secondaryAnimation) {
        return PermissionPrimerDialog(config: config);
      },
    );
    return result ?? false;
  }

  @override
  Widget build(BuildContext context) {
    final spotlight = config.variant == PermissionPrimerVariant.spotlight;
    final mediaQuery = MediaQuery.of(context);
    final maxDialogHeight =
        mediaQuery.size.height - (AppSpacing.xl * 2) - (AppSpacing.lg * 2);

    return Dialog(
      insetPadding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.xl,
        vertical: AppSpacing.xl,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
      ),
      elevation: 0,
      backgroundColor: AppColors.surface,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: 360, maxHeight: maxDialogHeight),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Flexible(
              fit: FlexFit.loose,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _PermissionPrimerHero(config: config),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.xl,
                        AppSpacing.xl,
                        AppSpacing.xl,
                        AppSpacing.lg,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            config.title,
                            textAlign: TextAlign.center,
                            style: context.appTypography.h4.copyWith(
                              color: AppColors.textPrimary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.md),
                          Text(
                            config.message,
                            textAlign: TextAlign.center,
                            style: context.appTypography.bodyMedium.copyWith(
                              color: AppColors.textSecondary,
                              fontWeight: FontWeight.w600,
                              height: 1.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.xl,
                0,
                AppSpacing.xl,
                AppSpacing.lg,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(height: spotlight ? AppSpacing.md : AppSpacing.sm),
                  VihiButton(
                    text: config.confirmLabel,
                    onPressed: () => Navigator.of(context).pop(true),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(false),
                    child: Text(
                      config.cancelLabel,
                      textAlign: TextAlign.center,
                      style: context.appTypography.buttonMedium.copyWith(
                        color: AppColors.textSecondary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  if (config.footer != null &&
                      config.footer!.trim().isNotEmpty) ...[
                    SizedBox(height: spotlight ? AppSpacing.lg : AppSpacing.md),
                    Text(
                      config.footer!,
                      textAlign: TextAlign.center,
                      style: context.appTypography.labelSmall.copyWith(
                        color: AppColors.textSecondary,
                        letterSpacing: 0.8,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PermissionPrimerHero extends StatelessWidget {
  const _PermissionPrimerHero({required this.config});

  final PermissionPrimerDialogConfig config;

  @override
  Widget build(BuildContext context) {
    final spotlight = config.variant == PermissionPrimerVariant.spotlight;
    final accent = config.accentColor;
    final textScale = MediaQuery.textScalerOf(context).scale(1);
    final heroHeight = spotlight
        ? (textScale > 1.3 ? 200.0 : 236.0)
        : (textScale > 1.3 ? 152.0 : 176.0);
    final badgeSize = spotlight
        ? (textScale > 1.3 ? 96.0 : 112.0)
        : (textScale > 1.3 ? 76.0 : 88.0);
    final iconSize = spotlight
        ? (textScale > 1.3 ? 42.0 : 48.0)
        : (textScale > 1.3 ? 34.0 : 38.0);
    final topOffset = spotlight
        ? (textScale > 1.3 ? 24.0 : 32.0)
        : (textScale > 1.3 ? 20.0 : 24.0);
    final pulseBottom = spotlight
        ? (textScale > 1.3 ? 28.0 : 44.0)
        : (textScale > 1.3 ? 20.0 : 28.0);

    return Container(
      height: heroHeight,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            accent.withValues(alpha: 0.76),
            accent.withValues(alpha: 0.92),
          ],
        ),
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(AppSpacing.radiusXl),
        ),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned(
            top: topOffset,
            child: Container(
              width: badgeSize,
              height: badgeSize,
              decoration: const BoxDecoration(
                color: AppColors.surface,
                shape: BoxShape.circle,
              ),
              child: Icon(config.icon, color: accent, size: iconSize),
            ),
          ),
          Positioned(
            bottom: pulseBottom,
            child: _PermissionPulse(accent: accent, spotlight: spotlight),
          ),
        ],
      ),
    );
  }
}

class _PermissionPulse extends StatelessWidget {
  const _PermissionPulse({required this.accent, required this.spotlight});

  final Color accent;
  final bool spotlight;

  @override
  Widget build(BuildContext context) {
    final heights = spotlight
        ? const [18.0, 30.0, 42.0, 30.0, 18.0]
        : const [12.0, 20.0, 30.0, 20.0, 12.0];
    final width = spotlight ? 6.0 : 5.0;
    final spacing = spotlight ? 6.0 : 5.0;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (int i = 0; i < heights.length; i++) ...[
          Container(
            width: width,
            height: heights[i],
            decoration: BoxDecoration(
              color: AppColors.surface.withValues(alpha: 0.94),
              borderRadius: BorderRadius.circular(AppSpacing.radiusFull),
            ),
          ),
          if (i < heights.length - 1) SizedBox(width: spacing),
        ],
      ],
    );
  }
}

IconData primerIconForKind(String kind) {
  switch (kind) {
    case 'notification':
      return Iconsax.notification_copy;
    case 'microphone':
      return Iconsax.microphone_copy;
    case 'camera':
      return Iconsax.camera_copy;
    case 'photos':
      return Iconsax.gallery_copy;
    case 'location':
      return Iconsax.location_copy;
    default:
      return Iconsax.shield_tick_copy;
  }
}
