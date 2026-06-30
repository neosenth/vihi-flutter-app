import 'package:flutter/material.dart';

import '../../../core/constants/app_animations.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/constants/app_typography.dart';
import '../../../core/theme/vihi_colors.dart';

/// Shared confirm/cancel alert with consistent styling and optional fade/scale animation.
/// Use [AppAlert.show] for destructive actions (e.g. block, delete) with [isDestructive] true.
class AppAlertDialog extends StatelessWidget {
  static const double _maxWidth = 420;
  static const double _stackedActionsBreakpoint = 320;

  final String title;
  final String message;
  final String confirmLabel;
  final String? cancelLabel;
  final VoidCallback onConfirm;
  final VoidCallback? onCancel;
  final bool isDestructive;

  const AppAlertDialog({
    super.key,
    required this.title,
    required this.message,
    required this.confirmLabel,
    this.cancelLabel,
    required this.onConfirm,
    this.onCancel,
    this.isDestructive = false,
  });

  /// Shows an alert dialog with fade + scale transition.
  /// Returns true if user confirmed, false if cancelled/dismissed.
  static Future<bool> show(
    BuildContext context, {
    required String title,
    required String message,
    required String confirmLabel,
    String? cancelLabel,
    VoidCallback? onConfirm,
    VoidCallback? onCancel,
    bool isDestructive = false,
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
        return AppAlertDialog(
          title: title,
          message: message,
          confirmLabel: confirmLabel,
          cancelLabel: cancelLabel,
          onConfirm: () {
            Navigator.of(context).pop(true);
            onConfirm?.call();
          },
          onCancel: onCancel != null || cancelLabel != null
              ? () {
                  Navigator.of(context).pop(false);
                  onCancel?.call();
                }
              : null,
          isDestructive: isDestructive,
        );
      },
    );
    return result ?? false;
  }

  @override
  Widget build(BuildContext context) {
    final typography = context.appTypography;
    final colors = context.colors;

    return Dialog(
      insetPadding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.xl,
        vertical: AppSpacing.xl,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
      ),
      elevation: 0,
      backgroundColor: colors.bg,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: _maxWidth),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.xl,
            AppSpacing.xl,
            AppSpacing.xl,
            AppSpacing.lg,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                title,
                style: typography.h5.copyWith(
                  color: colors.textPrimary,
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  height: 1.25,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                message,
                style: typography.bodyMedium.copyWith(
                  color: colors.textSecondary,
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  height: 1.45,
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              _buildActions(context),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildActions(BuildContext context) {
    final hasCancel = cancelLabel != null && onCancel != null;

    return LayoutBuilder(
      builder: (context, constraints) {
        final shouldStack =
            hasCancel && constraints.maxWidth < _stackedActionsBreakpoint;
        if (shouldStack) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildConfirmButton(context),
              const SizedBox(height: AppSpacing.sm),
              _buildCancelButton(context),
            ],
          );
        }

        return Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            if (hasCancel) ...[
              _buildCancelButton(context),
              const SizedBox(width: AppSpacing.md),
            ],
            ConstrainedBox(
              constraints: const BoxConstraints(minWidth: 116),
              child: _buildConfirmButton(context),
            ),
          ],
        );
      },
    );
  }

  Widget _buildCancelButton(BuildContext context) {
    final colors = context.colors;
    return TextButton(
      onPressed: onCancel,
      style: TextButton.styleFrom(
        minimumSize: const Size(0, AppSpacing.buttonHeight),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        foregroundColor: colors.textSecondary,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.buttonRadius),
        ),
      ),
      child: Text(
        cancelLabel!,
        style: context.appTypography.buttonMedium.copyWith(
          color: colors.textSecondary,
          fontSize: 15,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  Widget _buildConfirmButton(BuildContext context) {
    final colors = context.colors;
    return FilledButton(
      onPressed: onConfirm,
      style: FilledButton.styleFrom(
        minimumSize: const Size(0, AppSpacing.buttonHeight),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        backgroundColor: isDestructive ? colors.error : colors.primary,
        foregroundColor: colors.textOnPrimary,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.buttonRadius),
        ),
      ),
      child: Text(
        confirmLabel,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: context.appTypography.buttonMedium.copyWith(
          fontSize: 15,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
