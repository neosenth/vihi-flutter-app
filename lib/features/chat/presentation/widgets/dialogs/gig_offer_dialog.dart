import 'package:flutter/material.dart';

import '../../../../../app.dart';
import '../../../../../core/constants/app_colors.dart';

class GigOfferDialog extends StatelessWidget {
  final String gigTitle;
  final String budget;
  final VoidCallback onAccept;
  final VoidCallback onDecline;

  const GigOfferDialog({
    super.key,
    required this.gigTitle,
    required this.budget,
    required this.onAccept,
    required this.onDecline,
  });

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: Text(context.l10n.gigOfferReceivedTitle),
      content: Text(
        context.l10n.gigOfferReceivedMessage(gigTitle, budget),
        style: const TextStyle(fontSize: 16),
      ),
      actions: [
        TextButton(
          onPressed: onDecline,
          child: Text(
            context.l10n.decline,
            style: const TextStyle(color: AppColors.error),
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
          child: Text(context.l10n.accept),
        ),
      ],
    );
  }
}
