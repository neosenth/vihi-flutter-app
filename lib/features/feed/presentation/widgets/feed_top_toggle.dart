import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app.dart';
import '../../../../core/constants/app_colors.dart';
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
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: TextStyle(
              color: isSelected ? Colors.white : Colors.white70,
              fontSize: 16,
              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
          const SizedBox(height: 4),
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            height: 3,
            width: isSelected ? 32 : 0,
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        ],
      ),
    );
  }
}
