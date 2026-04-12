import 'package:flutter/material.dart';
import 'package:vihi_api/chat/v1/chat.pb.dart' as chatv1;
import 'package:vihi_api/gig/v1/gig.pb.dart' as gigv1;

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../shared/widgets/vihi_pressable.dart';
import '../../domain/entities/chat_message.dart';
import 'workflow_surface_presentation.dart';

class SmartMessageRenderer extends StatelessWidget {
  const SmartMessageRenderer({
    super.key,
    required this.message,
    this.activeView,
    this.isLatestWorkflowCard = false,
    this.actionsLocked = false,
    this.peerFirstName = 'They',
    this.onWorkflowActionPressed,
    this.onGigTitlePressed,
  });

  final ChatMessage message;
  final chatv1.ConversationWorkflowView? activeView;
  final bool isLatestWorkflowCard;
  final bool actionsLocked;
  final String peerFirstName;
  final void Function(gigv1.WorkflowCard card, gigv1.WorkflowAction action)?
  onWorkflowActionPressed;
  final void Function(gigv1.WorkflowCard card)? onGigTitlePressed;

  @override
  Widget build(BuildContext context) {
    final gigv1.WorkflowCard? renderedCard = switch (message.type) {
      MessageType.workflowEvent => _resolveWorkflowCard(),
      _ => null,
    };
    if (renderedCard == null) {
      return const SizedBox.shrink();
    }

    final canShowInlineActions =
        isLatestWorkflowCard &&
        activeView != null &&
        renderedCard.version.toInt() == activeView!.workflowVersion.toInt() &&
        renderedCard.actions.isNotEmpty &&
        !actionsLocked;

    return _WorkflowCardRenderer(
      card: renderedCard,
      peerFirstName: peerFirstName,
      showInlineActions: canShowInlineActions,
      onActionPressed: onWorkflowActionPressed,
      onGigTitlePressed: onGigTitlePressed,
    );
  }

  gigv1.WorkflowCard? _resolveWorkflowCard() {
    final snapshot = message.workflowCardSnapshot;
    if (snapshot == null) return null;
    if (activeView == null ||
        !isLatestWorkflowCard ||
        !activeView!.hasDetailCard()) {
      return snapshot;
    }
    final detailCard = activeView!.detailCard;
    if (detailCard.version.toInt() != snapshot.version.toInt()) {
      return snapshot;
    }
    return (gigv1.WorkflowCard()..mergeFromMessage(snapshot))
      ..viewerRole = detailCard.viewerRole
      ..workflowState = detailCard.workflowState
      ..version = detailCard.version
      ..cardKind = detailCard.cardKind
      ..body = detailCard.body
      ..stateLabel = detailCard.stateLabel
      ..requiresAttention = detailCard.requiresAttention
      ..actions.clear()
      ..actions.addAll(detailCard.actions)
      ..updatedAt = detailCard.updatedAt
      ..isTerminal = detailCard.isTerminal;
  }
}

class _WorkflowCardRenderer extends StatelessWidget {
  const _WorkflowCardRenderer({
    required this.card,
    required this.peerFirstName,
    required this.showInlineActions,
    this.onActionPressed,
    this.onGigTitlePressed,
  });

  final gigv1.WorkflowCard card;
  final String peerFirstName;
  final bool showInlineActions;
  final void Function(gigv1.WorkflowCard card, gigv1.WorkflowAction action)?
  onActionPressed;
  final void Function(gigv1.WorkflowCard card)? onGigTitlePressed;

  @override
  Widget build(BuildContext context) {
    final palette = workflowPalette(card.workflowState);
    final gigTitle = card.gigTitle.trim().isNotEmpty
        ? card.gigTitle.trim()
        : card.title.trim();
    final headline = workflowHeadline(card.workflowState);
    final hasReviewAction = card.actions.any(
      (action) =>
          action.actionType ==
          gigv1.GigWorkflowActionType.GIG_WORKFLOW_ACTION_TYPE_RATE_AND_REVIEW,
    );
    final body = workflowBody(
      state: card.workflowState,
      viewerRole: card.viewerRole,
      peerFirstName: peerFirstName,
      hasReviewAction: hasReviewAction,
      fallbackBody: card.body,
    );

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final availableWidth =
              constraints.maxWidth.isFinite && constraints.maxWidth > 0
              ? constraints.maxWidth
              : MediaQuery.sizeOf(context).width;
          final cardWidth = availableWidth * 0.8;

          return Center(
            child: SizedBox(
              width: cardWidth,
              child: Container(
                key: ValueKey<String>(
                  'smart-message-card:${card.workflowInstanceId}:${card.version}',
                ),
                padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
                decoration: BoxDecoration(
                  color: palette.cardBackground,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: palette.cardBorder),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.06),
                      blurRadius: 18,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _CardTitleRow(
                      title: gigTitle,
                      accent: palette.accent,
                      onTap: onGigTitlePressed == null
                          ? null
                          : () => onGigTitlePressed!(card),
                    ),
                    const SizedBox(height: 14),
                    _StageIllustration(
                      icon: workflowIllustrationIcon(card.workflowState),
                      tint: palette.iconTint,
                    ),
                    const SizedBox(height: 14),
                    Text(
                      headline,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF152033),
                        height: 1.15,
                      ),
                    ),
                    if (card.price.toInt() > 0) ...[
                      const SizedBox(height: 12),
                      _PricePill(
                        label: workflowPriceLabel(
                          card.price.toInt(),
                          card.currency,
                        ),
                      ),
                    ],
                    if (body.trim().isNotEmpty) ...[
                      const SizedBox(height: 14),
                      Text(
                        body.trim(),
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 13,
                          color: Color(0xFF4B5563),
                          height: 1.35,
                        ),
                      ),
                    ],
                    if (showInlineActions) ...[
                      const SizedBox(height: 16),
                      _WorkflowActionLayout(
                        actions: card.actions,
                        accent: palette.accent,
                        onPressed: onActionPressed == null
                            ? null
                            : (action) => onActionPressed!(card, action),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _CardTitleRow extends StatelessWidget {
  const _CardTitleRow({required this.title, required this.accent, this.onTap});

  final String title;
  final Color accent;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final titleText = Text(
      title,
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
      textAlign: TextAlign.center,
      style: const TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w800,
        color: Color(0xFF1C2738),
      ),
    );

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Container(
          width: 26,
          height: 26,
          decoration: BoxDecoration(color: accent, shape: BoxShape.circle),
          child: const Icon(
            Icons.work_outline_rounded,
            color: Colors.white,
            size: 15,
          ),
        ),
        const SizedBox(width: 8),
        Flexible(
          child: onTap == null
              ? titleText
              : VihiPressable(
                  onTap: onTap,
                  borderRadius: BorderRadius.circular(10),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 4,
                    vertical: 2,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Flexible(child: titleText),
                      const SizedBox(width: 6),
                      const Icon(
                        Icons.open_in_new_rounded,
                        size: 16,
                        color: Color(0xFF1C2738),
                      ),
                    ],
                  ),
                ),
        ),
      ],
    );
  }
}

