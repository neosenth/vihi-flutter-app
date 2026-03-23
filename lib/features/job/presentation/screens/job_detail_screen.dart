import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:vihi_api/job/v1/job.pb.dart' as jobv1;

import '../../../../core/router/app_routes.dart';
import 'package:intl/intl.dart';
import '../../../../core/util/safe_url.dart';
import '../../../../shared/providers/auth_state_provider.dart';
import '../../../../shared/widgets/vihi_image.dart';
import '../../data/repositories/job_repository.dart';
import '../providers/job_providers.dart';
import '../../../../app.dart';

/// Job detail screen: shows job info and allows placing a bid (or viewing bids if poster).
class JobDetailScreen extends ConsumerStatefulWidget {
  const JobDetailScreen({
    super.key,
    required this.jobId,
    this.isBottomSheet = false,
    this.forceDarkMode = false,
  });

  final String jobId;
  final bool isBottomSheet;
  final bool forceDarkMode;

  static void showSheet(BuildContext context, String jobId, {bool forceDarkMode = false}) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      useRootNavigator: true,
      builder: (context) => _JobDetailSheet(jobId: jobId, forceDarkMode: forceDarkMode),
    );
  }

  @override
  ConsumerState<JobDetailScreen> createState() => _JobDetailScreenState();
}

