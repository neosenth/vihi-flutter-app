import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vihi_api/gig/v1/gig.pb.dart' as gigv1;

import '../../../../app.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../shared/widgets/vihi_image.dart';
import '../../../../shared/widgets/vihi_pressable.dart';
import '../../../gig/domain/gig_urgency.dart';
import 'workflow_surface_presentation.dart';
import 'workflow_thumbnail_resolver.dart';

class GigRibbon extends StatefulWidget {
  const GigRibbon({
    super.key,
    required this.items,
    this.currentIndex = 0,
    this.peerFirstName = 'They',
    this.onIndexChanged,
    required this.onViewDetails,
    required this.onActionPressed,
  });

  final List<gigv1.WorkflowRibbonItem> items;
  final int currentIndex;
  final String peerFirstName;
  final ValueChanged<int>? onIndexChanged;
  final ValueChanged<gigv1.WorkflowRibbonItem> onViewDetails;
  final void Function(
    gigv1.WorkflowRibbonItem item,
    gigv1.WorkflowAction action,
  )
  onActionPressed;

  @override
  State<GigRibbon> createState() => _GigRibbonState();
}

class _GigRibbonState extends State<GigRibbon> {
  late PageController _pageController;
  int? _pendingPageSyncIndex;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: _effectiveIndex);
  }

  int get _effectiveIndex {
    if (widget.items.isEmpty) return 0;
    return widget.currentIndex.clamp(0, widget.items.length - 1).toInt();
  }

  @override
  void didUpdateWidget(covariant GigRibbon oldWidget) {
    super.didUpdateWidget(oldWidget);
    final nextIndex = _effectiveIndex;
    final previousIndex = oldWidget.items.isEmpty
        ? 0
        : oldWidget.currentIndex.clamp(0, oldWidget.items.length - 1).toInt();
    if (previousIndex != nextIndex) {
      _syncPageController(nextIndex);
    }
  }

  @override
  void dispose() {
    _pendingPageSyncIndex = null;
    _pageController.dispose();
    super.dispose();
  }

  void _syncPageController(int targetIndex) {
    if (!mounted) return;
    if (_pageController.hasClients) {
      final currentPage = _pageController.page?.round();
      if (currentPage != targetIndex) {
        _pageController.jumpToPage(targetIndex);
      }
      _pendingPageSyncIndex = null;
      return;
    }

    if (_pendingPageSyncIndex == targetIndex) return;
    _pendingPageSyncIndex = targetIndex;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _pendingPageSyncIndex != targetIndex) return;
      _pendingPageSyncIndex = null;
      if (!_pageController.hasClients) return;
      final currentPage = _pageController.page?.round();
      if (currentPage != targetIndex) {
        _pageController.jumpToPage(targetIndex);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    if (widget.items.isEmpty) return const SizedBox.shrink();

    final activeItem = widget.items[_effectiveIndex];
    final palette = workflowPalette(activeItem.workflowState);
    final activeHasActions =
        activeItem.hasPrimaryAction() || activeItem.secondaryActions.isNotEmpty;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      color: palette.ribbonBackground,
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.sm,
        AppSpacing.md,
        AppSpacing.sm,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            height: activeHasActions ? 104 : 60,
            child: PageView.builder(
              controller: _pageController,
              itemCount: widget.items.length,
              onPageChanged: widget.onIndexChanged,
              itemBuilder: (context, index) {
                final ribbonItem = widget.items[index];
                return _RibbonPage(
                  item: ribbonItem,
                  peerFirstName: widget.peerFirstName,
                  onTap: () => widget.onViewDetails(ribbonItem),
                  onActionPressed: (action) =>
                      widget.onActionPressed(ribbonItem, action),
                );
              },
            ),
          ),
          if (widget.items.length > 1) ...[
            const SizedBox(height: 6),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(widget.items.length, (index) {
                final isActive = index == _effectiveIndex;
                return AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  width: isActive ? 18 : 6,
                  height: 6,
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(
                      alpha: isActive ? 0.95 : 0.38,
                    ),
                    borderRadius: BorderRadius.circular(999),
                  ),
                );
              }),
            ),
          ],
        ],
      ),
    );
  }
}

class _RibbonPage extends StatelessWidget {
  const _RibbonPage({
    required this.item,
    required this.peerFirstName,
    required this.onTap,
    required this.onActionPressed,
  });

  final gigv1.WorkflowRibbonItem item;
  final String peerFirstName;
  final VoidCallback onTap;
  final void Function(gigv1.WorkflowAction action) onActionPressed;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final palette = workflowPalette(item.workflowState);
    final hasReviewAction =
        (item.hasPrimaryAction() &&
            item.primaryAction.actionType ==
                gigv1
                    .GigWorkflowActionType
                    .GIG_WORKFLOW_ACTION_TYPE_RATE_AND_REVIEW) ||
        item.secondaryActions.any(
          (action) =>
              action.actionType ==
              gigv1
                  .GigWorkflowActionType
                  .GIG_WORKFLOW_ACTION_TYPE_RATE_AND_REVIEW,
        );
    final headline = workflowHeadline(l10n, item.workflowState);
    final priceLabel = item.price.toInt() > 0
        ? workflowPriceLabel(item.price.toInt(), item.currency)
        : '';
    final subtitle = workflowRibbonSubtitle(
      l10n: l10n,
      state: item.workflowState,
      viewerRole: item.viewerRole,
      peerFirstName: peerFirstName,
      hasReviewAction: hasReviewAction,
      priceLabel: priceLabel,
      notPaidReported: item.notPaidReportedAt.toInt() > 0,
    );

