import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:vihi_api/booking/v1/booking.pb.dart' as bookingv1;
import 'package:vihi_api/feed/v1/feed.pb.dart' as feedv1;
import 'package:vihi_api/user/v1/user.pb.dart' as userv1;

import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/vihi_colors.dart';
import '../../../../core/util/safe_url.dart';
import '../../../../core/util/user_display_name.dart';
import '../../../../shared/providers/auth_state_provider.dart';
import '../../../../shared/widgets/vihi_image.dart';
import '../../../../shared/widgets/vihi_primitives.dart';
import '../../../cart/application/cart_controller.dart';
import '../../../cart/presentation/widgets/cart_bars.dart';
import '../../../catalog/presentation/catalog_visuals.dart';
import '../../../catalog/presentation/providers/catalog_providers.dart';
import '../../../location/data/active_location_repository.dart';
import '../../../location/presentation/providers/active_location_provider.dart';
import '../../../location/presentation/widgets/location_switcher_sheet.dart';
import '../../../notifications/presentation/providers/notification_providers.dart';
import '../../../video_player/presentation/providers/video_playback_preload_provider.dart';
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
    final activeLoc = ref.watch(activeLocationProvider).asData?.value.active;
    final unserved = activeLoc != null && !activeLoc.serviced;
    final cartCount = ref.watch(cartItemCountProvider);
    // The floating tab bar sits this far above the screen bottom; the cart bar
    // floats just above it, and the list reserves room so nothing hides behind.
    final bottomInset = MediaQuery.of(context).padding.bottom;
    final navClearance =
        (bottomInset > 0 ? bottomInset : 16) + AppSpacing.tabBarHeight;

    final heroBanner = homeContent == null
        ? null
        : bannerForPlacement(homeContent, 'HERO');
    final promoBanner = homeContent == null
        ? null
        : bannerForPlacement(homeContent, 'PROMO');
    final searchHints = homeContent?.config.searchHints ?? const <String>[];
    final searchHint = searchHints.isNotEmpty
        ? "Search '${searchHints.first}', a pro…"
        : "Search 'hair botox', 'bridal', a pro…";

    return Scaffold(
      body: Stack(
        children: [
          SafeArea(
            bottom: false,
            child: ListView(
              padding: EdgeInsets.only(
                bottom: cartCount > 0 ? navClearance + 80 : 120,
              ),
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
                  child: _Header(
                    unread: unread,
                    city: city,
                    onLocationTap: () => showLocationSwitcher(context),
                  ),
                ),
                const SizedBox(height: 16),
                if (unserved) ...[
                  // Dedicated "we're not here yet" experience: lead with the message,
                  // give the action (cities we serve), then sell the breadth + Takes.
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: _ComingSoonHero(
                      label: activeLoc.displayLabel.trim().isNotEmpty
                          ? activeLoc.displayLabel.trim()
                          : activeLoc.city.trim(),
                    ),
                  ),
                  const SizedBox(height: 28),
                  _AvailableCities(
                    onPick: (area) => _selectServedCity(ref, area),
                  ),
                  const SizedBox(height: 28),
                  const Padding(
                    padding: EdgeInsets.fromLTRB(20, 0, 20, 14),
                    child: VihiSectionHead(title: 'What we do'),
                  ),
                  categories.when(
                    loading: () => const _CategoriesSkeleton(),
                    error: (_, _) => const SizedBox.shrink(),
                    data: (cats) => _CategoryGrid(categories: cats),
                  ),
                  const SizedBox(height: 28),
                  const Padding(
                    padding: EdgeInsets.fromLTRB(20, 0, 20, 14),
                    child: VihiSectionHead(title: 'A peek at our work'),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: _FeaturedHero(
                      banner: heroBanner,
                      onTap: () => context.go(AppRoutes.takes),
                    ),
                  ),
                  const SizedBox(height: 26),
                ] else ...[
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
                  takes.maybeWhen(
                    data: (items) => items.isEmpty
                        ? const SizedBox.shrink()
                        : _TakesStrip(items: items),
                    orElse: () => const SizedBox.shrink(),
                  ),
                  topPros.maybeWhen(
                    data: (pros) => pros.isEmpty
                        ? const SizedBox.shrink()
                        : _TopPros(pros: pros),
                    orElse: () => const SizedBox.shrink(),
                  ),
                  const SizedBox(height: 26),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: _ComboBanner(banner: promoBanner),
                  ),
                ],
              ],
            ),
          ),
          if (cartCount > 0)
            Positioned(
              left: 20,
              right: 20,
              bottom: navClearance + 10,
              child: const HomeCartBar(),
            ),
        ],
      ),
    );
  }
}