class _StageIllustration extends StatelessWidget {
  const _StageIllustration({required this.icon, required this.tint});

  final IconData icon;
  final Color tint;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 84,
      height: 84,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white.withValues(alpha: 0.9),
        boxShadow: [
          BoxShadow(
            color: tint.withValues(alpha: 0.12),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Icon(icon, size: 38, color: tint),
    );
  }
}

class _PricePill extends StatelessWidget {
  const _PricePill({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: const Color(0xFFDDEEE2)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.account_balance_wallet_outlined,
            color: AppColors.success,
            size: 16,
          ),
          const SizedBox(width: 6),
          Text(
            label,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w800,
              color: AppColors.success,
            ),
          ),
        ],
      ),
    );
  }
}

class _WorkflowActionLayout extends StatelessWidget {
  const _WorkflowActionLayout({
    required this.actions,
    required this.accent,
    this.onPressed,
  });

  final List<gigv1.WorkflowAction> actions;
  final Color accent;
  final void Function(gigv1.WorkflowAction action)? onPressed;

  @override
  Widget build(BuildContext context) {
    if (actions.isEmpty) {
      return const SizedBox.shrink();
    }

    if (actions.length == 1) {
      final action = actions.first;
      return _WorkflowActionButton(
        action: action,
        accent: accent,
        onPressed: onPressed == null ? null : () => onPressed!(action),
      );
    }

    if (actions.length == 2) {
      return Row(
        children: [
          for (var i = 0; i < actions.length; i++) ...[
            if (i > 0) const SizedBox(width: 8),
            Expanded(
              child: _WorkflowActionButton(
                action: actions[i],
                accent: accent,
                onPressed: onPressed == null
                    ? null
                    : () => onPressed!(actions[i]),
              ),
            ),
          ],
        ],
      );
    }

    return Column(
      children: [
        for (var i = 0; i < actions.length; i++) ...[
          if (i > 0) const SizedBox(height: 8),
          _WorkflowActionButton(
            action: actions[i],
            accent: accent,
            onPressed: onPressed == null ? null : () => onPressed!(actions[i]),
          ),
        ],
      ],
    );
  }
}

class _WorkflowActionButton extends StatelessWidget {
  const _WorkflowActionButton({
    required this.action,
    required this.accent,
    this.onPressed,
  });

  final gigv1.WorkflowAction action;
  final Color accent;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final isPrimary =
        action.style == gigv1.WorkflowActionStyle.WORKFLOW_ACTION_STYLE_PRIMARY;
    final isDestructive =
        action.style ==
        gigv1.WorkflowActionStyle.WORKFLOW_ACTION_STYLE_DESTRUCTIVE;

    final background = isDestructive
        ? const Color(0xFFFFE7E4)
        : (isPrimary ? accent : Colors.white);
    final foreground = isDestructive
        ? const Color(0xFFB42318)
        : (isPrimary ? Colors.white : const Color(0xFF1C2738));
    final border = isDestructive
        ? const Color(0xFFF5C5BF)
        : (isPrimary ? accent : accent.withValues(alpha: 0.22));

    return SizedBox(
      width: double.infinity,
      child: VihiPressable(
        decoration: BoxDecoration(
          color: onPressed == null
              ? background.withValues(alpha: 0.55)
              : background,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: onPressed == null ? border.withValues(alpha: 0.55) : border,
          ),
        ),
        borderRadius: BorderRadius.circular(999),
        onTap: onPressed,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Center(
          child: Text(
            workflowActionLabel(action),
            textAlign: TextAlign.center,
            style: TextStyle(
              color: onPressed == null
                  ? foreground.withValues(alpha: 0.55)
                  : foreground,
              fontWeight: FontWeight.w800,
              fontSize: 14,
              height: 1.1,
            ),
          ),
        ),
      ),
    );
  }
}
