import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:vihi_api/job/v1/job.pb.dart' as jobv1;

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/util/safe_url.dart';
import '../../../../shared/widgets/vihi_image.dart';
import '../../../feed/presentation/providers/feed_providers.dart';
import '../../../job/presentation/providers/job_providers.dart';
import '../../../../app.dart';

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
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: const Text(
            'Cancel this Bid?',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
          ),
          content: const Text(
            'Are you sure you want to cancel this bid? This action cannot be undone.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Keep Bid'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(context).pop(true),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
              ),
              child: const Text('Confirm Cancel'),
            ),
          ],
        );
      },
    );

    if (shouldCancel != true || !mounted) return;
    final result = await notifier.withdrawBid(bid.id);
    if (!mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    if (result.isSuccess) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Bid cancelled successfully')),
      );
      return;
    }
    messenger.showSnackBar(
      SnackBar(content: Text(result.error ?? 'Failed to cancel bid')),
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
          return 'Quota unavailable';
        }
        final quota = result?.data?.quota;
        if (quota == null) return '--/-- Left';
        return '${quota.remaining}/${quota.dailyLimit} Left';
      },
      loading: () => '.../... Left',
      orElse: () => '--/-- Left',
    );

    return Scaffold(
      backgroundColor: AppColors.backgroundSecondary,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Iconsax.arrow_left_2_copy, color: Colors.black),
          onPressed: () => context.pop(),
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
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF3ED),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  quotaLabel,
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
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
                  onViewDetails: (jobId) =>
                      context.push(AppRoutes.jobDetailWith(jobId)),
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
  required void Function(String jobId) onViewDetails,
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
            TextButton(onPressed: () => onRetry(), child: const Text('Retry')),
          ],
        ),
      ),
    );
  }

  if (bidsState.visibleBids.isEmpty) {
    return const Center(
      child: Text(
        'No bids yet.',
        style: TextStyle(color: Color(0xFF6C757D), fontSize: 15),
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
              : () => onViewDetails(bid.jobId),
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
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? AppColors.primary : const Color(0xFFAAAAAA),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 14,
            color: isSelected ? AppColors.primary : const Color(0xFF6C757D),
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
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
  final VoidCallback? onViewDetails;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final statusUi = _statusMeta(bid.status);
    final createdAt = _createdAtFromBid(bid);
    final relative = _relativeTime(createdAt);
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
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 10),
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
                  borderRadius: BorderRadius.circular(12),
                  child: SizedBox(
                    height: 64,
                    width: 56,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        if (thumbnailUrl != null)
                          VihiImage(
                            url: thumbnailUrl,
                            fit: BoxFit.cover,
                          )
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
                            child: const Icon(
                              Icons.play_arrow_rounded,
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
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 31 / 2,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF202124),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: statusUi.background,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            statusUi.label,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: statusUi.foreground,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      amountText,
                      style: const TextStyle(
                        fontSize: 31 / 2,
                        fontWeight: FontWeight.w700,
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Align(
                      alignment: Alignment.centerRight,
                      child: Text(
                        relative,
                        style: const TextStyle(
                          fontSize: 12,
                          color: Color(0xFF6C757D),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          const Divider(height: 1, color: Color(0xFFE9ECEF)),
          const SizedBox(height: 8),
          Row(
            children: [
              TextButton(
                style: TextButton.styleFrom(
                  padding: EdgeInsets.zero,
                  minimumSize: const Size(0, 24),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                onPressed: onViewDetails,
                child: const Text('View Details'),
              ),
              const Spacer(),
              if (canCancel)
                TextButton.icon(
                  onPressed: isCancelling ? null : onCancel,
                  style: TextButton.styleFrom(
                    foregroundColor: const Color(0xFFCF2E2E),
                    padding: EdgeInsets.zero,
                    minimumSize: const Size(0, 24),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  icon: isCancelling
                      ? const SizedBox(
                          height: 13,
                          width: 13,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Iconsax.close_circle_copy, size: 14),
                  label: Text(isCancelling ? 'Cancelling...' : 'Cancel Bid'),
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

String _relativeTime(DateTime createdAtUtc) {
  final diff = DateTime.now().toUtc().difference(createdAtUtc);
  if (diff.inMinutes < 1) return 'Just now';
  if (diff.inMinutes < 60) return '${diff.inMinutes} mins ago';
  if (diff.inHours < 24) return '${diff.inHours} hrs ago';
  return '${diff.inDays} days ago';
}

_StatusUi _statusMeta(jobv1.BidStatus status) {
  switch (status) {
    case jobv1.BidStatus.BID_STATUS_PENDING:
      return const _StatusUi('PENDING', Color(0xFFFFF3ED), Color(0xFFF16D34));
    case jobv1.BidStatus.BID_STATUS_ACCEPTED:
      return const _StatusUi('ACCEPTED', Color(0xFFECFDF3), Color(0xFF027A48));
    case jobv1.BidStatus.BID_STATUS_REJECTED:
      return const _StatusUi('REJECTED', Color(0xFFFEECEC), Color(0xFFCF2E2E));
    case jobv1.BidStatus.BID_STATUS_WITHDRAWN:
      return const _StatusUi('WITHDRAWN', Color(0xFFF2F4F7), Color(0xFF667085));
    case jobv1.BidStatus.BID_STATUS_HIRED:
      return const _StatusUi('HIRED', Color(0xFFEAF2FF), Color(0xFF155EEF));
    case jobv1.BidStatus.BID_STATUS_UNSPECIFIED:
      return const _StatusUi('UNKNOWN', Color(0xFFF2F4F7), Color(0xFF667085));
  }
  return const _StatusUi('UNKNOWN', Color(0xFFF2F4F7), Color(0xFF667085));
}

class _StatusUi {
  const _StatusUi(this.label, this.background, this.foreground);

  final String label;
  final Color background;
  final Color foreground;
}
