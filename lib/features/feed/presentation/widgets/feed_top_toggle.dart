import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app.dart';
import '../../../../core/theme/vihi_colors.dart';
import '../../../../shared/widgets/vihi_pressable.dart';
import '../providers/feed_providers.dart';

/// For You / Following toggle at top center. No pill/bar; text only with underline for active.
class FeedTopToggle extends ConsumerWidget {
  const FeedTopToggle({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mode = ref.watch(feedModeProvider);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _ToggleChip(
          label: context.l10n.feedForYou,
          isSelected: mode == FeedMode.forYou,
          onTap: () =>
              ref.read(feedModeProvider.notifier).setMode(FeedMode.forYou),
        ),
        const SizedBox(width: 24),
        _ToggleChip(
          label: context.l10n.feedFollowing,
          isSelected: mode == FeedMode.following,
          onTap: () =>
              ref.read(feedModeProvider.notifier).setMode(FeedMode.following),
        ),
      ],
    );
  }
}

class _ToggleChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _ToggleChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return VihiPressable(
      onTap: onTap,
      tone: VihiPressableTone.inverse,
      borderRadius: BorderRadius.circular(12),
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: TextStyle(
              color: isSelected ? Colors.white : Colors.white70,
              fontSize: 16,
              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
              shadows: [
                Shadow(
                  color: Colors.black.withValues(alpha: 0.35),
                  offset: const Offset(0, 1),
                  blurRadius: 4,
                ),
              ],
            ),
          ),
          const SizedBox(height: 4),
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            height: 3,
            width: isSelected ? 32 : 0,
            decoration: BoxDecoration(
              color: context.colors.primary,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        ],
      ),
    );
  }
}
