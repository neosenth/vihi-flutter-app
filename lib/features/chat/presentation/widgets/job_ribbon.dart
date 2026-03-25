import 'package:flutter/material.dart';
import 'package:vihi_api/job/v1/job.pb.dart' as jobv1;

import '../../../../app.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../shared/widgets/vihi_pressable.dart';

/// Job ribbon shown below chat header when there are active jobs/bids.
/// Supports multiple items with horizontal swipe.
class JobRibbon extends StatelessWidget {
  final List<jobv1.ChatJobRibbonItem> items;
  final int currentIndex;
  final ValueChanged<int>? onIndexChanged;
  final ValueChanged<jobv1.ChatJobRibbonItem> onViewDetails;

  const JobRibbon({
    super.key,
    required this.items,
    this.currentIndex = 0,
    this.onIndexChanged,
    required this.onViewDetails,
  });

  bool get _isJobInProgress {
    if (items.isEmpty) return false;
    final label = items[currentIndex.clamp(0, items.length - 1)].statusLabel;
    return label.contains('progress') || label.contains('start pending');
  }

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) return const SizedBox.shrink();

    final effectiveIndex = currentIndex.clamp(0, items.length - 1);
    final item = items[effectiveIndex];

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: 10,
      ),
      color: _isJobInProgress ? const Color(0xFF00C853) : AppColors.primary,
      child: Row(
        children: [
          if (items.length > 1) ...[
            VihiIconPressable(
              onTap: () {
                final next = (effectiveIndex - 1).clamp(0, items.length - 1);
                if (next != effectiveIndex) onIndexChanged?.call(next);
              },
              width: 28,
              height: 28,
              tone: VihiPressableTone.inverse,
              child: Padding(
                padding: const EdgeInsets.only(right: 4),
                child: Icon(Icons.chevron_left, color: Colors.white, size: 24),
              ),
            ),
          ],
          Expanded(child: _RibbonTile(item: item)),
          if (items.length > 1) ...[
            VihiIconPressable(
              onTap: () {
                final next = (effectiveIndex + 1).clamp(0, items.length - 1);
                if (next != effectiveIndex) onIndexChanged?.call(next);
              },
              width: 28,
              height: 28,
              tone: VihiPressableTone.inverse,
              child: Padding(
                padding: const EdgeInsets.only(left: 4),
                child: Icon(Icons.chevron_right, color: Colors.white, size: 24),
              ),
            ),
          ],
          const SizedBox(width: AppSpacing.sm),
          VihiPressable(
            onTap: () => onViewDetails(item),
            tone: VihiPressableTone.custom,
            overlayBaseColor: _isJobInProgress
                ? const Color(0xFF00C853)
                : AppColors.primary,
            borderRadius: BorderRadius.circular(20),
            color: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            child: Text(
              context.l10n.jobRibbonView,
              style: TextStyle(
                color: _isJobInProgress
                    ? const Color(0xFF00C853)
                    : AppColors.primary,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _RibbonTile extends StatelessWidget {
  final jobv1.ChatJobRibbonItem item;

  const _RibbonTile({required this.item});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Colors.white.withValues(alpha: 0.3),
                Colors.white.withValues(alpha: 0.15),
              ],
            ),
          ),
          alignment: Alignment.center,
          child: const Text(
            'J',
            style: TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                item.statusLabel,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                item.truncatedDescription.isNotEmpty
                    ? item.truncatedDescription
                    : item.description,
                style: const TextStyle(color: Colors.white, fontSize: 12),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
