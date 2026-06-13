import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:vihi_api/gig/v1/gig.pb.dart' as gigv1;

import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/router/app_routes.dart';
import '../../../../../l10n/app_localizations.dart';
import '../../../../../shared/widgets/vihi_image.dart';
import '../../../../../shared/widgets/vihi_pressable.dart';
import '../../../../gig/domain/gig_urgency.dart';
import '../../../../gig/presentation/widgets/gig_urgency_badge.dart';
import '../../providers/chat_gig_ribbon_provider.dart';
import '../workflow_surface_presentation.dart';
import '../workflow_thumbnail_resolver.dart';

class WorkflowDetailsDialog extends ConsumerWidget {
  const WorkflowDetailsDialog({
    super.key,
    required this.sessionKey,
    required this.workflowInstanceId,
    required this.fallbackItem,
    required this.peerFirstName,
    required this.onActionPressed,
    this.onOpenGig,
  });

  final String sessionKey;
  final String workflowInstanceId;
  final gigv1.WorkflowRibbonItem fallbackItem;
  final String peerFirstName;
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
    final hasReviewAction = actions.any(
      (action) =>
          action.actionType ==
          gigv1.GigWorkflowActionType.GIG_WORKFLOW_ACTION_TYPE_RATE_AND_REVIEW,
    );
    final l10n = AppLocalizations.of(context)!;
    final palette = workflowPalette(
      item.workflowState,
      brightness: Theme.of(context).brightness,
    );
    final gigTitle = item.title.trim().isEmpty
        ? l10n.gigDetailTitle
        : item.title.trim();
    final headline = workflowHeadline(l10n, item.workflowState);
    final rawPriceLabel = item.price.toInt() > 0
        ? workflowPriceLabel(item.price.toInt(), item.currency)
        : '';
    final body = workflowBody(
      l10n: l10n,
      state: item.workflowState,
      viewerRole: item.viewerRole,
      peerFirstName: peerFirstName,
      hasReviewAction: hasReviewAction,
      priceLabel: rawPriceLabel,
      notPaidReported: item.notPaidReportedAt.toInt() > 0,
    );
    final locationName = item.locationName.trim();
    final scheduledLabel = _formatScheduledTime(item.scheduledTime.toInt());

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 430),
        child: Container(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
          decoration: BoxDecoration(
            color: palette.surface,
            borderRadius: BorderRadius.circular(WorkflowRadii.dialog),
            border: Border.all(
              color: palette.cardBorder.withValues(alpha: 0.9),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.10),
                blurRadius: 30,
                offset: const Offset(0, 16),
              ),
            ],
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Align(
                  alignment: Alignment.topRight,
                  child: IconButton(
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                    onPressed: () => Navigator.of(context).pop(),
                    icon: Icon(
                      Icons.close_rounded,
                      color: palette.headline,
                      size: 28,
                    ),
                  ),
                ),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: _DialogTitleBlock(
                        title: gigTitle,
                        accent: palette.accent,
                        onTap: onOpenGig == null
                            ? null
                            : () {
                                Navigator.of(context).pop();
                                onOpenGig?.call(item);
                              },
                      ),
                    ),
                    if (gigUrgencyHasPriorityBadge(item.urgency)) ...[
                      const SizedBox(width: 12),
                      GigUrgencyBadge(
                        urgency: item.urgency,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        fontSize: 11,
                        iconSize: 12,
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 18),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _WorkflowMediaThumbnail(
                      contentId: item.contentId,
                      mediaUrl: item.mediaUrl,
                      conversationId: item.conversationId,
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _DialogStatusRow(
                            icon: workflowIllustrationIcon(item.workflowState),
                            label: headline,
                            accent: palette.iconTint,
                            labelColor: palette.headline,
                          ),
                          if (body.trim().isNotEmpty) ...[
                            const SizedBox(height: 10),
                            Text(
                              body.trim(),
                              style: TextStyle(
                                fontSize: 14,
                                color: palette.body,
                                height: 1.5,
                                fontWeight: FontWeight.w500,
                              ),
                              maxLines: 4,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
                if (locationName.isNotEmpty || scheduledLabel != null) ...[
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      if (locationName.isNotEmpty)
                        _DialogInfoChip(
                          icon: Icons.location_on_outlined,
                          label: locationName,
                          palette: palette,
                        ),
                      if (scheduledLabel != null)
                        _DialogInfoChip(
                          icon: Icons.schedule_outlined,
                          label: scheduledLabel,
                          palette: palette,
                        ),
                    ],
                  ),
                ],
                if (item.price.toInt() > 0) ...[
                  const SizedBox(height: 14),
                  _DialogPricePill(
                    label: workflowStagePriceLabel(
                      l10n: l10n,
                      state: item.workflowState,
                      viewerRole: item.viewerRole,
                      amount: item.price.toInt(),
                      currency: item.currency,
                    ),
                  ),
                ],
                if (item.completionCode.trim().isNotEmpty) ...[
                  const SizedBox(height: 14),
                  _DialogCompletionCodeBlock(
                    code: item.completionCode.trim(),
                    peerFirstName: peerFirstName,
                    palette: palette,
                  ),
                ],
                if (item.proposedPrice.toInt() > 0) ...[
                  const SizedBox(height: 14),
                  _DialogProposedPriceBlock(
                    priceLabel: workflowPriceLabel(
                      item.proposedPrice.toInt(),
                      item.currency,
                    ),
                    proposedByViewer: item.proposedByRole == item.viewerRole,
                    peerFirstName: peerFirstName,
                    palette: palette,
                  ),
                ],
                if (actions.isNotEmpty) ...[
                  const SizedBox(height: 22),
                  _DialogActionLayout(
                    actions: actions,
                    accent: palette.accent,
                    actionsLocked: actionsLocked,
                    amountLabel: rawPriceLabel,
                    onPressed: (action) {
                      Navigator.of(context).pop();
                      onActionPressed(item, action);
                    },
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DialogTitleBlock extends StatelessWidget {
  const _DialogTitleBlock({
    required this.title,
    required this.accent,
    this.onTap,
  });

  final String title;
  final Color accent;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final text = Text(
      title,
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.w800,
        color: accent,
        height: 1.2,
      ),
    );

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: text),
          if (onTap != null) ...[
            const SizedBox(width: 8),
            Icon(Icons.open_in_new_rounded, color: accent, size: 18),
          ],
        ],
      ),
    );
  }
}

