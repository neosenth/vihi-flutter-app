import 'package:flutter/material.dart';
import 'package:vihi_api/interaction/v1/interaction.pb.dart' as interactionv1;

import '../../../../app.dart';
import '../../../../shared/widgets/vihi_report_bottom_sheet.dart';

class ReportReviewBottomSheet {
  static Future<void> show(
    BuildContext context, {
    required String reviewerName,
    required Future<bool> Function(
      interactionv1.ContentReportReason reason,
      String? otherText,
    )
    onReport,
  }) {
    final l10n = context.l10n;
    final options = [
      ReportOption(
        label: l10n.reportReviewReasonExtortion,
        value: interactionv1
            .ContentReportReason
            .CONTENT_REPORT_REASON_REVIEW_EXTORTION,
      ),
      ReportOption(
        label: l10n.reportVideoReasonFake,
        value: interactionv1
            .ContentReportReason
            .CONTENT_REPORT_REASON_FAKE_OR_MISLEADING,
      ),
      ReportOption(
        label: l10n.reportVideoReasonScam,
        value: interactionv1
            .ContentReportReason
            .CONTENT_REPORT_REASON_SCAM_OR_FRAUD_ATTEMPT,
      ),
      ReportOption(
        label: l10n.reportVideoReasonInappropriate,
        value: interactionv1
            .ContentReportReason
            .CONTENT_REPORT_REASON_INAPPROPRIATE_OR_OFFENSIVE_CONTENT,
      ),
      ReportOption(
        label: l10n.reportVideoReasonHarassment,
        value: interactionv1
            .ContentReportReason
            .CONTENT_REPORT_REASON_HARASSMENT_OR_ABUSIVE_LANGUAGE,
      ),
      ReportOption(
        label: l10n.reportVideoReasonDangerous,
        value: interactionv1
            .ContentReportReason
            .CONTENT_REPORT_REASON_DANGEROUS_OR_ILLEGAL_ACTIVITY,
      ),
      ReportOption(
        label: l10n.reportVideoReasonPrivacy,
        value: interactionv1
            .ContentReportReason
            .CONTENT_REPORT_REASON_PRIVACY_VIOLATION,
      ),
      ReportOption(
        label: l10n.reportReasonOther,
        value: interactionv1.ContentReportReason.CONTENT_REPORT_REASON_OTHER,
      ),
    ];

    return VihiReportBottomSheet.show<interactionv1.ContentReportReason>(
      context,
      title: l10n.reviewReportAction,
      subtitle: l10n.reportReviewSubtitle(reviewerName),
      options: options,
      otherValue: interactionv1.ContentReportReason.CONTENT_REPORT_REASON_OTHER,
      isLightMode: true,
      onReport: (reason, otherText) async {
        await onReport(reason, otherText);
      },
    );
  }
}
