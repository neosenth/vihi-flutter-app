import 'package:flutter/material.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

import '../../../../app.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/theme/vihi_colors.dart';
import '../../../../shared/widgets/vihi_pressable.dart';

class QuickChatSection extends StatelessWidget {
  final bool isProvider;
  final Function(String) onSendMessage;

  const QuickChatSection({
    super.key,
    required this.isProvider,
    required this.onSendMessage,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final questions = isProvider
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
          color: context.colors.backgroundSecondary,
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
                    color: context.colors.primary.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Iconsax.electricity_copy,
                    color: context.colors.primary,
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
                child: _buildQuickQuestion(context, q),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickQuestion(BuildContext context, String text) {
    final colors = context.colors;
    return VihiPressable(
      onTap: () => onSendMessage(text),
      borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border.all(color: colors.border),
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
              style: TextStyle(
                fontSize: 14,
                color: colors.textPrimary,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: 8),
          Icon(
            Iconsax.send_2_copy,
            color: colors.iconSecondary,
            size: 18,
          ),
        ],
      ),
    );
  }
}

class ActionChipsSection extends StatelessWidget {
  final bool isProvider;
  final Function(String) onSendMessage;
  final VoidCallback onSendLocation;
  final VoidCallback onScheduleTiming;

  const ActionChipsSection({
    super.key,
    required this.isProvider,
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
        children: isProvider
            ? [
                _buildActionChip(
                  context,
                  l10n.quickChatWhenShouldArrive,
                  onTap: () => onSendMessage(l10n.quickChatWhenShouldArrive),
                ),
                const SizedBox(width: AppSpacing.sm),
                _buildActionChip(
                  context,
                  l10n.quickChatShareExactAddress,
                  onTap: () => onSendMessage(l10n.quickChatShareExactAddress),
                ),
              ]
            : [
                _buildActionChip(
                  context,
                  l10n.sendCurrentLocation,
                  onTap: onSendLocation,
                ),
                const SizedBox(width: AppSpacing.sm),
                _buildActionChip(
                  context,
                  l10n.scheduleTiming,
                  onTap: onScheduleTiming,
                ),
              ],
      ),
    );
  }

  Widget _buildActionChip(
    BuildContext context,
    String label, {
    VoidCallback? onTap,
  }) {
    final colors = context.colors;
    return VihiPressable(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border.all(color: colors.border),
        borderRadius: BorderRadius.circular(20),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Text(
        label,
        style: TextStyle(
          color: colors.textPrimary,
          fontSize: 13,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}
