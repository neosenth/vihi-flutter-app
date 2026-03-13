import 'package:flutter/material.dart';

import '../constants/app_spacing.dart';
import '../storage/app_update_preferences.dart';

import '../../app.dart';

/// Bottom sheet shown when a Play Store update is available.
/// Returns true if user tapped [Update], false if [Remind me in 5 min], null if dismissed.
Future<bool?> showUpdateAvailableBottomSheet(BuildContext context) async {
  final canShow = await AppUpdatePreferences.canShowPromptAgain(
    AppUpdatePreferences.keyPlayStoreUpdateAvailableDismissedAt,
  );
  if (!canShow) return null;

  if (!context.mounted) return null;
  return showModalBottomSheet<bool>(
    context: context,
    backgroundColor: Colors.transparent,
    isDismissible: true,
    enableDrag: true,
    builder: (ctx) => const _UpdateAvailableSheetContent(),
  );
}

class _UpdateAvailableSheetContent extends StatelessWidget {
  const _UpdateAvailableSheetContent();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.xl),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        boxShadow: [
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
                color: Colors.grey.shade400,
              ),
            ),
            Text(
              l10n.updateAvailableTitle,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              l10n.updateAvailableMessage,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: AppSpacing.xl),
            ElevatedButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: Text(l10n.update),
            ),
            const SizedBox(height: AppSpacing.sm),
            TextButton(
              onPressed: () async {
                await AppUpdatePreferences.setDismissedNow(
                  AppUpdatePreferences.keyPlayStoreUpdateAvailableDismissedAt,
                );
                if (context.mounted) Navigator.of(context).pop(false);
              },
              child: Text(l10n.remindMeIn5Min),
            ),
          ],
        ),
      ),
    );
  }
}
