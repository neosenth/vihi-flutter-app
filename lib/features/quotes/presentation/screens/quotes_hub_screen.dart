import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:vihi_api/gig/v1/gig.pb.dart' as gigv1;

import '../../../../app.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/util/compact_time_formatter.dart';
import '../../../../core/util/currency_format.dart';
import '../../../../core/util/safe_url.dart';
import '../../../../shared/widgets/skeletons.dart';
import '../../../../shared/widgets/vihi_empty_state.dart';
import '../../../../shared/widgets/vihi_image.dart';
import '../../../../shared/widgets/vihi_tab_count_badge.dart';
import '../../../first_use_assistance/presentation/widgets/first_use_nudge.dart';
import '../../../gig/presentation/providers/gig_providers.dart';
import '../../../localized_content/domain/localized_text_for_mode.dart';
import '../../../localized_content/presentation/providers/localized_content_display_mode_provider.dart';
import '../../../localized_content/presentation/widgets/localized_translation_edge_tag.dart';
import '../../../profile/presentation/screens/quote_history_screen.dart';
import '../providers/quotes_hub_providers.dart';
import '../widgets/quote_filter_pill.dart';

enum _QuotesHubTab { received, placed }

class QuotesHubScreen extends ConsumerStatefulWidget {
  const QuotesHubScreen({super.key});

  @override
  ConsumerState<QuotesHubScreen> createState() => _QuotesHubScreenState();
}

class _QuotesHubScreenState extends ConsumerState<QuotesHubScreen> {
  _QuotesHubTab _selectedTab = _QuotesHubTab.received;
  bool _hasVisitedPlacedTab = false;

