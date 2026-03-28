import 'package:flutter/material.dart';
import 'package:vihi_api/chat/v1/chat.pb.dart' as chatv1;
import 'package:vihi_api/gig/v1/gig.pb.dart' as gigv1;

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../domain/entities/chat_message.dart';

class SmartMessageRenderer extends StatelessWidget {
  const SmartMessageRenderer({
    super.key,
    required this.message,
    this.activeProjection,
    this.onWorkflowActionPressed,
    this.onGigTitlePressed,
  });

  final ChatMessage message;
  final chatv1.ConversationWorkflowProjection? activeProjection;
  final void Function(gigv1.WorkflowCard card, gigv1.WorkflowAction action)?
  onWorkflowActionPressed;
  final void Function(gigv1.WorkflowCard card)? onGigTitlePressed;

  @override
  Widget build(BuildContext context) {
    final originalCard = message.smartCard;
    if (originalCard == null) {
      return const SizedBox.shrink();
    }

    final projection = activeProjection;
    final projectionCard = projection != null && projection.hasActiveCard()
        ? projection.activeCard
        : null;
    final currentProjectionKey = projectionCard?.projectionKey.trim() ?? '';
    final messageProjectionKey =
        (message.smartProjectionKey ?? originalCard.projectionKey).trim();
    final isCurrentActiveMessage =
        projectionCard != null &&
        projection?.workflowInstanceId == message.workflowInstanceId &&
        ((currentProjectionKey.isNotEmpty &&
                currentProjectionKey == messageProjectionKey) ||
            (messageProjectionKey.contains(':viewer:') &&
                currentProjectionKey.contains(':viewer:')));
    final gigv1.WorkflowCard renderedCard;
    if (isCurrentActiveMessage) {
      renderedCard = projectionCard;
    } else {
      renderedCard = originalCard;
    }
    final canShowInlineActions =
        isCurrentActiveMessage &&
        projection != null &&
        renderedCard.version.toInt() == projection.workflowVersion.toInt() &&
        renderedCard.actions.isNotEmpty &&
        !renderedCard.isTerminal;

    return _WorkflowCardRenderer(
      card: renderedCard,
      showInlineActions: canShowInlineActions,
      onActionPressed: onWorkflowActionPressed,
      onGigTitlePressed: onGigTitlePressed,
    );
  }
}

class _WorkflowCardRenderer extends StatelessWidget {
  const _WorkflowCardRenderer({
    required this.card,
    required this.showInlineActions,
    this.onActionPressed,
    this.onGigTitlePressed,
  });

  final gigv1.WorkflowCard card;
  final bool showInlineActions;
  final void Function(gigv1.WorkflowCard card, gigv1.WorkflowAction action)?
  onActionPressed;
  final void Function(gigv1.WorkflowCard card)? onGigTitlePressed;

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
    final gigTitle = card.gigTitle.trim().isNotEmpty
        ? card.gigTitle.trim()
        : card.title.trim();
    final primaryTitle = card.title.trim();
    final shouldShowPrimaryTitle =
        primaryTitle.isNotEmpty && primaryTitle != gigTitle;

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
                child: _GigTitle(
                  title: gigTitle,
                  onTap: onGigTitlePressed == null
                      ? null
                      : () => onGigTitlePressed!(card),
                ),
              ),
              if (card.price.toInt() > 0)
                Padding(
                  padding: const EdgeInsets.only(left: AppSpacing.sm),
                  child: Text(
                    '${card.currency.trim().toUpperCase() == 'INR' ? '₹' : '${card.currency} '}${card.price.toInt()}',
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 14,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
            ],
          ),
          if (shouldShowPrimaryTitle) ...[
            const SizedBox(height: AppSpacing.sm),
            Text(
              primaryTitle,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
          ],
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
          if (showInlineActions) ...[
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

class _GigTitle extends StatelessWidget {
  const _GigTitle({required this.title, this.onTap});

  final String title;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final text = Text(
      title,
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w700,
        color: onTap == null ? AppColors.textSecondary : AppColors.primary,
        decoration: onTap == null ? null : TextDecoration.underline,
        decorationColor: onTap == null ? null : AppColors.primary,
      ),
    );
    if (onTap == null) return text;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 2),
        child: text,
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
