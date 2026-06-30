import 'package:flutter/material.dart';

import '../constants/app_spacing.dart';
import '../services/app_update_models.dart';
import '../theme/vihi_colors.dart';
import '../../l10n/app_localizations.dart';

Future<UpdateAvailablePromptAction> showUpdateAvailableBottomSheet(
  BuildContext context,
) async {
  if (!context.mounted) return UpdateAvailablePromptAction.dismissed;
  final result = await showModalBottomSheet<UpdateAvailablePromptAction>(
    context: context,
    backgroundColor: Colors.transparent,
    isDismissible: true,
    enableDrag: true,
    builder: (ctx) => const _UpdateAvailableSheetContent(),
  );
  return result ?? UpdateAvailablePromptAction.dismissed;
}

class _UpdateAvailableSheetContent extends StatelessWidget {
  const _UpdateAvailableSheetContent();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.xl),
      decoration: BoxDecoration(
        color: colors.surface,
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
                color: colors.lineStrong,
              ),
            ),
            Text(
              l10n.updateAvailableTitle,
              style: Theme.of(
                context,
              ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              l10n.updateAvailableMessage,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: AppSpacing.xl),
            ElevatedButton(
              onPressed: () => Navigator.of(
                context,
              ).pop(UpdateAvailablePromptAction.updateNow),
              child: Text(l10n.update),
            ),
            const SizedBox(height: AppSpacing.sm),
            TextButton(
              onPressed: () => Navigator.of(
                context,
              ).pop(UpdateAvailablePromptAction.remindLater),
              child: Text(l10n.remindMeIn5Min),
            ),
          ],
        ),
      ),
    );
  }
}
