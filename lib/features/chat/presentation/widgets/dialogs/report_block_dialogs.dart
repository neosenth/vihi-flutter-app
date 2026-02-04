import 'package:flutter/material.dart';
import '../../../../../core/constants/app_colors.dart';

class ReportDialog extends StatelessWidget {
  final VoidCallback onReport;

  const ReportDialog({super.key, required this.onReport});

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Report User'),
      content: const Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('Please select the reason for reporting this user:'),
          SizedBox(height: 16),
          // Add options here if needed
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text(
            'Cancel',
            style: TextStyle(color: AppColors.textSecondary),
          ),
        ),
        ElevatedButton(
          onPressed: () {
            onReport();
            Navigator.pop(context);
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
          ),
          child: const Text('Report'),
        ),
      ],
    );
  }
}

class BlockDialog extends StatelessWidget {
  final VoidCallback onBlock;

  const BlockDialog({super.key, required this.onBlock});

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Block User'),
      content: const Text(
        'Are you sure you want to block this user? You will no longer receive messages from them.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text(
            'Cancel',
            style: TextStyle(color: AppColors.textSecondary),
          ),
        ),
        ElevatedButton(
          onPressed: () {
            onBlock();
            Navigator.pop(context);
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.error,
            foregroundColor: Colors.white,
          ),
          child: const Text('Block'),
        ),
      ],
    );
  }
}
