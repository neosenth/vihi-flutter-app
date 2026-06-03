import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lottie/lottie.dart';
import '../../../../app.dart';
import '../../../../core/router/app_routes.dart';

class ReviewSubmittedDialog extends StatelessWidget {
  final String engineerName;
  final String? avatarUrl;
  final double rating;

  const ReviewSubmittedDialog({
    super.key,
    required this.engineerName,
    this.avatarUrl,
    required this.rating,
  });

  static Future<void> show(
    BuildContext context, {
    required String engineerName,
    String? avatarUrl,
    required double rating,
  }) {
    return showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => ReviewSubmittedDialog(
        engineerName: engineerName,
        avatarUrl: avatarUrl,
        rating: rating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      elevation: 0,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24),
      backgroundColor: Colors.transparent,
      child: Container(
        width: 316,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 30),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Animation Part with Background Circle and Stars
            Stack(
              alignment: Alignment.center,
              children: [
                // Background Circle (Soft orange glow - Primary-50 approx)
                Container(
                  width: 124,
                  height: 124,
                  decoration: const BoxDecoration(
                    color: Color(0xFFFFF7F2),
                    shape: BoxShape.circle,
                  ),
                ),
                // Background Stars (Exactly 2 Decorative stars - Orange #FF6A2B)
                ...List.generate(2, (index) {
                  final offsets = [
                    const Offset(-55, 25), // Left, now closer
                    const Offset(60, -25), // Right, now closer
                  ];
                  return Transform.translate(
                    offset: offsets[index],
                    child: Icon(
                      Icons.star_rounded,
                      color: const Color(0xFFFF6A2B).withValues(alpha: 0.9),
                      size: 20,
                    ),
                  );
                }),
                // The Lottie Animation (Exactly 118x118)
                SizedBox(
                  width: 118,
                  height: 118,
                  child: Lottie.asset(
                    'assets/animations/rating_review.json',
                    fit: BoxFit.contain,
                    repeat: true,
                    animate: true,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            // Main Text
            Text(
              context.l10n.reviewSubmittedTitle,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w700,
                color: Color(0xFF111827),
                height: 32 / 24,
                letterSpacing: 0,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              context.l10n.reviewSubmittedMessage,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w400,
                color: Color(0xFF6B7280),
                height: 22.75 / 14,
                letterSpacing: 0,
              ),
            ),
            const SizedBox(height: 12),
            // Review Summary Card (Internal - 285px Width)
            Container(
              width: 285,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFFF9FAFB),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFE5E7EB)),
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 20,
                    backgroundImage: avatarUrl != null
                        ? NetworkImage(avatarUrl!)
                        : null,
                    backgroundColor: Colors.grey.shade300,
                    child: avatarUrl == null
                        ? const Icon(
                            Icons.person,
                            color: Colors.white,
                            size: 20,
                          )
                        : null,
                  ),
                  const SizedBox(width: 16), // Gap of 16px
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          engineerName,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF212529),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: List.generate(5, (index) {
                            return Icon(
                              index < rating.floor()
                                  ? Icons.star_rounded
                                  : Icons.star_outline_rounded,
                              color: const Color(0xFFFF9800),
                              size: 14,
                            );
                          }),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 16), // Gap of 16px
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: Colors.grey.shade200),
                    ),
                    child: Text(
                      context.l10n.submittedStatus,
                      style: const TextStyle(
                        fontSize: 8,
                        fontWeight: FontWeight.w900,
                        color: Color(0xFFADB5BD),
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            // Bottom Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pop(context); // Close dialog
                  context.go(AppRoutes.feed); // Go to Home
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFF16D34),
                  foregroundColor: Colors.white,
                  fixedSize: const Size(285, 42),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                  elevation: 0,
                  padding: EdgeInsets.zero, // Use fixed size
                ),
                child: Text(
                  context.l10n.home,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
