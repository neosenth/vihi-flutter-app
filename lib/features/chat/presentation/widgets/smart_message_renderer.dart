import 'package:flutter/material.dart';
import 'package:vihi_api/chat/v1/chat.pb.dart' as chatv1;
import 'package:vihi_api/gig/v1/gig.pb.dart' as gigv1;

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../core/util/safe_url.dart';
import '../../../../shared/widgets/vihi_image.dart';
import '../../../../shared/widgets/vihi_pressable.dart';
import '../../domain/entities/chat_message.dart';
import 'workflow_surface_presentation.dart';

class SmartMessageRenderer extends StatelessWidget {
  const SmartMessageRenderer({
    super.key,
    required this.message,
    this.activeView,
    this.actionsLocked = false,
    this.peerFirstName = 'They',
    this.onWorkflowActionPressed,
    this.onGigTitlePressed,
  });

  final ChatMessage message;
  final chatv1.ConversationWorkflowView? activeView;
  final bool actionsLocked;
  final String peerFirstName;
  final void Function(gigv1.WorkflowCard card, gigv1.WorkflowAction action)?
  onWorkflowActionPressed;
  final void Function(gigv1.WorkflowCard card)? onGigTitlePressed;

  @override
  Widget build(BuildContext context) {
    if (message.type != MessageType.workflowEvent) {
      return const SizedBox.shrink();
    }
    final snapshot = message.workflowCardSnapshot;
    if (snapshot == null) {
      return const SizedBox.shrink();
    }

    // Price-negotiation milestones (proposed/accepted/declined/cancelled) render
    // as their own informational card keyed off the event type — not the generic
    // workflow-state card. The accept/decline/cancel actions live on the ribbon
    // and the details popup, so this card carries no inline actions and renders
    // straight from its snapshot (no live-card merge that would overwrite it).
    final priceEventType = isWorkflowPriceEvent(message.workflowEventType)
        ? message.workflowEventType
        : null;
    if (priceEventType != null) {
      return _WorkflowCardRenderer(
        card: snapshot,
        peerFirstName: peerFirstName,
        showInlineActions: false,
        priceEventType: priceEventType,
        onActionPressed: onWorkflowActionPressed,
        onGigTitlePressed: onGigTitlePressed,
      );
    }

    // A card is the current one for its workflow when its version matches the
    // workflow's live version. ConversationWorkflowView (activeView) is the
    // server-authoritative, real-time source of that version, so no client-side
    // scan of loaded messages is needed.
    final isCurrent =
        activeView != null &&
        snapshot.version.toInt() == activeView!.workflowVersion.toInt();

    final renderedCard = _resolveWorkflowCard(snapshot, isCurrent);

    final canShowInlineActions =
        isCurrent && renderedCard.actions.isNotEmpty && !actionsLocked;

    return _WorkflowCardRenderer(
      card: renderedCard,
      peerFirstName: peerFirstName,
      showInlineActions: canShowInlineActions,
      priceEventType: null,
      onActionPressed: onWorkflowActionPressed,
      onGigTitlePressed: onGigTitlePressed,
    );
  }

  gigv1.WorkflowCard _resolveWorkflowCard(
    gigv1.WorkflowCard snapshot,
    bool isCurrent,
  ) {
    if (!isCurrent || activeView == null || !activeView!.hasDetailCard()) {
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
      ..title = detailCard.title
      ..body = detailCard.body
      ..gigTitle = detailCard.gigTitle
      ..stateLabel = detailCard.stateLabel
      ..price = detailCard.price
      ..currency = detailCard.currency
      ..requiresAttention = detailCard.requiresAttention
      ..actions.clear()
      ..actions.addAll(detailCard.actions)
      ..updatedAt = detailCard.updatedAt
      ..isTerminal = detailCard.isTerminal
      ..completionCode = detailCard.completionCode
      ..notPaidReportedAt = detailCard.notPaidReportedAt
      ..proposedPrice = detailCard.proposedPrice
      ..proposedByRole = detailCard.proposedByRole
      ..completionProofUrls.clear()
      ..completionProofUrls.addAll(detailCard.completionProofUrls);
  }
}

class _WorkflowCardRenderer extends StatelessWidget {
  const _WorkflowCardRenderer({
    required this.card,
    required this.peerFirstName,
    required this.showInlineActions,
    this.priceEventType,
    this.onActionPressed,
    this.onGigTitlePressed,
  });

  final gigv1.WorkflowCard card;
  final String peerFirstName;
  final bool showInlineActions;

