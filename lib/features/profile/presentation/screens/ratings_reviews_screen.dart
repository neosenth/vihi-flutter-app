import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:vihi_api/gig/v1/gig.pb.dart' as gigv1;

import '../../../../app.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/router/app_router.dart';
import '../../../gig/data/repositories/gig_repository.dart';
import '../providers/current_user_profile_provider.dart';

enum _SortOrder { newest, oldest }

class RatingsReviewsScreen extends ConsumerStatefulWidget {
  const RatingsReviewsScreen({super.key, this.returnTo});

  /// When 'profile', back goes to profile; when 'settings', back goes to settings.
  final String? returnTo;

  @override
  ConsumerState<RatingsReviewsScreen> createState() =>
      _RatingsReviewsScreenState();
}

class _RatingsReviewsScreenState extends ConsumerState<RatingsReviewsScreen> {
  double _averageRating = 0;
  int _totalReviews = 0;
  bool _loading = true;
  String? _error;

  bool _showAllReviews = false;
  static const int _maxVisibleReviews = 3;

  // Static demo reviews until backend list API is wired.
  final List<_Review> _reviews = const [
    _Review(
      name: 'Saksham',
      date: '15 Dec 2025',
      rating: 4.5,
      text: '“Arrived on time and fixed the issue quickly. Very professional.”',
      hasMedia: true,
    ),
    _Review(
      name: 'Charu',
      date: '15 Dec 2025',
      rating: 4.0,
      text:
          '“Great experience with Rahul! Explained the problem well and gave some tips related to maintenance”',
      hasMedia: false,
    ),
    _Review(
      name: 'Aryan',
      date: '15 Dec 2025',
      rating: 3.5,
      text:
          'The installation of our new AC unit was flawless. You can see the clean setup in the video below.',
      hasMedia: true,
    ),
  ];

  _SortOrder _sortOrder = _SortOrder.newest;

  List<_Review> get _sortedReviews =>
      _sortOrder == _SortOrder.newest ? _reviews : _reviews.reversed.toList();

  @override
  void initState() {
    super.initState();
    // Show an immediate demo summary; backend will overwrite when available.
    _totalReviews = _reviews.length;
    _averageRating = _computeDemoAverageRating();
    _loading = false;
    _loadRatingSummary();
  }

  double _computeDemoAverageRating() {
    if (_reviews.isEmpty) return 0;
    final sum = _reviews.fold<double>(0, (acc, r) => acc + r.rating);
    return sum / _reviews.length;
  }

