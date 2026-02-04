import 'package:flutter/material.dart';
import '../../../../../core/constants/app_colors.dart';

class JobOfferDialog extends StatelessWidget {
  final String jobTitle;
  final String budget;
  final VoidCallback onAccept;
  final VoidCallback onDecline;

  const JobOfferDialog({
    super.key,
    required this.jobTitle,
    required this.budget,
    required this.onAccept,
    required this.onDecline,
  });

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: const Text('Job Offer Received'),
      content: Text(
        'You have received a job offer for "$jobTitle".\nBudget: $budget\n\nDo you want to accept this offer?',
        style: const TextStyle(fontSize: 16),
      ),
      actions: [
        TextButton(
          onPressed: onDecline,
          child: const Text(
            'Decline',
            style: TextStyle(color: AppColors.error),
          ),
        ),
        ElevatedButton(
          onPressed: onAccept,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
          ),
          child: const Text('Accept'),
        ),
      ],
    );
  }
}
