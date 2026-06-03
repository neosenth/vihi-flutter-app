import 'package:flutter/material.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

import '../../../../app.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../shared/widgets/vihi_pressable.dart';

class QuickChatSection extends StatelessWidget {
  final bool isGigSeeker;
  final Function(String) onSendMessage;

  const QuickChatSection({
    super.key,
    required this.isGigSeeker,
    required this.onSendMessage,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final questions = isGigSeeker
        ? [
            l10n.quickChatReachedLocation,
            l10n.quickChatWhenShouldArrive,
            l10n.quickChatShareExactAddress,
          ]
        : [
            l10n.quickChatCanYouFixSink,
            l10n.quickChatCanYouComeTomorrow,
            l10n.quickChatSimilarWorkBefore,
          ];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.cardPadding),
        decoration: BoxDecoration(
          color: AppColors.backgroundSecondary,
          borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Iconsax.electricity_copy,
                    color: AppColors.primary,
                    size: AppSpacing.iconSm,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Text(
                  l10n.quickChatTitle,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            ...questions.map(
              (q) => Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                child: _buildQuickQuestion(q),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickQuestion(String text) {
    return VihiPressable(
      onTap: () => onSendMessage(text),
      borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: 12,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                fontSize: 14,
                color: AppColors.textPrimary,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: 8),
          const Icon(
            Iconsax.send_2_copy,
            color: AppColors.iconSecondary,
            size: 18,
          ),
        ],
      ),
    );
  }
}

class ActionChipsSection extends StatelessWidget {
  final bool isGigSeeker;
  final Function(String) onSendMessage;
  final VoidCallback onSendLocation;
  final VoidCallback onScheduleTiming;

  const ActionChipsSection({
    super.key,
    required this.isGigSeeker,
    required this.onSendMessage,
    required this.onSendLocation,
    required this.onScheduleTiming,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
      child: Row(
        children: isGigSeeker
            ? [
                _buildActionChip(
                  l10n.quickChatWhenShouldArrive,
                  onTap: () => onSendMessage(l10n.quickChatWhenShouldArrive),
                ),
                const SizedBox(width: AppSpacing.sm),
                _buildActionChip(
                  l10n.quickChatShareExactAddress,
                  onTap: () => onSendMessage(l10n.quickChatShareExactAddress),
                ),
              ]
            : [
                _buildActionChip(
                  l10n.sendCurrentLocation,
                  onTap: onSendLocation,
                ),
                const SizedBox(width: AppSpacing.sm),
                _buildActionChip(l10n.scheduleTiming, onTap: onScheduleTiming),
              ],
      ),
    );
  }

  Widget _buildActionChip(String label, {VoidCallback? onTap}) {
    return VihiPressable(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(20),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Text(
        label,
        style: const TextStyle(
          color: AppColors.textPrimary,
          fontSize: 13,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}
