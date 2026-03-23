import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:intl/intl.dart';
import 'package:vihi_api/job/v1/job.pb.dart' as jobv1;

import '../../../../app.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/util/safe_url.dart';
import '../../../../shared/widgets/vihi_image.dart';
import '../../../feed/presentation/providers/feed_providers.dart';
import '../../../job/presentation/providers/job_providers.dart';
import '../providers/viewer_profile_provider.dart';

class BidHistoryScreen extends ConsumerStatefulWidget {
  const BidHistoryScreen({super.key});

  @override
  ConsumerState<BidHistoryScreen> createState() => _BidHistoryScreenState();
}

class _BidHistoryScreenState extends ConsumerState<BidHistoryScreen> {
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
      ref.read(myBidsProvider.notifier).loadMore();
    }
  }

  Future<void> _confirmCancelBid(jobv1.Bid bid) async {
    final notifier = ref.read(myBidsProvider.notifier);
    final allowed = notifier.canWithdraw(bid.status);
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
                        context.l10n.bidsCancelConfirmTitle,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontFamily: AppTypography.headingFontFamily,
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF1A1A1A),
                          height: 1.5,
                          letterSpacing: 0.2, // 1% of 20px
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        context.l10n.bidsCancelConfirmMessage,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontFamily: AppTypography.bodyFontFamily,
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
                                  context.l10n.bidsKeepBid,
                                  maxLines: 1,
                                  style: const TextStyle(
                                    fontFamily: AppTypography.bodyFontFamily,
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
                                  context.l10n.bidsConfirmCancel,
                                  maxLines: 1,
                                  style: const TextStyle(
                                    fontFamily: AppTypography.bodyFontFamily,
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
    final result = await notifier.withdrawBid(bid.id);
    if (!mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    if (result.isSuccess) {
      messenger.showSnackBar(
        SnackBar(content: Text(context.l10n.bidsCancelSuccess)),
      );
      return;
    }
    messenger.showSnackBar(
      SnackBar(content: Text(result.error ?? context.l10n.bidsCancelError)),
    );
  }

  void _showBidDetails(jobv1.Bid bid, jobv1.Job? job) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
        child: _BidDetailsDialog(
          bid: bid,
          job: job,
          onChat: bid.conversationId.isNotEmpty
              ? () => _openChat(bid, job)
              : null,
        ),
      ),
    );
  }

  void _openChat(jobv1.Bid bid, jobv1.Job? job) {
    final posterAsync = ref.read(viewerProfileProvider(job?.posterId ?? ''));
    final poster = posterAsync.maybeWhen(data: (p) => p, orElse: () => null);

    context.push(
      AppRoutes.chat,
      extra: {
        'conversationId': bid.conversationId,
        'otherUserId': job?.posterId,
        'userName':
            poster?.displayName ?? (job?.poster.displayName ?? 'Employer'),
        'userAvatar': poster?.avatarUrl ?? job?.poster.avatarUrl,
        'jobId': bid.jobId,
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final bidsState = ref.watch(myBidsProvider);
    final bidNotifier = ref.read(myBidsProvider.notifier);
    final quotaAsync = ref.watch(bidQuotaProvider);

    final quotaLabel = quotaAsync.maybeWhen(
      data: (result) {
        if (result != null && !result.isSuccess) {
          return context.l10n.bidsQuotaUnavailable;
        }
        final quota = result?.data?.quota;
        if (quota == null) return '--/-- Left';
        return context.l10n.bidsLeft(quota.remaining, quota.dailyLimit);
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
          context.l10n.bidHistory,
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
      body: SafeArea(
        child: RefreshIndicator(
          color: AppColors.primary,
          onRefresh: () async {
            ref.invalidate(bidQuotaProvider);
            await ref.read(myBidsProvider.notifier).refresh();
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
                      _FilterPill(
                        label: context.l10n.bidHistoryAll,
                        isSelected: bidsState.selectedTab == MyBidsTab.all,
                        onTap: () => bidNotifier.switchTab(MyBidsTab.all),
                      ),
                      const SizedBox(width: 8),
                      _FilterPill(
                        label: context.l10n.bidHistoryHired,
                        isSelected: bidsState.selectedTab == MyBidsTab.hired,
                        onTap: () => bidNotifier.switchTab(MyBidsTab.hired),
                      ),
                      const SizedBox(width: 8),
                      _FilterPill(
                        label: context.l10n.bidHistoryPending,
                        isSelected: bidsState.selectedTab == MyBidsTab.pending,
                        onTap: () => bidNotifier.switchTab(MyBidsTab.pending),
                      ),
                      const SizedBox(width: 8),
                      _FilterPill(
                        label: context.l10n.bidHistoryRejected,
                        isSelected: bidsState.selectedTab == MyBidsTab.rejected,
                        onTap: () => bidNotifier.switchTab(MyBidsTab.rejected),
                      ),
                    ],
                  ),
                ),
              ),
              Expanded(
                child: _buildBody(
                  context,
                  bidsState: bidsState,
                  scrollController: _scrollController,
                  onRetry: () => bidNotifier.refresh(),
                  onCancelBid: _confirmCancelBid,
                  onViewDetails: _showBidDetails,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

Widget _buildBody(
  BuildContext context, {
  required MyBidsState bidsState,
  required ScrollController scrollController,
  required Future<void> Function() onRetry,
  required Future<void> Function(jobv1.Bid bid) onCancelBid,
  required void Function(jobv1.Bid bid, jobv1.Job? job) onViewDetails,
}) {
  if (bidsState.isLoading && bidsState.visibleBids.isEmpty) {
    return const Center(
      child: CircularProgressIndicator(color: AppColors.primary),
    );
  }

  if (bidsState.error != null && bidsState.visibleBids.isEmpty) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              bidsState.error!,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Color(0xFF4F4F4F)),
            ),
            const SizedBox(height: 12),
            TextButton(
              onPressed: () => onRetry(),
              child: Text(context.l10n.retry),
            ),
          ],
        ),
      ),
    );
  }

  if (bidsState.visibleBids.isEmpty) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: const Color(0xFFF8F9FA),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Iconsax.note_2_copy,
              size: 48,
              color: const Color(0xFFADB5BD),
            ),
          ),
          const SizedBox(height: 24),
          Text(
            context.l10n.bidsNoBids,
            style: const TextStyle(
              color: Color(0xFF212529),
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 48),
            child: Text(
              "You haven't placed any bids yet. Explore jobs and start bidding!",
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Color(0xFF6C757D),
                fontSize: 14,
                fontWeight: FontWeight.w400,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }

  return ListView.builder(
    controller: scrollController,
    padding: const EdgeInsets.only(
      left: AppSpacing.pagePaddingHorizontal,
      right: AppSpacing.pagePaddingHorizontal,
      bottom: AppSpacing.xl,
    ),
    itemCount: bidsState.visibleBids.length + (bidsState.hasMore ? 1 : 0),
    itemBuilder: (context, index) {
      if (index >= bidsState.visibleBids.length) {
        if (!bidsState.isLoadingMore) return const SizedBox.shrink();
        return const Padding(
          padding: EdgeInsets.all(16),
          child: Center(
            child: CircularProgressIndicator(color: AppColors.primary),
          ),
        );
      }

      final bid = bidsState.visibleBids[index];
      return Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: _BidCard(
          bid: bid,
          isCancelling: bidsState.withdrawingBidIds.contains(bid.id),
          onCancel: () => onCancelBid(bid),
          onViewDetails: bid.jobId.isEmpty
              ? null
              : (job) => onViewDetails(bid, job),
        ),
      );
    },
  );
}