  /// Non-null when this card represents a price-negotiation milestone; selects
  /// event-specific copy/icon/tint instead of the workflow-state defaults.
  final String? priceEventType;
  final void Function(gigv1.WorkflowCard card, gigv1.WorkflowAction action)?
  onActionPressed;
  final void Function(gigv1.WorkflowCard card)? onGigTitlePressed;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isPriceEvent = priceEventType != null;
    final palette = workflowPalette(
      isPriceEvent
          ? workflowPriceEventPaletteState(priceEventType!, card.workflowState)
          : card.workflowState,
      brightness: Theme.of(context).brightness,
    );
    final gigTitle = card.gigTitle.trim().isNotEmpty
        ? card.gigTitle.trim()
        : card.title.trim();
    final hasReviewAction = card.actions.any(
      (action) =>
          action.actionType ==
          gigv1.GigWorkflowActionType.GIG_WORKFLOW_ACTION_TYPE_RATE_AND_REVIEW,
    );
    final rawPriceLabel = card.price.toInt() > 0
        ? workflowPriceLabel(card.price.toInt(), card.currency)
        : '';
    final headline = isPriceEvent
        ? workflowPriceEventHeadline(l10n, priceEventType!)
        : workflowHeadline(l10n, card.workflowState);
    final body = isPriceEvent
        ? workflowPriceEventBody(
            l10n,
            priceEventType!,
            peerFirstName: peerFirstName,
            amountLabel: rawPriceLabel,
          )
        : workflowBody(
            l10n: l10n,
            state: card.workflowState,
            viewerRole: card.viewerRole,
            peerFirstName: peerFirstName,
            hasReviewAction: hasReviewAction,
            priceLabel: rawPriceLabel,
            notPaidReported: card.notPaidReportedAt.toInt() > 0,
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
                  borderRadius: BorderRadius.circular(WorkflowRadii.card),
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
                      titleColor: palette.headline,
                      onTap: onGigTitlePressed == null
                          ? null
                          : () => onGigTitlePressed!(card),
                    ),
                    const SizedBox(height: 14),
                    _StageIllustration(
                      icon: isPriceEvent
                          ? workflowPriceEventIcon(priceEventType!)
                          : workflowIllustrationIcon(card.workflowState),
                      tint: palette.iconTint,
                      surface: palette.surface,
                    ),
                    const SizedBox(height: 14),
                    Text(
                      headline,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                        color: palette.headline,
                        height: 1.15,
                      ),
                    ),
                    if (!isPriceEvent && card.price.toInt() > 0) ...[
                      const SizedBox(height: 12),
                      _PricePill(
                        label: workflowStagePriceLabel(
                          l10n: l10n,
                          state: card.workflowState,
                          viewerRole: card.viewerRole,
                          amount: card.price.toInt(),
                          currency: card.currency,
                        ),
                        surface: palette.surface,
                      ),
                    ],
                    if (card.completionCode.trim().isNotEmpty) ...[
                      const SizedBox(height: 12),
                      _CompletionCodeNote(
                        code: card.completionCode.trim(),
                        peerFirstName: peerFirstName,
                        palette: palette,
                      ),
                    ],
                    if (card.proposedPrice.toInt() > 0) ...[
                      const SizedBox(height: 12),
                      _ProposedPriceNote(
                        priceLabel: workflowPriceLabel(
                          card.proposedPrice.toInt(),
                          card.currency,
                        ),
                        proposedByViewer:
                            card.proposedByRole == card.viewerRole,
                        peerFirstName: peerFirstName,
                        palette: palette,
                      ),
                    ],
                    if (card.completionProofUrls.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      _ProofPhotosRow(
                        urls: card.completionProofUrls,
                        labelColor: palette.body,
                      ),
                    ],
                    if (body.trim().isNotEmpty) ...[
                      const SizedBox(height: 14),
                      Text(
                        body.trim(),
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 13,
                          color: palette.body,
                          height: 1.35,
                        ),
                      ),
                    ],
                    if (showInlineActions) ...[
                      const SizedBox(height: 16),
                      _WorkflowActionLayout(
                        actions: card.actions,
                        accent: palette.accent,
                        amountLabel: rawPriceLabel,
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
  const _CardTitleRow({
    required this.title,
    required this.accent,
    required this.titleColor,
    this.onTap,
  });

  final String title;
  final Color accent;
  final Color titleColor;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final titleText = Text(
      title,
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
      textAlign: TextAlign.center,
      style: TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w800,
        color: titleColor,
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
                      Icon(
                        Icons.open_in_new_rounded,
                        size: 16,
                        color: titleColor,
                      ),
                    ],
                  ),
                ),
        ),
      ],
    );
  }
}

class _CardNotice extends StatelessWidget {
  const _CardNotice({required this.palette, required this.children});

  final WorkflowStagePalette palette;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: palette.noticeBackground,
        borderRadius: BorderRadius.circular(WorkflowRadii.notice),
        border: Border.all(color: palette.noticeBorder),
      ),
      child: Column(children: children),
    );
  }
}

class _CompletionCodeNote extends StatelessWidget {
  const _CompletionCodeNote({
    required this.code,
    required this.peerFirstName,
    required this.palette,
  });

