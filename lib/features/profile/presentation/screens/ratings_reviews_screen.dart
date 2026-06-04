import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

import '../../../../app.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/router/app_router.dart';
import '../../../../shared/widgets/skeletons.dart';
import '../../../../shared/widgets/vihi_empty_state.dart';
import '../../../reviews/data/repositories/reviews_repository.dart';
import '../../../reviews/presentation/widgets/report_review_bottom_sheet.dart';
import '../../../reviews/presentation/widgets/review_card.dart';
import '../../../reviews/presentation/widgets/review_composer_dialog.dart';
import '../../../reviews/presentation/widgets/review_rating_stars.dart';
import '../../domain/entities/profile_review.dart';
import '../../domain/entities/viewer_profile_data.dart';
import '../providers/profile_reviews_provider.dart';
import '../providers/viewer_profile_provider.dart';

enum RatingsReviewsReturnTo { profile, settings, viewProfile }

class RatingsReviewsRouteArgs {
  const RatingsReviewsRouteArgs({required this.userId, this.returnTo});

  final String userId;
  final RatingsReviewsReturnTo? returnTo;
}

class RatingsReviewsScreen extends ConsumerStatefulWidget {
  const RatingsReviewsScreen({super.key, required this.args});

  final RatingsReviewsRouteArgs args;

  @override
  ConsumerState<RatingsReviewsScreen> createState() =>
      _RatingsReviewsScreenState();
}

class _RatingsReviewsScreenState extends ConsumerState<RatingsReviewsScreen> {
  late final ScrollController _scrollController;

