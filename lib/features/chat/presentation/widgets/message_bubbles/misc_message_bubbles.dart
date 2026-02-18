import 'package:flutter/material.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/constants/app_spacing.dart';
import '../../../domain/entities/chat_message.dart';

class VerificationSuccessBubble extends StatelessWidget {
  final String engineerName;

  const VerificationSuccessBubble({super.key, required this.engineerName});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFFE8FFE9),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFB2FFB7)),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text(
                'Verification Successful',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
              const SizedBox(width: 8),
              const Icon(
                Iconsax.tick_circle_copy,
                color: Colors.black,
                size: 20,
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            '$engineerName has been verified at the job location.',
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.black87, fontSize: 14),
          ),
        ],
      ),
    );
  }
}

class HappyCodeBubble extends StatelessWidget {
  final ChatMessage message;

  const HappyCodeBubble({super.key, required this.message});

  @override
  Widget build(BuildContext context) {
    final String code = message.data?['code'] ?? '4563';
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF5F1),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFFFDED1)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text(
                'Happy Code',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
              const SizedBox(width: 8),
              const Icon(
                Iconsax.lock_1_copy,
                color: Color(0xFFFF5722),
                size: 20,
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            code,
            style: const TextStyle(
              fontSize: 48,
              fontWeight: FontWeight.bold,
              color: Color(0xFFFF6D3B),
              letterSpacing: 2,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'is your happy code. Share with the worker to get benefits!',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.black87, fontSize: 14, height: 1.4),
          ),
        ],
      ),
    );
  }
}

class HiredBubble extends StatelessWidget {
  final String employerName;

  const HiredBubble({super.key, required this.employerName});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        vertical: AppSpacing.md,
        horizontal: AppSpacing.md,
      ),
      margin: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF3E0),
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        border: Border.all(color: const Color(0xFFFFCCBC)),
      ),
      child: Column(
        children: [
          const Text(
            'Hired 🎉',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            'You are hired by $employerName for this job.\nCongratulations!',
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 13,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class JobCompletedBubble extends StatelessWidget {
  const JobCompletedBubble({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        vertical: AppSpacing.md,
        horizontal: AppSpacing.md,
      ),
      margin: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      decoration: BoxDecoration(
        color: AppColors.success.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        border: Border.all(color: AppColors.success.withValues(alpha: 0.3)),
      ),
      child: Column(
        children: [
          const Text(
            'Job Completed 🏆',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          const Text(
            'You have successfully completed this job.\nGreat work!',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }
}

/// Smart message from job service (HIRE_CONFIRMATION, BID_ACCEPTED, JOB_COMPLETED, etc.)
class SmartMessageBubble extends StatelessWidget {
  const SmartMessageBubble({super.key, required this.message});

  final ChatMessage message;

  @override
  Widget build(BuildContext context) {
    final type = message.data?['smart_message_type'] as String? ?? '';
    final payload = message.data?['smart_message_payload'] as String? ?? '';
    final (title, body) = _titleAndBody(type, payload);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        vertical: AppSpacing.md,
        horizontal: AppSpacing.md,
      ),
      margin: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.25)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          if (body.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(
              body,
              style: const TextStyle(fontSize: 13, color: AppColors.textSecondary),
            ),
          ],
        ],
      ),
    );
  }

  (String, String) _titleAndBody(String smartType, String payload) {
    switch (smartType.toUpperCase()) {
      case 'HIRE_CONFIRMATION':
        return ('Hired 🎉', 'You have been hired for this job.');
      case 'BID_ACCEPTED':
        return ('Bid accepted', 'Your bid has been accepted by the poster.');
      case 'JOB_COMPLETED':
        return ('Job completed 🏆', 'This job has been marked as completed.');
      case 'CANCEL_HIRING':
        return ('Hiring cancelled', 'The hiring has been cancelled.');
      default:
        return (smartType.isNotEmpty ? smartType : 'Job update', payload);
    }
  }
}
