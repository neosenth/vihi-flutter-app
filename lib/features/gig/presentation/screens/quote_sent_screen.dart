import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../../core/router/app_routes.dart';

class QuoteSentArguments {
  final String formattedAmount;
  final String recipientName;
  final String? contentId;
  final String date;

  QuoteSentArguments({
    required this.formattedAmount,
    required this.recipientName,
    this.contentId,
    String? date,
  }) : date = date ?? DateFormat('dd MMM yyyy').format(DateTime.now());
}

/// Bottom sheet shown after a quote is successfully sent.
/// Features a Lottie animation, dynamic message, and 'Back to Home' button.
class QuoteSentBottomSheet extends StatelessWidget {
  const QuoteSentBottomSheet({super.key, required this.arguments});

  final QuoteSentArguments arguments;

  static Future<void> show(BuildContext context, QuoteSentArguments arguments) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useRootNavigator: true,
      backgroundColor: Colors.transparent,
      builder: (context) => QuoteSentBottomSheet(arguments: arguments),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primaryColor = theme.primaryColor;

    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 12),
              // Grabber handle
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: const Color(0xFFE5E7EB),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              // Animation (Contact Email Lottie)
              Center(
                child: SizedBox(
                  width: 200,
                  height: 200,
                  child: Lottie.asset(
                    'assets/animations/contact-email.json',
                    fit: BoxFit.contain,
                    repeat: true,
                    animate: true,
                    errorBuilder: (context, error, stackTrace) => Container(
                      width: 140,
                      height: 100,
                      decoration: BoxDecoration(
                        color: primaryColor,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.email_outlined,
                        color: Colors.white,
                        size: 60,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              // Title
              const Text(
                'Your Quote is Sent!',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF111827),
                  letterSpacing: -0.5,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              // Subtitle with dynamic content
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Text(
                  'Your quote of ${arguments.formattedAmount} has been sent to ${arguments.recipientName} for this job.',
                  style: const TextStyle(
                    fontSize: 15,
                    color: Color(0xFF6B7280),
                    height: 1.5,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(height: 12),
              // Date and See Post
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    arguments.date,
                    style: const TextStyle(
                      fontSize: 14,
                      color: Color(0xFFADB5BD),
                    ),
                  ),
                  if (arguments.contentId != null) ...[
                    const SizedBox(width: 8),
                    GestureDetector(
                      onTap: () {
                        context.pop(); // Close bottom sheet
                        context.push(
                          AppRoutes.videoShareWith(arguments.contentId!),
                        );
                      },
                      child: const Text(
                        'See Post',
                        style: TextStyle(
                          fontSize: 14,
                          color: Color(0xFFF16D34),
                          fontWeight: FontWeight.bold,
                          decoration: TextDecoration.underline,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 40),
              // Home CTA
              SizedBox(
                width: double.infinity,
                height: 52,
                child: FilledButton(
                  onPressed: () {
                    // Use rootNavigator: true to ensure the modal is popped from the root navigator stack.
                    Navigator.of(context, rootNavigator: true).pop();
                    context.go(AppRoutes.feed);
                  },
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFFF16D34),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(26),
                    ),
                    elevation: 0,
                  ),
                  child: const Text(
                    'Go Home',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}