  ReviewListQuery get _query => ReviewListQuery(userId: widget.args.userId);

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController()..addListener(_handleScroll);
  }

  @override
  void dispose() {
    _scrollController
      ..removeListener(_handleScroll)
      ..dispose();
    super.dispose();
  }

  void _handleScroll() {
    if (!_scrollController.hasClients) return;
    final position = _scrollController.position;
    if (position.extentAfter < 320) {
      ref.read(profileReviewListControllerProvider(_query).notifier).loadMore();
    }
  }

  Future<void> _refresh() async {
    ref.invalidate(profileReviewSummaryProvider(widget.args.userId));
    ref.invalidate(profileReviewStripProvider(widget.args.userId));
    await ref
        .read(profileReviewListControllerProvider(_query).notifier)
        .refresh();
  }

  String _reviewedUserName(ViewerProfileData? profile) {
    if (profile == null) {
      return 'Professional';
    }
    if (profile.displayName.trim().isNotEmpty) {
      return profile.displayName.trim();
    }
    if (profile.username.trim().isNotEmpty) {
      return profile.username.trim();
    }
    return 'Professional';
  }

  Future<void> _openEditReview(Review review, String reviewedUserName) async {
    final updated = await showDialog<Review>(
      context: context,
      builder: (context) => ReviewComposerDialog(
        engineerName: reviewedUserName,
        gigId: review.gigId,
        ratedUserId: review.ratedUserId,
        existingReview: review,
      ),
    );
    if (updated == null || !mounted) {
      return;
    }
    ref
        .read(profileReviewListControllerProvider(_query).notifier)
        .upsertReview(updated);
    await invalidateReviewData(
      ref,
      ratedUserId: review.ratedUserId,
      gigId: review.gigId,
      invalidateList: false,
    );
  }

  Future<void> _deleteReview(Review review) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(context.l10n.reviewDeleteTitle),
        content: Text(context.l10n.reviewDeleteMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(context.l10n.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(
              context.l10n.deletePostLabel,
              style: const TextStyle(color: Colors.redAccent),
            ),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) {
      return;
    }

    final result = await ref
        .read(reviewsRepositoryProvider)
        .deleteReview(review.id);
    if (!mounted) {
      return;
    }
    if (!result.isSuccess) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result.error ?? context.l10n.reviewDeleteFailed),
        ),
      );
      return;
    }

    ref
        .read(profileReviewListControllerProvider(_query).notifier)
        .removeReview(review.id);
    await invalidateReviewData(
      ref,
      ratedUserId: review.ratedUserId,
      gigId: review.gigId,
      invalidateList: false,
    );
    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(context.l10n.reviewDeletedMessage)));
  }

  Future<void> _reportReview(Review review) async {
    await ReportReviewBottomSheet.show(
      context,
      reviewerName: review.reviewerName,
      onReport: (reason, otherText) async {
        final result = await ref
            .read(reviewsRepositoryProvider)
            .reportReview(
              ratingId: review.id,
              reason: reason,
              details: otherText,
            );
        if (!mounted) {
          return false;
        }
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              result.isSuccess
                  ? 'Report submitted'
                  : (result.error ?? 'Failed to submit report'),
            ),
          ),
        );
        return result.isSuccess;
      },
    );
  }

  Future<ReviewFeedback?> _setReviewFeedback(
    Review review,
    ReviewFeedbackVote vote,
  ) async {
    final result = await ref
        .read(reviewsRepositoryProvider)
        .setHelpfulVote(ratingId: review.id, vote: vote);
    if (!result.isSuccess || result.data == null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(result.error ?? 'Failed to update feedback')),
        );
      }
      return null;
    }
    ref
        .read(profileReviewListControllerProvider(_query).notifier)
        .upsertReview(review.copyWith(feedback: result.data));
    return result.data;
  }

  void _handleBack() {
    switch (widget.args.returnTo) {
      case RatingsReviewsReturnTo.settings:
        context.go(AppRoutes.settings);
        return;
      case RatingsReviewsReturnTo.profile:
        context.go(AppRoutes.profile);
        return;
      case RatingsReviewsReturnTo.viewProfile:
        if (context.canPop()) {
          context.pop();
        } else {
          context.go(AppRoutes.viewProfileWithUser(widget.args.userId));
        }
        return;
      case null:
        if (context.canPop()) {
          context.pop();
        } else {
          context.go(AppRoutes.profile);
        }
    }
  }

  @override
  Widget build(BuildContext context) {
    final summaryAsync = ref.watch(
      profileReviewSummaryProvider(widget.args.userId),
    );
    final listState = ref.watch(profileReviewListControllerProvider(_query));
    final reviewedProfileAsync = ref.watch(
      viewerProfileProvider(widget.args.userId),
    );
    final reviewedUserName = _reviewedUserName(
      reviewedProfileAsync.asData?.value,
    );
    final summary = summaryAsync.asData?.value;
    final titleCount = summary?.totalReviews ?? listState.reviews.length;

    if (widget.args.userId.isEmpty) {
      return Scaffold(
        appBar: AppBar(
          leading: IconButton(
            icon: const Icon(Iconsax.arrow_left_2_copy),
            onPressed: _handleBack,
          ),
        ),
        body: Center(child: Text(context.l10n.reviewsLoadError)),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.backgroundSecondary,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: const Icon(
            Iconsax.arrow_left_2_copy,
            color: AppColors.textPrimary,
          ),
          onPressed: _handleBack,
        ),
        centerTitle: true,
        title: Text(
          titleCount > 0
              ? '${context.l10n.ratingsAndReviews} ($titleCount)'
              : context.l10n.ratingsAndReviews,
          style: TextStyle(
            fontSize: 18,
            fontFamily: Theme.of(context).textTheme.titleLarge?.fontFamily,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _refresh,
          child: ListView(
            controller: _scrollController,
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
            children: [
              summaryAsync.when(
                data: (value) => _ReviewSummaryCard(summary: value),
                loading: () => const _SummaryCardSkeleton(),
                error: (_, _) => _SummaryCardError(onRetry: _refresh),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Text(
                    context.l10n.allReviews,
                    style: TextStyle(
                      fontSize: 20,
                      fontFamily: Theme.of(
                        context,
                      ).textTheme.titleLarge?.fontFamily,
                      color: const Color(0xFF212529),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const Spacer(),
                  PopupMenuButton<ReviewSortOrder>(
                    initialValue: listState.sortOrder,
                    onSelected: (value) {
                      ref
                          .read(
                            profileReviewListControllerProvider(
                              _query,
                            ).notifier,
                          )
                          .setSortOrder(value);
                    },
                    itemBuilder: (context) => [
                      PopupMenuItem(
                        value: ReviewSortOrder.newest,
                        child: Text(context.l10n.reviewsSortNewest),
                      ),
                      PopupMenuItem(
                        value: ReviewSortOrder.oldest,
                        child: Text(context.l10n.reviewsSortOldest),
                      ),
                    ],
                    offset: const Offset(0, 8),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        Text(
                          listState.sortOrder == ReviewSortOrder.newest
                              ? context.l10n.reviewsSortNewest
                              : context.l10n.reviewsSortOldest,
                          style: TextStyle(
                            fontSize: 14,
                            fontFamily: Theme.of(
                              context,
                            ).textTheme.bodyMedium?.fontFamily,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFFF16D34),
                          ),
                        ),
                        const SizedBox(width: 4),
                        const Icon(
                          Iconsax.arrow_down_1,
                          size: 16,
                          color: Color(0xFFF16D34),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              if (listState.isLoading)
                const _ReviewListSkeleton()
              else if (listState.reviews.isEmpty)
                const _EmptyReviewsState()
              else ...[
                for (var index = 0; index < listState.reviews.length; index++)
                  Padding(
                    padding: EdgeInsets.only(
                      top: index == 0 ? 4 : 0,
                      bottom: index == listState.reviews.length - 1 ? 4 : 14,
                    ),
                    child: ReviewCard(
                      review: listState.reviews[index],
                      onEdit: (review) =>
                          _openEditReview(review, reviewedUserName),
                      onDelete: _deleteReview,
                      onReport: _reportReview,
                      onSetFeedback: _setReviewFeedback,
                    ),
                  ),
                if (listState.isLoadingMore) ...[
                  const SizedBox(height: 16),
                  const _ReviewListTailSkeleton(),
                ],
              ],
              if (listState.error != null && !listState.isLoading) ...[
                const SizedBox(height: 16),
                Text(
                  listState.error!,
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontFamily: Theme.of(
                      context,
                    ).textTheme.bodyMedium?.fontFamily,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _ReviewSummaryCard extends StatelessWidget {
  const _ReviewSummaryCard({required this.summary});

  final ProfileReviewSummary summary;

  @override
  Widget build(BuildContext context) {
    final maxCount = math.max(
      1,
      summary.distributionCounts.fold<int>(0, math.max),
    );
    final distributionCounts = summary.distributionCounts;

    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFF8F9FA),
        borderRadius: BorderRadius.circular(24),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                RichText(
                  text: TextSpan(
                    text: summary.averageRating.toStringAsFixed(1),
                    style: TextStyle(
                      color: const Color(0xFFF16D34),
                      fontSize: 28,
                      fontFamily: Theme.of(
                        context,
                      ).textTheme.titleLarge?.fontFamily,
                      fontWeight: FontWeight.w700,
                    ),
                    children: [
                      TextSpan(
                        text: ' out of 5',
                        style: TextStyle(
                          color: const Color(0xFF625B71),
                          fontSize: 16,
                          fontFamily: Theme.of(
                            context,
                          ).textTheme.bodyMedium?.fontFamily,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 6),
                ReviewRatingStars(
                  score: summary.averageRating,
                  size: 18,
                  spacing: 2,
                  inactiveColor: const Color(0xFFDDE2E7),
                ),
                const SizedBox(height: 10),
                Text(
                  context.l10n.ratingsReviewsSummary(
                    summary.totalRatings,
                    summary.totalReviews,
                  ),
                  style: TextStyle(
                    color: const Color(0xFF6C757D),
                    fontSize: 13,
                    fontFamily: Theme.of(
                      context,
                    ).textTheme.bodyMedium?.fontFamily,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          SizedBox(
            width: 138,
            child: Column(
              children: [
                for (
                  var index = 0;
                  index < distributionCounts.length;
                  index++
                ) ...[
                  _DistributionBarRow(
                    fraction: distributionCounts[index] / maxCount,
                    color: const Color(0xFFF16D34),
                  ),
                  if (index < distributionCounts.length - 1)
                    const SizedBox(height: 8),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SummaryCardSkeleton extends StatelessWidget {
  const _SummaryCardSkeleton();

  @override
  Widget build(BuildContext context) {
    return const SizedBox(
      height: 132,
      child: VihiSkeletonGroup(
        child: VihiSkeletonCard(
          borderRadius: 24,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              VihiSkeletonLine(width: 86, height: 28),
              SizedBox(height: 12),
              VihiSkeletonLine(widthFactor: 0.58, height: 14),
              SizedBox(height: 8),
              VihiSkeletonLine(widthFactor: 0.74, height: 12),
            ],
          ),
        ),
      ),
    );
  }
}

class _ReviewListSkeleton extends StatelessWidget {
  const _ReviewListSkeleton();

  @override
  Widget build(BuildContext context) {
    return const VihiSkeletonGroup(
      child: Column(
        children: [
          VihiSkeletonQuoteCard(),
          VihiSkeletonQuoteCard(),
          VihiSkeletonQuoteCard(),
        ],
      ),
    );
  }
}

class _ReviewListTailSkeleton extends StatelessWidget {
  const _ReviewListTailSkeleton();

  @override
  Widget build(BuildContext context) {
    return const VihiSkeletonGroup(child: VihiSkeletonQuoteCard());
  }
}

class _SummaryCardError extends StatelessWidget {
  const _SummaryCardError({required this.onRetry});

  final Future<void> Function() onRetry;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 22),
      decoration: BoxDecoration(
        color: const Color(0xFFF8F9FA),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        children: [
          const Icon(Iconsax.warning_2_copy, color: Color(0xFFF16D34)),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              context.l10n.ratingSummaryLoadError,
              style: TextStyle(
                color: AppColors.textPrimary,
                fontFamily: Theme.of(context).textTheme.bodyMedium?.fontFamily,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          TextButton(
            onPressed: () => onRetry(),
            child: Text(context.l10n.retry),
          ),
        ],
      ),
    );
  }
}

class _DistributionBarRow extends StatelessWidget {
  const _DistributionBarRow({required this.fraction, required this.color});

  final double fraction;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 8,
      child: Row(
        children: [
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: LinearProgressIndicator(
                value: fraction.clamp(0, 1),
                minHeight: 5,
                backgroundColor: const Color(0xFFE9ECEF),
                valueColor: AlwaysStoppedAnimation<Color>(color),
              ),
            ),
          ),
          const SizedBox(width: 6),
          Container(
            width: 5,
            height: 5,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
        ],
      ),
    );
  }
}

class _EmptyReviewsState extends StatelessWidget {
  const _EmptyReviewsState();

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 136),
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: VihiEmptyState(
        title: context.l10n.profileNoReviewsTitle,
        message: context.l10n.profileNoReviewsSubtitle,
        icon: Iconsax.star_copy,
        iconColor: const Color(0xFFF16D34),
        iconBackgroundColor: const Color(0xFFFFF3ED),
        contentPadding: EdgeInsets.zero,
        iconSize: 20,
        iconPadding: const EdgeInsets.all(10),
        spacingAfterIcon: 10,
        spacingAfterTitle: 6,
        titleStyle: const TextStyle(
          color: AppColors.textPrimary,
          fontSize: 16,
          fontWeight: FontWeight.w600,
        ),
        messageStyle: TextStyle(
          color: AppColors.textSecondary,
          fontSize: 13,
          fontWeight: FontWeight.w400,
          height: 1.35,
        ),
      ),
    );
  }
}