  @override
  Widget build(BuildContext context) {
    final receivedState = ref.watch(receivedQuoteGigsProvider);
    final placedBadgeCount = ref
        .watch(myQuotesCountProvider)
        .maybeWhen(data: (count) => count, orElse: () => 0);
    final showQuotaPill = _selectedTab == _QuotesHubTab.placed;
    final quotaLabel = showQuotaPill
        ? ref
              .watch(quoteQuotaProvider)
              .maybeWhen(
                data: (result) {
                  if (result != null && !result.isSuccess) {
                    return context.l10n.quotesQuotaUnavailable;
                  }
                  final quota = result?.data?.quota;
                  if (quota == null) return '--/-- Left';
                  return context.l10n.quotesLeft(
                    quota.remaining,
                    quota.dailyLimit,
                  );
                },
                loading: () => '.../... Left',
                orElse: () => '--/-- Left',
              )
        : null;

    return Scaffold(
      backgroundColor: AppColors.backgroundSecondary,
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(
            Iconsax.arrow_left_2_copy,
            color: Colors.black,
            size: 22,
          ),
          onPressed: () => context.pop(),
        ),
        centerTitle: true,
        title: Text(
          context.l10n.myQuotesTitle,
          style: context.appTypography.topBarTitle.copyWith(
            color: const Color(0xFF303030),
          ),
        ),
        actions: [
          if (showQuotaPill && quotaLabel != null)
            Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF3ED),
                    borderRadius: BorderRadius.circular(100),
                    border: Border.all(
                      color: AppColors.primary.withValues(alpha: 0.1),
                    ),
                  ),
                  child: Text(
                    quotaLabel,
                    style: const TextStyle(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w800,
                      fontSize: 12,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Container(
              color: Colors.white,
              padding: const EdgeInsets.only(top: 4),
              child: Row(
                children: [
                  Expanded(
                    child: _HubTopTab(
                      label: context.l10n.quotesReceived,
                      isSelected: _selectedTab == _QuotesHubTab.received,
                      badgeCount: receivedState.totalGigCount,
                      onTap: () {
                        if (_selectedTab == _QuotesHubTab.received) return;
                        setState(() => _selectedTab = _QuotesHubTab.received);
                      },
                    ),
                  ),
                  Expanded(
                    child: _HubTopTab(
                      label: context.l10n.quotesPlaced,
                      isSelected: _selectedTab == _QuotesHubTab.placed,
                      badgeCount: placedBadgeCount,
                      onTap: () {
                        if (_selectedTab == _QuotesHubTab.placed) return;
                        setState(() {
                          _selectedTab = _QuotesHubTab.placed;
                          _hasVisitedPlacedTab = true;
                        });
                      },
                    ),
                  ),
                ],
              ),
            ),
            const Divider(height: 1, color: Color(0xFFE5E7EB)),
            FirstUseNudge(
              surfaceId: 'quotes_hub_tracking',
              icon: Iconsax.briefcase_copy,
              title: context.l10n.firstUseQuotesNudgeTitle,
              body: context.l10n.firstUseQuotesNudgeBody,
              margin: const EdgeInsets.fromLTRB(
                AppSpacing.pagePaddingHorizontal,
                AppSpacing.md,
                AppSpacing.pagePaddingHorizontal,
                0,
              ),
            ),
            Expanded(
              child: IndexedStack(
                index: _selectedTab.index,
                children: [
                  const _QuotesReceivedTab(),
                  if (_hasVisitedPlacedTab)
                    const PlacedQuotesTabContent()
                  else
                    const SizedBox.shrink(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuotesReceivedTab extends ConsumerStatefulWidget {
  const _QuotesReceivedTab();

  @override
  ConsumerState<_QuotesReceivedTab> createState() => _QuotesReceivedTabState();
}

class _QuotesReceivedTabState extends ConsumerState<_QuotesReceivedTab> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController
      ..removeListener(_onScroll)
      ..dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final threshold = _scrollController.position.maxScrollExtent - 300;
    if (_scrollController.position.pixels >= threshold) {
      ref.read(receivedQuoteGigsProvider.notifier).loadMore();
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(receivedQuoteGigsProvider);
    final notifier = ref.read(receivedQuoteGigsProvider.notifier);
    final hasTranslatableContent = state.gigs.any(
      (gig) =>
          gig.hasGigTitleLocalized() &&
          localizedHasTranslatedText(gig.gigTitleLocalized),
    );

    return RefreshIndicator(
      color: AppColors.primary,
      onRefresh: notifier.refresh,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.only(
              left: AppSpacing.pagePaddingHorizontal,
              top: AppSpacing.md,
              bottom: AppSpacing.md,
            ),
            child: Row(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        QuoteFilterPill(
                          label: context.l10n.quoteHistoryAll,
                          isSelected:
                              state.selectedFilter ==
                              QuotesHubReceivedFilter.all,
                          onTap: () => notifier.switchFilter(
                            QuotesHubReceivedFilter.all,
                          ),
                        ),
                        const SizedBox(width: 8),
                        QuoteFilterPill(
                          label: context.l10n.quoteHistoryPending,
                          isSelected:
                              state.selectedFilter ==
                              QuotesHubReceivedFilter.pending,
                          onTap: () => notifier.switchFilter(
                            QuotesHubReceivedFilter.pending,
                          ),
                        ),
                        const SizedBox(width: 8),
                        QuoteFilterPill(
                          label: _receivedAcceptedFilterLabel(context),
                          isSelected:
                              state.selectedFilter ==
                              QuotesHubReceivedFilter.accepted,
                          onTap: () => notifier.switchFilter(
                            QuotesHubReceivedFilter.accepted,
                          ),
                        ),
                        const SizedBox(width: 8),
                        QuoteFilterPill(
                          label: context.l10n.quotesFilterRejected,
                          isSelected:
                              state.selectedFilter ==
                              QuotesHubReceivedFilter.rejected,
                          onTap: () => notifier.switchFilter(
                            QuotesHubReceivedFilter.rejected,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                if (hasTranslatableContent) ...[
                  const SizedBox(width: 8),
                  const LocalizedTranslationEdgeTag(visible: true),
                ] else
                  const SizedBox(width: AppSpacing.pagePaddingHorizontal),
              ],
            ),
          ),
          Expanded(
            child: _ReceivedQuotesBody(
              state: state,
              scrollController: _scrollController,
              onRetry: notifier.refresh,
            ),
          ),
        ],
      ),
    );
  }
}

class _ReceivedQuotesBody extends StatelessWidget {
  const _ReceivedQuotesBody({
    required this.state,
    required this.scrollController,
    required this.onRetry,
  });

  final ReceivedQuoteGigsState state;
  final ScrollController scrollController;
  final Future<void> Function() onRetry;

  @override
  Widget build(BuildContext context) {
    if (state.isLoading && state.gigs.isEmpty) {
      return const _ReceivedQuotesSkeleton();
    }

    if (state.error != null && state.gigs.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          SizedBox(
            height: MediaQuery.sizeOf(context).height * 0.45,
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      state.error!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Color(0xFF4F4F4F)),
                    ),
                    const SizedBox(height: 12),
                    TextButton(
                      onPressed: onRetry,
                      child: Text(context.l10n.retry),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      );
    }

    if (state.gigs.isEmpty) {
      return VihiScrollableEmptyState(
        title: context.l10n.noReceivedQuotesYet,
        message: context.l10n.quotesFromProfessionalsMessage,
      );
    }

    return ListView.builder(
      controller: scrollController,
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.only(
        left: AppSpacing.pagePaddingHorizontal,
        right: AppSpacing.pagePaddingHorizontal,
        bottom: AppSpacing.xl,
      ),
      itemCount: state.gigs.length + (state.hasMore ? 1 : 0),
      itemBuilder: (context, index) {
        if (index >= state.gigs.length) {
          if (!state.isLoadingMore) return const SizedBox.shrink();
          return const _ReceivedQuotesTailSkeleton();
        }

        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: _ReceivedGigCard(summary: state.gigs[index]),
        );
      },
    );
  }
}

class _ReceivedQuotesSkeleton extends StatelessWidget {
  const _ReceivedQuotesSkeleton();

  @override
  Widget build(BuildContext context) {
    return VihiSkeletonGroup(
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.only(
          left: AppSpacing.pagePaddingHorizontal,
          right: AppSpacing.pagePaddingHorizontal,
          bottom: AppSpacing.xl,
        ),
        children: List.generate(5, (_) => const VihiSkeletonGigCard()),
      ),
    );
  }
}

class _ReceivedQuotesTailSkeleton extends StatelessWidget {
  const _ReceivedQuotesTailSkeleton();

