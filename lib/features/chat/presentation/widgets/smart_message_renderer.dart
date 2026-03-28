import 'package:flutter/material.dart';
import 'package:vihi_api/gig/v1/gig.pb.dart' as gigv1;

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../domain/entities/chat_message.dart';

class SmartMessageRenderer extends StatelessWidget {
  const SmartMessageRenderer({
    super.key,
    required this.message,
    this.onWorkflowActionPressed,
  });

  final ChatMessage message;
  final void Function(gigv1.WorkflowCard card, gigv1.WorkflowAction action)?
  onWorkflowActionPressed;

  @override
  Widget build(BuildContext context) {
    final card = message.smartCard;
    if (card == null) {
      return const SizedBox.shrink();
    }
    return _WorkflowCardRenderer(
      card: card,
      onActionPressed: onWorkflowActionPressed,
    );
  }
}

class _WorkflowCardRenderer extends StatelessWidget {
  const _WorkflowCardRenderer({required this.card, this.onActionPressed});

  final gigv1.WorkflowCard card;
  final void Function(gigv1.WorkflowCard card, gigv1.WorkflowAction action)?
  onActionPressed;

  Color _background() {
    switch (card.workflowState) {
      case gigv1.GigWorkflowState.GIG_WORKFLOW_STATE_COMPLETED:
        return AppColors.success.withValues(alpha: 0.10);
      case gigv1.GigWorkflowState.GIG_WORKFLOW_STATE_CANCELLED_BY_POSTER:
      case gigv1.GigWorkflowState.GIG_WORKFLOW_STATE_CANCELLED_BY_WORKER:
      case gigv1.GigWorkflowState.GIG_WORKFLOW_STATE_SUPERSEDED:
        return const Color(0xFFFFF1F2);
      case gigv1.GigWorkflowState.GIG_WORKFLOW_STATE_HAPPY_CODE_ISSUED:
        return const Color(0xFFFFF5EC);
      default:
        return AppColors.primary.withValues(alpha: 0.08);
    }
  }

  Color _border() {
    switch (card.workflowState) {
      case gigv1.GigWorkflowState.GIG_WORKFLOW_STATE_COMPLETED:
        return AppColors.success.withValues(alpha: 0.30);
      case gigv1.GigWorkflowState.GIG_WORKFLOW_STATE_CANCELLED_BY_POSTER:
      case gigv1.GigWorkflowState.GIG_WORKFLOW_STATE_CANCELLED_BY_WORKER:
      case gigv1.GigWorkflowState.GIG_WORKFLOW_STATE_SUPERSEDED:
        return const Color(0xFFFECACA);
      case gigv1.GigWorkflowState.GIG_WORKFLOW_STATE_HAPPY_CODE_ISSUED:
        return const Color(0xFFFBD5A5);
      default:
        return AppColors.primary.withValues(alpha: 0.22);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.md),
      margin: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      decoration: BoxDecoration(
        color: _background(),
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        border: Border.all(color: _border()),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      card.title.isNotEmpty ? card.title : card.gigTitle,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      card.stateLabel,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: card.requiresAttention
                            ? AppColors.primary
                            : AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              if (card.price.toInt() > 0)
                Text(
                  '${card.currency.trim().toUpperCase() == 'INR' ? '₹' : '${card.currency} '}${card.price.toInt()}',
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 14,
                    color: AppColors.textPrimary,
                  ),
                ),
            ],
          ),
          if (card.body.trim().isNotEmpty) ...[
            const SizedBox(height: AppSpacing.sm),
            Text(
              card.body.trim(),
              style: const TextStyle(
                fontSize: 13,
                color: AppColors.textSecondary,
                height: 1.35,
              ),
            ),
          ],
          if (card.actions.isNotEmpty && !card.isTerminal) ...[
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: card.actions
                  .map(
                    (action) => _WorkflowActionButton(
                      action: action,
                      onPressed: onActionPressed == null
                          ? null
                          : () => onActionPressed!(card, action),
                    ),
                  )
                  .toList(growable: false),
            ),
          ],
        ],
      ),
    );
  }
}

class _WorkflowActionButton extends StatelessWidget {
  const _WorkflowActionButton({required this.action, this.onPressed});

  final gigv1.WorkflowAction action;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final isPrimary =
        action.style == gigv1.WorkflowActionStyle.WORKFLOW_ACTION_STYLE_PRIMARY;
    final isDestructive =
        action.style ==
        gigv1.WorkflowActionStyle.WORKFLOW_ACTION_STYLE_DESTRUCTIVE;
    final foreground = isDestructive
        ? const Color(0xFFB42318)
        : (isPrimary ? Colors.white : AppColors.textPrimary);
    final background = isDestructive
        ? const Color(0xFFFEE4E2)
        : (isPrimary ? AppColors.primary : Colors.white);
    final border = isDestructive
        ? const Color(0xFFFECACA)
        : (isPrimary
              ? AppColors.primary
              : AppColors.primary.withValues(alpha: 0.2));

    return InkWell(
      onTap: onPressed,
      borderRadius: BorderRadius.circular(999),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: border),
        ),
        child: Text(
          action.label,
          style: TextStyle(
            color: foreground,
            fontWeight: FontWeight.w700,
            fontSize: 12,
          ),
        ),
      ),
    );
  }
}