/// Switch the active location to a served city (from the "Available now" cards).
void _selectServedCity(WidgetRef ref, userv1.ServedArea area) {
  final label = area.displayName.trim().isNotEmpty
      ? area.displayName.trim()
      : area.city.trim();
  ref
      .read(activeLocationProvider.notifier)
      .setActive(
        ActiveLocation(
          city: area.city.trim(),
          displayLabel: label,
          lat: area.centerLat,
          lng: area.centerLng,
          areaId: area.id,
          serviced: true,
          source: ActiveLocationSource.cityCard,
        ),
      );
}

/// Hero block for the "we're not here yet" Home: states the message warmly and
/// points the user at the served-city cards + showcase below.
class _ComingSoonHero extends StatelessWidget {
  const _ComingSoonHero({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final scheme = context.appFontScheme;
    final colors = context.colors;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(22, 26, 22, 26),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF2C2215), Color(0xFF17110A)],
        ),
        borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
        border: Border.all(color: colors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: colors.gold.withValues(alpha: 0.14),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.near_me_disabled_outlined,
              color: colors.gold,
              size: 24,
            ),
          ),
          const SizedBox(height: 18),
          Text(
            label.isEmpty ? "We're not here yet" : 'Not available in\n$label yet',
            style: TextStyle(
              fontFamily: scheme.headingFontFamily,
              fontFamilyFallback: scheme.fontFamilyFallback,
              fontSize: 26,
              height: 1.15,
              fontWeight: FontWeight.w700,
              color: colors.text,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            "ViHi at-home beauty isn't live in your area yet - but we're "
            "expanding fast. Pick a city we serve below to start booking, or "
            "scroll on to see what we do.",
            style: TextStyle(color: colors.muted, fontSize: 14, height: 1.45),
          ),
        ],
      ),
    );
  }
}

/// Horizontal carousel of served cities (the primary action on the unserved
/// Home): tapping one switches the active location to that city.
class _AvailableCities extends ConsumerWidget {
  const _AvailableCities({required this.onPick});

  final void Function(userv1.ServedArea area) onPick;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final areas = ref.watch(servedAreasProvider).asData?.value ?? const [];
    if (areas.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.fromLTRB(20, 0, 20, 14),
          child: VihiSectionHead(title: 'Available now'),
        ),
        SizedBox(
          // 172 at the default text scale; the text block (LIVE chip + city +
          // 2-line tagline) grows with the user's font size, the imagery
          // padding does not.
          height: 102 + MediaQuery.textScalerOf(context).scale(70),
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            itemCount: areas.length,
            separatorBuilder: (_, _) => const SizedBox(width: 14),
            itemBuilder: (context, i) => _AvailableCityCard(
              area: areas[i],
              onTap: () => onPick(areas[i]),
            ),
          ),
        ),
      ],
    );
  }
}

class _AvailableCityCard extends StatelessWidget {
  const _AvailableCityCard({required this.area, required this.onTap});