class _FilterPill extends StatelessWidget {
  const _FilterPill({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary : Colors.white,
          borderRadius: BorderRadius.circular(100),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: 0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ]
              : null,
          border: Border.all(
            color: isSelected ? AppColors.primary : const Color(0xFFE0E0E0),
            width: 1,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            color: isSelected ? Colors.white : const Color(0xFF616161),
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

class _BidCard extends ConsumerWidget {
  const _BidCard({
    required this.bid,
    required this.isCancelling,
    required this.onCancel,
    required this.onViewDetails,
  });

  final jobv1.Bid bid;
  final bool isCancelling;
  final VoidCallback onCancel;
  final void Function(jobv1.Job? job)? onViewDetails;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final statusUi = _statusMeta(context, bid.status);
    final createdAt = _createdAtFromBid(bid);
    final relative = _relativeTime(context, createdAt);
    final canCancel = ref.read(myBidsProvider.notifier).canWithdraw(bid.status);
    final jobAsync = bid.jobId.isEmpty
        ? null
        : ref.watch(jobDetailProvider(bid.jobId));
    final jobResult = jobAsync?.maybeWhen(
      data: (result) => result,
      orElse: () => null,
    );
    final job = (jobResult != null && jobResult.isSuccess)
        ? jobResult.data?.job
        : null;
    final showAcceptedPrice =
        (bid.status == jobv1.BidStatus.BID_STATUS_HIRED ||
            bid.status == jobv1.BidStatus.BID_STATUS_ACCEPTED) &&
        job != null &&
        job.acceptedPrice.toInt() > 0;
    final effectiveAmount = showAcceptedPrice
        ? job.acceptedPrice.toInt()
        : bid.amount.toInt();
    final amountText = '\u20b9$effectiveAmount';
    final videoId = (job?.videoId ?? '').trim();
    final title = (job?.title ?? '').trim().isNotEmpty
        ? job!.title
        : (bid.jobId.isEmpty
              ? 'Job'
              : 'Job ${bid.jobId.length > 8 ? bid.jobId.substring(0, 8) : bid.jobId}');
    final thumbAsync = videoId.isEmpty
        ? null
        : ref.watch(singleVideoForShareProvider(videoId));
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
                onTap: videoId.isEmpty
                    ? null
                    : () => context.push(
                        AppRoutes.chatSharedVideoFeedWith(videoId),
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
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Expanded(
                          child: Text(
                            title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontFamily: AppTypography.headingFontFamily,
                              fontSize: 18,
                              fontWeight: FontWeight.w500,
                              color: Color(0xFF1A1A1A),
                              height: 1.5,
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
                          style: const TextStyle(
                            fontFamily: AppTypography.headingFontFamily,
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
                          style: const TextStyle(
                            fontFamily: AppTypography.bodyFontFamily,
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
                  textStyle: const TextStyle(
                    fontFamily: AppTypography.bodyFontFamily,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    height: 1.5,
                    letterSpacing: 0.42, // 3% of 14px
                    decoration: TextDecoration.underline,
                  ),
                ),
                onPressed: () => onViewDetails?.call(job),
                child: Text(context.l10n.bidsViewDetails),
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
                            ? context.l10n.bidsCancelling
                            : context.l10n.bidsCancelBid,
                        style: const TextStyle(
                          fontFamily: AppTypography.bodyFontFamily,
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

DateTime _createdAtFromBid(jobv1.Bid bid) {
  final createdAtSec = bid.createdAt.toInt();
  if (createdAtSec <= 0) return DateTime.now().toUtc();
  return DateTime.fromMillisecondsSinceEpoch(createdAtSec * 1000, isUtc: true);
}

String _relativeTime(BuildContext context, DateTime createdAtUtc) {
  final diff = DateTime.now().toUtc().difference(createdAtUtc);
  if (diff.inMinutes < 1) return context.l10n.bidsTimeJustNow;
  if (diff.inMinutes < 60) {
    return context.l10n.bidsTimeMinsAgo(diff.inMinutes);
  }
  if (diff.inHours < 24) {
    return context.l10n.bidsTimeHrsAgo(diff.inHours);
  }
  return context.l10n.bidsTimeDaysAgo(diff.inDays);
}

_StatusUi _statusMeta(BuildContext context, jobv1.BidStatus status) {
  final l10n = context.l10n;
  switch (status) {
    case jobv1.BidStatus.BID_STATUS_PENDING:
      return _StatusUi(
        l10n.bidsStatusPending,
        const Color(0xFFFFF3ED),
        const Color(0xFFF16D34),
      );
    case jobv1.BidStatus.BID_STATUS_ACCEPTED:
      return _StatusUi(
        l10n.bidsStatusAccepted,
        const Color(0xFFECFDF3),
        const Color(0xFF027A48),
      );
    case jobv1.BidStatus.BID_STATUS_REJECTED:
      return _StatusUi(
        l10n.bidsStatusRejected,
        const Color(0xFFFEECEC),
        const Color(0xFFCF2E2E),
      );
    case jobv1.BidStatus.BID_STATUS_WITHDRAWN:
      return _StatusUi(
        l10n.bidsStatusWithdrawn,
        const Color(0xFFF2F4F7),
        const Color(0xFF667085),
      );
    case jobv1.BidStatus.BID_STATUS_HIRED:
      return _StatusUi(
        l10n.bidsStatusHired,
        const Color(0xFFE6F4EA),
        const Color(0xFF1E8E3E),
      );
    case jobv1.BidStatus.BID_STATUS_UNSPECIFIED:
      return _StatusUi(
        l10n.bidsStatusUnknown,
        const Color(0xFFF2F4F7),
        const Color(0xFF667085),
      );
  }
  return _StatusUi(
    l10n.bidsStatusUnknown,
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

class _BidDetailsDialog extends ConsumerStatefulWidget {
  const _BidDetailsDialog({required this.bid, required this.job, this.onChat});

  final jobv1.Bid bid;
  final jobv1.Job? job;
  final VoidCallback? onChat;

  @override
  ConsumerState<_BidDetailsDialog> createState() => _BidDetailsDialogState();
}

class _BidDetailsDialogState extends ConsumerState<_BidDetailsDialog> {
  final ScrollController _descriptionController = ScrollController();

  @override
  void dispose() {
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bid = widget.bid;
    final job = widget.job;
    final onChat = widget.onChat;
    if (job == null) {
      return Container(
        height: 200,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(32),
        ),
        child: const Center(child: CircularProgressIndicator()),
      );
    }

    final statusUi = _statusMeta(context, bid.status);
    final createdAt = _createdAtFromBid(bid);
    final relative = _relativeTime(context, createdAt);
    final locale = Localizations.localeOf(context).toString();
    final dateStr = DateFormat.yMMMd(locale).format(createdAt);

    final posterAsync = ref.watch(viewerProfileProvider(job.posterId));
    final poster = posterAsync.maybeWhen(data: (p) => p, orElse: () => null);

    final ratingDouble = double.tryParse(poster?.rating ?? '0') ?? 0.0;

    final videoId = (job.videoId).trim();
    final thumbAsync = videoId.isEmpty
        ? null
        : ref.watch(singleVideoForShareProvider(videoId));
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
                        job.title,
                        style: const TextStyle(
                          fontFamily: AppTypography.headingFontFamily,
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

                // Poster Profile
                GestureDetector(
                  onTap: () =>
                      context.push(AppRoutes.viewProfileWithUser(job.posterId)),
                  behavior: HitTestBehavior.opaque,
                  child: Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(100),
                        child: VihiImage(
                          url: poster?.avatarUrl ?? '',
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
                              poster?.displayName ?? 'Employer',
                              style: const TextStyle(
                                fontFamily: AppTypography.bodyFontFamily,
                                fontSize: 16,
                                fontWeight: FontWeight.w900,
                                color: Color(0xFF000000),
                                height: 1.6,
                                letterSpacing: 0.96, // 6% of 16px
                              ),
                            ),
                            Text(
                              context.l10n.bidDetailsEmployer,
                              style: const TextStyle(
                                fontFamily: AppTypography.bodyFontFamily,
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
                      if (poster != null && ratingDouble > 0)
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
                                style: const TextStyle(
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

                // Bid Amount Highlights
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
                        context.l10n.bidDetailsYourAmount,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontFamily: AppTypography.bodyFontFamily,
                          fontSize: 12,
                          fontWeight: FontWeight.w400,
                          color: Color(0xFF616161),
                          height: 1.4,
                          letterSpacing: 0.6, // 5% of 12px
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '\u20b9${bid.amount.toInt()}',
                        style: const TextStyle(
                          fontFamily: AppTypography.headingFontFamily,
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
                      style: const TextStyle(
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
                        context.l10n.bidDetailsSubmittedAt(relative),
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: Color(0xFF6C757D),
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 20),

                // Job Description Container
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
                        onTap: videoId.isEmpty
                            ? null
                            : () => context.push(
                                AppRoutes.chatSharedVideoFeedWith(videoId),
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
                                  context.l10n.bidDetailsJobDescription
                                      .toUpperCase(),
                                  style: const TextStyle(
                                    fontFamily: AppTypography.bodyFontFamily,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                    color: Color(0xFF1A1A1A),
                                    letterSpacing: 0.5,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  () {
                                    final desc = job.description.trim();
                                    final title = job.title.trim();
                                    if (desc.startsWith(title) &&
                                        desc.length > title.length) {
                                      final cleaned = desc
                                          .substring(title.length)
                                          .trim();
                                      if (cleaned.isNotEmpty) return cleaned;
                                    }
                                    return job.description.isNotEmpty
                                        ? job.description
                                        : 'No description provided.';
                                  }(),
                                  style: const TextStyle(
                                    fontFamily: AppTypography.bodyFontFamily,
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
                if (bid.status == jobv1.BidStatus.BID_STATUS_REJECTED) ...[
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
                            context.l10n.bidDetailsRejectedMessage,
                            style: const TextStyle(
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
                if (bid.status == jobv1.BidStatus.BID_STATUS_HIRED ||
                    bid.status == jobv1.BidStatus.BID_STATUS_ACCEPTED) ...[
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
                        context.l10n.bidDetailsChatWithClient,
                        style: const TextStyle(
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
