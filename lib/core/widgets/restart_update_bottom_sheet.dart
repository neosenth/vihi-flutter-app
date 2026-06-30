import 'package:flutter/material.dart';

import '../constants/app_spacing.dart';
import '../services/app_update_models.dart';
import '../theme/vihi_colors.dart';
import '../../l10n/app_localizations.dart';

Future<PatchRestartPromptAction> showRestartUpdateBottomSheet(
  BuildContext context, {
  required AppPatchRelaunchMode relaunchMode,
  required bool allowRemindLater,
}) async {
  if (!context.mounted) return PatchRestartPromptAction.dismissed;
  final result = await showModalBottomSheet<PatchRestartPromptAction>(
    context: context,
    backgroundColor: Colors.transparent,
    isDismissible: allowRemindLater,
    enableDrag: allowRemindLater,
    builder: (ctx) => _RestartUpdateSheetContent(
      relaunchMode: relaunchMode,
      allowRemindLater: allowRemindLater,
    ),
  );
  return result ?? PatchRestartPromptAction.dismissed;
}

class _RestartUpdateSheetContent extends StatelessWidget {
  const _RestartUpdateSheetContent({
    required this.relaunchMode,
    required this.allowRemindLater,
  });

  final AppPatchRelaunchMode relaunchMode;
  final bool allowRemindLater;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final primaryLabel = relaunchMode == AppPatchRelaunchMode.automatic
        ? l10n.restartNow
        : l10n.appUpdateCloseAppToApply;
    final message = relaunchMode == AppPatchRelaunchMode.automatic
        ? l10n.appUpdatePatchReadyAutoRestartMessage
        : l10n.appUpdateReopenManuallyMessage;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.xl),
      decoration: BoxDecoration(
        color: context.colors.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        boxShadow: const [
          BoxShadow(
            color: Color.fromRGBO(0, 0, 0, 0.15),
            offset: Offset(0, -2),
            blurRadius: 12,
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 8),
            Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.only(bottom: AppSpacing.md),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(2),
                color: context.colors.line,
              ),
            ),
            Text(
              l10n.updateReadyTitle,
              style: Theme.of(
                context,
              ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(message, style: Theme.of(context).textTheme.bodyMedium),
            const SizedBox(height: AppSpacing.xl),
            ElevatedButton(
              onPressed: () =>
                  Navigator.of(context).pop(PatchRestartPromptAction.applyNow),
              child: Text(primaryLabel),
            ),
            if (allowRemindLater) ...[
              const SizedBox(height: AppSpacing.sm),
              TextButton(
                onPressed: () => Navigator.of(
                  context,
                ).pop(PatchRestartPromptAction.remindLater),
                child: Text(l10n.remindMeIn5Min),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
