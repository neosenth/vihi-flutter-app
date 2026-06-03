import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:lottie/lottie.dart';

import '../../../../app.dart';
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
    final router = GoRouter.of(context);

    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
      ),
      child: SafeArea(
        child: QuoteSentSheetBody(
          arguments: arguments,
          primaryButtonLabel: context.l10n.close,
          onPrimaryPressed: () =>
              Navigator.of(context, rootNavigator: true).pop(),
          onSeePost: arguments.contentId == null
              ? null
              : () {
                  Navigator.of(context, rootNavigator: true).pop();
                  router.push(AppRoutes.videoShareWith(arguments.contentId!));
                },
        ),
      ),
    );
  }
}

class QuoteSentSheetBody extends StatelessWidget {
  const QuoteSentSheetBody({
    super.key,
    required this.arguments,
    required this.onPrimaryPressed,
    this.primaryButtonLabel = '',
    this.onSeePost,
    this.primaryColor,
    this.showHandle = true,
    this.darkSurface = false,
  });

  final QuoteSentArguments arguments;
  final VoidCallback onPrimaryPressed;
  final String primaryButtonLabel;
  final VoidCallback? onSeePost;
  final Color? primaryColor;
  final bool showHandle;
  final bool darkSurface;

  @override
  Widget build(BuildContext context) {
    final resolvedPrimaryColor = primaryColor ?? Theme.of(context).primaryColor;
    final isDark =
        darkSurface || Theme.of(context).brightness == Brightness.dark;
    final titleColor = isDark ? Colors.white : const Color(0xFF111827);
    final bodyColor = isDark
        ? Colors.white.withValues(alpha: 0.72)
        : const Color(0xFF6B7280);
    final metadataColor = isDark
        ? Colors.white.withValues(alpha: 0.45)
        : const Color(0xFFADB5BD);
    final handleColor = isDark
        ? Colors.white.withValues(alpha: 0.18)
        : const Color(0xFFE5E7EB);
    final effectivePrimaryButtonLabel = primaryButtonLabel.isEmpty
        ? context.l10n.close
        : primaryButtonLabel;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (showHandle) ...[
            const SizedBox(height: 12),
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: handleColor,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
          ],
          const SizedBox(height: 24),
          Center(
            child: SizedBox(
              width: 200,
              height: 200,
              child: Lottie.asset(
                'assets/animations/sent-animation.json',
                fit: BoxFit.contain,
                repeat: true,
                animate: true,
                errorBuilder: (context, error, stackTrace) => Container(
                  width: 140,
                  height: 100,
                  decoration: BoxDecoration(
                    color: resolvedPrimaryColor,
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
          Text(
            context.l10n.quoteSentTitle,
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w800,
              color: titleColor,
              letterSpacing: -0.5,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              context.l10n.quoteSentMessage(
                arguments.formattedAmount,
                arguments.recipientName,
              ),
              style: TextStyle(fontSize: 15, color: bodyColor, height: 1.5),
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                arguments.date,
                style: TextStyle(fontSize: 14, color: metadataColor),
              ),
              if (onSeePost != null) ...[
                const SizedBox(width: 8),
                GestureDetector(
                  onTap: onSeePost,
                  child: Text(
                    context.l10n.seePost,
                    style: const TextStyle(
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
          SizedBox(
            width: double.infinity,
            height: 52,
            child: FilledButton(
              onPressed: onPrimaryPressed,
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFFF16D34),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(26),
                ),
                elevation: 0,
              ),
              child: Text(
                effectivePrimaryButtonLabel,
                style: const TextStyle(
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
    );
  }
}