  final String code;
  final String peerFirstName;
  final WorkflowStagePalette palette;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return _CardNotice(
      palette: palette,
      children: [
        Text(
          l10n.workflowCompletionCodeLabel(code),
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w800,
            color: palette.noticeForeground,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          l10n.workflowCompletionCodeHint(peerFirstName),
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 11,
            color: palette.noticeForeground,
            height: 1.3,
          ),
        ),
      ],
    );
  }
}

class _ProposedPriceNote extends StatelessWidget {
  const _ProposedPriceNote({
    required this.priceLabel,
    required this.proposedByViewer,
    required this.peerFirstName,
    required this.palette,
  });

  final String priceLabel;
  final bool proposedByViewer;
  final String peerFirstName;
  final WorkflowStagePalette palette;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return _CardNotice(
      palette: palette,
      children: [
        Text(
          l10n.workflowProposedPriceLabel(priceLabel),
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w800,
            color: palette.noticeForeground,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          proposedByViewer
              ? l10n.workflowProposedPricePendingYou(peerFirstName)
              : l10n.workflowProposedPricePendingPeer(peerFirstName),
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 11,
            color: palette.noticeForeground,
            height: 1.3,
          ),
        ),
      ],
    );
  }
}

class _ProofPhotosRow extends StatelessWidget {
  const _ProofPhotosRow({required this.urls, required this.labelColor});

  final List<String> urls;
  final Color labelColor;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final sanitized = urls
        .map((u) => SafeUrl.sanitizeNetworkUrl(u))
        .whereType<String>()
        .take(3)
        .toList();
    if (sanitized.isEmpty) return const SizedBox.shrink();
    return Column(
      children: [
        Text(
          l10n.workflowProofLabel,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: labelColor,
          ),
        ),
        const SizedBox(height: 6),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (final url in sanitized)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 3),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(WorkflowRadii.thumb),
                  child: SizedBox(
                    width: 56,
                    height: 56,
                    child: VihiImage(url: url, fit: BoxFit.cover),
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _StageIllustration extends StatelessWidget {
  const _StageIllustration({
    required this.icon,
    required this.tint,
    required this.surface,
  });

  final IconData icon;
  final Color tint;
  final Color surface;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 84,
      height: 84,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: surface,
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
  const _PricePill({required this.label, required this.surface});

  final String label;
  final Color surface;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(WorkflowRadii.pill),
        border: Border.all(color: AppColors.success.withValues(alpha: 0.25)),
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
    required this.amountLabel,
    this.onPressed,
  });

  final List<gigv1.WorkflowAction> actions;
  final Color accent;
  final String amountLabel;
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
        amountLabel: amountLabel,
        onPressed: onPressed == null ? null : () => onPressed!(action),
      );
    }

    // All multi-action layouts stack vertically (top-down) rather than sitting
    // side-by-side, so longer labels never get cramped.
    return Column(
      children: [
        for (var i = 0; i < actions.length; i++) ...[
          if (i > 0) const SizedBox(height: 8),
          _WorkflowActionButton(
            action: actions[i],
            accent: accent,
            amountLabel: amountLabel,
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
    required this.amountLabel,
    this.onPressed,
  });

  final gigv1.WorkflowAction action;
  final Color accent;
  final String amountLabel;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final isPrimary =
        action.style == gigv1.WorkflowActionStyle.WORKFLOW_ACTION_STYLE_PRIMARY;
    final isDestructive =
        action.style ==
        gigv1.WorkflowActionStyle.WORKFLOW_ACTION_STYLE_DESTRUCTIVE;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final neutralSurface = isDark ? const Color(0xFF2A2D33) : Colors.white;
    final neutralText = isDark
        ? const Color(0xFFF3F4F6)
        : const Color(0xFF1C2738);
    final destructiveBg = isDark
        ? const Color(0xFF3A1F1C)
        : const Color(0xFFFFE7E4);
    final destructiveText = isDark
        ? const Color(0xFFFFB4AC)
        : const Color(0xFFB42318);

    final background = isDestructive
        ? destructiveBg
        : (isPrimary ? accent : neutralSurface);
    final foreground = isDestructive
        ? destructiveText
        : (isPrimary ? Colors.white : neutralText);
    final border = isDestructive
        ? destructiveText.withValues(alpha: 0.4)
        : (isPrimary ? accent : accent.withValues(alpha: 0.22));

    return SizedBox(
      width: double.infinity,
      child: VihiPressable(
        decoration: BoxDecoration(
          color: onPressed == null
              ? background.withValues(alpha: 0.55)
              : background,
          borderRadius: BorderRadius.circular(WorkflowRadii.pill),
          border: Border.all(
            color: onPressed == null ? border.withValues(alpha: 0.55) : border,
          ),
        ),
        borderRadius: BorderRadius.circular(WorkflowRadii.pill),
        onTap: onPressed,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Center(
          child: Text(
            workflowActionLabel(
              AppLocalizations.of(context)!,
              action,
              amountLabel: amountLabel,
            ),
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
