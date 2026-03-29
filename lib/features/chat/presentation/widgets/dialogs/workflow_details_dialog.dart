import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:vihi_api/gig/v1/gig.pb.dart' as gigv1;

import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/constants/app_spacing.dart';
import '../../../../../shared/widgets/vihi_image.dart';
import '../../providers/chat_gig_ribbon_provider.dart';

class WorkflowDetailsDialog extends ConsumerWidget {
  const WorkflowDetailsDialog({
    super.key,
    required this.sessionKey,
    required this.workflowInstanceId,
    required this.fallbackItem,
    required this.onActionPressed,
    this.onOpenGig,
  });

  final String sessionKey;
  final String workflowInstanceId;
  final gigv1.WorkflowRibbonItem fallbackItem;
  final void Function(
    gigv1.WorkflowRibbonItem item,
    gigv1.WorkflowAction action,
  )
  onActionPressed;
  final void Function(gigv1.WorkflowRibbonItem item)? onOpenGig;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final view = ref.watch(
      chatWorkflowViewProvider((
        sessionKey: sessionKey,
        workflowInstanceId: workflowInstanceId,
      )),
    );
    final item = view?.hasRibbonItem() == true
        ? view!.ribbonItem
        : fallbackItem;
    final actionsLocked = ref.watch(
      workflowActionLockedProvider((
        sessionKey: sessionKey,
        workflowInstanceId: workflowInstanceId,
      )),
    );
    final actions = <gigv1.WorkflowAction>[
      if (item.hasPrimaryAction()) item.primaryAction,
      ...item.secondaryActions,
    ];

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    item.title,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            _StatePill(
              label: item.stateLabel,
              attention: item.requiresAttention,
            ),
            const SizedBox(height: AppSpacing.md),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (item.mediaUrl.isNotEmpty) ...[
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: VihiImage(
                      url: item.mediaUrl,
                      width: 84,
                      height: 84,
                      fit: BoxFit.cover,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                ],
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (item.description.trim().isNotEmpty)
                        Text(
                          item.description.trim(),
                          style: const TextStyle(
                            fontSize: 14,
                            color: AppColors.textSecondary,
                            height: 1.35,
                          ),
                        ),
                      if (item.locationName.trim().isNotEmpty) ...[
                        const SizedBox(height: AppSpacing.sm),
                        Text(
                          item.locationName.trim(),
                          style: const TextStyle(
                            fontSize: 13,
                            color: AppColors.textSecondary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                      if (item.scheduledTime.toInt() > 0) ...[
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          DateFormat('MMM d, h:mm a').format(
                            DateTime.fromMillisecondsSinceEpoch(
                              item.scheduledTime.toInt(),
                            ),
                          ),
                          style: const TextStyle(
                            fontSize: 13,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
            if (item.price.toInt() > 0) ...[
              const SizedBox(height: AppSpacing.md),
              Text(
                _formatPrice(item.price.toInt(), item.currency),
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: AppColors.primary,
                ),
              ),
            ],
            const SizedBox(height: AppSpacing.lg),
            if (actions.isNotEmpty)
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: actions
                    .map(
                      (action) => _ActionButton(
                        action: action,
                        onPressed: actionsLocked
                            ? null
                            : () {
                                Navigator.of(context).pop();
                                onActionPressed(item, action);
                              },
                      ),
                    )
                    .toList(growable: false),
              ),
            if (onOpenGig != null) ...[
              const SizedBox(height: AppSpacing.sm),
              TextButton(
                onPressed: () {
                  Navigator.of(context).pop();
                  onOpenGig?.call(item);
                },
                child: const Text('View Gig'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _StatePill extends StatelessWidget {
  const _StatePill({required this.label, required this.attention});

  final String label;
  final bool attention;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: attention
            ? AppColors.primary.withValues(alpha: 0.10)
            : const Color(0xFFF3F4F6),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: attention ? AppColors.primary : AppColors.textSecondary,
          fontWeight: FontWeight.w700,
          fontSize: 12,
        ),
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({required this.action, required this.onPressed});

  final gigv1.WorkflowAction action;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final isPrimary =
        action.style == gigv1.WorkflowActionStyle.WORKFLOW_ACTION_STYLE_PRIMARY;
    final isDestructive =
        action.style ==
        gigv1.WorkflowActionStyle.WORKFLOW_ACTION_STYLE_DESTRUCTIVE;
    final background = isDestructive
        ? const Color(0xFFFEE4E2)
        : (isPrimary ? AppColors.primary : const Color(0xFFF4F4F5));
    final foreground = isDestructive
        ? const Color(0xFFB42318)
        : (isPrimary ? Colors.white : AppColors.textPrimary);
    final border = isDestructive
        ? const Color(0xFFFECACA)
        : (isPrimary ? AppColors.primary : const Color(0xFFE4E4E7));
    final disabled = onPressed == null;

    return InkWell(
      onTap: onPressed,
      borderRadius: BorderRadius.circular(999),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: disabled ? background.withValues(alpha: 0.5) : background,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: disabled ? border.withValues(alpha: 0.5) : border,
          ),
        ),
        child: Text(
          action.label,
          style: TextStyle(
            color: disabled ? foreground.withValues(alpha: 0.55) : foreground,
            fontWeight: FontWeight.w700,
            fontSize: 13,
          ),
        ),
      ),
    );
  }
}

String _formatPrice(int amount, String currency) {
  final symbol = switch (currency.trim().toUpperCase()) {
    'USD' => '\$',
    'EUR' => 'EUR ',
    _ => '₹',
  };
  return '$symbol$amount';
}
