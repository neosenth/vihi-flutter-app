import 'package:flutter/material.dart';

import '../../../../../app.dart';
import '../../../../../shared/widgets/dialogs/app_alert_dialog.dart';

class ReportDialog {
  ReportDialog._();

  static Future<void> show(
    BuildContext context, {
    required VoidCallback onReport,
  }) async {
    await AppAlertDialog.show(
      context,
      title: context.l10n.reportUser,
      message: context.l10n.reportUserMessage,
      confirmLabel: context.l10n.report,
      cancelLabel: context.l10n.cancel,
      onConfirm: onReport,
    );
  }
}

class BlockDialog {
  BlockDialog._();

  static Future<void> show(
    BuildContext context, {
    required VoidCallback onBlock,
  }) async {
    await AppAlertDialog.show(
      context,
      title: context.l10n.blockUser,
      message: context.l10n.blockUserMessage,
      confirmLabel: context.l10n.block,
      cancelLabel: context.l10n.cancel,
      isDestructive: true,
      onConfirm: onBlock,
    );
  }
}