class _DialogStatusRow extends StatelessWidget {
  const _DialogStatusRow({
    required this.icon,
    required this.label,
    required this.accent,
    required this.labelColor,
  });

  final IconData icon;
  final String label;
  final Color accent;
  final Color labelColor;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Container(
          width: 28,
          height: 28,
          decoration: BoxDecoration(
            color: accent.withValues(alpha: 0.12),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, size: 16, color: accent),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: labelColor,
              height: 1.15,
            ),
          ),
        ),
      ],
    );
  }
}

class _DialogInfoChip extends StatelessWidget {
  const _DialogInfoChip({
    required this.icon,
    required this.label,
    required this.palette,
  });

  final IconData icon;
  final String label;
  final WorkflowStagePalette palette;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
      decoration: BoxDecoration(
        color: palette.cardBackground,
        borderRadius: BorderRadius.circular(WorkflowRadii.pill),
        border: Border.all(color: palette.cardBorder),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: palette.body),
          const SizedBox(width: 6),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 170),
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 13,
                color: palette.body,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DialogPricePill extends StatelessWidget {
  const _DialogPricePill({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.success.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(WorkflowRadii.pill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.account_balance_wallet_outlined,
            color: AppColors.success,
            size: 18,
          ),
          const SizedBox(width: 8),
          Text(
            label,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: AppColors.success,
            ),
          ),
        ],
      ),
    );
  }
}

class _DialogCompletionCodeBlock extends StatelessWidget {
  const _DialogCompletionCodeBlock({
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
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: palette.noticeBackground,
        borderRadius: BorderRadius.circular(WorkflowRadii.notice),
        border: Border.all(color: palette.noticeBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.lock_outline_rounded,
                size: 18,
                color: palette.noticeForeground,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  l10n.workflowCompletionCodeLabel(code),
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: palette.noticeForeground,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            l10n.workflowCompletionCodeHint(peerFirstName),
            style: TextStyle(
              fontSize: 12,
              color: palette.noticeForeground,
              height: 1.35,
            ),
          ),
        ],
      ),
    );
  }
}

