import 'package:flutter/material.dart';

import '../../app.dart';
import '../../core/constants/app_typography.dart';

class PostingDialog extends StatelessWidget {
  final String username;

  const PostingDialog({super.key, required this.username});

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(
              width: 40,
              height: 40,
              child: CircularProgressIndicator(
                strokeWidth: 3,
                valueColor: AlwaysStoppedAnimation<Color>(Color(0xFFF16D34)),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              context.l10n.postingToUser(username),
              style: TextStyle(
                fontFamily: context.appFontScheme.bodyFontFamily,
                fontSize: 16,
                fontWeight: FontWeight.w500,
                color: Colors.black87,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
