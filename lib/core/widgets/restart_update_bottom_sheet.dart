import 'dart:io';

import 'package:flutter/material.dart';

import '../constants/app_spacing.dart';
import '../storage/app_update_preferences.dart';
import 'package:in_app_update/in_app_update.dart';

import '../../app.dart';
import '../services/app_update_service.dart';

/// Bottom sheet shown when an update (Shorebird patch or Play Store flexible update)
/// is downloaded and ready. Offers [Restart Now] or [Remind me in 5 min].
Future<void> showRestartUpdateBottomSheet(
  BuildContext context, {
  required RestartType restartType,
}) async {
  final canShow = await AppUpdatePreferences.canShowPromptAgain(
    AppUpdatePreferences.keyRestartPromptDismissedAt,
  );
  if (!canShow) return;

  if (!context.mounted) return;
  await showModalBottomSheet<void>(
    context: context,
    backgroundColor: Colors.transparent,
    isDismissible: true,
    enableDrag: true,
    builder: (ctx) => _RestartUpdateSheetContent(restartType: restartType),
  );
}

class _RestartUpdateSheetContent extends StatelessWidget {
  const _RestartUpdateSheetContent({required this.restartType});

  final RestartType restartType;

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
              l10n.updateReadyTitle,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              l10n.updateReadyMessage,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: AppSpacing.xl),
            ElevatedButton(
              onPressed: () async {
                Navigator.of(context).pop();
                if (restartType == RestartType.shorebird) {
                  exit(0);
                } else {
                  await InAppUpdate.completeFlexibleUpdate();
                }
              },
              child: Text(l10n.restartNow),
            ),
            const SizedBox(height: AppSpacing.sm),
            TextButton(
              onPressed: () async {
                await AppUpdatePreferences.setDismissedNow(
                  AppUpdatePreferences.keyRestartPromptDismissedAt,
                );
                if (context.mounted) Navigator.of(context).pop();
              },
              child: Text(l10n.remindMeIn5Min),
            ),
          ],
        ),
      ),
    );
  }
}
