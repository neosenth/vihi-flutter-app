import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:vihi_api/gig/v1/gig.pb.dart' as gigv1;

import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/router/app_routes.dart';
import '../../../../../core/util/safe_url.dart';
import '../../../../../shared/widgets/vihi_image.dart';
import '../../../../../shared/widgets/vihi_pressable.dart';
import '../../../../feed/domain/feed_content.dart';
import '../../../../feed/presentation/providers/feed_providers.dart';
import '../../../../gig/domain/gig_urgency.dart';
import '../../../../gig/presentation/widgets/gig_urgency_badge.dart';
import '../../providers/chat_gig_ribbon_provider.dart';
import '../workflow_surface_presentation.dart';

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
    final palette = workflowPalette(item.workflowState);
    final gigTitle = item.title.trim().isEmpty ? 'Gig' : item.title.trim();
    final headline = workflowHeadline(item.workflowState);
    final body = workflowBody(
      state: item.workflowState,
      viewerRole: item.viewerRole,
      peerFirstName: peerFirstName,
      hasReviewAction: hasReviewAction,
      fallbackBody: item.description,
    );

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 430),
        child: Container(
          padding: const EdgeInsets.fromLTRB(18, 18, 18, 16),
          decoration: BoxDecoration(
            color: palette.cardBackground,
            borderRadius: BorderRadius.circular(30),
            border: Border.all(color: palette.cardBorder),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.10),
                blurRadius: 26,
                offset: const Offset(0, 14),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: onOpenGig == null
                          ? const SizedBox.shrink()
                          : TextButton(
                              onPressed: () {
                                Navigator.of(context).pop();
                                onOpenGig?.call(item);
                              },
                              child: Text(
                                'Open gig',
                                style: TextStyle(
                                  color: palette.accent,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
              _DialogTitleRow(title: gigTitle, accent: palette.accent),
              if (gigUrgencyHasPriorityBadge(item.urgency)) ...[
                const SizedBox(height: 12),
                GigUrgencyBadge(
                  urgency: item.urgency,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 7,
                  ),
                  fontSize: 12,
                  iconSize: 14,
                ),
              ],
              const SizedBox(height: 18),
              _DialogStageIllustration(
                icon: workflowIllustrationIcon(item.workflowState),
                tint: palette.iconTint,
              ),
              const SizedBox(height: 18),
              Text(
                headline,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF152033),
                  height: 1.1,
                ),
              ),
              if (item.price.toInt() > 0) ...[
                const SizedBox(height: 16),
                _DialogPricePill(
                  label: workflowPriceLabel(item.price.toInt(), item.currency),
                ),
              ],
              if (body.trim().isNotEmpty) ...[
                const SizedBox(height: 18),
                Text(
                  body.trim(),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 14,
                    color: Color(0xFF4B5563),
                    height: 1.45,
                  ),
                ),
              ],
              if (item.mediaUrl.isNotEmpty || item.contentId.isNotEmpty) ...[
                const SizedBox(height: 18),
                _WorkflowMediaThumbnail(
                  contentId: item.contentId,
                  mediaUrl: item.mediaUrl,
                  conversationId: item.conversationId,
                ),
              ],
              if (actions.isNotEmpty) ...[
                const SizedBox(height: 22),
                _DialogActionLayout(
                  actions: actions,
                  accent: palette.accent,
                  actionsLocked: actionsLocked,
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
    );
  }
}

class _DialogTitleRow extends StatelessWidget {
  const _DialogTitleRow({required this.title, required this.accent});

  final String title;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          width: 30,
          height: 30,
          decoration: BoxDecoration(color: accent, shape: BoxShape.circle),
          child: const Icon(
            Icons.work_outline_rounded,
            color: Colors.white,
            size: 17,
          ),
        ),
        const SizedBox(width: 10),
        Flexible(
          child: Text(
            title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: Color(0xFF1C2738),
              decoration: TextDecoration.underline,
              decorationColor: Color(0xFF1C2738),
            ),
          ),
        ),
      ],
    );
  }
}

class _DialogStageIllustration extends StatelessWidget {
  const _DialogStageIllustration({required this.icon, required this.tint});

  final IconData icon;
  final Color tint;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 112,
      height: 112,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white.withValues(alpha: 0.94),
        boxShadow: [
          BoxShadow(
            color: tint.withValues(alpha: 0.12),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Icon(icon, size: 52, color: tint),
    );
  }
}

class _DialogPricePill extends StatelessWidget {
  const _DialogPricePill({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(999),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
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
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: AppColors.success,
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
    required this.onPressed,
  });

  final List<gigv1.WorkflowAction> actions;
  final Color accent;
  final bool actionsLocked;
  final void Function(gigv1.WorkflowAction action) onPressed;

  @override
  Widget build(BuildContext context) {
    if (actions.length == 1) {
      return _DialogActionButton(
        action: actions.first,
        accent: accent,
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
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        child: Center(
          child: Text(
            workflowActionLabel(action),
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
    final normalizedContentId = contentId.trim();
    final hasVideo = normalizedContentId.isNotEmpty;
    final AsyncValue<List<FeedContent>> previewAsync = hasVideo
        ? ref.watch(singleVideoForShareProvider(normalizedContentId))
        : const AsyncValue.data(<FeedContent>[]);
    final previewThumbnail = previewAsync.maybeWhen(
      data: (videos) {
        if (videos.isEmpty) return null;
        final thumbnailUrl = videos.first.thumbnailUrl;
        if (thumbnailUrl == null || thumbnailUrl.isEmpty) return null;
        return SafeUrl.sanitizeNetworkUrl(thumbnailUrl);
      },
      orElse: () => null,
    );
    final fallbackUrl = mediaUrl.trim().isEmpty ? null : mediaUrl.trim();
    final displayUrl = previewThumbnail ?? fallbackUrl;

    final child = ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: SizedBox(
        width: 132,
        height: 112,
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
            normalizedContentId,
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
