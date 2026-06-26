import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:vihi_api/booking/v1/booking.pb.dart' as bookingv1;

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../shared/widgets/vihi_primitives.dart';
import '../../../catalog/presentation/catalog_visuals.dart';
import '../../../catalog/presentation/providers/catalog_providers.dart';
import '../../../notifications/presentation/providers/notification_providers.dart';
import '../providers/home_providers.dart';

/// Routes a backend banner CTA deeplink to an app route. Unknown deeplinks are
/// no-ops (never a dead-end navigation). Supported: `takes`, `discover`/`search`,
/// and `category:<id>`.
void _routeBannerDeeplink(BuildContext context, String deeplink) {
  final d = deeplink.trim();
  switch (d.toLowerCase()) {
    case 'takes':
      context.go(AppRoutes.takes);
      return;
    case 'discover':
    case 'search':
      context.push(AppRoutes.discover);
      return;
    case '':
      return;
  }
  final lower = d.toLowerCase();
  if (lower.startsWith('category:')) {
    final id = d.substring('category:'.length).trim();
    if (id.isNotEmpty) context.push(AppRoutes.categoryWith(id));
    return;
  }
  // A combo / catalog deep-link lands on the subcategory's curated menu, where
  // the combo catalog item is surfaced (e.g. "service:<subId>" / "catalog:<subId>").
  if (lower.startsWith('service:') || lower.startsWith('catalog:')) {
    final id = d.substring(d.indexOf(':') + 1).trim();
    if (id.isNotEmpty) context.push(AppRoutes.serviceMenuWith(id));
  }
}

/// Client Home tab — ViHi editorial browse: location header + bell + search,
/// a featured Takes hero, category tiles (live catalog), top pros, a Takes
/// strip and a combo banner.
class VihiHomeScreen extends ConsumerWidget {
  const VihiHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final unread = ref.watch(notificationsUnreadCountProvider);
    final categories = ref.watch(serviceCategoriesProvider);
    final topPros = ref.watch(topProsProvider);
    final takes = ref.watch(homeTakesProvider);
    final homeContent = ref.watch(homeBannersProvider).asData?.value;
    final city = ref.watch(headerCityProvider).asData?.value ?? 'Bengaluru';

    final heroBanner =
        homeContent == null ? null : bannerForPlacement(homeContent, 'HERO');
    final promoBanner =
        homeContent == null ? null : bannerForPlacement(homeContent, 'PROMO');
    final searchHints = homeContent?.config.searchHints ?? const <String>[];
    final searchHint = searchHints.isNotEmpty
        ? "Search '${searchHints.first}', a pro…"
        : "Search 'hair botox', 'bridal', a pro…";

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.only(bottom: 120),
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
              child: _Header(unread: unread, city: city),
            ),
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: _SearchField(
                hint: searchHint,
                onTap: () => context.push(AppRoutes.discover),
              ),
            ),
            const SizedBox(height: 20),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: _FeaturedHero(
                banner: heroBanner,
                onTap: () {
                  if (heroBanner != null &&
                      heroBanner.ctaDeeplink.isNotEmpty) {
                    _routeBannerDeeplink(context, heroBanner.ctaDeeplink);
                  } else {
                    context.go(AppRoutes.takes);
                  }
                },
              ),
            ),
            const SizedBox(height: 26),
            const Padding(
              padding: EdgeInsets.fromLTRB(20, 0, 20, 14),
              child: VihiSectionHead(title: 'What can we do today?'),
            ),
            categories.when(
              loading: () => const _CategoriesSkeleton(),
              error: (_, _) => const SizedBox.shrink(),
              data: (cats) => _CategoryGrid(categories: cats),
            ),
            topPros.maybeWhen(
              data: (offers) => offers.isEmpty
                  ? const SizedBox.shrink()
                  : _TopPros(offers: offers),
              orElse: () => const SizedBox.shrink(),
            ),
            takes.maybeWhen(
              data: (items) =>
                  items.isEmpty ? const SizedBox.shrink() : _TakesStrip(items: items),
              orElse: () => const SizedBox.shrink(),
            ),
            const SizedBox(height: 26),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: _ComboBanner(banner: promoBanner),
            ),
          ],
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.unread, required this.city});

  final int unread;
  final String city;

  @override
  Widget build(BuildContext context) {
    final scheme = context.appFontScheme;
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'YOUR LOCATION',
                style: TextStyle(
                  fontFamily: scheme.bodyFontFamily,
                  fontFamilyFallback: scheme.fontFamilyFallback,
                  fontWeight: FontWeight.w700,
                  fontSize: 10.5,
                  letterSpacing: 1.2,
                  color: AppColors.muted,
                ),
              ),
              const SizedBox(height: 2),
              Row(
                children: [
                  const Icon(Icons.location_on, size: 16, color: AppColors.gold),
                  const SizedBox(width: 4),
                  Text(
                    city,
                    style: TextStyle(
                      fontFamily: scheme.bodyFontFamily,
                      fontFamilyFallback: scheme.fontFamilyFallback,
                      fontWeight: FontWeight.w700,
                      fontSize: 16,
                      color: AppColors.text,
                    ),
                  ),
                  const Icon(
                    Icons.keyboard_arrow_down_rounded,
                    size: 20,
                    color: AppColors.text,
                  ),
                ],
              ),
            ],
          ),
        ),
        _BellButton(unread: unread),
      ],
    );
  }
}