    final actions = <gigv1.WorkflowAction>[
      if (item.hasPrimaryAction()) item.primaryAction,
      ...item.secondaryActions,
    ];

    // The whole ribbon opens the details popup on tap; the action buttons below
    // sit in their own pressables and absorb their own taps.
    return VihiPressable(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _RibbonThumb(item: item, accent: palette.accent),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      headline,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        height: 1.05,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        height: 1.15,
                      ),
                    ),
                  ],
                ),
              ),
              if (workflowEscrowChip(l10n, item.paymentStatus) != null) ...[
                const SizedBox(width: 8),
                WorkflowEscrowChip(
                  status: item.paymentStatus,
                  onColoredSurface: true,
                ),
              ] else if (gigUrgencyHasPriorityBadge(item.urgency)) ...[
                const SizedBox(width: 10),
                _RibbonUrgencyBadge(urgency: item.urgency),
              ],
            ],
          ),
          if (actions.isNotEmpty) ...[
            const SizedBox(height: 10),
            Row(
              children: [
                for (var i = 0; i < actions.length; i++) ...[
                  if (i > 0) const SizedBox(width: 8),
                  Expanded(
                    child: _RibbonActionButton(
                      action: actions[i],
                      accent: palette.accent,
                      amountLabel: _ribbonAmountLabel(item, actions[i]),
                      onTap: () => onActionPressed(actions[i]),
                    ),
                  ),
                ],
              ],
            ),
          ],
        ],
      ),
    );
  }
}

/// Amount shown on a ribbon action button: the proposed price for an
/// accept-price action, otherwise the current/agreed price.
String _ribbonAmountLabel(
  gigv1.WorkflowRibbonItem item,
  gigv1.WorkflowAction action,
) {
  final useProposed =
      action.actionType ==
          gigv1.GigWorkflowActionType.GIG_WORKFLOW_ACTION_TYPE_ACCEPT_PRICE &&
      item.proposedPrice.toInt() > 0;
  final amount = useProposed ? item.proposedPrice.toInt() : item.price.toInt();
  return amount > 0 ? workflowPriceLabel(amount, item.currency) : '';
}

class _RibbonUrgencyBadge extends StatelessWidget {
  const _RibbonUrgencyBadge({required this.urgency});

  final gigv1.GigUrgency urgency;

  @override
  Widget build(BuildContext context) {
    final label = urgency == gigv1.GigUrgency.GIG_URGENCY_HIGH_PRIORITY
        ? context.l10n.highPriority
        : context.l10n.gigDetailsUrgent;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: Colors.white.withValues(alpha: 0.55)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.bolt_rounded, size: 12, color: Colors.white),
          const SizedBox(width: 2),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 10,
              fontWeight: FontWeight.w800,
              height: 1.1,
            ),
          ),
        ],
      ),
    );
  }
}

class _RibbonActionButton extends StatelessWidget {
  const _RibbonActionButton({
    required this.action,
    required this.accent,
    required this.amountLabel,
    required this.onTap,
  });

  final gigv1.WorkflowAction action;
  final Color accent;
  final String amountLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isPrimary =
        action.style == gigv1.WorkflowActionStyle.WORKFLOW_ACTION_STYLE_PRIMARY;
    final isDestructive =
        action.style ==
        gigv1.WorkflowActionStyle.WORKFLOW_ACTION_STYLE_DESTRUCTIVE;

    final Color background;
    final Color foreground;
    final Color border;
    if (isPrimary) {
      background = Colors.white;
      foreground = accent;
      border = Colors.white;
    } else if (isDestructive) {
      background = Colors.white;
      foreground = const Color(0xFFB42318);
      border = Colors.white;
    } else {
      background = Colors.white.withValues(alpha: 0.16);
      foreground = Colors.white;
      border = Colors.white.withValues(alpha: 0.6);
    }

    return VihiPressable(
      onTap: onTap,
      borderRadius: BorderRadius.circular(999),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: border),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      child: Center(
        child: Text(
          workflowActionLabel(context.l10n, action, amountLabel: amountLabel),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: foreground,
            fontWeight: FontWeight.w800,
            fontSize: 13,
            height: 1,
          ),
        ),
      ),
    );
  }
}

class _RibbonThumb extends ConsumerWidget {
  const _RibbonThumb({required this.item, required this.accent});

  final gigv1.WorkflowRibbonItem item;
  final Color accent;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final displayUrl = resolveWorkflowThumbnailUrl(
      ref,
      contentId: item.contentId,
      mediaUrl: item.mediaUrl,
    );

    final child = displayUrl != null
        ? VihiImage(
            url: displayUrl,
            fit: BoxFit.cover,
            placeholder: (context, url) =>
                _RibbonThumbFallback(accent: accent, state: item.workflowState),
            errorWidget: (context, url, error) =>
                _RibbonThumbFallback(accent: accent, state: item.workflowState),
          )
        : _RibbonThumbFallback(accent: accent, state: item.workflowState);

    return ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: SizedBox(width: 44, height: 44, child: child),
    );
  }
}

class _RibbonThumbFallback extends StatelessWidget {
  const _RibbonThumbFallback({required this.accent, required this.state});

  final Color accent;
  final gigv1.GigWorkflowState state;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.18),
        border: Border.all(color: Colors.white.withValues(alpha: 0.26)),
      ),
      child: Center(
        child: Icon(
          workflowIllustrationIcon(state),
          color: Colors.white,
          size: 22,
        ),
      ),
    );
  }
}