class _DialogProposedPriceBlock extends StatelessWidget {
  const _DialogProposedPriceBlock({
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
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: palette.noticeBackground,
        borderRadius: BorderRadius.circular(WorkflowRadii.notice),
        border: Border.all(color: palette.noticeBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.workflowProposedPriceLabel(priceLabel),
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: palette.noticeForeground,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            proposedByViewer
                ? l10n.workflowProposedPricePendingYou(peerFirstName)
                : l10n.workflowProposedPricePendingPeer(peerFirstName),
            style: TextStyle(
              fontSize: 12,
              color: palette.noticeForeground,
              height: 1.35,
            ),
          ),
        ],
      ),
    );
  }
}

class _DialogActionLayout extends StatelessWidget {
  const _DialogActionLayout({
    required this.actions,
    required this.accent,
    required this.actionsLocked,
    required this.amountLabel,
    required this.onPressed,
  });

  final List<gigv1.WorkflowAction> actions;
  final Color accent;
  final bool actionsLocked;
  final String amountLabel;
  final void Function(gigv1.WorkflowAction action) onPressed;

  @override
  Widget build(BuildContext context) {
    if (actions.length == 1) {
      return _DialogActionButton(
        action: actions.first,
        accent: accent,
        amountLabel: amountLabel,
        onPressed: actionsLocked ? null : () => onPressed(actions.first),
      );
    }

    if (actions.length == 2) {
      return Row(
        children: [
          for (var i = 0; i < actions.length; i++) ...[
            if (i > 0) const SizedBox(width: 10),
            Expanded(
              child: _DialogActionButton(
                action: actions[i],
                accent: accent,
                amountLabel: amountLabel,
                onPressed: actionsLocked ? null : () => onPressed(actions[i]),
              ),
            ),
          ],
        ],
      );
    }

    return Column(
      children: [
        for (var i = 0; i < actions.length; i++) ...[
          if (i > 0) const SizedBox(height: 10),
          _DialogActionButton(
            action: actions[i],
            accent: accent,
            amountLabel: amountLabel,
            onPressed: actionsLocked ? null : () => onPressed(actions[i]),
          ),
        ],
      ],
    );
  }
}

class _DialogActionButton extends StatelessWidget {
  const _DialogActionButton({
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
    final neutralText = isDark ? const Color(0xFFF3F4F6) : const Color(0xFF1C2738);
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
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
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
              fontSize: 15,
              height: 1.1,
            ),
          ),
        ),
      ),
    );
  }
}

class _WorkflowMediaThumbnail extends ConsumerWidget {
  const _WorkflowMediaThumbnail({
    required this.contentId,
    required this.mediaUrl,
    required this.conversationId,
  });

  final String contentId;
  final String mediaUrl;
  final String conversationId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hasVideo = contentId.trim().isNotEmpty;
    final displayUrl = resolveWorkflowThumbnailUrl(
      ref,
      contentId: contentId,
      mediaUrl: mediaUrl,
    );

    final child = ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: SizedBox(
        width: 96,
        height: 118,
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (displayUrl != null)
              VihiImage(
                url: displayUrl,
                fit: BoxFit.cover,
                errorWidget: (context, url, error) => _placeholder(),
              )
            else
              _placeholder(),
            if (hasVideo)
              Center(
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.45),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.play_arrow_rounded,
                    color: Colors.white,
                    size: 22,
                  ),
                ),
              ),
          ],
        ),
      ),
    );

    if (!hasVideo) return child;

    return GestureDetector(
      onTap: () {
        final router = GoRouter.of(context);
        Navigator.of(context).pop();
        router.push(
          AppRoutes.chatSharedVideoFeedWith(
            contentId.trim(),
            conversationId: conversationId.trim().isEmpty
                ? null
                : conversationId.trim(),
          ),
        );
      },
      child: child,
    );
  }

  Widget _placeholder() {
    return Container(
      color: const Color(0xFFF3F4F6),
      child: Icon(
        contentId.trim().isNotEmpty ? Icons.play_circle_outline : Icons.image,
        color: AppColors.textSecondary,
        size: 28,
      ),
    );
  }
}

String? _formatScheduledTime(int scheduledTime) {
  if (scheduledTime <= 0) {
    return null;
  }
  final scheduledAt = DateTime.fromMillisecondsSinceEpoch(scheduledTime);
  final now = DateTime.now();
  final isToday =
      scheduledAt.year == now.year &&
      scheduledAt.month == now.month &&
      scheduledAt.day == now.day;
  if (isToday) {
    return DateFormat("'Today,' h:mm a").format(scheduledAt);
  }
  return DateFormat('MMM d, h:mm a').format(scheduledAt);
}