class _JobDetailScreenState extends ConsumerState<JobDetailScreen> {
  @override
  Widget build(BuildContext context) {
    final jobAsync = ref.watch(jobDetailProvider(widget.jobId));
    final bidsAsync = ref.watch(jobBidsProvider(widget.jobId));
    final auth = ref.watch(authStateProvider).value;

    final isDark =
        widget.forceDarkMode || Theme.of(context).brightness == Brightness.dark;

    Widget content = Scaffold(
      backgroundColor: widget.isBottomSheet ? Colors.transparent : null,
      appBar: widget.isBottomSheet
          ? null
          : AppBar(
              leading: IconButton(
                icon: const Icon(Iconsax.arrow_left_2_copy),
                onPressed: () => context.pop(),
              ),
              title: Text(context.l10n.jobDetailTitle),
            ),
      body: jobAsync.when(
        data: (result) {
          if (result == null || !result.isSuccess || result.data?.job == null) {
            return Center(
              child: Text(
                result?.error ?? context.l10n.jobNotFound,
                textAlign: TextAlign.center,
              ),
            );
          }
          final response = result.data as jobv1.GetJobResponse;
          final job = response.job;
          final isPoster = auth?.user?.id == job.posterId;

          return SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Title and Urgency Badge
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        job.title,
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 24,
                          fontWeight: FontWeight.w600,
                          color: isDark ? Colors.white : const Color(0xFF1F2937),
                          height: 1.4,
                        ),
                      ),
                    ),
                    if (job.urgency != jobv1.JobUrgency.JOB_URGENCY_UNSPECIFIED) ...[
                      const SizedBox(width: 12),
                      _UrgentBadge(),
                    ],
                  ],
                ),
                const SizedBox(height: 32),

                // Job Description Header
                Text(
                  context.l10n.bidDetailsJobDescription.toUpperCase(),
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: isDark ? Colors.white : const Color(0xFF374151),
                    letterSpacing: 0.5,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  job.description.trim().startsWith(job.title.trim())
                      ? job.description
                          .trim()
                          .substring(job.title.trim().length)
                          .trim()
                      : job.description,
                  style: TextStyle(
                    fontSize: 16,
                    color: isDark ? Colors.white : const Color(0xFF4B5563),
                    height: 1.6,
                    fontStyle: FontStyle.italic,
                  ),
                ),
                const SizedBox(height: 32),

                // Location and Time
                Row(
                  children: [
                    Expanded(
                      child: _InfoTag(
                        icon: Iconsax.location_copy,
                        label: job.locationName.isNotEmpty
                            ? job.locationName
                            : 'N/A',
                      ),
                    ),
                    const SizedBox(width: 12),
                    _InfoTag(
                      icon: Iconsax.clock_copy,
                      label: _relativeTime(job.createdAt.toInt()),
                    ),
                  ],
                ),
                const SizedBox(height: 40),

                // Bids Summary Box (for professionals) or Bids List (for posters)
                if (!isPoster) ...[
                  _BidsSummaryBox(
                    bidCount: job.totalBidCount,
                    bidders: bidsAsync.maybeWhen(
                      data: (r) =>
                          r?.data?.bids
                              .map((b) => b.bidder)
                              .take(3)
                              .toList() ??
                          [],
                      orElse: () => [],
                    ),
                  ),
                ] else ...[
                  Text(
                    context.l10n.bidsSectionTitle,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                      color: isDark ? Colors.white : const Color(0xFF1F2937),
                    ),
                  ),
                  const SizedBox(height: 16),
                  bidsAsync.when(
                    data: (bidsResult) {
                      if (bidsResult == null || !bidsResult.isSuccess) {
                        return Text(
                          bidsResult?.error ?? context.l10n.couldNotLoadBids,
                          style: Theme.of(context).textTheme.bodySmall,
                        );
                      }
                      final bids =
                          (bidsResult.data as jobv1.GetJobBidsResponse).bids;
                      if (bids.isEmpty) {
                        return Text(
                          context.l10n.bidsNoBids,
                          style: Theme.of(context).textTheme.bodyMedium,
                        );
                      }
                      return Column(
                        children: bids
                            .map(
                              (bid) => _BidTile(
                                bid: bid,
                                acceptedPrice: job.acceptedPrice.toInt(),
                                onAccept: () => _acceptBid(bid.id),
                                onReject: () => _rejectBid(bid.id),
                                onHire: () => _hireBidder(bid.id, bid),
                                onChat: bid.conversationId.isNotEmpty
                                    ? () => _openChat(bid)
                                    : null,
                              ),
                            )
                            .toList(),
                      );
                    },
                    loading:
                        () => const Center(child: CircularProgressIndicator()),
                    error: (e, _) => Text(e.toString()),
                  ),
                ],
                const SizedBox(height: 48),
              ],
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(child: Text(err.toString())),
      ),
    );

    if (widget.forceDarkMode) {
      return Theme(
        data: ThemeData.dark(),
        child: content,
      );
    }
    return content;
  }

  String _relativeTime(int timestampMs) {
    if (timestampMs == 0) return 'Just now';
    final now = DateTime.now();
    final date = DateTime.fromMillisecondsSinceEpoch(timestampMs);
    final diff = now.difference(date);

    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours} hours ago';
    if (diff.inDays < 7) return '${diff.inDays}d ago';
    return DateFormat('MMM d').format(date);
  }

  Future<void> _acceptBid(String bidId) async {
    final repo = ref.read(jobRepositoryProvider);
    final result = await repo.acceptBid(bidId: bidId);
    if (!mounted) return;
    if (result.isSuccess && result.data != null) {
      final response = result.data as jobv1.AcceptBidResponse;
      ref.invalidate(jobDetailProvider(widget.jobId));
      ref.invalidate(jobBidsProvider(widget.jobId));
      ref.invalidate(myBidsProvider);
      ref.invalidate(bidQuotaProvider);
      if (response.conversationId.isNotEmpty && response.bid.hasBidder()) {
        context.push(
          AppRoutes.chat,
          extra: {
            'conversationId': response.conversationId,
            'otherUserId': response.bid.bidderId,
            'userName': response.bid.bidder.displayName.isNotEmpty
                ? response.bid.bidder.displayName
                : response.bid.bidder.username,
            'userAvatar': response.bid.bidder.avatarUrl,
            'jobId': widget.jobId,
          },
        );
      }
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(context.l10n.bidAcceptedMessage)));
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(result.error ?? context.l10n.failedToAcceptBid)),
      );
    }
  }

  Future<void> _rejectBid(String bidId) async {
    final repo = ref.read(jobRepositoryProvider);
    final result = await repo.rejectBid(bidId: bidId);
    if (!mounted) return;
    ref.invalidate(jobDetailProvider(widget.jobId));
    ref.invalidate(jobBidsProvider(widget.jobId));
    ref.invalidate(myBidsProvider);
    ref.invalidate(bidQuotaProvider);
    if (result.isSuccess) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(context.l10n.bidRejectedMessage)));
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(result.error ?? context.l10n.failedToRejectBid)),
      );
    }
  }

  Future<void> _hireBidder(String bidId, jobv1.Bid bid) async {
    final repo = ref.read(jobRepositoryProvider);
    final result = await repo.hireBidder(bidId: bidId);
    if (!mounted) return;
    if (result.isSuccess && result.data != null) {
      final response = result.data as jobv1.HireBidderResponse;
      ref.invalidate(jobDetailProvider(widget.jobId));
      ref.invalidate(jobBidsProvider(widget.jobId));
      ref.invalidate(myBidsProvider);
      ref.invalidate(bidQuotaProvider);
      if (response.conversationId.isNotEmpty) {
        context.push(
          AppRoutes.chat,
          extra: {
            'conversationId': response.conversationId,
            'otherUserId': response.bid.bidderId,
            'userName': response.bid.hasBidder()
                ? (response.bid.bidder.displayName.isNotEmpty
                      ? response.bid.bidder.displayName
                      : response.bid.bidder.username)
                : null,
            'userAvatar': response.bid.hasBidder()
                ? response.bid.bidder.avatarUrl
                : null,
            'jobId': widget.jobId,
          },
        );
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.l10n.hiredSuccessMessage),
        ),
      );
    } else {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(result.error ?? context.l10n.failedToHire)));
    }
  }

  void _openChat(jobv1.Bid bid) {
    context.push(
      AppRoutes.chat,
      extra: {
        'conversationId': bid.conversationId,
        'otherUserId': bid.bidderId,
        'userName': bid.hasBidder()
            ? (bid.bidder.displayName.isNotEmpty
                  ? bid.bidder.displayName
                  : bid.bidder.username)
            : null,
        'userAvatar': bid.hasBidder() ? bid.bidder.avatarUrl : null,
        'jobId': widget.jobId,
      },
    );
  }
}

