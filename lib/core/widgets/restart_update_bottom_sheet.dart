import 'package:flutter/material.dart';

import '../constants/app_spacing.dart';
import '../services/app_update_models.dart';

import '../../app.dart';

Future<RestartPromptAction> showRestartUpdateBottomSheet(
  BuildContext context, {
  required AppUpdateRestartType restartType,
}) async {
  if (!context.mounted) return RestartPromptAction.dismissed;
  final result = await showModalBottomSheet<RestartPromptAction>(
    context: context,
    backgroundColor: Colors.transparent,
    isDismissible: true,
    enableDrag: true,
    builder: (ctx) => _RestartUpdateSheetContent(restartType: restartType),
  );
  return result ?? RestartPromptAction.dismissed;
}

class _RestartUpdateSheetContent extends StatelessWidget {
  const _RestartUpdateSheetContent({required this.restartType});

  final AppUpdateRestartType restartType;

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
              style: Theme.of(
                context,
              ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              l10n.updateReadyMessage,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: AppSpacing.xl),
            ElevatedButton(
              onPressed: () =>
                  Navigator.of(context).pop(RestartPromptAction.restartNow),
              child: Text(l10n.restartNow),
            ),
            const SizedBox(height: AppSpacing.sm),
            TextButton(
              onPressed: () =>
                  Navigator.of(context).pop(RestartPromptAction.remindLater),
              child: Text(l10n.remindMeIn5Min),
            ),
          ],
        ),
      ),
    );
  }
}
