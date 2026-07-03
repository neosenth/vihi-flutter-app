import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:vihi_api/booking/v1/booking.pb.dart' as bookingv1;

import '../../../../app.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/vihi_colors.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/vihi_primitives.dart';
import '../../../cart/presentation/widgets/cart_bars.dart';
import '../catalog_visuals.dart';
import '../providers/catalog_providers.dart';

/// The Service screen: a subcategory's hero (image + title) on top with the
/// pros who offer it listed below, each at their own "from ₹X" (pro-set
/// pricing). Tapping a pro opens the focused Pro · Service screen.
class ProsScreen extends ConsumerStatefulWidget {
  const ProsScreen({
    super.key,
    required this.subcategoryId,
    this.subcategoryName = '',
    this.imageUrl = '',
  });

  final String subcategoryId;

  /// Subcategory display name + cover image, passed from the category grid so
  /// the screen leads with "{Service}" rather than a generic header. Empty when
  /// reached via deep link — the header falls back gracefully.
  final String subcategoryName;
  final String imageUrl;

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
    final async = ref.watch(prosForServiceProvider(widget.subcategoryId));
    return Scaffold(
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _SubcategoryHero(
            name: widget.subcategoryName,
            imageUrl: widget.imageUrl,
            count: async.maybeWhen(
              data: (offers) => offers.length,
              orElse: () => null,
            ),
          ),
          const SizedBox(height: 16),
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
              loading: () => const Center(child: CircularProgressIndicator()),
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
                    // Open the focused Pro · Service screen (this pro's
                    // packages in this subcategory), not the full storefront.
                    onTap: () => context.push(
                      AppRoutes.proServiceWith(
                        sorted[i].provider.id,
                        widget.subcategoryId,
                      ),
                      extra: widget.subcategoryName,
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// Full-bleed subcategory banner: cover image (or gradient) with the service
/// name + a live "{n} pros" count overlaid, and a back button up top.
class _SubcategoryHero extends StatelessWidget {
  const _SubcategoryHero({
    required this.name,
    required this.imageUrl,
    required this.count,
  });

  final String name;
  final String imageUrl;

  /// Number of pros, or null while the list is still loading.
  final int? count;

  @override
  Widget build(BuildContext context) {
    final scheme = context.appFontScheme;
    final title = name.isEmpty ? 'Choose your pro' : name;
    return SizedBox(
      // Notch-aware: a fixed content band below the safe area, so the column
      // never overflows the hero regardless of the device's top inset.
      height: MediaQuery.of(context).padding.top + 150,
      child: VihiImageFill(
        gradient: serviceGradient(name.hashCode),
        imageUrl: imageUrl,
        child: Stack(
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [const Color(0x40141009), context.colors.bg],
                ),
              ),
              child: const SizedBox.expand(),
            ),
            // Back + cart (top) and title (bottom) flow vertically so the
            // safe-area inset can never push the buttons onto the title.
            SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _CircleButton(
                          icon: Icons.arrow_back_rounded,
                          onTap: () => context.pop(),
                        ),
                        const CartIconButton(),
                      ],
                    ),
                    const Spacer(),
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: scheme.headingFontFamily,
                        fontFamilyFallback: scheme.fontFamilyFallback,
                        fontWeight: FontWeight.w600,
                        fontSize: 32,
                        color: Colors.white,
                      ),
                    ),
                    if (count != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        count == 1
                            ? '1 pro available near you'
                            : '$count pros available near you',
                        style: TextStyle(
                          fontFamily: scheme.bodyFontFamily,
                          fontFamilyFallback: scheme.fontFamilyFallback,
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: const Color(0xCCFFFFFF),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CircleButton extends StatelessWidget {
  const _CircleButton({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0x6B14110D),
      shape: const CircleBorder(),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          width: 42,
          height: 42,
          child: Center(
            child: Icon(icon, size: 20, color: Colors.white),
          ),
        ),
      ),
    );
  }
}

class _ProCard extends StatelessWidget {
  const _ProCard({required this.offer, required this.index, required this.onTap});

  final bookingv1.ProServiceOffer offer;
  final int index;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final scheme = context.appFontScheme;
    final name = publicUserName(offer.provider);
    final price = vihiFmtMinor(offer.package.priceMinor.toInt());
    // Soft-pause: paused pros stay listed (sorted last by the server) with an
    // explicit chip instead of silently disappearing.
    final paused = !offer.provider.providerProfile.acceptingBookings;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
          border: Border.all(color: colors.line, width: 1),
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
                      color: colors.text,
                    ),
                  ),
                  if (paused)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: colors.warning.withValues(alpha: 0.14),
                          borderRadius:
                              BorderRadius.circular(AppSpacing.radiusFull),
                        ),
                        child: Text(
                          context.l10n.proUnavailableChip,
                          style: TextStyle(
                            fontFamily: scheme.bodyFontFamily,
                            fontFamilyFallback: scheme.fontFamilyFallback,
                            fontWeight: FontWeight.w700,
                            fontSize: 10.5,
                            color: colors.warning,
                          ),
                        ),
                      ),
                    ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      VihiStars(value: offer.avgRating),
                      const SizedBox(width: 10),
                      Text(
                        '${offer.totalReviews} reviews',
                        style: _muted(context, scheme),
                      ),
                      if (offer.distanceKm > 0) ...[
                        const SizedBox(width: 10),
                        Icon(
                          Icons.location_on_outlined,
                          size: 13,
                          color: colors.muted,
                        ),
                        Text(
                          ' ${offer.distanceKm.toStringAsFixed(1)} km',
                          style: _muted(context, scheme),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    offer.package.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: _muted(context, scheme).copyWith(fontSize: 13),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Text(
                        AppLocalizations.of(context)!.fromPriceLabel,
                        style: _muted(context, scheme),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        price,
                        style: TextStyle(
                          fontFamily: scheme.headingFontFamily,
                          fontFamilyFallback: scheme.fontFamilyFallback,
                          fontWeight: FontWeight.w600,
                          fontSize: 23,
                          color: colors.text,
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

  TextStyle _muted(BuildContext context, AppFontScheme scheme) => TextStyle(
    fontFamily: scheme.bodyFontFamily,
    fontFamilyFallback: scheme.fontFamilyFallback,
    fontSize: 12.5,
    color: context.colors.muted,
  );
}