class _BidTile extends StatelessWidget {
  const _BidTile({
    required this.bid,
    required this.acceptedPrice,
    required this.onAccept,
    required this.onReject,
    required this.onHire,
    this.onChat,
  });

  final jobv1.Bid bid;
  final int acceptedPrice;
  final VoidCallback onAccept;
  final VoidCallback onReject;
  final VoidCallback onHire;
  final VoidCallback? onChat;

  @override
  Widget build(BuildContext context) {
    final status = bid.status;
    final isPending = status == jobv1.BidStatus.BID_STATUS_PENDING;
    final isAccepted = status == jobv1.BidStatus.BID_STATUS_ACCEPTED;
    final isHired = status == jobv1.BidStatus.BID_STATUS_HIRED;

    final bidderName = bid.hasBidder()
        ? (bid.bidder.displayName.isNotEmpty
              ? bid.bidder.displayName
              : bid.bidder.username)
        : context.l10n.bidderLabel;

    final effectiveAmount = (isHired && acceptedPrice > 0)
        ? acceptedPrice
        : bid.amount.toInt();
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 20,
                  backgroundColor: Theme.of(
                    context,
                  ).colorScheme.surfaceContainerHighest,
                  backgroundImage:
                      bid.hasBidder() && bid.bidder.avatarUrl.isNotEmpty
                      ? VihiImage.provider(SafeUrl.sanitizeNetworkUrl(bid.bidder.avatarUrl) ?? '')
                      : null,
                  child: !(bid.hasBidder() && bid.bidder.avatarUrl.isNotEmpty)
                      ? const Icon(
                          Iconsax.user_copy,
                          color: Color(0xFF9CA3AF),
                          size: 20,
                        )
                      : null,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        bidderName,
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        '${bid.currency.isNotEmpty ? bid.currency : 'INR'} $effectiveAmount',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Theme.of(
                      context,
                    ).colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    _bidStatusLabel(context, status),
                    style: Theme.of(context).textTheme.labelSmall,
                  ),
                ),
              ],
            ),
            if (bid.pitch.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                bid.pitch,
                style: Theme.of(context).textTheme.bodySmall,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
            if (isPending || isAccepted || isHired) ...[
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: [
                  if (isPending) ...[
                    FilledButton.tonal(
                      onPressed: onAccept,
                      child: Text(context.l10n.jobDetailsAccept),
                    ),
                    OutlinedButton(
                      onPressed: onReject,
                      child: Text(context.l10n.jobDetailsReject),
                    ),
                  ],
                  if (isAccepted)
                    FilledButton(
                      onPressed: onHire,
                      child: Text(context.l10n.jobDetailsHire),
                    ),
                  if ((isAccepted || isHired) && onChat != null)
                    FilledButton.icon(
                      onPressed: onChat,
                      icon: const Icon(Iconsax.message_text_1_copy, size: 18),
                      label: Text(context.l10n.chatAction),
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  String _bidStatusLabel(BuildContext context, jobv1.BidStatus status) {
    switch (status) {
      case jobv1.BidStatus.BID_STATUS_PENDING:
        return context.l10n.bidsStatusPending;
      case jobv1.BidStatus.BID_STATUS_ACCEPTED:
        return context.l10n.bidsStatusAccepted;
      case jobv1.BidStatus.BID_STATUS_REJECTED:
        return context.l10n.bidsStatusRejected;
      case jobv1.BidStatus.BID_STATUS_HIRED:
        return context.l10n.bidsStatusHired;
      case jobv1.BidStatus.BID_STATUS_WITHDRAWN:
        return context.l10n.bidsStatusWithdrawn;
      default:
        return '—';
    }
  }
}


class _UrgentBadge extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFFE53935),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.error_outline_rounded, color: Colors.white, size: 14),
          const SizedBox(width: 6),
          const Text(
            'Urgent',
            style: TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoTag extends StatelessWidget {
  const _InfoTag({required this.icon, required this.label});
  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: isDark ? Colors.white12 : const Color(0xFFF9FAFB),
        borderRadius: BorderRadius.circular(100),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18, color: isDark ? Colors.white70 : const Color(0xFF4B5563)),
          const SizedBox(width: 10),
          Flexible(
            child: Text(
              label,
              style: TextStyle(
                color: isDark ? Colors.white : const Color(0xFF1F2937),
                fontSize: 14,
                fontWeight: FontWeight.w700,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}

class _BidsSummaryBox extends StatelessWidget {
  const _BidsSummaryBox({required this.bidCount, required this.bidders});
  final int bidCount;
  final List<dynamic> bidders;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF2D2D2D) : const Color(0xFFFFF7F2),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: isDark ? Colors.white38 : const Color(0xFFFFEAD9)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (bidders.isNotEmpty) ...[
                _AvatarsStack(bidders: bidders, totalCount: bidCount),
                const SizedBox(width: 12),
              ],
              if (bidders.isEmpty && bidCount > 0)
                Container(
                  width: 32,
                  height: 32,
                  decoration: const BoxDecoration(
                    color: Color(0xFFFF7A51),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Iconsax.tag, color: Colors.white, size: 16),
                ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            bidCount > 0
                ? '$bidCount professionals have placed bids'
                : 'No bids placed yet',
            style: TextStyle(
              color: isDark ? Colors.white : const Color(0xFF111827),
              fontSize: 18,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.2,
            ),
          ),
        ],
      ),
    );
  }
}

