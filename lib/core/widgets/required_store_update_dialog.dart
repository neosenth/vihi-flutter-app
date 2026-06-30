import 'package:flutter/material.dart';

import '../constants/app_spacing.dart';
import '../services/app_update_models.dart';
import '../theme/vihi_colors.dart';
import '../../l10n/app_localizations.dart';

Future<RequiredStorePromptAction> showRequiredStoreUpdateDialog(
  BuildContext context, {
  required bool installReady,
}) async {
  if (!context.mounted) return RequiredStorePromptAction.retry;
  final result = await showGeneralDialog<RequiredStorePromptAction>(
    context: context,
    barrierDismissible: false,
    barrierLabel: 'required_store_update',
    transitionDuration: const Duration(milliseconds: 220),
    pageBuilder: (ctx, animation, secondaryAnimation) {
      return _RequiredStoreUpdateDialogContent(installReady: installReady);
    },
    transitionBuilder: (ctx, animation, secondaryAnimation, child) {
      final curved = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutCubic,
      );
      return FadeTransition(
        opacity: curved,
        child: SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0, 0.04),
            end: Offset.zero,
          ).animate(curved),
          child: child,
        ),
      );
    },
  );
  return result ?? RequiredStorePromptAction.retry;
}

class _RequiredStoreUpdateDialogContent extends StatelessWidget {
  const _RequiredStoreUpdateDialogContent({required this.installReady});

  final bool installReady;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    return Material(
      color: colors.bg,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: AppSpacing.xl),
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  color: colors.primary.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(24),
                ),
                alignment: Alignment.center,
                child: Icon(
                  Icons.system_update_alt_rounded,
                  size: 38,
                  color: colors.primary,
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              Text(
                installReady
                    ? l10n.appUpdateStoreInstallRequiredTitle
                    : l10n.appUpdateStoreRequiredTitle,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: colors.textPrimary,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                installReady
                    ? l10n.appUpdateStoreInstallRequiredMessage
                    : l10n.appUpdateStoreRequiredMessage,
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: colors.textSecondary,
                  height: 1.45,
                ),
              ),
              const Spacer(),
              ElevatedButton(
                onPressed: () => Navigator.of(
                  context,
                ).pop(RequiredStorePromptAction.updateNow),
                child: Text(
                  installReady ? l10n.appUpdateInstallNow : l10n.update,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              OutlinedButton(
                onPressed: () =>
                    Navigator.of(context).pop(RequiredStorePromptAction.retry),
                child: Text(l10n.retry),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
