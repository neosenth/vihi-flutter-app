import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:intl/intl.dart';
import 'package:vihi_api/gig/v1/gig.pb.dart' as gigv1;

import '../../../../app.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../../core/l10n/localized_text_value.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/util/compact_time_formatter.dart';
import '../../../../core/util/currency_format.dart';
import '../../../../core/util/safe_url.dart';
import '../../../../shared/widgets/skeletons.dart';
import '../../../../shared/widgets/vihi_empty_state.dart';
import '../../../../shared/widgets/vihi_image.dart';
import '../../../feed/presentation/providers/feed_providers.dart';
import '../../../gig/presentation/providers/gig_providers.dart';
import '../../../quotes/presentation/widgets/quote_filter_pill.dart';
import '../providers/viewer_profile_provider.dart';

String _firstNameOrUsername(String? displayName, {String? username}) {
  final primary = (displayName ?? '').trim();
  if (primary.isNotEmpty) {
    final parts = primary.split(RegExp(r'\s+'));
    if (parts.isNotEmpty && parts.first.trim().isNotEmpty) {
      return parts.first.trim();
    }
  }

  final handle = (username ?? '').trim();
  if (handle.isNotEmpty) {
    return handle;
  }

  return 'User';
}

String _profileUsernameLabel(String? username, {String? displayName}) {
  final handle = (username ?? '').trim();
  if (handle.isNotEmpty) {
    return '@$handle';
  }
  return _firstNameOrUsername(displayName, username: username);
}

class QuoteHistoryScreen extends ConsumerWidget {
  const QuoteHistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final quotaAsync = ref.watch(quoteQuotaProvider);
    final quotaLabel = quotaAsync.maybeWhen(
      data: (result) {
        if (result != null && !result.isSuccess) {
          return context.l10n.quotesQuotaUnavailable;
        }
        final quota = result?.data?.quota;
        if (quota == null) return '--/-- Left';
        return context.l10n.quotesLeft(quota.remaining, quota.dailyLimit);
      },
      loading: () => '.../... Left',
      orElse: () => '--/-- Left',
    );

    return Scaffold(
      backgroundColor: AppColors.backgroundSecondary,
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        elevation: 0,
        leadingWidth: 48,
        leading: Padding(
          padding: const EdgeInsets.only(left: 8),
          child: IconButton(
            icon: const Icon(
              Iconsax.arrow_left_2_copy,
              color: Colors.black,
              size: 22,
            ),
            onPressed: () => context.pop(),
          ),
        ),
        centerTitle: true,
        title: Text(
          context.l10n.quoteHistory,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: Color(0xFF303030),
          ),
        ),
        actions: [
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
      body: const SafeArea(child: PlacedQuotesTabContent()),
    );
  }
}

class PlacedQuotesTabContent extends ConsumerStatefulWidget {
  const PlacedQuotesTabContent({super.key});

  @override
  ConsumerState<PlacedQuotesTabContent> createState() =>
      _PlacedQuotesTabContentState();
}

