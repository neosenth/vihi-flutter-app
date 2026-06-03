import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vihi_api/gig/v1/gig.pb.dart' as gigv1;

import '../../../../app.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/util/safe_url.dart';
import '../../../../shared/widgets/vihi_image.dart';
import '../../../../shared/widgets/vihi_pressable.dart';
import '../../../feed/domain/feed_content.dart';
import '../../../feed/presentation/providers/feed_providers.dart';
import '../../../gig/domain/gig_urgency.dart';
import 'workflow_surface_presentation.dart';

class GigRibbon extends StatefulWidget {
  const GigRibbon({
    super.key,
    required this.items,
    this.currentIndex = 0,
    this.peerFirstName = 'They',
    this.onIndexChanged,
    required this.onViewDetails,
  });

  final List<gigv1.WorkflowRibbonItem> items;
  final int currentIndex;
  final String peerFirstName;
  final ValueChanged<int>? onIndexChanged;
  final ValueChanged<gigv1.WorkflowRibbonItem> onViewDetails;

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

    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      color: palette.ribbonBackground,
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.xs,
        AppSpacing.md,
        AppSpacing.sm,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            height: 62,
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
  });

  final gigv1.WorkflowRibbonItem item;
  final String peerFirstName;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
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
    final headline = workflowHeadline(item.workflowState);
    final subtitle = workflowRibbonSubtitle(
      state: item.workflowState,
      viewerRole: item.viewerRole,
      peerFirstName: peerFirstName,
      hasReviewAction: hasReviewAction,
      fallbackBody: item.description.isNotEmpty
          ? item.description
          : item.truncatedDescription,
    );

    return VihiPressable(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Row(
        children: [
          _RibbonThumb(item: item, accent: palette.accent),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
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
                if (gigUrgencyHasPriorityBadge(item.urgency)) ...[
                  const SizedBox(height: 4),
                  Text(
                    item.urgency == gigv1.GigUrgency.GIG_URGENCY_HIGH_PRIORITY
                        ? 'High Priority'
                        : 'Urgent',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      height: 1.1,
                    ),
                  ),
                ],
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
          const SizedBox(width: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              context.l10n.view,
              style: TextStyle(
                color: palette.accent,
                fontSize: 15,
                fontWeight: FontWeight.w700,
                height: 1,
              ),
            ),
          ),
        ],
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
    final normalizedContentId = item.contentId.trim();
    final previewAsync = normalizedContentId.isNotEmpty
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
    final fallbackUrl = item.mediaUrl.trim().isEmpty
        ? null
        : SafeUrl.sanitizeNetworkUrl(item.mediaUrl.trim());
    final displayUrl = previewThumbnail ?? fallbackUrl;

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