  Future<void> _loadRatingSummary() async {
    final currentUser = ref.read(currentUserProfileProvider).value;
    final userId = currentUser?.id ?? '';
    if (userId.isEmpty) {
      return;
    }

    final repo = ref.read(gigRepositoryProvider);
    final result = await repo.getUserRatingSummary(userId);
    if (!mounted) return;

    if (result.isSuccess && result.data != null) {
      final gigv1.GetUserRatingSummaryResponse response = result.data!;
      final summary = response.summary;
      setState(() {
        _averageRating = summary.avgRating;
        // If backend adds a separate totalReviews, wire it here.
        _totalReviews = summary.totalRatings;
        _loading = false;
        _error =
            null; // Keep demo summary if backend fails, but overwrite on success.
      });
    } else {
      setState(() {
        _loading = false;
        // Keep demo summary UI visible even if backend fails.
        _error = null;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final visibleReviews = _showAllReviews
        ? _sortedReviews
        : _sortedReviews.take(_maxVisibleReviews).toList();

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
          onPressed: () {
            switch (widget.returnTo) {
              case 'settings':
                context.go(AppRoutes.settings);
                break;
              case 'profile':
                context.go(AppRoutes.profile);
                break;
              default:
                if (context.canPop()) {
                  context.pop();
                } else {
                  context.go(AppRoutes.profile);
                }
            }
          },
        ),
        centerTitle: true,
        title: Text(
          context.l10n.ratingsAndReviews,
          style: TextStyle(
            fontSize: 18,
            fontFamily: Theme.of(context).textTheme.titleLarge?.fontFamily,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
      ),
      body: SafeArea(
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : SingleChildScrollView(
                padding: EdgeInsets.symmetric(
                  horizontal: AppSpacing.pagePaddingHorizontal,
                  vertical: AppSpacing.lg,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Rating summary card
                    Container(
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(28),
                        boxShadow: const [
                          BoxShadow(
                            color: Color.fromRGBO(0, 0, 0, 0.04),
                            offset: Offset(0, 2),
                            blurRadius: 8,
                          ),
                        ],
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 16,
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            _averageRating.toStringAsFixed(1),
                            style: TextStyle(
                              fontSize: 40,
                              fontFamily: Theme.of(
                                context,
                              ).textTheme.titleLarge?.fontFamily,
                              fontWeight: FontWeight.normal,
                              color: Colors.black,
                              height: 1.5,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: List.generate(5, (index) {
                              final starValue = index + 1;
                              return Icon(
                                Iconsax.star_copy,
                                size: 20,
                                color: starValue <= _averageRating
                                    ? const Color(0xFFF6B11E)
                                    : const Color(0xFFE0E0E0),
                              );
                            }),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            'Based on $_totalReviews reviews',
                            style: TextStyle(
                              fontSize: 18,
                              fontFamily: Theme.of(
                                context,
                              ).textTheme.bodyMedium?.fontFamily,
                              color: Colors.black,
                              height: 1.5,
                            ),
                          ),
                        ],
                      ),
                    ),

                    if (_error != null) ...[
                      const SizedBox(height: 8),
                      Text(
                        _error!,
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontFamily: Theme.of(
                            context,
                          ).textTheme.bodyMedium?.fontFamily,
                        ),
                      ),
                    ],

                    SizedBox(height: AppSpacing.lg),

                    // Header row: All reviews / Sort by
                    Row(
                      children: [
                        Text(
                          'All reviews',
                          style: TextStyle(
                            fontSize: 18,
                            fontFamily: Theme.of(
                              context,
                            ).textTheme.titleLarge?.fontFamily,
                            color: Color(0xFF212529),
                            height: 1.5,
                          ),
                        ),
                        const Spacer(),
                        PopupMenuButton<_SortOrder>(
                          onSelected: (value) {
                            setState(() => _sortOrder = value);
                          },
                          itemBuilder: (context) => [
                            const PopupMenuItem(
                              value: _SortOrder.newest,
                              child: Text('Newest'),
                            ),
                            const PopupMenuItem(
                              value: _SortOrder.oldest,
                              child: Text('Oldest'),
                            ),
                          ],
                          offset: const Offset(0, 8),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            children: [
                              Text(
                                'Sort by: ${_sortOrder == _SortOrder.newest ? "Newest" : "Oldest"}',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontFamily: Theme.of(
                                    context,
                                  ).textTheme.bodyMedium?.fontFamily,
                                  color: Color(0xFFF16D34),
                                  height: 1.5,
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

                    // Reviews list: show only a few by default so the whole screen scrolls smoothly.
                    Column(
                      children: List.generate(visibleReviews.length, (index) {
                        final review = visibleReviews[index];
                        return Padding(
                          padding: EdgeInsets.only(
                            bottom: index == visibleReviews.length - 1
                                ? 0
                                : AppSpacing.xs,
                          ),
                          child: _ReviewCard(review: review),
                        );
                      }),
                    ),

                    if (!_showAllReviews &&
                        _sortedReviews.length > _maxVisibleReviews) ...[
                      SizedBox(height: AppSpacing.lg),
                      Center(
                        child: TextButton(
                          onPressed: () {
                            setState(() => _showAllReviews = true);
                          },
                          child: Text(
                            'See all reviews (${_sortedReviews.length})',
                            style: TextStyle(
                              fontFamily: Theme.of(
                                context,
                              ).textTheme.bodyMedium?.fontFamily,
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: AppColors.primary,
                            ),
                          ),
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

class _Review {
  final String name;
  final String date;
  final double rating;
  final String text;
  final bool hasMedia;

  const _Review({
    required this.name,
    required this.date,
    required this.rating,
    required this.text,
    required this.hasMedia,
  });
}

class _ReviewCard extends StatelessWidget {
  final _Review review;

  const _ReviewCard({required this.review});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(
            color: Color.fromRGBO(0, 0, 0, 0.15),
            offset: Offset(0, 1),
            blurRadius: 3,
          ),
        ],
      ),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Avatar placeholder
              Container(
                width: 40,
                height: 40,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: Color(0xFFE9ECEF),
                ),
                child: Center(
                  child: Text(
                    review.name.substring(0, 1).toUpperCase(),
                    style: TextStyle(
                      fontSize: 16,
                      fontFamily: Theme.of(
                        context,
                      ).textTheme.titleLarge?.fontFamily,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF212529),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      review.name,
                      style: TextStyle(
                        fontSize: 18,
                        fontFamily: Theme.of(
                          context,
                        ).textTheme.titleLarge?.fontFamily,
                        color: Color(0xFF212529),
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      review.date,
                      style: TextStyle(
                        fontSize: 10,
                        fontFamily: Theme.of(
                          context,
                        ).textTheme.bodyMedium?.fontFamily,
                        color: Color(0xFF6C757D),
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: List.generate(5, (index) {
                  final starValue = index + 1;
                  return Icon(
                    Iconsax.star_copy,
                    size: 16,
                    color: starValue <= review.rating
                        ? const Color(0xFFF6B11E)
                        : const Color(0xFFE0E0E0),
                  );
                }),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            review.text,
            style: TextStyle(
              fontSize: 12,
              fontFamily: Theme.of(context).textTheme.bodyMedium?.fontFamily,
              color: Color(0xFF343A40),
              height: 1.5,
            ),
          ),
          if (review.hasMedia) ...[
            const SizedBox(height: 16),
            GestureDetector(
              onTap: () => _openMedia(context),
              child: const _MediaPreview(),
            ),
          ],
        ],
      ),
    );
  }

  void _openMedia(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: AspectRatio(
            aspectRatio: 9 / 16,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(15.27),
                child: const _MediaPreview(),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _MediaPreview extends StatelessWidget {
  const _MediaPreview();
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 150,
      height: 169,
      decoration: const BoxDecoration(
        borderRadius: BorderRadius.all(Radius.circular(15.27)),
        gradient: LinearGradient(
          begin: Alignment.bottomCenter,
          end: Alignment.centerLeft,
          colors: [Colors.white, Color(0xFF353535)],
        ),
      ),
      child: Stack(
        children: [
          Align(
            alignment: Alignment.center,
            child: Container(
              width: 24,
              height: 24,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white,
              ),
              child: const Icon(
                Iconsax.play_circle_copy,
                size: 18,
                color: Colors.black,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
