import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:vihi_api/job/v1/job.pb.dart' as jobv1;

import '../../../../core/router/app_routes.dart';
import '../../../../core/util/safe_url.dart';
import '../../../../shared/providers/auth_state_provider.dart';
import '../../../../shared/widgets/vihi_image.dart';
import '../../../feed/domain/feed_video.dart';
import '../../../feed/presentation/providers/feed_providers.dart';
import '../../data/repositories/job_repository.dart';
import '../providers/job_providers.dart';
import '../widgets/place_bid_bottom_sheet.dart';
import '../../../../app.dart';

/// Job detail screen: shows job info and allows placing a bid (or viewing bids if poster).
class JobDetailScreen extends ConsumerStatefulWidget {
  const JobDetailScreen({super.key, required this.jobId});

  final String jobId;

  @override
  ConsumerState<JobDetailScreen> createState() => _JobDetailScreenState();
}

class _JobDetailScreenState extends ConsumerState<JobDetailScreen> {
  @override
  Widget build(BuildContext context) {
    final jobAsync = ref.watch(jobDetailProvider(widget.jobId));
    final bidsAsync = ref.watch(jobBidsProvider(widget.jobId));
    final auth = ref.watch(authStateProvider).value;
    final quotaAsync = ref.watch(bidQuotaProvider);

    return Scaffold(
      appBar: AppBar(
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
          final isOpen = job.status == jobv1.JobStatus.JOB_STATUS_OPEN;

          final videoId = (job.videoId).trim();
          final thumbAsync = videoId.isNotEmpty
              ? ref.watch(singleVideoForShareProvider(videoId))
              : const AsyncValue.data(<FeedVideo>[]);
          final thumbnailUrl = thumbAsync.maybeWhen(
            data: (List<FeedVideo> videos) {
              if (videos.isEmpty) return null;
              final u = videos.first.thumbnailUrl;
              return (u != null && u.isNotEmpty)
                  ? SafeUrl.sanitizeNetworkUrl(u)
                  : null;
            },
            orElse: () => null,
          );

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (videoId.isNotEmpty) ...[
                  GestureDetector(
                    onTap: () => context.push(
                      AppRoutes.chatSharedVideoFeedWith(videoId),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: SizedBox(
                        height: 200,
                        width: double.infinity,
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            if (thumbnailUrl != null)
                              VihiImage(
                                url: thumbnailUrl,
                                fit: BoxFit.cover,
                                errorWidget: (context, url, error) => _videoPlaceholder(),
                              )
                            else
                              _videoPlaceholder(),
                            Center(
                              child: Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: Colors.black.withValues(alpha: 0.5),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Iconsax.play,
                                  color: Colors.white,
                                  size: 32,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
                Text(
                  job.title,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                if (job.description.isNotEmpty &&
                    job.description.trim() != job.title.trim()) ...[
                  const SizedBox(height: 12),
                  Text(
                    job.description.trim().startsWith(job.title.trim())
                        ? job.description
                            .trim()
                            .substring(job.title.trim().length)
                            .trim()
                        : job.description,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
                const SizedBox(height: 16),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _Chip(
                      label: context.l10n.jobBidCount(job.totalBidCount),
                    ),
                    if (job.currency.isNotEmpty &&
                        job.estimatedPrice.toInt() > 0)
                      _Chip(
                        label: '${job.currency} ${job.estimatedPrice.toInt()}',
                      ),
                    if (job.status != jobv1.JobStatus.JOB_STATUS_UNSPECIFIED)
                      _Chip(label: _formatStatus(job.status.name)),
                  ],
                ),
                if (job.tags.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: job.tags
                        .map(
                          (t) => Chip(
                            label: Text(t),
                            materialTapTargetSize:
                                MaterialTapTargetSize.shrinkWrap,
                          ),
                        )
                        .toList(),
                  ),
                ],
                const SizedBox(height: 24),
                if (!isPoster) ...[
                  if (quotaAsync.hasValue && quotaAsync.value!.isSuccess) ...[
                    Text(
                      context.l10n.bidsLeftToday((quotaAsync.value!.data as jobv1.GetMyBidQuotaResponse).quota.remaining.toInt()),
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    const SizedBox(height: 8),
                  ],
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: isOpen
                          ? () => showPlaceBidBottomSheet(
                              context,
                              ref,
                              widget.jobId,
                            )
                          : null,
                      icon: const Icon(Iconsax.tag_copy, size: 20),
                      label: Text(isOpen ? context.l10n.jobBidAction : context.l10n.jobBiddingClosed),
                    ),
                  ),
                ] else ...[
                  const SizedBox(height: 8),
                  Text(
                    context.l10n.bidsSectionTitle,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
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
                    loading: () => const Padding(
                      padding: EdgeInsets.symmetric(vertical: 12),
                      child: Center(
                        child: SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                      ),
                    ),
                    error: (e, _) => Text(
                      e.toString(),
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ),
                ],
              ],
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(child: Text(err.toString())),
      ),
    );
  }

  String _formatStatus(String name) {
    if (name.isEmpty) return '';
    return name.replaceFirst('JOB_STATUS_', '').toLowerCase();
  }

  Widget _videoPlaceholder() {
    return Container(
      color: const Color(0xFFE9ECEF),
      child: const Center(
        child: Icon(Iconsax.video, color: Colors.white54, size: 48),
      ),
    );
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
                      ? VihiImage.provider(bid.bidder.avatarUrl)
                      : null,
                  child: bid.hasBidder() && bid.bidder.avatarUrl.isEmpty
                      ? Text(
                          bidderName.isNotEmpty
                              ? bidderName[0].toUpperCase()
                              : '?',
                          style: Theme.of(context).textTheme.titleMedium,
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

class _Chip extends StatelessWidget {
  const _Chip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Text(label, style: Theme.of(context).textTheme.labelMedium),
    );
  }
}
