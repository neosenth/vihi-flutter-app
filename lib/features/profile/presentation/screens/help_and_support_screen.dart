import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/router/app_router.dart';

/// Design colors for Help and Support screen
class _HelpSupportColors {
  static const Color title = Color(0xFF494D4F);
  static const Color sectionHeader = Color(0xFF6F7680);
  static const Color cardBg = Color(0xFFF8F9FA);
  static const Color iconCircleBg = Color(0xFFFFE7DB);
  static const Color questionText = Color(0xFF1F2121);
  static const Color answerText = Color(0xFF6F7680);
  static const Color faqBorder = Color(0xFFE9ECEF);
}

class HelpAndSupportScreen extends StatefulWidget {
  const HelpAndSupportScreen({super.key});

  @override
  State<HelpAndSupportScreen> createState() => _HelpAndSupportScreenState();
}

class _HelpAndSupportScreenState extends State<HelpAndSupportScreen> {
  int? _expandedIndex;

  static const List<Map<String, String>> _faqItems = [
    {
      'question': 'How to post a job?',
      'answer':
          'Go to the Feed tab and tap the + button, or open the Jobs section and tap "Post a job". Fill in the details and publish.',
    },
    {
      'question': 'What payment methods are supported?',
      'answer':
          'We support card payments, UPI, and wallet. You can add or change payment methods in Settings.',
    },
    {
      'question': 'How do I verify my account?',
      'answer':
          'Complete your profile and add a phone number. We may send a verification code or link to verify your identity.',
    },
    {
      'question': 'Can I cancel a hired service?',
      'answer':
          'Yes. Open the job or bid details and use "Cancel" before work starts. Refunds follow our cancellation policy.',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: const Icon(Iconsax.arrow_left_copy, color: _HelpSupportColors.title),
          onPressed: () => context.go(AppRoutes.settings),
        ),
        title: const Text(
          'Help and Support',
          style: TextStyle(
            color: _HelpSupportColors.title,
            fontSize: 18,
            fontWeight: FontWeight.w500,
            height: 1.5,
          ),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.pagePaddingHorizontal,
            vertical: AppSpacing.pagePaddingVertical,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // CONTACT US
              const Text(
                'CONTACT US',
                style: TextStyle(
                  color: _HelpSupportColors.sectionHeader,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  height: 1.5,
                  letterSpacing: 0.5,
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: _ContactCard(
                      icon: Iconsax.message,
                      label: 'Live Chat',
                      onTap: () {},
                    ),
                  ),
                  const SizedBox(width: 20),
                  Expanded(
                    child: _ContactCard(
                      icon: Iconsax.sms,
                      label: 'Email Support',
                      onTap: () => context.push(AppRoutes.contactSupport),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 32),
              // FREQUENTLY ASKED QUESTIONS
              const Text(
                'FREQUENTLY ASKED QUESTIONS',
                style: TextStyle(
                  color: _HelpSupportColors.sectionHeader,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  height: 1.5,
                  letterSpacing: 0.5,
                ),
              ),
              const SizedBox(height: 16),
              ...List.generate(_faqItems.length, (index) {
                final item = _faqItems[index];
                final isExpanded = _expandedIndex == index;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _FaqTile(
                    question: item['question']!,
                    answer: item['answer']!,
                    isExpanded: isExpanded,
                    onTap: () {
                      setState(() {
                        _expandedIndex = isExpanded ? null : index;
                      });
                    },
                  ),
                );
              }),
            ],
          ),
        ),
      ),
    );
  }
}

class _ContactCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _ContactCard({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
          decoration: BoxDecoration(
            color: _HelpSupportColors.cardBg,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: _HelpSupportColors.iconCircleBg,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Icon(icon, color: AppColors.primary, size: 28),
              ),
              const SizedBox(height: 12),
              Text(
                label,
                style: const TextStyle(
                  color: Colors.black,
                  fontSize: 18,
                  fontWeight: FontWeight.w500,
                  height: 1.5,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FaqTile extends StatelessWidget {
  final String question;
  final String answer;
  final bool isExpanded;
  final VoidCallback onTap;

  const _FaqTile({
    required this.question,
    required this.answer,
    required this.isExpanded,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: _HelpSupportColors.faqBorder),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      question,
                      style: const TextStyle(
                        color: _HelpSupportColors.questionText,
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                        height: 1.5,
                      ),
                    ),
                  ),
                  Icon(
                    isExpanded
                        ? Iconsax.arrow_up_2
                        : Iconsax.arrow_down_2,
                    size: 24,
                    color: _HelpSupportColors.sectionHeader,
                  ),
                ],
              ),
              if (isExpanded) ...[
                const SizedBox(height: 12),
                Text(
                  answer,
                  style: const TextStyle(
                    color: _HelpSupportColors.answerText,
                    fontSize: 14,
                    height: 1.5,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
