import 'package:flutter/material.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

import '../../../../app.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../shared/widgets/vihi_report_bottom_sheet.dart';

/// Predefined report reasons. Only one can be selected (radio behavior).
enum ReportReason {
  fakeOrImpersonating,
  scamOrFraudulent,
  misleadingServiceInfo,
  harassmentOrAbusive,
  spamAccount,
  illegalOrUnsafeServices,
  suspiciousActivity,
  other,
}

/// Reason code string for the report API (profile repository).
String reportReasonToCode(ReportReason reason) {
  switch (reason) {
    case ReportReason.fakeOrImpersonating:
      return 'fake';
    case ReportReason.scamOrFraudulent:
      return 'scam';
    case ReportReason.misleadingServiceInfo:
      return 'misleading';
    case ReportReason.harassmentOrAbusive:
      return 'harassment';
    case ReportReason.spamAccount:
      return 'spam';
    case ReportReason.illegalOrUnsafeServices:
      return 'illegal';
    case ReportReason.suspiciousActivity:
      return 'suspicious';
    case ReportReason.other:
      return 'other';
  }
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
  final Future<bool> Function(ReportReason reason, String? otherText)? onReport;
  /// Username of the reported user; if set, confirmation shows "Block [username]" row.
  final String? reportedUsername;
  /// Called when user taps Block on the confirmation screen. Call block API then pop sheet/profile as needed.
  final Future<void> Function()? onBlock;

  static Future<void> show(
    BuildContext context, {
    Future<bool> Function(ReportReason reason, String? otherText)? onReport,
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

  static const List<ReportReason> _reasons = [
    ReportReason.fakeOrImpersonating,
    ReportReason.scamOrFraudulent,
    ReportReason.misleadingServiceInfo,
    ReportReason.harassmentOrAbusive,
    ReportReason.spamAccount,
    ReportReason.illegalOrUnsafeServices,
    ReportReason.suspiciousActivity,
  ];

  String _reasonLabel(BuildContext context, ReportReason reason) {
    final l10n = context.l10n;
    switch (reason) {
      case ReportReason.fakeOrImpersonating:
        return l10n.reportReasonFake;
      case ReportReason.scamOrFraudulent:
        return l10n.reportReasonScam;
      case ReportReason.misleadingServiceInfo:
        return l10n.reportReasonMisleading;
      case ReportReason.harassmentOrAbusive:
        return l10n.reportReasonHarassment;
      case ReportReason.spamAccount:
        return l10n.reportReasonSpam;
      case ReportReason.illegalOrUnsafeServices:
        return l10n.reportReasonIllegal;
      case ReportReason.suspiciousActivity:
        return l10n.reportReasonSuspicious;
      case ReportReason.other:
        return l10n.reportReasonOther;
    }
  }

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
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.only(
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
    return VihiReportBottomSheet<ReportReason>(
      title: l10n.reportWhyTitle,
      subtitle: l10n.reportWhySubtitle,
      options: [
        ..._reasons.map((r) => ReportOption(
              label: _reasonLabel(context, r),
              value: r,
            )),
      ],
      otherValue: ReportReason.other,
      isLightMode: true,
      autoClose: false,
      primaryButtonLabel: l10n.reportAndBlock,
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
          color: const Color(0xFFE9ECEF),
          borderRadius: BorderRadius.circular(2),
        ),
      ),
    );
  }

  /// Confirmation view after report: thanks icon, title, message, divider, Block row.
  Widget _buildConfirmationContent(BuildContext context) {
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
            color: const Color(0xFFFFE7DB),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Icon(
            Iconsax.tick_circle_copy,
            size: 32,
            color: AppColors.primary,
          ),
        ),
        SizedBox(height: AppSpacing.md),
        Text(
          l10n.reportThanksTitle,
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: Color(0xFF212529),
            fontFamily: 'Nunito Sans',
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
            style: const TextStyle(
              color: Color(0xFF6C757D),
              fontFamily: 'Nunito Sans',
              fontSize: 14,
              fontWeight: FontWeight.w400,
              height: 1.5,
            ),
          ),
        ),
        SizedBox(height: AppSpacing.xl),
        const Divider(
          color: Color(0xFFE9ECEF),
          thickness: 1,
        ),
        SizedBox(height: AppSpacing.md),
        if (username.isNotEmpty && widget.onBlock != null)
          _buildBlockRow(context, username),
        SizedBox(
          height: MediaQuery.of(context).padding.bottom + AppSpacing.lg,
        ),
      ],
    );
  }

  Widget _buildBlockRow(BuildContext context, String username) {
    final l10n = context.l10n;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: _onBlockTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          width: double.infinity,
          padding: EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.md,
          ),
          decoration: BoxDecoration(
            color: const Color(0xFFFFF3ED),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            children: [
              const Icon(
                Iconsax.forbidden_2_copy,
                size: 24,
                color: Color(0xFFDC3545),
              ),
              SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  l10n.blockUsername(username),
                  style: const TextStyle(
                    color: Color(0xFFDC3545),
                    fontFamily: 'Nunito Sans',
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
