import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:intl/intl.dart';

import '../../../../app.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/util/safe_url.dart';
import '../../../../shared/widgets/vihi_image.dart';
import '../../domain/entities/profile_review.dart';
import '../providers/profile_reviews_provider.dart';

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

  ProfileReviewListQuery get _query =>
      ProfileReviewListQuery(userId: widget.args.userId);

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
        body: const Center(child: Text('Unable to load reviews.')),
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
                    'All reviews',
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
                  PopupMenuButton<ProfileReviewSortOrder>(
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
                    itemBuilder: (context) => const [
                      PopupMenuItem(
                        value: ProfileReviewSortOrder.newest,
                        child: Text('Newest'),
                      ),
                      PopupMenuItem(
                        value: ProfileReviewSortOrder.oldest,
                        child: Text('Oldest'),
                      ),
                    ],
                    offset: const Offset(0, 8),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        Text(
                          listState.sortOrder == ProfileReviewSortOrder.newest
                              ? 'Newest'
                              : 'Oldest',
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
                const Padding(
                  padding: EdgeInsets.only(top: 48),
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (listState.reviews.isEmpty)
                const _EmptyReviewsState()
              else ...[
                for (var index = 0; index < listState.reviews.length; index++)
                  Padding(
                    padding: EdgeInsets.only(
                      bottom: index == listState.reviews.length - 1 ? 0 : 14,
                    ),
                    child: _ProfileReviewCard(review: listState.reviews[index]),
                  ),
                if (listState.isLoadingMore) ...[
                  const SizedBox(height: 16),
                  const Center(child: CircularProgressIndicator()),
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
                Row(
                  children: List.generate(5, (index) {
                    return Padding(
                      padding: EdgeInsets.only(right: index == 4 ? 0 : 2),
                      child: Icon(
                        Iconsax.star_copy,
                        size: 18,
                        color: index < summary.averageRating.floor()
                            ? const Color(0xFFF6B11E)
                            : const Color(0xFFDDE2E7),
                      ),
                    );
                  }),
                ),
                const SizedBox(height: 10),
                Text(
                  'Based on ${summary.totalRatings} ratings and ${summary.totalReviews} reviews',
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
    return Container(
      height: 132,
      decoration: BoxDecoration(
        color: const Color(0xFFF8F9FA),
        borderRadius: BorderRadius.circular(24),
      ),
      child: const Center(child: CircularProgressIndicator()),
    );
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
              'Unable to load rating summary right now.',
              style: TextStyle(
                color: AppColors.textPrimary,
                fontFamily: Theme.of(context).textTheme.bodyMedium?.fontFamily,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          TextButton(onPressed: () => onRetry(), child: const Text('Retry')),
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
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 28),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          const Icon(Iconsax.star_copy, size: 28, color: Color(0xFFF16D34)),
          const SizedBox(height: 12),
          Text(
            'No reviews yet',
            style: TextStyle(
              fontSize: 18,
              fontFamily: Theme.of(context).textTheme.titleLarge?.fontFamily,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Completed gig reviews will appear here.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14,
              fontFamily: Theme.of(context).textTheme.bodyMedium?.fontFamily,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _ProfileReviewCard extends StatelessWidget {
  const _ProfileReviewCard({required this.review});

  final ProfileReview review;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xFFE9ECEF)),
        boxShadow: const [
          BoxShadow(
            color: Color.fromRGBO(15, 23, 42, 0.06),
            blurRadius: 18,
            offset: Offset(0, 6),
          ),
        ],
      ),
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _ReviewerAvatar(review: review, radius: 22),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      review.reviewerName,
                      style: TextStyle(
                        fontSize: 18,
                        fontFamily: Theme.of(
                          context,
                        ).textTheme.titleLarge?.fontFamily,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    Text(
                      DateFormat('dd MMM yyyy').format(review.createdAt),
                      style: TextStyle(
                        fontSize: 12,
                        fontFamily: Theme.of(
                          context,
                        ).textTheme.bodyMedium?.fontFamily,
                        fontWeight: FontWeight.w500,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              _RatingStars(score: review.score, size: 18),
            ],
          ),
          if (review.hasText) ...[
            const SizedBox(height: 10),
            Text(
              review.reviewText.trim(),
              style: TextStyle(
                fontSize: 14,
                fontFamily: Theme.of(context).textTheme.bodyMedium?.fontFamily,
                color: const Color(0xFF343A40),
                height: 1.55,
              ),
            ),
          ],
          if (review.hasMedia) ...[
            const SizedBox(height: 14),
            _ReviewMediaPreview(review: review),
          ],
        ],
      ),
    );
  }
}

class _ReviewMediaPreview extends StatelessWidget {
  const _ReviewMediaPreview({required this.review});

  final ProfileReview review;

  @override
  Widget build(BuildContext context) {
    final media = review.primaryMedia;
    if (media == null) {
      return const SizedBox.shrink();
    }

    final safeUrl = SafeUrl.sanitizeNetworkUrl(media.url);
    final isVideo = media.isVideo;

    return Container(
      width: 176,
      height: 176,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        color: const Color(0xFFF3F4F6),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (!isVideo && safeUrl != null)
            VihiImage(url: safeUrl, fit: BoxFit.cover)
          else
            Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0xFFCBD5E1), Color(0xFF94A3B8)],
                ),
              ),
              alignment: Alignment.center,
              child: Text(
                isVideo ? 'Video review' : 'Media unavailable',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontFamily: Theme.of(
                    context,
                  ).textTheme.bodyMedium?.fontFamily,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          if (isVideo)
            Center(
              child: Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.92),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Iconsax.play_copy,
                  size: 18,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _ReviewerAvatar extends StatelessWidget {
  const _ReviewerAvatar({required this.review, required this.radius});

  final ProfileReview review;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final safeAvatar = SafeUrl.sanitizeNetworkUrl(review.reviewerAvatarUrl);
    final trimmedName = review.reviewerName.trim();
    final fallbackInitial = trimmedName.isEmpty
        ? '?'
        : trimmedName.substring(0, 1).toUpperCase();
    return CircleAvatar(
      radius: radius,
      backgroundColor: const Color(0xFFDDEAFE),
      backgroundImage: safeAvatar != null
          ? VihiImage.provider(safeAvatar)
          : null,
      child: safeAvatar == null
          ? Text(
              fallbackInitial,
              style: TextStyle(
                fontSize: radius * 0.72,
                fontFamily: Theme.of(context).textTheme.titleLarge?.fontFamily,
                fontWeight: FontWeight.w700,
                color: const Color(0xFF1F2937),
              ),
            )
          : null,
    );
  }
}

class _RatingStars extends StatelessWidget {
  const _RatingStars({required this.score, required this.size});

  final int score;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(5, (index) {
        return Icon(
          Iconsax.star_copy,
          size: size,
          color: index < score
              ? const Color(0xFFF6B11E)
              : const Color(0xFFD5DCE3),
        );
      }),
    );
  }
}