  final userv1.ServedArea area;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final label = area.displayName.trim().isNotEmpty
        ? area.displayName.trim()
        : area.city.trim();
    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: 150,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(AppSpacing.radiusCard),
          child: VihiImageFill(
            imageUrl: area.imageUrl.trim().isNotEmpty ? area.imageUrl : null,
            gradient: const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFF2A2114), Color(0xFF161009)],
            ),
            radius: AppSpacing.radiusCard,
            dim: 0.3,
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: context.colors.success.withValues(alpha: 0.9),
                      borderRadius: BorderRadius.circular(
                        AppSpacing.radiusFull,
                      ),
                    ),
                    child: const Text(
                      'LIVE',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 9,
                        letterSpacing: 0.8,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  const Spacer(),
                  Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                  if (area.tagline.trim().isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      area.tagline.trim(),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 11.5,
                        color: Colors.white70,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.unread, required this.city, this.onLocationTap});

  final int unread;
  final String city;
  final VoidCallback? onLocationTap;

  @override
  Widget build(BuildContext context) {
    final scheme = context.appFontScheme;
    final colors = context.colors;
    return Row(
      children: [
        Expanded(
          child: InkWell(
            onTap: onLocationTap,
            borderRadius: BorderRadius.circular(8),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 2),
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
                      color: colors.muted,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      Icon(Icons.location_on, size: 16, color: colors.gold),
                      const SizedBox(width: 4),
                      Flexible(
                        child: Text(
                          city,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontFamily: scheme.bodyFontFamily,
                            fontFamilyFallback: scheme.fontFamilyFallback,
                            fontWeight: FontWeight.w700,
                            fontSize: 16,
                            color: colors.text,
                          ),
                        ),
                      ),
                      Icon(
                        Icons.keyboard_arrow_down_rounded,
                        size: 20,
                        color: colors.text,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
        _BellButton(unread: unread),
        const SizedBox(width: 10),
        const _CartButton(),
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
    final colors = context.colors;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 50,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
          border: Border.all(color: colors.line, width: 1),
        ),
        child: Row(
          children: [
            Icon(Icons.search_rounded, size: 20, color: colors.muted),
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
                  color: colors.muted,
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
                        decoration: BoxDecoration(
                          color: context.colors.gold,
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
                          Shadow(
                            color: Color(0x80000000),
                            blurRadius: 14,
                            offset: Offset(0, 2),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        const Icon(
                          Icons.play_circle_fill_rounded,
                          size: 22,
                          color: Colors.white,
                        ),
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

/// Grid delegate for the 2-up category tiles. The design wants ~3:2 cards, but
/// the tile's fixed content (34px icon chip + serif name + tagline) sets a hard
/// floor — on narrow screens or large text scales a plain childAspectRatio
/// undershoots it and the tile overflows by a few pixels. Grow instead.
SliverGridDelegate _categoryGridDelegate(BuildContext context, double maxWidth) {
  const spacing = 12.0;
  final tileWidth = (maxWidth - spacing) / 2;
  final scheme = context.appFontScheme;
  // Measure the two text lines with their real styles + the user's text scale
  // (estimating line heights undershoots with the serif/fallback fonts).
  // Text widgets merge their style onto DefaultTextStyle (which carries the
  // theme's line-height multiplier) — measure the merged style, not the raw one.
  final baseStyle = DefaultTextStyle.of(context).style;
  double lineHeight(TextStyle style) {
    final painter = TextPainter(
      text: TextSpan(text: 'Ag', style: baseStyle.merge(style)),
      textDirection: TextDirection.ltr,
      textScaler: MediaQuery.textScalerOf(context),
    )..layout();
    // Ceil: the render pipeline snaps line boxes up to physical pixels, so a
    // fractional measurement can undershoot the painted height by ~1px/line.
    final h = painter.height.ceilToDouble();
    painter.dispose();
    return h;
  }

  // 13px padding × 2 + icon chip + breathing gap + name line + tagline line.
  final minContent = 26 +
      34 +
      8 +
      lineHeight(
        TextStyle(
          fontFamily: scheme.headingFontFamily,
          fontFamilyFallback: scheme.fontFamilyFallback,
          fontWeight: FontWeight.w600,
          fontSize: 19,
        ),
      ) +
      lineHeight(
        TextStyle(
          fontFamily: scheme.bodyFontFamily,
          fontFamilyFallback: scheme.fontFamilyFallback,
          fontWeight: FontWeight.w500,
          fontSize: 11.5,
        ),
      );
  return SliverGridDelegateWithFixedCrossAxisCount(
    crossAxisCount: 2,
    mainAxisSpacing: spacing,
    crossAxisSpacing: spacing,
    // +2 safety for sub-pixel rounding of the tile itself.
    mainAxisExtent: math.max(tileWidth / 1.5, minContent + 2),
  );
}

class _CategoriesSkeleton extends StatelessWidget {
  const _CategoriesSkeleton();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: LayoutBuilder(
        builder: (context, constraints) => GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: _categoryGridDelegate(context, constraints.maxWidth),
          itemCount: 4,
          itemBuilder: (_, _) => Container(
            decoration: BoxDecoration(
              color: context.colors.surface2,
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
      child: LayoutBuilder(
        builder: (context, constraints) => GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: _categoryGridDelegate(context, constraints.maxWidth),
          itemCount: categories.length,
          itemBuilder: (context, i) => _CategoryTile(
            category: categories[i],
            onTap: () => context.push(AppRoutes.categoryWith(categories[i].id)),
          ),
        ),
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
                  child: Icon(
                    iconForToken(category.icon),
                    size: 18,
                    color: Colors.white,
                  ),
                ),
              ),
              // Flexible so an unexpectedly short tile truncates the text
              // instead of painting overflow stripes.
              Flexible(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      category.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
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
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TopPros extends StatelessWidget {
  const _TopPros({required this.pros});

  final List<bookingv1.HomeProCard> pros;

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
            onAction: () => context.push(AppRoutes.discover),
          ),
          const SizedBox(height: 12),
          for (final p in pros.take(3))
            Padding(
              padding: const EdgeInsets.only(bottom: 11),
              child: _ProRow(
                pro: p,
                onTap: () =>
                    context.push(AppRoutes.proStorefrontWith(p.provider.id)),
              ),
            ),
        ],
      ),
    );
  }
}

class _ProRow extends StatelessWidget {
  const _ProRow({required this.pro, required this.onTap});

  final bookingv1.HomeProCard pro;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = context.appFontScheme;
    final colors = context.colors;
    final name = publicUserName(pro.provider);
    final verified = pro.provider.providerProfile.verified;
    final services = pro.topServices.join(' · ');
    final mutedStyle = TextStyle(
      fontFamily: scheme.bodyFontFamily,
      fontFamilyFallback: scheme.fontFamilyFallback,
      fontSize: 12,
      color: colors.muted,
    );
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(13),
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
          border: Border.all(color: colors.line, width: 1),
        ),
        child: Row(
          children: [
            VihiProAvatar(
              name: name,
              imageUrl: pro.provider.avatarUrl,
              size: 56,
            ),
            const SizedBox(width: 13),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontFamily: scheme.bodyFontFamily,
                            fontFamilyFallback: scheme.fontFamilyFallback,
                            fontWeight: FontWeight.w700,
                            fontSize: 15.5,
                            color: colors.text,
                          ),
                        ),
                      ),
                      if (verified) ...[
                        const SizedBox(width: 4),
                        Icon(
                          Icons.verified_rounded,
                          size: 15,
                          color: colors.gold,
                        ),
                      ],
                    ],
                  ),
                  if (services.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      services,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: scheme.bodyFontFamily,
                        fontFamilyFallback: scheme.fontFamilyFallback,
                        fontSize: 12.5,
                        color: colors.muted,
                      ),
                    ),
                  ],
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      if (pro.avgRating > 0) ...[
                        Icon(Icons.star_rounded, size: 14, color: colors.gold),
                        const SizedBox(width: 3),
                        Text(
                          pro.avgRating.toStringAsFixed(2),
                          style: TextStyle(
                            fontFamily: scheme.bodyFontFamily,
                            fontFamilyFallback: scheme.fontFamilyFallback,
                            fontWeight: FontWeight.w700,
                            fontSize: 12.5,
                            color: colors.text,
                          ),
                        ),
                      ],
                      if (pro.completedJobs > 0) ...[
                        const SizedBox(width: 10),
                        Text(
                          '${_thousands(pro.completedJobs)} jobs',
                          style: mutedStyle,
                        ),
                      ],
                      if (pro.distanceKm > 0) ...[
                        const SizedBox(width: 10),
                        Icon(Icons.location_on_rounded,
                            size: 12, color: colors.muted),
                        const SizedBox(width: 1),
                        Text(
                          '${pro.distanceKm.toStringAsFixed(1)} km',
                          style: mutedStyle,
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right_rounded, size: 20, color: colors.muted),
          ],
        ),
      ),
    );
  }
}