class _PlacedQuotesTabContentState
    extends ConsumerState<PlacedQuotesTabContent> {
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
      ref.read(myQuotesProvider.notifier).loadMore();
    }
  }

  Future<void> _confirmCancelQuote(gigv1.Quote quote) async {
    final notifier = ref.read(myQuotesProvider.notifier);
    final allowed = notifier.canWithdraw(quote.status);
    if (!allowed) return;

    final shouldCancel = await showDialog<bool>(
      context: context,
      builder: (context) {
        return Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: const EdgeInsets.symmetric(horizontal: 24),
          child: Container(
            constraints: const BoxConstraints(maxWidth: 332),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Stack(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFF7A51),
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: const Color(
                                0xFFFF7A51,
                              ).withValues(alpha: 0.2),
                              blurRadius: 15,
                              offset: const Offset(0, 8),
                            ),
                          ],
                        ),
                        child: const Icon(
                          Iconsax.close_circle_copy,
                          color: Colors.white,
                          size: 24,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        context.l10n.quotesCancelConfirmTitle,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontFamily: context.appFontScheme.headingFontFamily,
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF1A1A1A),
                          height: 1.5,
                          letterSpacing: 0.2, // 1% of 20px
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        context.l10n.quotesCancelConfirmMessage,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontFamily: context.appFontScheme.bodyFontFamily,
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF424242),
                          height: 1.6,
                          letterSpacing: 0.36, // 2% of 18px
                        ),
                      ),
                      const SizedBox(height: 24),
                      Row(
                        children: [
                          Expanded(
                            child: TextButton(
                              onPressed: () => Navigator.of(context).pop(false),
                              style: TextButton.styleFrom(
                                backgroundColor: const Color(0xFFF8F9FA),
                                foregroundColor: const Color(0xFF1A1A1A),
                                minimumSize: const Size(0, 42),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(28),
                                ),
                              ),
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  context.l10n.quotesKeepQuote,
                                  maxLines: 1,
                                  style: TextStyle(
                                    fontFamily:
                                        context.appFontScheme.bodyFontFamily,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                    height: 1.4,
                                    letterSpacing: 0.8, // 5% of 16px
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: TextButton(
                              onPressed: () => Navigator.of(context).pop(true),
                              style: TextButton.styleFrom(
                                backgroundColor: const Color(0xFFFFE6E6),
                                foregroundColor: const Color(0xFFFF5252),
                                minimumSize: const Size(0, 42),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(28),
                                ),
                              ),
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  context.l10n.quotesConfirmCancel,
                                  maxLines: 1,
                                  style: TextStyle(
                                    fontFamily:
                                        context.appFontScheme.bodyFontFamily,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                    height: 1.4,
                                    letterSpacing: 0.8, // 5% of 16px
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                Positioned(
                  top: 16,
                  right: 16,
                  child: GestureDetector(
                    onTap: () => Navigator.of(context).pop(false),
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: const BoxDecoration(
                        color: Color(0xFF1A1A1A),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.close,
                        color: Colors.white,
                        size: 16,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );

    if (shouldCancel != true || !mounted) return;
    final result = await notifier.withdrawQuote(quote.id);
    if (!mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    if (result.isSuccess) {
      messenger.showSnackBar(
        SnackBar(content: Text(context.l10n.quotesCancelSuccess)),
      );
      return;
    }
    messenger.showSnackBar(
      SnackBar(content: Text(result.error ?? context.l10n.quotesCancelError)),
    );
  }

  void _showQuoteDetails(gigv1.Quote quote, gigv1.Gig? gig) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
        child: _QuoteDetailsDialog(
          quote: quote,
          gig: gig,
          onChat: quote.conversationId.isNotEmpty
              ? () => _openChat(quote, gig)
              : null,
        ),
      ),
    );
  }

  void _openChat(gigv1.Quote quote, gigv1.Gig? gig) {
    final clientAsync = ref.read(viewerProfileProvider(gig?.clientId ?? ''));
    final client = clientAsync.maybeWhen(data: (p) => p, orElse: () => null);
    final clientName = _firstNameOrUsername(
      client?.displayName ?? gig?.client.displayName,
      username: client?.username ?? gig?.client.username,
    );

    context.push(
      AppRoutes.chat,
      extra: {
        'conversationId': quote.conversationId,
        'otherUserId': gig?.clientId,
        'userName': clientName,
        'userAvatar': client?.avatarUrl ?? gig?.client.avatarUrl,
        'gigId': quote.gigId,
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final quotesState = ref.watch(myQuotesProvider);
    final quoteNotifier = ref.read(myQuotesProvider.notifier);
    return RefreshIndicator(
      color: AppColors.primary,
      onRefresh: () async {
        ref.invalidate(quoteQuotaProvider);
        await ref.read(myQuotesProvider.notifier).refresh();
      },
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.pagePaddingHorizontal,
              vertical: AppSpacing.md,
            ),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  QuoteFilterPill(
                    label: context.l10n.quoteHistoryAll,
                    isSelected: quotesState.selectedTab == MyQuotesTab.all,
                    onTap: () => quoteNotifier.switchTab(MyQuotesTab.all),
                  ),
                  const SizedBox(width: 8),
                  QuoteFilterPill(
                    label: context.l10n.quoteHistoryHired,
                    isSelected: quotesState.selectedTab == MyQuotesTab.hired,
                    onTap: () => quoteNotifier.switchTab(MyQuotesTab.hired),
                  ),
                  const SizedBox(width: 8),
                  QuoteFilterPill(
                    label: context.l10n.quoteHistoryPending,
                    isSelected: quotesState.selectedTab == MyQuotesTab.pending,
                    onTap: () => quoteNotifier.switchTab(MyQuotesTab.pending),
                  ),
                  const SizedBox(width: 8),
                  QuoteFilterPill(
                    label: context.l10n.quoteHistoryRejected,
                    isSelected: quotesState.selectedTab == MyQuotesTab.rejected,
                    onTap: () => quoteNotifier.switchTab(MyQuotesTab.rejected),
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: _buildBody(
              context,
              quotesState: quotesState,
              scrollController: _scrollController,
              onRetry: () => quoteNotifier.refresh(),
              onCancelQuote: _confirmCancelQuote,
              onViewDetails: _showQuoteDetails,
            ),
          ),
        ],
      ),
    );
  }
}

Widget _buildBody(
  BuildContext context, {
  required MyQuotesState quotesState,
  required ScrollController scrollController,
  required Future<void> Function() onRetry,
  required Future<void> Function(gigv1.Quote quote) onCancelQuote,
  required void Function(gigv1.Quote quote, gigv1.Gig? gig) onViewDetails,
}) {
  if (quotesState.isLoading && quotesState.visibleQuotes.isEmpty) {
    return const _QuoteHistorySkeleton();
  }

  if (quotesState.error != null && quotesState.visibleQuotes.isEmpty) {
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
                    quotesState.error!,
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

  if (quotesState.visibleQuotes.isEmpty) {
    return VihiScrollableEmptyState(
      title: context.l10n.quotesNoQuotes,
      message: context.l10n.quotesPlacedEmptyMessage,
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
    itemCount: quotesState.visibleQuotes.length + (quotesState.hasMore ? 1 : 0),
    itemBuilder: (context, index) {
      if (index >= quotesState.visibleQuotes.length) {
        if (!quotesState.isLoadingMore) return const SizedBox.shrink();
        return const _QuoteHistoryTailSkeleton();
      }

      final quote = quotesState.visibleQuotes[index];
      return Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: _QuoteCard(
          quote: quote,
          isCancelling: quotesState.withdrawingQuoteIds.contains(quote.id),
          onCancel: () => onCancelQuote(quote),
          onViewDetails: quote.gigId.isEmpty
              ? null
              : (gig) => onViewDetails(quote, gig),
        ),
      );
    },
  );
}

class _QuoteCard extends ConsumerWidget {
  const _QuoteCard({
    required this.quote,
    required this.isCancelling,
    required this.onCancel,
    required this.onViewDetails,
  });

  final gigv1.Quote quote;
  final bool isCancelling;
  final VoidCallback onCancel;
  final void Function(gigv1.Gig? gig)? onViewDetails;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final statusUi = _statusMeta(context, quote.status);
    final createdAt = _createdAtFromQuote(quote);
    final relative = _relativeTime(context, createdAt);
    final canCancel = ref
        .read(myQuotesProvider.notifier)
        .canWithdraw(quote.status);
    final gigAsync = quote.gigId.isEmpty
        ? null
        : ref.watch(gigDetailProvider(quote.gigId));
    final gigResult = gigAsync?.maybeWhen(
      data: (result) => result,
      orElse: () => null,
    );
    final gig = (gigResult != null && gigResult.isSuccess)
        ? gigResult.data?.gig
        : null;
    final isGigLoading =
        quote.gigId.isNotEmpty && gig == null && (gigAsync?.isLoading ?? false);
    final showAcceptedPrice =
        (quote.status == gigv1.QuoteStatus.QUOTE_STATUS_HIRED ||
            quote.status == gigv1.QuoteStatus.QUOTE_STATUS_ACCEPTED) &&
        gig != null &&
        gig.acceptedPrice.toInt() > 0;
    final effectiveAmount = showAcceptedPrice
        ? gig.acceptedPrice.toInt()
        : quote.amount.toInt();
    final amountText = formatMinorCurrencyAmount(
      effectiveAmount,
      quote.currency.isNotEmpty ? quote.currency : (gig?.currency ?? ''),
    );
    final contentId = (gig?.contentId ?? '').trim();
    final gigTitle = gig != null && gig.hasTitle()
        ? localizedDisplayText(gig.title)
        : '';
    final title = gigTitle.trim().isNotEmpty ? gigTitle : 'Gig';
    final thumbAsync = contentId.isEmpty
        ? null
        : ref.watch(singleVideoForShareProvider(contentId));
    final thumbnailUrl = thumbAsync?.maybeWhen(
      data: (videos) {
        if (videos.isEmpty) return null;
        final u = videos.first.thumbnailUrl;
        return (u != null && u.isNotEmpty)
            ? SafeUrl.sanitizeNetworkUrl(u)
            : null;
      },
      orElse: () => null,
    );
    final isThumbnailLoading =
        !isGigLoading &&
        contentId.isNotEmpty &&
        thumbnailUrl == null &&
        (thumbAsync?.isLoading ?? false);

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(27),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 15,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              GestureDetector(
                onTap: contentId.isEmpty
                    ? null
                    : () => context.push(
                        AppRoutes.chatSharedVideoFeedWith(contentId),
                      ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Container(
                    height: 85,
                    width: 61,
                    decoration: BoxDecoration(
                      color: const Color(0xFFF8F9FA),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        if (isGigLoading || isThumbnailLoading)
                          _QuoteCardThumbnailSkeleton(
                            key: ValueKey(
                              'placed-quote-card-skeleton-thumb-${quote.id}',
                            ),
                          )
                        else ...[
                          if (thumbnailUrl != null)
                            VihiImage(url: thumbnailUrl, fit: BoxFit.cover)
                          else
                            Container(color: const Color(0xFFE9ECEF)),
                          Center(
                            child: Container(
                              height: 22,
                              width: 22,
                              decoration: BoxDecoration(
                                color: Colors.black.withValues(alpha: 0.65),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                Iconsax.play,
                                color: Colors.white,
                                size: 14,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: isGigLoading
                              ? _QuoteCardTextSkeleton(
                                  key: ValueKey(
                                    'placed-quote-card-skeleton-title-${quote.id}',
                                  ),
                                )
                              : Text(
                                  title,
                                  maxLines: 2,
                                  softWrap: true,
                                  style: TextStyle(
                                    fontFamily:
                                        context.appFontScheme.headingFontFamily,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w500,
                                    color: Color(0xFF1A1A1A),
                                    height: 1.35,
                                    letterSpacing: 0.18,
                                  ),
                                ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 9.22,
                            vertical: 2.51,
                          ),
                          decoration: BoxDecoration(
                            color: statusUi.background,
                            borderRadius: BorderRadius.circular(10.06),
                          ),
                          child: Text(
                            statusUi.label.toUpperCase(),
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w900,
                              color: statusUi.foreground,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          amountText,
                          style: TextStyle(
                            fontFamily: context.appFontScheme.headingFontFamily,
                            fontSize: 20,
                            fontWeight: FontWeight.w600,
                            color: AppColors.primary,
                            height: 1.5,
                            letterSpacing: 0.2, // 1% of 20px
                          ),
                        ),
                        Text(
                          relative,
                          textAlign: TextAlign.right,
                          style: TextStyle(
                            fontFamily: context.appFontScheme.bodyFontFamily,
                            fontSize: 12,
                            fontWeight: FontWeight.w300,
                            color: Color(0xFF9E9E9E),
                            height: 1.4,
                            letterSpacing: 0.6, // 5% of 12px
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 7),
          Divider(
            height: 1,
            color: const Color(0xFFE0E0E0).withValues(alpha: 0.6),
          ),
          const SizedBox(height: 7),
          Row(
            children: [
              TextButton(
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.primary,
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  minimumSize: const Size(0, 32),
                ),
                onPressed: gig == null ? null : () => onViewDetails?.call(gig),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      context.l10n.quotesViewDetails,
                      style: TextStyle(
                        fontFamily: context.appFontScheme.bodyFontFamily,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        height: 1.5,
                        letterSpacing: 0.42, // 3% of 14px
                      ),
                    ),
                    const SizedBox(width: 6),
                    const Icon(Icons.open_in_new_rounded, size: 16),
                  ],
                ),
              ),
              const Spacer(),
              if (canCancel)
                TextButton(
                  onPressed: isCancelling ? null : onCancel,
                  style: TextButton.styleFrom(
                    foregroundColor: const Color(0xFFE53935),
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    minimumSize: const Size(0, 32),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      isCancelling
                          ? const SizedBox(
                              height: 12,
                              width: 12,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Color(0xFFE53935),
                              ),
                            )
                          : const Icon(Iconsax.close_circle_copy, size: 14),
                      const SizedBox(width: 4),
                      Text(
                        isCancelling
                            ? context.l10n.quotesCancelling
                            : context.l10n.quotesCancelQuote,
                        style: TextStyle(
                          fontFamily: context.appFontScheme.bodyFontFamily,
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          height: 1.5,
                          letterSpacing: 0.42, // 3% of 14px
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _QuoteHistorySkeleton extends StatelessWidget {
  const _QuoteHistorySkeleton();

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
        children: List.generate(5, (_) => const VihiSkeletonQuoteCard()),
      ),
    );
  }
}

class _QuoteHistoryTailSkeleton extends StatelessWidget {
  const _QuoteHistoryTailSkeleton();

  @override
  Widget build(BuildContext context) {
    return const VihiSkeletonGroup(
      child: Column(
        children: [VihiSkeletonQuoteCard(), VihiSkeletonQuoteCard()],
      ),
    );
  }
}

DateTime _createdAtFromQuote(gigv1.Quote quote) {
  final createdAtSec = quote.createdAt.toInt();
  if (createdAtSec <= 0) return DateTime.now().toUtc();
  return DateTime.fromMillisecondsSinceEpoch(createdAtSec * 1000, isUtc: true);
}

String _relativeTime(BuildContext context, DateTime createdAtUtc) {
  return formatCompactRelativeOrDateForContext(context, createdAtUtc);
}

_StatusUi _statusMeta(BuildContext context, gigv1.QuoteStatus status) {
  final l10n = context.l10n;
  switch (status) {
    case gigv1.QuoteStatus.QUOTE_STATUS_PENDING:
      return _StatusUi(
        l10n.quotesStatusPending,
        const Color(0xFFFFF3ED),
        const Color(0xFFF16D34),
      );
    case gigv1.QuoteStatus.QUOTE_STATUS_ACCEPTED:
      return _StatusUi(
        l10n.quotesStatusAccepted,
        const Color(0xFFECFDF3),
        const Color(0xFF027A48),
      );
    case gigv1.QuoteStatus.QUOTE_STATUS_REJECTED:
      return _StatusUi(
        l10n.quotesStatusRejected,
        const Color(0xFFFEECEC),
        const Color(0xFFCF2E2E),
      );
    case gigv1.QuoteStatus.QUOTE_STATUS_WITHDRAWN:
      return _StatusUi(
        l10n.quotesStatusWithdrawn,
        const Color(0xFFF2F4F7),
        const Color(0xFF667085),
      );
    case gigv1.QuoteStatus.QUOTE_STATUS_HIRED:
      return _StatusUi(
        l10n.quotesStatusHired,
        const Color(0xFFE6F4EA),
        const Color(0xFF1E8E3E),
      );
    case gigv1.QuoteStatus.QUOTE_STATUS_UNSPECIFIED:
      return _StatusUi(
        l10n.quotesStatusUnknown,
        const Color(0xFFF2F4F7),
        const Color(0xFF667085),
      );
  }
  return _StatusUi(
    l10n.quotesStatusUnknown,
    const Color(0xFFF2F4F7),
    const Color(0xFF667085),
  );
}

class _StatusUi {
  const _StatusUi(this.label, this.background, this.foreground);

  final String label;
  final Color background;
  final Color foreground;
}

class _QuoteCardThumbnailSkeleton extends StatelessWidget {
  const _QuoteCardThumbnailSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFFE9ECEF),
      child: Center(
        child: Container(
          height: 22,
          width: 22,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.7),
            shape: BoxShape.circle,
          ),
        ),
      ),
    );
  }
}

class _QuoteCardTextSkeleton extends StatelessWidget {
  const _QuoteCardTextSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        height: 18,
        width: 180,
        decoration: BoxDecoration(
          color: AppColors.shimmer.withValues(alpha: 0.65),
          borderRadius: BorderRadius.circular(999),
        ),
      ),
    );
  }
}

class _QuoteDetailsDialog extends ConsumerStatefulWidget {
  const _QuoteDetailsDialog({
    required this.quote,
    required this.gig,
    this.onChat,
  });

  final gigv1.Quote quote;
  final gigv1.Gig? gig;
  final VoidCallback? onChat;

  @override
  ConsumerState<_QuoteDetailsDialog> createState() =>
      _QuoteDetailsDialogState();
}

class _QuoteDetailsDialogState extends ConsumerState<_QuoteDetailsDialog> {
  final ScrollController _descriptionController = ScrollController();

  @override
  void dispose() {
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final quote = widget.quote;
    final gig = widget.gig;
    final onChat = widget.onChat;
    if (gig == null) {
      return const SizedBox(
        height: 220,
        child: VihiSkeletonGroup(
          child: Padding(
            padding: EdgeInsets.all(20),
            child: VihiSkeletonQuoteCard(),
          ),
        ),
      );
    }

    final statusUi = _statusMeta(context, quote.status);
    final createdAt = _createdAtFromQuote(quote);
    final relative = _relativeTime(context, createdAt);
    final locale = Localizations.localeOf(context).toString();
    final dateStr = DateFormat.yMMMd(locale).format(createdAt);

    final clientAsync = ref.watch(viewerProfileProvider(gig.clientId));
    final client = clientAsync.maybeWhen(data: (p) => p, orElse: () => null);
    final clientName = _firstNameOrUsername(
      client?.displayName ?? gig.client.displayName,
      username: client?.username ?? gig.client.username,
    );
    final clientLabel = _profileUsernameLabel(
      client?.username ?? gig.client.username,
      displayName: client?.displayName ?? gig.client.displayName,
    );

    final ratingDouble = double.tryParse(client?.rating ?? '0') ?? 0.0;

    final contentId = (gig.contentId).trim();
    final thumbAsync = contentId.isEmpty
        ? null
        : ref.watch(singleVideoForShareProvider(contentId));
    final thumbnailUrl = thumbAsync?.maybeWhen(
      data: (videos) {
        if (videos.isEmpty) return null;
        final u = videos.first.thumbnailUrl;
        return (u != null && u.isNotEmpty)
            ? SafeUrl.sanitizeNetworkUrl(u)
            : null;
      },
      orElse: () => null,
    );
    final gigTitle = gig.hasTitle() ? localizedDisplayText(gig.title) : '';
    final gigDescription = gig.hasDescription()
        ? localizedDisplayText(gig.description)
        : '';

    return Container(
      constraints: BoxConstraints(
        maxWidth: 377,
        maxHeight: MediaQuery.of(context).size.height * 0.85,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 48, 16, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        gigTitle.isNotEmpty ? gigTitle : 'Gig',
                        style: TextStyle(
                          fontFamily: context.appFontScheme.headingFontFamily,
                          fontSize: 18,
                          fontWeight: FontWeight.w500,
                          color: Color(0xFF1A1A1A),
                          height: 1.5,
                          letterSpacing: 0.18,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 11,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: statusUi.background,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        statusUi.label.toUpperCase(),
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w900,
                          color: statusUi.foreground,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // Peer profile
                GestureDetector(
                  onTap: () =>
                      context.push(AppRoutes.viewProfileWithUser(gig.clientId)),
                  behavior: HitTestBehavior.opaque,
                  child: Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(100),
                        child: VihiImage(
                          url: client?.avatarUrl ?? '',
                          height: 48,
                          width: 48,
                          fit: BoxFit.cover,
                          errorWidget: (context, url, error) => Container(
                            color: const Color(0xFFDFE2E8),
                            child: const Icon(
                              Iconsax.user_copy,
                              color: Color(0xFFADB5BD),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              clientName,
                              style: TextStyle(
                                fontFamily:
                                    context.appFontScheme.bodyFontFamily,
                                fontSize: 16,
                                fontWeight: FontWeight.w900,
                                color: Color(0xFF000000),
                                height: 1.6,
                                letterSpacing: 0.96, // 6% of 16px
                              ),
                            ),
                            Text(
                              clientLabel,
                              style: TextStyle(
                                fontFamily:
                                    context.appFontScheme.bodyFontFamily,
                                fontSize: 16,
                                fontWeight: FontWeight.w500,
                                color: Color(0xFF000000),
                                height: 1.6,
                                letterSpacing: 0.32, // 2% of 16px
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (client != null && ratingDouble > 0)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFEF9F0),
                            borderRadius: BorderRadius.circular(100),
                            border: Border.all(color: const Color(0xFFFDEBB2)),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.star_rounded,
                                color: Color(0xFFF2994A),
                                size: 18,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                ratingDouble.toStringAsFixed(1),
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFF1A1A1A),
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                // Quote Amount Highlights
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    vertical: 13,
                    horizontal: 10,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF8F2),
                    borderRadius: BorderRadius.circular(25),
                    border: Border.all(color: const Color(0xFFFFEAD9)),
                  ),
                  child: Column(
                    children: [
                      Text(
                        context.l10n.quoteDetailsYourAmount,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontFamily: context.appFontScheme.bodyFontFamily,
                          fontSize: 12,
                          fontWeight: FontWeight.w400,
                          color: Color(0xFF616161),
                          height: 1.4,
                          letterSpacing: 0.6, // 5% of 12px
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        formatMinorCurrencyAmount(
                          quote.amount.toInt(),
                          quote.currency,
                        ),
                        style: TextStyle(
                          fontFamily: context.appFontScheme.headingFontFamily,
                          fontSize: 39.33,
                          fontWeight: FontWeight.w600,
                          color: AppColors.primary,
                          height: 1.5,
                          letterSpacing: 0.39, // 1% of 39.33px
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                // Date and Relative Time
                Row(
                  children: [
                    const Icon(
                      Iconsax.calendar_copy,
                      size: 20,
                      color: Color(0xFF6C757D),
                    ),
                    const SizedBox(width: 10),
                    Text(
                      dateStr,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF6C757D),
                      ),
                    ),
                    const SizedBox(width: 20),
                    const Icon(
                      Iconsax.clock_copy,
                      size: 20,
                      color: Color(0xFF6C757D),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        context.l10n.quoteDetailsSubmittedAt(relative),
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: Color(0xFF6C757D),
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 20),

                // Gig Description Container
                Container(
                  constraints: const BoxConstraints(
                    minHeight: 100,
                    maxHeight: 150,
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8F9FA),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      // Video Thumbnail
                      GestureDetector(
                        onTap: contentId.isEmpty
                            ? null
                            : () => context.push(
                                AppRoutes.chatSharedVideoFeedWith(contentId),
                              ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(16),
                          child: Container(
                            height: 85,
                            width: 61,
                            decoration: BoxDecoration(
                              color: const Color(0xFFF8F9FA),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Stack(
                              fit: StackFit.expand,
                              children: [
                                if (thumbnailUrl != null)
                                  VihiImage(
                                    url: thumbnailUrl,
                                    fit: BoxFit.cover,
                                  )
                                else
                                  const Icon(
                                    Icons.video_library_outlined,
                                    size: 24,
                                    color: Color(0xFFADB5BD),
                                  ),
                                Center(
                                  child: Container(
                                    padding: const EdgeInsets.all(8),
                                    decoration: BoxDecoration(
                                      color: Colors.black.withValues(
                                        alpha: 0.3,
                                      ),
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(
                                      Icons.play_arrow_rounded,
                                      color: Colors.white,
                                      size: 24,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Scrollbar(
                          controller: _descriptionController,
                          child: SingleChildScrollView(
                            controller: _descriptionController,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  context.l10n.quoteDetailsGigDescription
                                      .toUpperCase(),
                                  style: TextStyle(
                                    fontFamily:
                                        context.appFontScheme.bodyFontFamily,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                    color: Color(0xFF1A1A1A),
                                    letterSpacing: 0.5,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  () {
                                    final desc = gigDescription.trim();
                                    final title = gigTitle.trim();
                                    if (desc.startsWith(title) &&
                                        desc.length > title.length) {
                                      final cleaned = desc
                                          .substring(title.length)
                                          .trim();
                                      if (cleaned.isNotEmpty) return cleaned;
                                    }
                                    return gigDescription.isNotEmpty
                                        ? gigDescription
                                        : 'No description provided.';
                                  }(),
                                  style: TextStyle(
                                    fontFamily:
                                        context.appFontScheme.bodyFontFamily,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w400,
                                    fontStyle: FontStyle.italic,
                                    color: Color(0xFF424242),
                                    height: 1.5,
                                    letterSpacing: 0.42, // 3% of 14px
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                if (quote.status ==
                    gigv1.QuoteStatus.QUOTE_STATUS_REJECTED) ...[
                  const SizedBox(height: 32),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF8F9FA),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: const Color(0xFFE9ECEF)),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(
                          Icons.info_outline_rounded,
                          size: 20,
                          color: Color(0xFF6C757D),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            context.l10n.quoteDetailsRejectedMessage,
                            style: TextStyle(
                              fontSize: 13,
                              color: Color(0xFF495057),
                              fontWeight: FontWeight.w600,
                              height: 1.4,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                if (quote.status == gigv1.QuoteStatus.QUOTE_STATUS_HIRED ||
                    quote.status ==
                        gigv1.QuoteStatus.QUOTE_STATUS_ACCEPTED) ...[
                  const SizedBox(height: 32),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: onChat,
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFFFFF8F2),
                        foregroundColor: AppColors.primary,
                        padding: const EdgeInsets.symmetric(vertical: 18),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(25),
                          side: const BorderSide(color: Color(0xFFFFEAD9)),
                        ),
                        elevation: 0,
                      ),
                      icon: const Icon(Iconsax.message, size: 22),
                      label: Text(
                        context.l10n.chatWithUser(clientName),
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.18,
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          Positioned(
            top: 4,
            right: 4,
            child: IconButton(
              onPressed: () => Navigator.pop(context),
              icon: const Icon(
                Iconsax.close_circle,
                color: Color(0xFF1A1A1A),
                size: 24,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
