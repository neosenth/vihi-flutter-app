import 'package:flutter/material.dart';
import 'package:vihi_api/interaction/v1/interaction.pb.dart' as interactionv1;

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
    const options = [
      ReportOption(
        label: 'Fake or misleading',
        value: interactionv1
            .ContentReportReason
            .CONTENT_REPORT_REASON_FAKE_OR_MISLEADING,
      ),
      ReportOption(
        label: 'Scam or fraud attempt',
        value: interactionv1
            .ContentReportReason
            .CONTENT_REPORT_REASON_SCAM_OR_FRAUD_ATTEMPT,
      ),
      ReportOption(
        label: 'Inappropriate or offensive',
        value: interactionv1
            .ContentReportReason
            .CONTENT_REPORT_REASON_INAPPROPRIATE_OR_OFFENSIVE_CONTENT,
      ),
      ReportOption(
        label: 'Harassment or abusive language',
        value: interactionv1
            .ContentReportReason
            .CONTENT_REPORT_REASON_HARASSMENT_OR_ABUSIVE_LANGUAGE,
      ),
      ReportOption(
        label: 'Dangerous or illegal activity',
        value: interactionv1
            .ContentReportReason
            .CONTENT_REPORT_REASON_DANGEROUS_OR_ILLEGAL_ACTIVITY,
      ),
      ReportOption(
        label: 'Privacy violation',
        value: interactionv1
            .ContentReportReason
            .CONTENT_REPORT_REASON_PRIVACY_VIOLATION,
      ),
      ReportOption(
        label: 'Other',
        value: interactionv1.ContentReportReason.CONTENT_REPORT_REASON_OTHER,
      ),
    ];

    return VihiReportBottomSheet.show<interactionv1.ContentReportReason>(
      context,
      title: 'Report review',
      subtitle: 'Tell us what feels wrong about $reviewerName’s review.',
      options: options,
      otherValue: interactionv1.ContentReportReason.CONTENT_REPORT_REASON_OTHER,
      isLightMode: true,
      onReport: (reason, otherText) async {
        await onReport(reason, otherText);
      },
    );
  }
}