class _TakesStrip extends ConsumerWidget {
  const _TakesStrip({required this.items});

  final List<feedv1.FeedItem> items;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Padding(
      padding: const EdgeInsets.only(top: 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: VihiSectionHead(
              title: 'Watch pros at work',
              action: 'All reels',
              onAction: () => context.go(AppRoutes.takes),
            ),
          ),
          const SizedBox(height: 14),
          SizedBox(
            height: 256,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              physics: const BouncingScrollPhysics(),
              itemCount: items.length,
              separatorBuilder: (_, _) => const SizedBox(width: 13),
              itemBuilder: (context, i) {
                final v = items[i];
                return _TakeCard(
                  item: v,
                  onTap: () {
                    if (v.hlsUrl.isNotEmpty) {
                      unawaited(
                        ref
                            .read(videoPlaybackPreloadServiceProvider)
                            .preloadResolvedUrls([v.hlsUrl], max: 1),
                      );
                    } else if (v.heroMediaAssetId.isNotEmpty) {
                      unawaited(
                        ref
                            .read(videoPlaybackPreloadServiceProvider)
                            .preloadByVideoIds([v.heroMediaAssetId], max: 1),
                      );
                    }
                    // Guests can't open the authenticated shared-video feed
                    // (it 401s → "Failed to load content"). Route them to the
                    // public guest player anchored on this Take instead.
                    final isGuest =
                        ref.read(authStateProvider).asData?.value.status ==
                        AuthStatus.guest;
                    context.push(
                      isGuest
                          ? AppRoutes.guestTakesPlayerWith(v.contentId)
                          : AppRoutes.chatSharedVideoFeedWith(v.contentId),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _TakeCard extends StatelessWidget {
  const _TakeCard({required this.item, required this.onTap});

  final feedv1.FeedItem item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = context.appFontScheme;
    final colors = context.colors;
    final thumb = item.thumbnailUrl;
    final safeThumb =
        thumb.isNotEmpty ? SafeUrl.sanitizeNetworkUrl(thumb) : null;
    final caption = item.body.displayText.isNotEmpty
        ? item.body.displayText
        : item.body.sourceText;
    final proName = userFullNameOrUsername(
      displayName: item.creator.displayName,
      username: item.creator.username,
      userId: item.creator.id,
      fallback: 'Pro',
    );
    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: 158,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(18),
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (safeThumb != null)
                VihiImage(
                  url: safeThumb,
                  fit: BoxFit.cover,
                  placeholder: (_, _) => ColoredBox(color: colors.surface2),
                  errorWidget: (_, _, _) => ColoredBox(color: colors.surface2),
                )
              else
                ColoredBox(color: colors.surface2),
              // Bottom scrim for caption legibility.
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    stops: [0.35, 1],
                    colors: [Colors.transparent, Color(0xCC000000)],
                  ),
                ),
              ),
              // Play affordance.
              Positioned(
                top: 10,
                left: 10,
                child: Container(
                  width: 34,
                  height: 34,
                  decoration: const BoxDecoration(
                    color: Color(0x66000000),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.play_arrow_rounded,
                      size: 22, color: Colors.white),
                ),
              ),
              if (item.linkedPackageId.isNotEmpty)
                Positioned(
                  top: 10,
                  right: 10,
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: colors.gold,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(Icons.shopping_bag_rounded,
                        size: 13, color: colors.onGold),
                  ),
                ),
              Positioned(
                left: 12,
                right: 12,
                bottom: 12,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (caption.isNotEmpty)
                      Text(
                        caption,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontFamily: scheme.bodyFontFamily,
                          fontFamilyFallback: scheme.fontFamilyFallback,
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                          height: 1.25,
                          color: Colors.white,
                        ),
                      ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        VihiProAvatar(
                          name: proName,
                          imageUrl: item.creator.avatarUrl,
                          size: 20,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            proName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontFamily: scheme.bodyFontFamily,
                              fontFamilyFallback: scheme.fontFamilyFallback,
                              fontWeight: FontWeight.w500,
                              fontSize: 12,
                              color: Colors.white,
                            ),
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

/// Thousands-grouped integer for compact stats (e.g. 1240 → "1,240").
String _thousands(int n) {
  final s = n.abs().toString();
  final buf = StringBuffer();
  for (var i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) buf.write(',');
    buf.write(s[i]);
  }
  return n < 0 ? '-$buf' : buf.toString();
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

/// Home-header cart button: matches [_BellButton]'s chrome with a gold
/// item-count badge. Routes to the cart.
class _CartButton extends ConsumerWidget {
  const _CartButton();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = context.appFontScheme;
    final colors = context.colors;
    final count = ref.watch(cartItemCountProvider);
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Material(
          color: colors.surface2,
          shape: const CircleBorder(),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () => context.push(AppRoutes.cart),
            child: SizedBox(
              width: 44,
              height: 44,
              child: Center(
                child: Icon(
                  Icons.shopping_cart_outlined,
                  size: 22,
                  color: colors.text,
                ),
              ),
            ),
          ),
        ),
        if (count > 0)
          Positioned(
            right: 2,
            top: 2,
            child: Container(
              constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
              padding: const EdgeInsets.symmetric(horizontal: 4),
              decoration: BoxDecoration(
                color: colors.gold,
                borderRadius: BorderRadius.circular(AppSpacing.radiusFull),
              ),
              child: Center(
                child: Text(
                  count > 99 ? '99+' : '$count',
                  style: TextStyle(
                    fontFamily: scheme.bodyFontFamily,
                    fontFamilyFallback: scheme.fontFamilyFallback,
                    fontSize: 9,
                    fontWeight: FontWeight.w800,
                    color: colors.onGold,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _BellButton extends StatelessWidget {
  const _BellButton({required this.unread});

  final int unread;

  @override
  Widget build(BuildContext context) {
    final scheme = context.appFontScheme;
    final colors = context.colors;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Material(
          color: colors.surface2,
          shape: const CircleBorder(),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () => context.push(AppRoutes.notifications),
            child: SizedBox(
              width: 44,
              height: 44,
              child: Center(
                child: Icon(
                  Icons.notifications_none_rounded,
                  size: 22,
                  color: colors.text,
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
                color: colors.error,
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