  @override
  Widget build(BuildContext context) {
    return const VihiSkeletonGroup(
      child: Column(children: [VihiSkeletonGigCard(), VihiSkeletonGigCard()]),
    );
  }
}

class _ReceivedGigCard extends ConsumerWidget {
  const _ReceivedGigCard({required this.summary});

  final gigv1.ReceivedQuoteGigSummary summary;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mode = ref.watch(localizedContentDisplayModeValueProvider);
    final localizedTitle = summary.hasGigTitleLocalized()
        ? localizedTextForMode(summary.gigTitleLocalized, mode).trim()
        : '';
    final resolvedTitle = localizedTitle.isNotEmpty
        ? localizedTitle
        : summary.gigTitle;
    final statusUi = _receivedStatusUi(context, summary.state);
    final amountLabel = formatMinorCurrencyAmount(
      summary.bestQuoteAmount.toInt(),
      summary.currency,
    );
    final relative = formatCompactRelativeOrDateFromUnixSecondsForContext(
      context,
      summary.latestQuoteAt.toInt(),
    );
    final imageUrl = SafeUrl.sanitizeNetworkUrl(summary.gigMediaUrl);

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => context.push(
        AppRoutes.receivedQuoteGigWith(summary.gigId),
        extra: summary.gigMediaUrl,
      ),
      child: Container(
        decoration: _quoteCardDecoration(),
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: SizedBox(
                    width: 92,
                    height: 112,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        if (imageUrl != null)
                          VihiImage(url: imageUrl, fit: BoxFit.cover)
                        else
                          Container(color: const Color(0xFFE9ECEF)),
                        Center(
                          child: Container(
                            width: 30,
                            height: 30,
                            decoration: BoxDecoration(
                              color: Colors.black.withValues(alpha: 0.55),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.play_arrow_rounded,
                              color: Colors.white,
                              size: 18,
                            ),
                          ),
                        ),
                        Positioned(
                          top: 6,
                          left: 6,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: statusUi.background,
                              borderRadius: BorderRadius.circular(999),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.18),
                                  blurRadius: 4,
                                  offset: const Offset(0, 1),
                                ),
                              ],
                            ),
                            child: Text(
                              statusUi.label,
                              style: TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 0.2,
                                color: statusUi.foreground,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        resolvedTitle.trim().isEmpty
                            ? context.l10n.untitledGig
                            : resolvedTitle,
                        maxLines: 2,
                        softWrap: true,
                        overflow: TextOverflow.ellipsis,
                        style: context.appTypography.h6.copyWith(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w600,
                          height: 1.3,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text.rich(
                        TextSpan(
                          children: [
                            TextSpan(
                              text: '${context.l10n.bestQuoteLabel}  ',
                              style: context.appTypography.caption.copyWith(
                                fontSize: 12.5,
                                color: AppColors.textSecondary,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            TextSpan(
                              text: amountLabel,
                              style: context.appTypography.bodySmall.copyWith(
                                fontSize: 14.5,
                                color: AppColors.primary,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        relative,
                        style: context.appTypography.caption.copyWith(
                          fontSize: 12.5,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: Text(
                    context.l10n.quotesCountShort(summary.activeQuoteCount),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.appTypography.bodySmall.copyWith(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primary,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                FilledButton(
                  onPressed: () => context.push(
                    AppRoutes.receivedQuoteGigWith(summary.gigId),
                    extra: summary.gigMediaUrl,
                  ),
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    minimumSize: const Size(0, 38),
                    padding: const EdgeInsets.symmetric(horizontal: 18),
                    textStyle: context.appTypography.buttonMedium,
                    visualDensity: VisualDensity.compact,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                  child: Text(context.l10n.viewQuotesAction),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _HubTopTab extends StatelessWidget {
  const _HubTopTab({
    required this.label,
    required this.isSelected,
    required this.onTap,
    this.badgeCount = 0,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;
  final int badgeCount;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 14, 12, 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(
                  child: Text(
                    label,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: isSelected
                          ? FontWeight.w700
                          : FontWeight.w500,
                      color: isSelected
                          ? AppColors.primary
                          : const Color(0xFF4B5563),
                    ),
                  ),
                ),
                if (badgeCount > 0) ...[
                  const SizedBox(width: 6),
                  VihiTabCountBadge(count: badgeCount),
                ],
              ],
            ),
          ),
          AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            height: 3,
            width: 112,
            decoration: BoxDecoration(
              color: isSelected ? AppColors.primary : Colors.transparent,
              borderRadius: BorderRadius.circular(999),
            ),
          ),
        ],
      ),
    );
  }
}

_ReceivedStatusUi _receivedStatusUi(
  BuildContext context,
  gigv1.ReceivedQuoteGigState state,
) {
  switch (state) {
    case gigv1.ReceivedQuoteGigState.RECEIVED_QUOTE_GIG_STATE_ACCEPTED:
      return _ReceivedStatusUi(
        context.l10n.quotesStatusAccepted,
        const Color(0xFFECFDF3),
        const Color(0xFF027A48),
      );
    case gigv1.ReceivedQuoteGigState.RECEIVED_QUOTE_GIG_STATE_REJECTED:
      return _ReceivedStatusUi(
        context.l10n.quotesStatusRejected,
        const Color(0xFFFEF3F2),
        const Color(0xFFB42318),
      );
    case gigv1.ReceivedQuoteGigState.RECEIVED_QUOTE_GIG_STATE_PENDING:
    case gigv1.ReceivedQuoteGigState.RECEIVED_QUOTE_GIG_STATE_UNSPECIFIED:
      return _ReceivedStatusUi(
        context.l10n.quotesStatusPending,
        const Color(0xFFFFF3ED),
        const Color(0xFFF16D34),
      );
  }
  return _ReceivedStatusUi(
    context.l10n.quotesStatusPending,
    const Color(0xFFFFF3ED),
    const Color(0xFFF16D34),
  );
}

class _ReceivedStatusUi {
  const _ReceivedStatusUi(this.label, this.background, this.foreground);

  final String label;
  final Color background;
  final Color foreground;
}

BoxDecoration _quoteCardDecoration() {
  return BoxDecoration(
    color: Colors.white,
    borderRadius: BorderRadius.circular(16),
    border: Border.all(color: const Color(0xFFEEEEEE)),
    boxShadow: [
      BoxShadow(
        color: Colors.black.withValues(alpha: 0.05),
        blurRadius: 12,
        offset: const Offset(0, 3),
      ),
    ],
  );
}

String _receivedAcceptedFilterLabel(BuildContext context) {
  return context.l10n.quotesStatusAccepted.trim();
}