class _AvatarsStack extends StatelessWidget {
  const _AvatarsStack({required this.bidders, required this.totalCount});
  final List<dynamic> bidders;
  final int totalCount;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final displayBidders = bidders.take(3).toList();
    final extra = totalCount - displayBidders.length;
    final double stackWidth = displayBidders.isEmpty
        ? 0
        : displayBidders.length * 28.0 + (extra > 0 ? 40.0 : 12.0);

    return SizedBox(
      height: 40,
      width: stackWidth,
      child: Stack(
        children: [
          for (int i = 0; i < displayBidders.length; i++)
            Positioned(
              left: i * 28.0,
              child: Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: isDark ? const Color(0xFF2D2D2D) : Colors.white,
                    width: 2,
                  ),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(100),
                  child: (displayBidders[i].avatarUrl != null && displayBidders[i].avatarUrl.isNotEmpty)
                      ? VihiImage(
                          url: SafeUrl.sanitizeNetworkUrl(displayBidders[i].avatarUrl) ?? '',
                          width: 36,
                          height: 36,
                          fit: BoxFit.cover,
                        )
                      : Container(
                          width: 36,
                          height: 36,
                          color: isDark ? Colors.white24 : const Color(0xFFF3F4F6),
                          child: Center(
                            child: Icon(
                              Iconsax.user_copy,
                              color: isDark ? Colors.white : const Color(0xFF9CA3AF),
                              size: 20,
                            ),
                          ),
                        ),
                ),
              ),
            ),
          if (extra > 0)
            Positioned(
              left: displayBidders.length * 28.0,
              child: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: isDark ? Colors.white10 : Colors.white,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: isDark ? const Color(0xFF2D2D2D) : Colors.white,
                    width: 2,
                  ),
                ),
                child: Center(
                  child: Text(
                    '+$extra',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      color: isDark ? Colors.white70 : const Color(0xFF6B7280),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _JobDetailSheet extends ConsumerWidget {
  const _JobDetailSheet({required this.jobId, this.forceDarkMode = false});
  final String jobId;
  final bool forceDarkMode;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = forceDarkMode || Theme.of(context).brightness == Brightness.dark;
    return Container(
      height: MediaQuery.of(context).size.height * 0.75,
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(28),
          topRight: Radius.circular(28),
        ),
      ),
      child: Column(
        children: [
          const SizedBox(height: 12),
          Container(
            width: 32,
            height: 4,
            decoration: BoxDecoration(
              color: isDark ? Colors.white24 : Colors.black12,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: JobDetailScreen(
              jobId: jobId, 
              isBottomSheet: true,
              forceDarkMode: forceDarkMode,
            ),
          ),
        ],
      ),
    );
  }
}
