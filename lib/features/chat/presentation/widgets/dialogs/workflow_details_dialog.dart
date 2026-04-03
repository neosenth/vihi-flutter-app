import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:vihi_api/gig/v1/gig.pb.dart' as gigv1;

import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/constants/app_spacing.dart';
import '../../../../../core/router/app_routes.dart';
import '../../../../../core/util/safe_url.dart';
import '../../../../../shared/widgets/vihi_image.dart';
import '../../../../../shared/widgets/vihi_pressable.dart';
import '../../../../feed/domain/feed_content.dart';
import '../../../../feed/presentation/providers/feed_providers.dart';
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
                if (item.mediaUrl.isNotEmpty || item.contentId.isNotEmpty) ...[
                  _WorkflowMediaThumbnail(
                    contentId: item.contentId,
                    mediaUrl: item.mediaUrl,
                    conversationId: item.conversationId,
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

    return VihiPressable(
      decoration: BoxDecoration(
        color: disabled ? background.withValues(alpha: 0.5) : background,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: disabled ? border.withValues(alpha: 0.5) : border,
        ),
      ),
      borderRadius: BorderRadius.circular(999),
      onTap: onPressed,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Text(
        action.label,
        style: TextStyle(
          color: disabled ? foreground.withValues(alpha: 0.55) : foreground,
          fontWeight: FontWeight.w700,
          fontSize: 13,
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
      borderRadius: BorderRadius.circular(12),
      child: SizedBox(
        width: 80,
        height: 104,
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
