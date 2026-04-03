import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

import '../../../../core/constants/app_spacing.dart';
import '../../../../core/router/app_router.dart';

class CustomerReviewsScreen extends StatelessWidget {
  const CustomerReviewsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const averageRating = 4.5;
    const totalRatings = 23;
    const totalReviews = 10;

    final reviews = <_CustomerReview>[
      const _CustomerReview(
        name: 'Saksham',
        date: '15 Dec 2025',
        rating: 5,
        text:
            '“Arrived on time and fixed the issue quickly. Very professional.”',
        hasMedia: true,
      ),
      const _CustomerReview(
        name: 'Charu',
        date: '15 Dec 2025',
        rating: 4,
        text:
            '“Great experience with Rahul!! Explained the problem well and gave some tips related to maintenance”',
        hasMedia: false,
      ),
      const _CustomerReview(
        name: 'Aryan',
        date: '15 Dec 2025',
        rating: 3,
        text:
            'The installation of our new AC unit was flawless. You can see the clean setup in the video below.',
        hasMedia: true,
      ),
    ];

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: const Icon(Iconsax.arrow_left_2_copy, color: Color(0xFF494D4F)),
          onPressed: () {
            if (context.canPop()) {
              context.pop();
            } else {
              context.go(AppRoutes.settings);
            }
          },
        ),
        centerTitle: true,
        title: Text(
          'Customer reviews (10)',
          style: TextStyle(
            color: Color(0xFF494D4F),
            fontSize: 18,
            fontFamily: Theme.of(context).textTheme.titleLarge?.fontFamily,
            fontWeight: FontWeight.w600,
            height: 1.5,
          ),
        ),
      ),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Summary card
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.pagePaddingHorizontal,
                vertical: AppSpacing.pagePaddingVertical,
              ),
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: const Color(0xFFF8F9FA),
                  borderRadius: BorderRadius.circular(16),
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 16,
                ),
                child: Row(
                  children: [
                    // Left side: rating + stars + text
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                averageRating.toStringAsFixed(1),
                                style: TextStyle(
                                  color: Color(0xFFF16D34),
                                  fontFamily: Theme.of(
                                    context,
                                  ).textTheme.titleLarge?.fontFamily,
                                  fontSize: 28,
                                  height: 1.5,
                                ),
                              ),
                              const SizedBox(width: 4),
                              Text(
                                'out of 5',
                                style: TextStyle(
                                  color: Color(0xFF625B71),
                                  fontFamily: Theme.of(
                                    context,
                                  ).textTheme.bodyMedium?.fontFamily,
                                  fontSize: 18,
                                  height: 1.5,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: List.generate(5, (index) {
                              final starValue = index + 1;
                              return Icon(
                                Iconsax.star_copy,
                                size: 18,
                                color: starValue <= averageRating
                                    ? const Color(0xFFF6B11E)
                                    : const Color(0xFFE0E0E0),
                              );
                            }),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Based on $totalRatings ratings and $totalReviews reviews',
                            style: TextStyle(
                              color: Color(0xFF625B71),
                              fontFamily: Theme.of(
                                context,
                              ).textTheme.bodyMedium?.fontFamily,
                              fontSize: 12,
                              height: 1.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 16),
                    // Right side: rating distribution bars (static representation)
                    SizedBox(
                      width: 118,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _RatingBarRow(filledFraction: 0.9),
                          const SizedBox(height: 4),
                          _RatingBarRow(filledFraction: 0.6),
                          const SizedBox(height: 4),
                          _RatingBarRow(filledFraction: 0.35),
                          const SizedBox(height: 4),
                          _RatingBarRow(filledFraction: 0.15),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Reviews list
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.pagePaddingHorizontal,
                  vertical: 8,
                ),
                itemCount: reviews.length,
                separatorBuilder: (context, index) =>
                    const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  return _CustomerReviewCard(review: reviews[index]);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RatingBarRow extends StatelessWidget {
  final double filledFraction; // 0–1

  const _RatingBarRow({required this.filledFraction});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 12,
      child: Stack(
        children: [
          Container(
            decoration: BoxDecoration(
              color: const Color(0xFFE9ECEF),
              borderRadius: BorderRadius.circular(100),
            ),
          ),
          FractionallySizedBox(
            widthFactor: filledFraction.clamp(0.0, 1.0),
            child: Container(
              decoration: BoxDecoration(
                color: const Color(0xFFF16D34),
                borderRadius: BorderRadius.circular(100),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CustomerReview {
  final String name;
  final String date;
  final double rating;
  final String text;
  final bool hasMedia;

  const _CustomerReview({
    required this.name,
    required this.date,
    required this.rating,
    required this.text,
    required this.hasMedia,
  });
}

class _CustomerReviewCard extends StatelessWidget {
  final _CustomerReview review;

  const _CustomerReviewCard({required this.review});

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
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              review.name,
                              style: TextStyle(
                                color: Color(0xFF212529),
                                fontFamily: Theme.of(
                                  context,
                                ).textTheme.titleLarge?.fontFamily,
                                fontSize: 18,
                                height: 1.5,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              review.date,
                              style: TextStyle(
                                color: Color(0xFF6C757D),
                                fontFamily: Theme.of(
                                  context,
                                ).textTheme.bodyMedium?.fontFamily,
                                fontSize: 10,
                                height: 1.5,
                              ),
                            ),
                          ],
                        ),
                        const Spacer(),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: List.generate(5, (index) {
                            final starValue = index + 1;
                            return Icon(
                              Iconsax.star_1,
                              size: 16,
                              color: starValue <= review.rating
                                  ? const Color(0xFFFFC107)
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
                        color: Color(0xFF343A40),
                        fontFamily: Theme.of(
                          context,
                        ).textTheme.bodyMedium?.fontFamily,
                        fontSize: 12,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
            ],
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