class _SearchField extends StatelessWidget {
  const _SearchField({required this.onTap, required this.hint});

  final VoidCallback onTap;
  final String hint;

  @override
  Widget build(BuildContext context) {
    final scheme = context.appFontScheme;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 50,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
          border: Border.all(color: AppColors.line, width: 1),
        ),
        child: Row(
          children: [
            const Icon(Icons.search_rounded, size: 20, color: AppColors.muted),
            const SizedBox(width: 11),
            Expanded(
              child: Text(
                hint,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontFamily: scheme.bodyFontFamily,
                  fontFamilyFallback: scheme.fontFamilyFallback,
                  fontSize: 15,
                  color: AppColors.muted,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FeaturedHero extends StatelessWidget {
  const _FeaturedHero({required this.onTap, this.banner});

  final VoidCallback onTap;

  /// Backend hero banner; when null (or fields empty) the static design copy is
  /// used, so the home screen always renders even if the backend is unavailable.
  final bookingv1.HomeBanner? banner;

  @override
  Widget build(BuildContext context) {
    final scheme = context.appFontScheme;
    final badge = (banner?.badge.isNotEmpty ?? false)
        ? banner!.badge
        : 'TRENDING ON TAKES';
    final title = (banner?.title.isNotEmpty ?? false)
        ? banner!.title
        : 'Watch pros at work,\nthen book the look.';
    final cta = (banner?.ctaLabel.isNotEmpty ?? false)
        ? banner!.ctaLabel
        : 'Explore Takes';
    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        height: 280,
        child: VihiImageFill(
          gradient: categoryGradient('makeup'),
          imageUrl: banner?.imageUrl,
          radius: 26,
          child: Stack(
            children: [
              Positioned(
                top: 14,
                left: 14,
                child: Container(
                  height: 30,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    color: const Color(0x6B14110D),
                    borderRadius: BorderRadius.circular(AppSpacing.radiusFull),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 6,
                        height: 6,
                        decoration: const BoxDecoration(
                          color: AppColors.gold,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        badge,
                        style: TextStyle(
                          fontFamily: scheme.bodyFontFamily,
                          fontFamilyFallback: scheme.fontFamilyFallback,
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.8,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Positioned(
                left: 18,
                right: 18,
                bottom: 18,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontFamily: scheme.headingFontFamily,
                        fontFamilyFallback: scheme.fontFamilyFallback,
                        fontWeight: FontWeight.w600,
                        fontSize: 28,
                        height: 1.1,
                        color: Colors.white,
                        shadows: const [
                          Shadow(color: Color(0x80000000), blurRadius: 14, offset: Offset(0, 2)),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        const Icon(Icons.play_circle_fill_rounded, size: 22, color: Colors.white),
                        const SizedBox(width: 7),
                        Text(
                          cta,
                          style: TextStyle(
                            fontFamily: scheme.bodyFontFamily,
                            fontFamilyFallback: scheme.fontFamilyFallback,
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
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
      ),
    );
  }
}

class _CategoriesSkeleton extends StatelessWidget {
  const _CategoriesSkeleton();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: GridView.count(
        crossAxisCount: 2,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 1.5,
        children: List.generate(
          4,
          (_) => Container(
            decoration: BoxDecoration(
              color: AppColors.surface2,
              borderRadius: BorderRadius.circular(20),
            ),
          ),
        ),
      ),
    );
  }
}

class _CategoryGrid extends StatelessWidget {
  const _CategoryGrid({required this.categories});

  final List<bookingv1.ServiceCategory> categories;

  @override
  Widget build(BuildContext context) {
    if (categories.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: GridView.count(
        crossAxisCount: 2,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 1.5,
        children: [
          for (final c in categories)
            _CategoryTile(
              category: c,
              onTap: () => context.push(AppRoutes.categoryWith(c.id)),
            ),
        ],
      ),
    );
  }
}

class _CategoryTile extends StatelessWidget {
  const _CategoryTile({required this.category, required this.onTap});

  final bookingv1.ServiceCategory category;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = context.appFontScheme;
    return GestureDetector(
      onTap: onTap,
      child: VihiImageFill(
        gradient: categoryGradient(category.slug),
        imageUrl: category.imageUrl,
        radius: 20,
        child: Padding(
          padding: const EdgeInsets.all(13),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: const Color(0x57141009),
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Center(
                  child: Icon(iconForToken(category.icon), size: 18, color: Colors.white),
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    category.name,
                    style: TextStyle(
                      fontFamily: scheme.headingFontFamily,
                      fontFamilyFallback: scheme.fontFamilyFallback,
                      fontWeight: FontWeight.w600,
                      fontSize: 19,
                      color: Colors.white,
                    ),
                  ),
                  if (category.tagline.isNotEmpty)
                    Text(
                      category.tagline,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: scheme.bodyFontFamily,
                        fontFamilyFallback: scheme.fontFamilyFallback,
                        fontSize: 11.5,
                        fontWeight: FontWeight.w500,
                        color: const Color(0xD1FFFFFF),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TopPros extends StatelessWidget {
  const _TopPros({required this.offers});

  final List<bookingv1.ProServiceOffer> offers;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 28, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          VihiSectionHead(
            title: 'Top pros near you',
            action: 'See all',
            onAction: () {},
          ),
          const SizedBox(height: 12),
          for (final o in offers.take(3))
            Padding(
              padding: const EdgeInsets.only(bottom: 11),
              child: _ProRow(
                offer: o,
                onTap: () => context.push(AppRoutes.proStorefrontWith(o.provider.id)),
              ),
            ),
        ],
      ),
    );
  }
}

class _ProRow extends StatelessWidget {
  const _ProRow({required this.offer, required this.onTap});

  final bookingv1.ProServiceOffer offer;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = context.appFontScheme;
    final name = publicUserName(offer.provider);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(13),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
          border: Border.all(color: AppColors.line, width: 1),
        ),
        child: Row(
          children: [
            VihiProAvatar(
              name: name,
              imageUrl: offer.provider.avatarUrl,
              size: 56,
              verified: offer.provider.isProvider,
            ),
            const SizedBox(width: 13),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: scheme.bodyFontFamily,
                      fontFamilyFallback: scheme.fontFamilyFallback,
                      fontWeight: FontWeight.w700,
                      fontSize: 15.5,
                      color: AppColors.text,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    offer.package.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: scheme.bodyFontFamily,
                      fontFamilyFallback: scheme.fontFamilyFallback,
                      fontSize: 12.5,
                      color: AppColors.muted,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      VihiStars(value: offer.avgRating, size: 12),
                      if (offer.distanceKm > 0) ...[
                        const SizedBox(width: 10),
                        Text(
                          '${offer.distanceKm.toStringAsFixed(1)} km',
                          style: TextStyle(
                            fontFamily: scheme.bodyFontFamily,
                            fontFamilyFallback: scheme.fontFamilyFallback,
                            fontSize: 12,
                            color: AppColors.muted,
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded, size: 20, color: AppColors.muted),
          ],
        ),
      ),
    );
  }
}

class _TakesStrip extends StatelessWidget {
  const _TakesStrip({required this.items});

  final List<HomeTake> items;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 20),
            child: VihiSectionHead(title: 'Watch pros at work'),
          ),
          const SizedBox(height: 14),
          SizedBox(
            height: 272,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              itemCount: items.length,
              separatorBuilder: (_, _) => const SizedBox(width: 13),
              itemBuilder: (context, i) => SizedBox(
                width: 158,
                child: VihiTakeThumb(
                  gradient: items[i].gradient,
                  caption: items[i].caption,
                  proName: items[i].proName,
                  duration: items[i].duration,
                  height: 272,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ComboBanner extends StatelessWidget {
  const _ComboBanner({this.banner});

  /// Backend promo banner; when null (or fields empty) the static design copy is
  /// used. Tappable only when the banner carries a CTA deeplink.
  final bookingv1.HomeBanner? banner;

  @override
  Widget build(BuildContext context) {
    final scheme = context.appFontScheme;
    final badge = (banner?.badge.isNotEmpty ?? false)
        ? banner!.badge
        : 'MONSOON COMBO';
    final title = (banner?.title.isNotEmpty ?? false)
        ? banner!.title
        : 'Spa + Botox · save 25%';
    final detail = _comboDetail();

    Widget card = SizedBox(
      height: 132,
      child: VihiImageFill(
        gradient: categoryGradient('spa'),
        imageUrl: banner?.imageUrl,
        radius: 22,
        dim: 0.2,
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                badge,
                style: TextStyle(
                  fontFamily: scheme.bodyFontFamily,
                  fontFamilyFallback: scheme.fontFamilyFallback,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.5,
                  color: const Color(0xCCFFFFFF),
                ),
              ),
              const SizedBox(height: 3),
              Text(
                title,
                style: TextStyle(
                  fontFamily: scheme.headingFontFamily,
                  fontFamilyFallback: scheme.fontFamilyFallback,
                  fontSize: 24,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                detail,
                style: TextStyle(
                  fontFamily: scheme.bodyFontFamily,
                  fontFamilyFallback: scheme.fontFamilyFallback,
                  fontSize: 13,
                  color: const Color(0xD9FFFFFF),
                ),
              ),
            ],
          ),
        ),
      ),
    );

    final deeplink = banner?.ctaDeeplink ?? '';
    if (deeplink.isNotEmpty) {
      card = GestureDetector(
        onTap: () => _routeBannerDeeplink(context, deeplink),
        child: card,
      );
    }
    return card;
  }

  /// Detail line: backend subtitle + price hint when present, else the static
  /// "Two services, one visit. From ₹2,999." copy.
  String _comboDetail() {
    if (banner != null) {
      final parts = [
        banner!.subtitle.trim(),
        banner!.priceHint.trim(),
      ].where((s) => s.isNotEmpty).toList();
      if (parts.isNotEmpty) return parts.join(' ');
    }
    return 'Two services, one visit. From ${vihiFmt(2999)}.';
  }
}

class _BellButton extends StatelessWidget {
  const _BellButton({required this.unread});

  final int unread;

  @override
  Widget build(BuildContext context) {
    final scheme = context.appFontScheme;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Material(
          color: AppColors.surface2,
          shape: const CircleBorder(),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () => context.push(AppRoutes.notifications),
            child: const SizedBox(
              width: 44,
              height: 44,
              child: Center(
                child: Icon(
                  Icons.notifications_none_rounded,
                  size: 22,
                  color: AppColors.text,
                ),
              ),
            ),
          ),
        ),
        if (unread > 0)
          Positioned(
            right: 2,
            top: 2,
            child: Container(
              constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
              padding: const EdgeInsets.symmetric(horizontal: 4),
              decoration: BoxDecoration(
                color: AppColors.error,
                borderRadius: BorderRadius.circular(AppSpacing.radiusFull),
              ),
              child: Center(
                child: Text(
                  unread > 99 ? '99+' : '$unread',
                  style: TextStyle(
                    fontFamily: scheme.bodyFontFamily,
                    fontFamilyFallback: scheme.fontFamilyFallback,
                    fontSize: 9,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
