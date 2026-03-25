import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../app.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:intl/intl.dart';
import 'package:vihi_api/job/v1/job.pb.dart' as jobv1;

import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/router/app_routes.dart';
import '../../../../../core/util/safe_url.dart';
import '../../../../../shared/widgets/vihi_image.dart';
import '../../../../feed/domain/feed_video.dart';
import '../../../../feed/presentation/providers/feed_providers.dart';

class JobDetailsDialog extends ConsumerWidget {
  final bool isJobCompleted;
  final bool jobInProgress;
  final bool isHired;
  final bool isJobSeeker;
  final VoidCallback onCancelJob;
  final VoidCallback onReject;
  final VoidCallback onStart;
  final VoidCallback onHire;
  final VoidCallback onMarkAsDone;

  /// When provided, uses ribbon data for title, description, location, price, etc.
  final jobv1.ChatJobRibbonItem? ribbonItem;

  /// When false, hides Cancel Job and Mark as Done (e.g. when jobId is unknown).
  final bool hasValidJobContext;

  /// When false, hides Reject and Hire (e.g. when bidId is unknown).
  final bool hasValidBidContext;

  /// When provided, passed to shared video feed for chat context (scroll to other shared videos).
  final String? conversationId;

  const JobDetailsDialog({
    super.key,
    required this.isJobCompleted,
    required this.jobInProgress,
    required this.isHired,
    required this.isJobSeeker,
    required this.onCancelJob,
    required this.onReject,
    required this.onStart,
    required this.onHire,
    required this.onMarkAsDone,
    this.ribbonItem,
    this.hasValidJobContext = true,
    this.hasValidBidContext = true,
    this.conversationId,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      backgroundColor: Colors.white,
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  IconButton(
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(
                      Iconsax.close_circle_copy,
                      color: AppColors.textPrimary,
                      size: 20,
                    ),
                  ),
                ],
              ),
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: Text(
                      (ribbonItem?.title ?? '').trim().isNotEmpty
                          ? ribbonItem!.title
                          : '—',
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                  if (ribbonItem?.isUrgent ?? true) ...[
                    const SizedBox(width: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE53935),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Iconsax.danger_copy,
                            color: Colors.white,
                            size: 10,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            context.l10n.jobDetailsUrgent,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 9,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 16),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _JobVideoThumbnail(
                    videoId: ribbonItem?.videoId ?? '',
                    conversationId: conversationId,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(
                              Iconsax.clock_copy,
                              size: 16,
                              color: AppColors.textPrimary,
                            ),
                            const SizedBox(width: 6),
                            Flexible(
                              child: Text(
                                isJobCompleted
                                    ? context.l10n.jobDetailsJobCompleted
                                    : jobInProgress
                                    ? context.l10n.jobDetailsJobInProgress
                                    : isHired
                                    ? context.l10n.jobDetailsEngineerArriving
                                    : context.l10n.jobDetailsJobStartPending,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          (ribbonItem?.description ?? '').trim().isNotEmpty
                              ? ribbonItem!.description
                              : '—',
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.textSecondary,
                            height: 1.3,
                          ),
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: _buildInfoChip(
                      Iconsax.location_copy,
                      (ribbonItem?.locationName ?? '').trim().isNotEmpty
                          ? ribbonItem!.locationName
                          : '—',
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _buildInfoChip(
                      Iconsax.clock_copy,
                      ribbonItem?.scheduledTime != null &&
                              ribbonItem!.scheduledTime > 0
                          ? DateFormat('MMM d, h:mm a').format(
                              DateTime.fromMillisecondsSinceEpoch(
                                ribbonItem!.scheduledTime.toInt(),
                              ),
                            )
                          : '—',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFE8F5E9),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Iconsax.wallet_3_copy,
                      color: AppColors.success,
                      size: 14,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      _formatPrice(
                        ribbonItem?.price.toInt() ?? 1000,
                        ribbonItem?.currency ?? 'INR',
                      ),
                      style: const TextStyle(
                        color: AppColors.success,
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              if (!isJobCompleted) ...[
                if (!jobInProgress &&
                    (!isJobSeeker || isHired) &&
                    (isHired ? hasValidJobContext : hasValidBidContext))
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () {
                            Navigator.pop(context);
                            if (isHired) {
                              onCancelJob();
                            } else {
                              onReject();
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFD1D5DB),
                            foregroundColor: Colors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20),
                            ),
                            padding: const EdgeInsets.symmetric(vertical: 12),
                          ),
                          child: Text(
                            isHired
                                ? context.l10n.jobDetailsCancelJob
                                : context.l10n.jobDetailsReject,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () {
                            Navigator.pop(context);
                            if (isJobSeeker) {
                              onStart();
                            } else if (isHired) {
                              onStart();
                            } else {
                              onHire();
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: Colors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20),
                            ),
                            padding: const EdgeInsets.symmetric(vertical: 12),
                          ),
                          child: Text(
                            isHired
                                ? context.l10n.continueButton
                                : context.l10n.jobDetailsHire,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                if (hasValidJobContext && jobInProgress && isJobSeeker)
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () {
                            Navigator.pop(context);
                            onCancelJob();
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFD1D5DB),
                            foregroundColor: Colors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20),
                            ),
                            padding: const EdgeInsets.symmetric(vertical: 12),
                          ),
                          child: Text(
                            context.l10n.jobDetailsCancelJob,
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () {
                            Navigator.pop(context);
                            onMarkAsDone();
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF00C853),
                            foregroundColor: Colors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20),
                            ),
                            padding: const EdgeInsets.symmetric(vertical: 12),
                          ),
                          child: Text(
                            context.l10n.jobDetailsMarkAsDone,
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  static String _formatPrice(int pricePaise, String currency) {
    if (currency.toUpperCase() == 'INR') {
      return '₹${(pricePaise / 100).toStringAsFixed(0)}';
    }
    return '$currency $pricePaise';
  }

  Widget _buildInfoChip(IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFFF3F4F6),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: AppColors.textPrimary),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 11,
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w500,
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

/// Clickable job video thumbnail. On tap opens shared video feed (same as chat shared media).
class _JobVideoThumbnail extends ConsumerWidget {
  const _JobVideoThumbnail({required this.videoId, this.conversationId});

  final String videoId;
  final String? conversationId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hasVideo = videoId.trim().isNotEmpty;
    final thumbAsync = hasVideo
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

    final child = ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: SizedBox(
        width: 80,
        height: 100,
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (thumbnailUrl != null)
              VihiImage(
                url: thumbnailUrl,
                fit: BoxFit.cover,
                errorWidget: (context, url, error) => _placeholder(),
              )
            else
              _placeholder(),
            Center(
              child: Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.45),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Iconsax.play_copy,
                  color: Colors.white,
                  size: 18,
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
        Navigator.pop(context);
        context.push(
          AppRoutes.chatSharedVideoFeedWith(
            videoId,
            conversationId: conversationId,
          ),
        );
      },
      child: child,
    );
  }

  Widget _placeholder() {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.primary.withValues(alpha: 0.6),
            AppColors.primary.withValues(alpha: 0.3),
          ],
        ),
      ),
    );
  }
}
