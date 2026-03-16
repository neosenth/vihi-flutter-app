import 'package:flutter/material.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

import '../../../../app.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';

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
  ReportReason? _selectedReason;
  final TextEditingController _otherController = TextEditingController();
  final FocusNode _otherFocusNode = FocusNode();
  bool _submitting = false;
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

  @override
  void dispose() {
    _otherController.dispose();
    _otherFocusNode.dispose();
    super.dispose();
  }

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

  Future<void> _onReportTap() async {
    if (_submitting) return;
    final reason = _selectedReason;
    if (reason == null) return;
    setState(() => _submitting = true);
    final String? otherText = reason == ReportReason.other
        ? _otherController.text.trim()
        : null;
    final success = await widget.onReport?.call(
          reason,
          otherText != null && otherText.isNotEmpty ? otherText : null,
        ) ??
        true;
    if (!mounted) return;
    setState(() {
      _submitting = false;
      _submitted = success;
    });
  }

  Future<void> _onBlockTap() async {
    await widget.onBlock?.call();
    // Callback typically pops the sheet and profile on success; no pop here to avoid double-pop.
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.9,
      ),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(28),
          topRight: Radius.circular(28),
        ),
        boxShadow: [
          BoxShadow(
            color: Color(0x4D000000),
            offset: Offset(0, 1),
            blurRadius: 3,
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildDragHandle(),
          Flexible(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: AppSpacing.lg),
              child: _submitted
                  ? _buildConfirmationContent(context)
                  : Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SizedBox(height: AppSpacing.md),
                        _buildHeader(context),
                        SizedBox(height: AppSpacing.xl),
                        ..._reasons.map((r) => _buildReasonRow(context, r)),
                        SizedBox(height: AppSpacing.md),
                        _buildOtherSection(context),
                        SizedBox(height: AppSpacing.xl),
                        _buildReportButton(context),
                        SizedBox(
                            height:
                                MediaQuery.of(context).padding.bottom +
                                AppSpacing.lg),
                      ],
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDragHandle() {
    return Padding(
      padding: EdgeInsets.only(
        top: AppSpacing.lg,
        bottom: AppSpacing.sm,
      ),
      child: Container(
        width: 32,
        height: 4,
        decoration: BoxDecoration(
          color: const Color(0xFF495057),
          borderRadius: BorderRadius.circular(AppSpacing.radiusFull),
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
        SizedBox(height: AppSpacing.sm),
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
            size: AppSpacing.iconMd,
            color: AppColors.primary,
          ),
        ),
        SizedBox(height: AppSpacing.md),
        Text(
          l10n.reportThanksTitle,
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontFamily: 'Nunito Sans',
            fontSize: 16,
            fontWeight: FontWeight.normal,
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
              color: AppColors.textPrimary,
              fontFamily: 'Nunito Sans',
              fontSize: 12,
              fontWeight: FontWeight.normal,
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
        borderRadius: BorderRadius.circular(28),
        child: Container(
          width: double.infinity,
          padding: EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.md,
          ),
          decoration: BoxDecoration(
            color: const Color(0xFFFFF3ED),
            borderRadius: BorderRadius.circular(28),
          ),
          child: Row(
            children: [
              Icon(
                Iconsax.forbidden_2_copy,
                size: AppSpacing.iconMd,
                color: AppColors.error,
              ),
              SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  l10n.blockUsername(username),
                  style: const TextStyle(
                    color: AppColors.error,
                    fontFamily: 'Nunito Sans',
                    fontSize: 16,
                    fontWeight: FontWeight.normal,
                    height: 1.5,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      children: [
        Text(
          l10n.reportUser,
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: Color(0xFF000000),
            fontFamily: 'Nunito Sans',
            fontSize: 18,
            fontWeight: FontWeight.normal,
            height: 1.5,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          l10n.reportUserMessage,
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: Color(0xFF6C757D),
            fontFamily: 'Nunito Sans',
            fontSize: 12,
            fontWeight: FontWeight.normal,
            height: 1.5,
          ),
        ),
      ],
    );
  }

  Widget _buildReasonRow(BuildContext context, ReportReason reason) {
    final selected = _selectedReason == reason;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        InkWell(
          onTap: () {
            setState(() {
              _selectedReason = reason;
            });
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Row(
              children: [
                _buildRadio(selected: selected),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    _reasonLabel(context, reason),
                    style: const TextStyle(
                      color: Color(0xFF000000),
                      fontFamily: 'Nunito Sans',
                      fontSize: 16,
                      fontWeight: FontWeight.normal,
                      height: 1.5,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const Divider(color: Color(0xFFE9ECEF), thickness: 1, height: 12),
        const SizedBox(height: 12),
      ],
    );
  }

  Widget _buildRadio({required bool selected}) {
    return Container(
      width: 22,
      height: 22,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white,
        border: Border.all(
          color: selected ? AppColors.primary : const Color(0xFF000000),
          width: 2,
        ),
      ),
      child: selected
          ? Center(
              child: Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.primary,
                ),
              ),
            )
          : null,
    );
  }

  Widget _buildOtherSection(BuildContext context) {
    final l10n = context.l10n;
    final selected = _selectedReason == ReportReason.other;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        InkWell(
          onTap: () {
            setState(() => _selectedReason = ReportReason.other);
            _otherFocusNode.requestFocus();
          },
          child: Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              children: [
                _buildRadio(selected: selected),
                const SizedBox(width: 8),
                Text(
                  l10n.reportReasonOther,
                  style: const TextStyle(
                    color: Color(0xFF000000),
                    fontFamily: 'Nunito Sans',
                    fontSize: 16,
                    fontWeight: FontWeight.normal,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFE9ECEF), width: 1),
          ),
          child: TextField(
            controller: _otherController,
            focusNode: _otherFocusNode,
            onTap: () => setState(() => _selectedReason = ReportReason.other),
            maxLines: 3,
            decoration: InputDecoration(
              hintText: l10n.reportOtherPlaceholder,
              hintStyle: const TextStyle(
                color: Color(0xFF6C757D),
                fontFamily: 'Nunito Sans',
                fontSize: 16,
                fontWeight: FontWeight.normal,
                height: 1.5,
              ),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 15,
              ),
            ),
            style: const TextStyle(
              color: Color(0xFF000000),
              fontFamily: 'Nunito Sans',
              fontSize: 16,
              height: 1.5,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildReportButton(BuildContext context) {
    final l10n = context.l10n;
    final canSubmit = _selectedReason != null;
    return SizedBox(
      width: double.infinity,
      height: 48,
      child: Material(
        color: canSubmit ? AppColors.primary : AppColors.buttonDisabled,
        borderRadius: BorderRadius.circular(100),
        child: InkWell(
          onTap: canSubmit && !_submitting ? _onReportTap : null,
          borderRadius: BorderRadius.circular(100),
          child: Center(
            child: _submitting
                ? const SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  )
                : Text(
                    l10n.report,
                    style: TextStyle(
                      color: canSubmit
                          ? Colors.white
                          : AppColors.buttonTextDisabled,
                      fontFamily: 'Nunito Sans',
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      height: 1.5,
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}
