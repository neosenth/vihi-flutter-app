import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:vihi_api/booking/v1/booking.pb.dart' as bookingv1;

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/vihi_primitives.dart';
import '../catalog_visuals.dart';
import '../providers/catalog_providers.dart';

/// Pros offering a chosen service, each with their own price (pro-set pricing).
class ProsScreen extends ConsumerStatefulWidget {
  const ProsScreen({super.key, required this.subcategoryId});

  final String subcategoryId;

  @override
  ConsumerState<ProsScreen> createState() => _ProsScreenState();
}

class _ProsScreenState extends ConsumerState<ProsScreen> {
  bookingv1.ProSort _sort = bookingv1.ProSort.PRO_SORT_RECOMMENDED;

  static const _sorts = [
    (bookingv1.ProSort.PRO_SORT_RECOMMENDED, 'Recommended'),
    (bookingv1.ProSort.PRO_SORT_NEAREST, 'Nearest'),
    (bookingv1.ProSort.PRO_SORT_TOP_RATED, 'Top rated'),
    (bookingv1.ProSort.PRO_SORT_PRICE_LOW_HIGH, 'Price: low→high'),
  ];

  List<bookingv1.ProServiceOffer> _sorted(List<bookingv1.ProServiceOffer> in0) {
    final list = [...in0];
    switch (_sort) {
      case bookingv1.ProSort.PRO_SORT_NEAREST:
        list.sort((a, b) => a.distanceKm.compareTo(b.distanceKm));
      case bookingv1.ProSort.PRO_SORT_TOP_RATED:
        list.sort((a, b) => b.avgRating.compareTo(a.avgRating));
      case bookingv1.ProSort.PRO_SORT_PRICE_LOW_HIGH:
        list.sort(
          (a, b) => a.package.priceMinor.compareTo(b.package.priceMinor),
        );
      default:
        list.sort((a, b) => b.completedBookings.compareTo(a.completedBookings));
    }
    return list;
  }

  @override
  Widget build(BuildContext context) {
    final scheme = context.appFontScheme;
    final async = ref.watch(prosForServiceProvider(widget.subcategoryId));
    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
              child: Row(
                children: [
                  _circleBack(context),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Choose your pro',
                          style: TextStyle(
                            fontFamily: scheme.headingFontFamily,
                            fontFamilyFallback: scheme.fontFamilyFallback,
                            fontWeight: FontWeight.w600,
                            fontSize: 24,
                            color: AppColors.text,
                          ),
                        ),
                        async.maybeWhen(
                          data: (offers) => Text(
                            '${offers.length} available near you',
                            style: TextStyle(
                              fontFamily: scheme.bodyFontFamily,
                              fontFamilyFallback: scheme.fontFamilyFallback,
                              fontSize: 12.5,
                              color: AppColors.muted,
                            ),
                          ),
                          orElse: () => const SizedBox.shrink(),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            SizedBox(
              height: 38,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                itemCount: _sorts.length,
                separatorBuilder: (_, _) => const SizedBox(width: 9),
                itemBuilder: (context, i) {
                  final (value, label) = _sorts[i];
                  return VihiChip(
                    label: label,
                    active: _sort == value,
                    onTap: () => setState(() => _sort = value),
                  );
                },
              ),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: async.when(
                loading: () =>
                    const Center(child: CircularProgressIndicator()),
                error: (_, _) => const VihiPlaceholder(
                  icon: Icons.error_outline_rounded,
                  title: 'Could not load pros',
                  message: 'Pull back and try again.',
                ),
                data: (offers) {
                  if (offers.isEmpty) {
                    return const VihiPlaceholder(
                      icon: Icons.person_search_rounded,
                      title: 'No pros yet',
                      message: 'No pros offer this service near you right now.',
                    );
                  }
                  final sorted = _sorted(offers);
                  return ListView.separated(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 120),
                    itemCount: sorted.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 15),
                    itemBuilder: (context, i) => _ProCard(
                      offer: sorted[i],
                      index: i,
                      onTap: () => context.push(
                        AppRoutes.proStorefrontWith(sorted[i].provider.id),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _circleBack(BuildContext context) => Material(
    color: AppColors.surface2,
    shape: const CircleBorder(),
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: () => context.pop(),
      child: const SizedBox(
        width: 42,
        height: 42,
        child: Center(
          child: Icon(Icons.arrow_back_rounded, size: 20, color: AppColors.text),
        ),
      ),
    ),
  );
}

class _ProCard extends StatelessWidget {
  const _ProCard({required this.offer, required this.index, required this.onTap});

  final bookingv1.ProServiceOffer offer;
  final int index;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = context.appFontScheme;
    final name = publicUserName(offer.provider);
    final price = vihiFmtMinor(offer.package.priceMinor.toInt());
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
          border: Border.all(color: AppColors.line, width: 1),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(AppSpacing.radiusCard),
              child: SizedBox(
                width: 92,
                height: 112,
                child: VihiImageFill(
                  gradient: serviceGradient(index),
                  imageUrl: offer.provider.avatarUrl,
                ),
              ),
            ),
            const SizedBox(width: 15),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: scheme.headingFontFamily,
                      fontFamilyFallback: scheme.fontFamilyFallback,
                      fontWeight: FontWeight.w600,
                      fontSize: 21,
                      color: AppColors.text,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      VihiStars(value: offer.avgRating),
                      const SizedBox(width: 10),
                      Text(
                        '${offer.totalReviews} reviews',
                        style: _muted(scheme),
                      ),
                      if (offer.distanceKm > 0) ...[
                        const SizedBox(width: 10),
                        Icon(
                          Icons.location_on_outlined,
                          size: 13,
                          color: AppColors.muted,
                        ),
                        Text(
                          ' ${offer.distanceKm.toStringAsFixed(1)} km',
                          style: _muted(scheme),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    offer.package.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: _muted(scheme).copyWith(fontSize: 13),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Text(
                        AppLocalizations.of(context)!.fromPriceLabel,
                        style: _muted(scheme),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        price,
                        style: TextStyle(
                          fontFamily: scheme.headingFontFamily,
                          fontFamilyFallback: scheme.fontFamilyFallback,
                          fontWeight: FontWeight.w600,
                          fontSize: 23,
                          color: AppColors.text,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  TextStyle _muted(AppFontScheme scheme) => TextStyle(
    fontFamily: scheme.bodyFontFamily,
    fontFamilyFallback: scheme.fontFamilyFallback,
    fontSize: 12.5,
    color: AppColors.muted,
  );
}
