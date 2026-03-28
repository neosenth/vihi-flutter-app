import 'package:flutter/material.dart';
import 'package:vihi_api/gig/v1/gig.pb.dart' as gigv1;

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../shared/widgets/vihi_pressable.dart';

class GigRibbon extends StatelessWidget {
  const GigRibbon({
    super.key,
    required this.items,
    this.currentIndex = 0,
    this.onIndexChanged,
    required this.onViewDetails,
    this.onPrimaryAction,
  });

  final List<gigv1.WorkflowRibbonItem> items;
  final int currentIndex;
  final ValueChanged<int>? onIndexChanged;
  final ValueChanged<gigv1.WorkflowRibbonItem> onViewDetails;
  final void Function(
    gigv1.WorkflowRibbonItem item,
    gigv1.WorkflowAction action,
  )?
  onPrimaryAction;

  Color _backgroundFor(gigv1.WorkflowRibbonItem item) {
    switch (item.workflowState) {
      case gigv1.GigWorkflowState.GIG_WORKFLOW_STATE_IN_PROGRESS:
        return const Color(0xFF0B8F55);
      case gigv1.GigWorkflowState.GIG_WORKFLOW_STATE_COMPLETION_REQUESTED:
      case gigv1.GigWorkflowState.GIG_WORKFLOW_STATE_HAPPY_CODE_ISSUED:
        return const Color(0xFFE65100);
      case gigv1.GigWorkflowState.GIG_WORKFLOW_STATE_COMPLETED:
        return AppColors.success;
      case gigv1.GigWorkflowState.GIG_WORKFLOW_STATE_CANCELLED_BY_POSTER:
      case gigv1.GigWorkflowState.GIG_WORKFLOW_STATE_CANCELLED_BY_WORKER:
      case gigv1
          .GigWorkflowState
          .GIG_WORKFLOW_STATE_CANCELLATION_REQUESTED_BY_POSTER:
      case gigv1
          .GigWorkflowState
          .GIG_WORKFLOW_STATE_CANCELLATION_REQUESTED_BY_WORKER:
      case gigv1.GigWorkflowState.GIG_WORKFLOW_STATE_SUPERSEDED:
        return const Color(0xFF6B7280);
      default:
        return item.requiresAttention
            ? AppColors.primary
            : const Color(0xFF1F6FEB);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) return const SizedBox.shrink();

    final effectiveIndex = currentIndex.clamp(0, items.length - 1).toInt();
    final item = items[effectiveIndex];
    final background = _backgroundFor(item);
    final primaryAction = item.hasPrimaryAction() ? item.primaryAction : null;
    final buttonLabel = primaryAction?.label.trim().isNotEmpty == true
        ? primaryAction!.label
        : 'View';

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: 10,
      ),
      color: background,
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
              child: const Padding(
                padding: EdgeInsets.only(right: 4),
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
              child: const Padding(
                padding: EdgeInsets.only(left: 4),
                child: Icon(Icons.chevron_right, color: Colors.white, size: 24),
              ),
            ),
          ],
          const SizedBox(width: AppSpacing.sm),
          VihiPressable(
            onTap: () {
              if (primaryAction != null && onPrimaryAction != null) {
                onPrimaryAction!(item, primaryAction);
                return;
              }
              onViewDetails(item);
            },
            tone: VihiPressableTone.custom,
            overlayBaseColor: background,
            borderRadius: BorderRadius.circular(20),
            color: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            child: Text(
              buttonLabel,
              style: TextStyle(
                color: background,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _RibbonTile extends StatelessWidget {
  const _RibbonTile({required this.item});

  final gigv1.WorkflowRibbonItem item;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Colors.white.withValues(alpha: 0.30),
                Colors.white.withValues(alpha: 0.14),
              ],
            ),
          ),
          alignment: Alignment.center,
          child: const Icon(Icons.work_outline, color: Colors.white, size: 18),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                item.stateLabel.isNotEmpty ? item.stateLabel : item.title,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                item.title.isNotEmpty
                    ? item.title
                    : (item.truncatedDescription.isNotEmpty
                          ? item.truncatedDescription
                          : item.description),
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
