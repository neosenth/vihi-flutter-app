import 'package:flutter/material.dart';
import 'package:vihi_api/gig/v1/gig.pb.dart' as gigv1;

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';

class GigRibbon extends StatefulWidget {
  const GigRibbon({
    super.key,
    required this.items,
    this.currentIndex = 0,
    this.onIndexChanged,
    required this.onViewDetails,
  });

  final List<gigv1.WorkflowRibbonItem> items;
  final int currentIndex;
  final ValueChanged<int>? onIndexChanged;
  final ValueChanged<gigv1.WorkflowRibbonItem> onViewDetails;

  @override
  State<GigRibbon> createState() => _GigRibbonState();
}

class _GigRibbonState extends State<GigRibbon> {
  late PageController _pageController;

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
    final page = _pageController.hasClients
        ? _pageController.page?.round()
        : null;
    if (page != nextIndex) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || !_pageController.hasClients) return;
        _pageController.jumpToPage(nextIndex);
      });
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Color _backgroundFor(gigv1.WorkflowRibbonItem item) {
    switch (item.workflowState) {
      case gigv1.GigWorkflowState.GIG_WORKFLOW_STATE_IN_PROGRESS:
        return const Color(0xFF0B8F55);
      case gigv1.GigWorkflowState.GIG_WORKFLOW_STATE_COMPLETION_REQUESTED:
      case gigv1.GigWorkflowState.GIG_WORKFLOW_STATE_HAPPY_CODE_ISSUED:
        return const Color(0xFFE65100);
      case gigv1.GigWorkflowState.GIG_WORKFLOW_STATE_COMPLETED:
        return AppColors.success;
      case gigv1.GigWorkflowState.GIG_WORKFLOW_STATE_CANCELLED_BY_POSTER:
      case gigv1.GigWorkflowState.GIG_WORKFLOW_STATE_CANCELLED_BY_WORKER:
      case gigv1.GigWorkflowState.GIG_WORKFLOW_STATE_SUPERSEDED:
        return const Color(0xFF6B7280);
      default:
        return item.requiresAttention
            ? AppColors.primary
            : const Color(0xFF1F6FEB);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.items.isEmpty) return const SizedBox.shrink();

    final item = widget.items[_effectiveIndex];
    final background = _backgroundFor(item);
    final textScale = MediaQuery.textScalerOf(context).scale(1.0);
    final pageHeight = textScale > 1.15 ? 118.0 : 102.0;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      color: background,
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
            height: pageHeight,
            child: PageView.builder(
              controller: _pageController,
              itemCount: widget.items.length,
              onPageChanged: widget.onIndexChanged,
              itemBuilder: (context, index) {
                final ribbonItem = widget.items[index];
                return _RibbonPage(
                  item: ribbonItem,
                  onTap: () => widget.onViewDetails(ribbonItem),
                );
              },
            ),
          ),
          if (widget.items.length > 1) ...[
            const SizedBox(height: AppSpacing.xs),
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
                      alpha: isActive ? 0.95 : 0.4,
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
  const _RibbonPage({required this.item, required this.onTap});

  final gigv1.WorkflowRibbonItem item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final showHint = constraints.maxHeight >= 96;
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          Colors.white.withValues(alpha: 0.34),
                          Colors.white.withValues(alpha: 0.14),
                        ],
                      ),
                    ),
                    alignment: Alignment.center,
                    child: const Icon(
                      Icons.work_outline,
                      color: Colors.white,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          item.stateLabel.isNotEmpty
                              ? item.stateLabel
                              : item.title,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 3),
                        Text(
                          item.title.isNotEmpty
                              ? item.title
                              : (item.truncatedDescription.isNotEmpty
                                    ? item.truncatedDescription
                                    : item.description),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            height: 1.25,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        if (showHint) ...[
                          const SizedBox(height: 6),
                          Text(
                            'Tap for gig details and actions',
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.92),
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ],
                    ),
                  ),
                  if (item.price.toInt() > 0)
                    Padding(
                      padding: const EdgeInsets.only(left: AppSpacing.sm),
                      child: Text(
                        _formatPrice(item.price.toInt(), item.currency),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

String _formatPrice(int amount, String currency) {
  final normalized = currency.trim().toUpperCase();
  final prefix = switch (normalized) {
    'USD' => '\$',
    'EUR' => 'EUR ',
    _ => '₹',
  };
  return '$prefix$amount';
}
