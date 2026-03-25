import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../shared/widgets/dialogs/app_modal_bottom_sheet.dart';

enum PostLocationConfirmationDecision { useDetectedArea, adjustOnMap }

class PostLocationConfirmationSheet extends StatelessWidget {
  const PostLocationConfirmationSheet({
    super.key,
    required this.locationLabel,
    this.accuracyMeters,
    this.isApproximatePermission = false,
    this.title = 'Location may be broad',
    this.message,
  });

  final String locationLabel;
  final double? accuracyMeters;
  final bool isApproximatePermission;
  final String title;
  final String? message;

  static Future<PostLocationConfirmationDecision?> show(
    BuildContext context, {
    required String locationLabel,
    double? accuracyMeters,
    bool isApproximatePermission = false,
    bool isDismissible = true,
    String title = 'Location may be broad',
    String? message,
  }) {
    return AppModalBottomSheet.show<PostLocationConfirmationDecision>(
      context,
      isDismissible: isDismissible,
      enableDrag: isDismissible,
      child: PostLocationConfirmationSheet(
        locationLabel: locationLabel,
        accuracyMeters: accuracyMeters,
        isApproximatePermission: isApproximatePermission,
        title: title,
        message: message,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final accuracyText = accuracyMeters != null && accuracyMeters!.isFinite
        ? 'Approx. ${_formatAccuracy(accuracyMeters!)} radius'
        : null;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            message ??
                'We detected $locationLabel, but the location is still a little broad. You can keep this area or refine it on the map.',
            style: const TextStyle(
              fontSize: 14,
              height: 1.45,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 16),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.backgroundSecondary,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  locationLabel,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                if (accuracyText != null) ...[
                  const SizedBox(height: 6),
                  Text(
                    accuracyText,
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
                if (isApproximatePermission) ...[
                  const SizedBox(height: 8),
                  const Text(
                    'Your phone is currently sharing approximate location, so this area can be wider than usual.',
                    style: TextStyle(
                      fontSize: 13,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                Navigator.of(
                  context,
                ).pop(PostLocationConfirmationDecision.useDetectedArea);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                minimumSize: const Size.fromHeight(50),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              child: const Text('Use detected area'),
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              onPressed: () {
                Navigator.of(
                  context,
                ).pop(PostLocationConfirmationDecision.adjustOnMap);
              },
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.textPrimary,
                minimumSize: const Size.fromHeight(50),
                side: const BorderSide(color: AppColors.border),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              child: const Text('Adjust on map'),
            ),
          ),
        ],
      ),
    );
  }

  String _formatAccuracy(double meters) {
    if (meters >= 1000) {
      return '${(meters / 1000).toStringAsFixed(1)} km';
    }
    return '${meters.round()} m';
  }
}
