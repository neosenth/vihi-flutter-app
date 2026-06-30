import 'package:flutter/material.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:vihi_api/interaction/v1/interaction.pb.dart' as iv1;

import '../../../../app.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/theme/vihi_colors.dart';
import '../../../../shared/widgets/vihi_pressable.dart';
import '../../../../shared/widgets/vihi_report_bottom_sheet.dart';

const List<iv1.UserReportReason> userReportReasons = [
  iv1.UserReportReason.USER_REPORT_REASON_FAKE,
  iv1.UserReportReason.USER_REPORT_REASON_SCAM,
  iv1.UserReportReason.USER_REPORT_REASON_MISLEADING,
  iv1.UserReportReason.USER_REPORT_REASON_HARASSMENT,
  iv1.UserReportReason.USER_REPORT_REASON_SPAM,
  iv1.UserReportReason.USER_REPORT_REASON_ILLEGAL,
  iv1.UserReportReason.USER_REPORT_REASON_SUSPICIOUS,
];

String userReportReasonLabel(
  BuildContext context,
  iv1.UserReportReason reason,
) {
  final l10n = context.l10n;
  switch (reason) {
    case iv1.UserReportReason.USER_REPORT_REASON_FAKE:
      return l10n.reportReasonFake;
    case iv1.UserReportReason.USER_REPORT_REASON_SCAM:
      return l10n.reportReasonScam;
    case iv1.UserReportReason.USER_REPORT_REASON_MISLEADING:
      return l10n.reportReasonMisleading;
    case iv1.UserReportReason.USER_REPORT_REASON_HARASSMENT:
      return l10n.reportReasonHarassment;
    case iv1.UserReportReason.USER_REPORT_REASON_SPAM:
      return l10n.reportReasonSpam;
    case iv1.UserReportReason.USER_REPORT_REASON_ILLEGAL:
      return l10n.reportReasonIllegal;
    case iv1.UserReportReason.USER_REPORT_REASON_SUSPICIOUS:
      return l10n.reportReasonSuspicious;
    case iv1.UserReportReason.USER_REPORT_REASON_OTHER:
      return l10n.reportReasonOther;
    case iv1.UserReportReason.USER_REPORT_REASON_UNSPECIFIED:
      return l10n.reportReasonOther;
  }
  return l10n.reportReasonOther;
}

/// Bottom sheet for reporting a user. Matches design: title, subtitle,
/// single-selection list of reasons, Other text field, Report button.
/// After submit, shows confirmation (thanks + optional Block [username]).
/// Use [ReportUserBottomSheet.show] so the sheet is shown with no bottom nav.
class ReportUserBottomSheet extends StatefulWidget {
  const ReportUserBottomSheet({
    super.key,
    this.onReport,
    this.reportedUsername,
    this.onBlock,
  });

  /// Called when user taps Report. Return true to show confirmation screen, false to stay and show error.
  final Future<bool> Function(iv1.UserReportReason reason, String? otherText)?
  onReport;

  /// Username of the reported user; if set, confirmation shows "Block [username]" row.
  final String? reportedUsername;

  /// Called when user taps Block on the confirmation screen. Call block API then pop sheet/profile as needed.
  final Future<void> Function()? onBlock;

  static Future<void> show(
    BuildContext context, {
    Future<bool> Function(iv1.UserReportReason reason, String? otherText)?
    onReport,
    String? reportedUsername,
    Future<void> Function()? onBlock,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black54,
      useRootNavigator: true,
      builder: (ctx) => ReportUserBottomSheet(
        onReport: onReport,
        reportedUsername: reportedUsername,
        onBlock: onBlock,
      ),
    );
  }

  @override
  State<ReportUserBottomSheet> createState() => _ReportUserBottomSheetState();
}

class _ReportUserBottomSheetState extends State<ReportUserBottomSheet> {
  bool _submitted = false;

  Future<void> _onBlockTap() async {
    await widget.onBlock?.call();
    // Callback typically pops the sheet and profile on success; no pop here to avoid double-pop.
  }

  @override
  Widget build(BuildContext context) {
    if (_submitted) {
      return Container(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.9,
        ),
        decoration: BoxDecoration(
          color: context.colors.surface,
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(32),
            topRight: Radius.circular(32),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildDragHandle(),
            Flexible(
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                child: _buildConfirmationContent(context),
              ),
            ),
          ],
        ),
      );
    }

    final l10n = context.l10n;
    return VihiReportBottomSheet<iv1.UserReportReason>(
      title: l10n.reportWhyTitle,
      subtitle: l10n.reportWhySubtitle,
      options: [
        ...userReportReasons.map(
          (reason) => ReportOption(
            label: userReportReasonLabel(context, reason),
            value: reason,
          ),
        ),
      ],
      otherValue: iv1.UserReportReason.USER_REPORT_REASON_OTHER,
      isLightMode: true,
      autoClose: false,
      primaryButtonLabel: widget.onBlock != null
          ? l10n.reportAndBlock
          : l10n.report,
      onReport: (reason, otherText) async {
        final success = await widget.onReport?.call(reason, otherText) ?? true;
        if (mounted) {
          setState(() {
            _submitted = success;
          });
        }
      },
    );
  }

  Widget _buildDragHandle() {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: AppSpacing.md),
      child: Container(
        width: 36,
        height: 4,
        decoration: BoxDecoration(
          color: context.colors.line,
          borderRadius: BorderRadius.circular(2),
        ),
      ),
    );
  }

  /// Confirmation view after report: thanks icon, title, message, divider, Block row.
  Widget _buildConfirmationContent(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    final username = widget.reportedUsername ?? '';

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        SizedBox(height: AppSpacing.md),
        // Icon container: 60x60, radius 20, peach bg
        Container(
          width: 60,
          height: 60,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: colors.goldTint,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Icon(
            Iconsax.tick_circle_copy,
            size: 32,
            color: colors.primary,
          ),
        ),
        SizedBox(height: AppSpacing.md),
        Text(
          l10n.reportThanksTitle,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: colors.text,
            fontFamily: Theme.of(context).textTheme.bodyMedium?.fontFamily,
            fontSize: 16,
            fontWeight: FontWeight.w700,
            height: 1.5,
          ),
        ),
        SizedBox(height: AppSpacing.sm),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: AppSpacing.xs),
          child: Text(
            l10n.reportThanksMessage,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: colors.muted,
              fontFamily: Theme.of(context).textTheme.bodyMedium?.fontFamily,
              fontSize: 14,
              fontWeight: FontWeight.w400,
              height: 1.5,
            ),
          ),
        ),
        SizedBox(height: AppSpacing.xl),
        Divider(color: colors.line, thickness: 1),
        SizedBox(height: AppSpacing.md),
        if (username.isNotEmpty && widget.onBlock != null)
          _buildBlockRow(context, username),
        SizedBox(height: MediaQuery.of(context).padding.bottom + AppSpacing.lg),
      ],
    );
  }

  Widget _buildBlockRow(BuildContext context, String username) {
    final colors = context.colors;
    final l10n = context.l10n;

    return VihiPressable(
      decoration: BoxDecoration(
        color: colors.goldTint,
        borderRadius: BorderRadius.circular(16),
      ),
      borderRadius: BorderRadius.circular(16),
      onTap: _onBlockTap,
      padding: EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.md,
      ),
      child: Row(
        children: [
          Icon(Icons.block, size: 24, color: colors.error),
          SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              l10n.blockUsername(username),
              style: TextStyle(
                color: colors.error,
                fontFamily: Theme.of(context).textTheme.bodyMedium?.fontFamily,
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
