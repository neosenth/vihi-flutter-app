import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:vihi_api/booking/v1/booking.pb.dart' as bookingv1;
import 'package:vihi_api/user/v1/user.pb.dart' as userv1;

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../shared/widgets/vihi_primitives.dart';
import '../../../cart/application/cart_controller.dart';
import '../../../cart/presentation/widgets/add_to_cart_button.dart';
import '../catalog_visuals.dart';
import '../providers/catalog_providers.dart';

/// Storefront tab labels. `Featured` is a mixed landing tab (packages/combos
/// rail + videos); `Takes` holds the pro's service videos (placeholder until
/// the Takes pipeline lands).
const List<String> _kProTabs = ['Featured', 'Services', 'Takes', 'Reviews'];

/// Public pro storefront: hero + identity + stats + bio + Featured/Services/
/// Takes/Reviews tabs + a Book CTA.
class ProScreen extends ConsumerStatefulWidget {
  const ProScreen({super.key, required this.providerId});

  final String providerId;

  @override
  ConsumerState<ProScreen> createState() => _ProScreenState();
}

class _ProScreenState extends ConsumerState<ProScreen> {
  int _tab = 0; // 0=Featured 1=Services 2=Takes 3=Reviews

  @override
  Widget build(BuildContext context) {
    final async = ref.watch(proStorefrontProvider(widget.providerId));
    return Scaffold(
      body: async.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => const VihiPlaceholder(
          icon: Icons.error_outline_rounded,
          title: 'Could not load storefront',
          message: 'Pull back and try again.',
        ),
        data: (res) => _Content(
          res: res,
          tab: _tab,
          onTab: (t) => setState(() => _tab = t),
        ),
      ),
    );
  }
}

class _Content extends StatelessWidget {
  const _Content({required this.res, required this.tab, required this.onTab});

  final bookingv1.GetProStorefrontResponse res;
  final int tab;
  final ValueChanged<int> onTab;

  @override
  Widget build(BuildContext context) {
    final scheme = context.appFontScheme;
    final pro = res.provider;
    final name = publicUserName(pro);
    final profile = pro.providerProfile;
    final summary = res.ratingSummary;
    final tags = res.packages
        .map((p) => p.title)
        .toSet()
        .take(3)
        .join(' · ');
    final bio = profile.bioLong.isNotEmpty ? profile.bioLong : profile.headline;

    return Stack(
      children: [
        ListView(
          padding: const EdgeInsets.only(bottom: 130),
          children: [
            SizedBox(
              height: 210,
              child: VihiImageFill(
                gradient: serviceGradient(0),
                imageUrl: pro.avatarUrl,
                child: Stack(
                  children: [
                    const DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [Color(0x33141009), AppColors.bg],
                        ),
                      ),
                      child: SizedBox.expand(),
                    ),
                    SafeArea(
                      bottom: false,
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Material(
                              color: const Color(0x7314110D),
                              shape: const CircleBorder(),
                              clipBehavior: Clip.antiAlias,
                              child: InkWell(
                                onTap: () => context.pop(),
                                child: const SizedBox(
                                  width: 42,
                                  height: 42,
                                  child: Center(
                                    child: Icon(
                                      Icons.arrow_back_rounded,
                                      size: 20,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            const _CartIconButton(),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Transform.translate(
              offset: const Offset(0, -40),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    VihiProAvatar(
                      name: name,
                      imageUrl: pro.avatarUrl,
                      size: 84,
                      ring: true,
                      verified: pro.isProvider,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      name,
                      style: TextStyle(
                        fontFamily: scheme.headingFontFamily,
                        fontFamilyFallback: scheme.fontFamilyFallback,
                        fontWeight: FontWeight.w600,
                        fontSize: 30,
                        color: AppColors.text,
                      ),
                    ),
                    if (tags.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 2),
                        child: Text(
                          tags,
                          style: TextStyle(
                            fontFamily: scheme.bodyFontFamily,
                            fontFamilyFallback: scheme.fontFamilyFallback,
                            fontSize: 13.5,
                            color: AppColors.muted,
                          ),
                        ),
                      ),
                    const SizedBox(height: 16),
                    _StatRow(summary: summary),
                    if (bio.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 16),
                        child: Text(
                          bio,
                          style: TextStyle(
                            fontFamily: scheme.bodyFontFamily,
                            fontFamilyFallback: scheme.fontFamilyFallback,
                            fontSize: 14.5,
                            height: 1.55,
                            color: AppColors.text.withValues(alpha: 0.85),
                          ),
                        ),
                      ),
                    const SizedBox(height: 18),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          for (var i = 0; i < _kProTabs.length; i++)
                            Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: VihiChip(
                                label: _kProTabs[i],
                                active: i == tab,
                                onTap: () => onTab(i),
                              ),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    _TabBody(
                      tab: tab,
                      res: res,
                      providerId: pro.id,
                      providerName: name,
                      providerAvatarUrl: pro.avatarUrl,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: Container(
            padding: const EdgeInsets.fromLTRB(20, 22, 20, 30),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.bottomCenter,
                end: Alignment.topCenter,
                colors: [AppColors.bg, AppColors.bg.withValues(alpha: 0)],
                stops: const [0.6, 1.0],
              ),
            ),
            child: _StorefrontBottomBar(
              providerId: pro.id,
              providerFirstName: name.split(' ').first,
              hasPackages: res.packages.isNotEmpty,
            ),
          ),
        ),
      ],
    );
  }
}

/// Cart icon with an item-count badge (storefront hero). Routes to the cart.
class _CartIconButton extends ConsumerWidget {
  const _CartIconButton();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final count = ref.watch(cartItemCountProvider);
    return Material(
      color: const Color(0x7314110D),
      shape: const CircleBorder(),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.push(AppRoutes.cart),
        child: SizedBox(
          width: 42,
          height: 42,
          child: Stack(
            alignment: Alignment.center,
            children: [
              const Icon(Icons.shopping_cart_outlined, size: 20, color: Colors.white),
              if (count > 0)
                Positioned(
                  top: 6,
                  right: 6,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
                    decoration: const BoxDecoration(
                      color: AppColors.gold,
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      '$count',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 9,
                        height: 1,
                        color: AppColors.onGold,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Bottom CTA: when the cart has items, a "View cart" bar with the running
/// total; otherwise a hint to add a service (the `+` on each card adds to cart).
class _StorefrontBottomBar extends ConsumerWidget {
  const _StorefrontBottomBar({
    required this.providerId,
    required this.providerFirstName,
    required this.hasPackages,
  });

  final String providerId;
  final String providerFirstName;
  final bool hasPackages;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final count = ref.watch(cartItemCountProvider);
    final total = ref.watch(cartTotalMinorProvider);
    if (count > 0) {
      return VihiPillButton(
        label: 'View cart · $count ${count == 1 ? 'item' : 'items'} · ${vihiFmtMinor(total)}',
        full: true,
        size: VihiPillButtonSize.lg,
        icon: Icons.shopping_cart_rounded,
        onPressed: () => context.push(AppRoutes.cart),
      );
    }
    return VihiPillButton(
      label: hasPackages ? 'Add a service to book $providerFirstName' : 'No services yet',
      full: true,
      size: VihiPillButtonSize.lg,
      icon: Icons.add_rounded,
      onPressed: null,
    );
  }
}

class _StatRow extends StatelessWidget {
  const _StatRow({required this.summary});

  final bookingv1.UserRatingSummary summary;

  @override
  Widget build(BuildContext context) {
    final stats = <(String, String)>[
      (summary.avgRating.toStringAsFixed(2), 'rating'),
      ('${summary.completedBookings}', 'jobs done'),
      ('${summary.totalReviews}', 'reviews'),
    ];
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        border: Border.all(color: AppColors.line, width: 1),
      ),
      child: Row(
        children: [
          for (var i = 0; i < stats.length; i++)
            Expanded(child: _Stat(value: stats[i].$1, label: stats[i].$2, divider: i > 0)),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.value, required this.label, required this.divider});

  final String value;
  final String label;
  final bool divider;

  @override
  Widget build(BuildContext context) {
    final scheme = context.appFontScheme;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 13, horizontal: 6),
      decoration: divider
          ? const BoxDecoration(
              border: Border(left: BorderSide(color: AppColors.line)),
            )
          : null,
      child: Column(
        children: [
          Text(
            value,
            style: TextStyle(
              fontFamily: scheme.headingFontFamily,
              fontFamilyFallback: scheme.fontFamilyFallback,
              fontWeight: FontWeight.w600,
              fontSize: 18,
              color: AppColors.text,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: TextStyle(
              fontFamily: scheme.bodyFontFamily,
              fontFamilyFallback: scheme.fontFamilyFallback,
              fontSize: 10.5,
              fontWeight: FontWeight.w600,
              color: AppColors.muted,
            ),
          ),
        ],
      ),
    );
  }
}

class _TabBody extends StatelessWidget {
  const _TabBody({
    required this.tab,
    required this.res,
    required this.providerId,
    required this.providerName,
    required this.providerAvatarUrl,
  });

  final int tab;
  final bookingv1.GetProStorefrontResponse res;
  final String providerId;
  final String providerName;
  final String providerAvatarUrl;

  @override
  Widget build(BuildContext context) {
    switch (tab) {
      case 1:
        return _Services(
          packages: res.packages,
          providerId: providerId,
          providerName: providerName,
          providerAvatarUrl: providerAvatarUrl,
        );
      case 2:
        return const Padding(
          padding: EdgeInsets.symmetric(vertical: 24),
          child: VihiPlaceholder(
            icon: Icons.play_circle_outline_rounded,
            title: 'Takes coming soon',
            message: 'This pro\'s service videos arrive with Takes.',
          ),
        );
      case 3:
        return _Reviews(reviews: res.recentReviews);
      default:
        return _Featured(
          res: res,
          providerId: providerId,
          providerName: providerName,
          providerAvatarUrl: providerAvatarUrl,
        );
    }
  }
}

/// Mixed landing tab: a horizontal rail of the pro's packages/combos followed
/// by a videos section (Takes placeholder until that pipeline lands).
class _Featured extends StatelessWidget {
  const _Featured({
    required this.res,
    required this.providerId,
    required this.providerName,
    required this.providerAvatarUrl,
  });

  final bookingv1.GetProStorefrontResponse res;
  final String providerId;
  final String providerName;
  final String providerAvatarUrl;

  @override
  Widget build(BuildContext context) {
    final packages = res.packages;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (packages.isNotEmpty) ...[
          const _SectionHeader(title: 'Packages & combos'),
          const SizedBox(height: 12),
          SizedBox(
            height: 168,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: EdgeInsets.zero,
              physics: const BouncingScrollPhysics(),
              itemCount: packages.length,
              separatorBuilder: (_, _) => const SizedBox(width: 12),
              itemBuilder: (context, i) => _FeaturedPackageCard(
                package: packages[i],
                providerId: providerId,
                providerName: providerName,
                providerAvatarUrl: providerAvatarUrl,
              ),
            ),
          ),
          const SizedBox(height: 26),
        ],
        const _SectionHeader(title: 'Videos'),
        const SizedBox(height: 8),
        const VihiPlaceholder(
          icon: Icons.play_circle_outline_rounded,
          title: 'Takes coming soon',
          message: 'This pro\'s service videos arrive with Takes.',
        ),
      ],
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    final scheme = context.appFontScheme;
    return Text(
      title,
      style: TextStyle(
        fontFamily: scheme.headingFontFamily,
        fontFamilyFallback: scheme.fontFamilyFallback,
        fontWeight: FontWeight.w600,
        fontSize: 17,
        color: AppColors.text,
      ),
    );
  }
}

/// Compact package card used in the Featured horizontal rail.
class _FeaturedPackageCard extends StatelessWidget {
  const _FeaturedPackageCard({
    required this.package,
    required this.providerId,
    required this.providerName,
    required this.providerAvatarUrl,
  });

  final userv1.ServicePackage package;
  final String providerId;
  final String providerName;
  final String providerAvatarUrl;

  @override
  Widget build(BuildContext context) {
    final scheme = context.appFontScheme;
    return Container(
      width: 196,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        border: Border.all(color: AppColors.line, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            package.title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontFamily: scheme.bodyFontFamily,
              fontFamilyFallback: scheme.fontFamilyFallback,
              fontWeight: FontWeight.w700,
              fontSize: 14.5,
              height: 1.25,
              color: AppColors.text,
            ),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              const Icon(Icons.schedule_rounded, size: 12, color: AppColors.muted),
              const SizedBox(width: 4),
              Text(
                '${package.durationMinutes} min',
                style: TextStyle(
                  fontFamily: scheme.bodyFontFamily,
                  fontFamilyFallback: scheme.fontFamilyFallback,
                  fontSize: 12,
                  color: AppColors.muted,
                ),
              ),
            ],
          ),
          const Spacer(),
          Row(
            children: [
              Expanded(
                child: Text(
                  vihiFmtMinor(package.priceMinor.toInt()),
                  style: TextStyle(
                    fontFamily: scheme.headingFontFamily,
                    fontFamilyFallback: scheme.fontFamilyFallback,
                    fontWeight: FontWeight.w600,
                    fontSize: 18,
                    color: AppColors.text,
                  ),
                ),
              ),
              AddToCartButton(
                providerId: providerId,
                providerName: providerName,
                providerAvatarUrl: providerAvatarUrl,
                package: package,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Services extends StatelessWidget {
  const _Services({
    required this.packages,
    required this.providerId,
    required this.providerName,
    required this.providerAvatarUrl,
  });

  final List<userv1.ServicePackage> packages;
  final String providerId;
  final String providerName;
  final String providerAvatarUrl;

  @override
  Widget build(BuildContext context) {
    final scheme = context.appFontScheme;
    if (packages.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 24),
        child: VihiPlaceholder(
          icon: Icons.design_services_rounded,
          title: 'No services listed',
          message: 'This pro hasn\'t published services yet.',
        ),
      );
    }
    return Column(
      children: [
        for (final p in packages)
          Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
              border: Border.all(color: AppColors.line, width: 1),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            p.title,
                            style: TextStyle(
                              fontFamily: scheme.bodyFontFamily,
                              fontFamilyFallback: scheme.fontFamilyFallback,
                              fontWeight: FontWeight.w700,
                              fontSize: 15.5,
                              color: AppColors.text,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              const Icon(Icons.schedule_rounded, size: 13, color: AppColors.muted),
                              const SizedBox(width: 4),
                              Text(
                                '${p.durationMinutes} min · ${vihiFmtMinor(p.priceMinor.toInt())}',
                                style: TextStyle(
                                  fontFamily: scheme.bodyFontFamily,
                                  fontFamilyFallback: scheme.fontFamilyFallback,
                                  fontSize: 12.5,
                                  color: AppColors.muted,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    AddToCartButton(
                      providerId: providerId,
                      providerName: providerName,
                      providerAvatarUrl: providerAvatarUrl,
                      package: p,
                    ),
                  ],
                ),
                if (p.perks.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 10),
                    child: Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        for (final perk in p.perks)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                            decoration: BoxDecoration(
                              color: AppColors.surface2,
                              borderRadius: BorderRadius.circular(AppSpacing.radiusFull),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.check_rounded, size: 11, color: AppColors.gold),
                                const SizedBox(width: 4),
                                Text(
                                  perk,
                                  style: TextStyle(
                                    fontFamily: scheme.bodyFontFamily,
                                    fontFamilyFallback: scheme.fontFamilyFallback,
                                    fontSize: 11.5,
                                    color: AppColors.muted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}

class _Reviews extends StatelessWidget {
  const _Reviews({required this.reviews});

  final List<bookingv1.Rating> reviews;

  @override
  Widget build(BuildContext context) {
    final scheme = context.appFontScheme;
    if (reviews.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 24),
        child: VihiPlaceholder(
          icon: Icons.reviews_outlined,
          title: 'No reviews yet',
          message: 'Be the first to book and review this pro.',
        ),
      );
    }
    return Column(
      children: [
        for (final r in reviews)
          Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
              border: Border.all(color: AppColors.line, width: 1),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      r.rater.username.isNotEmpty ? r.rater.username : 'Client',
                      style: TextStyle(
                        fontFamily: scheme.bodyFontFamily,
                        fontFamilyFallback: scheme.fontFamilyFallback,
                        fontWeight: FontWeight.w700,
                        fontSize: 14.5,
                        color: AppColors.text,
                      ),
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        for (var i = 0; i < r.score; i++)
                          const Icon(Icons.star_rounded, size: 13, color: AppColors.gold),
                      ],
                    ),
                  ],
                ),
                if (r.reviewText.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      r.reviewText,
                      style: TextStyle(
                        fontFamily: scheme.bodyFontFamily,
                        fontFamilyFallback: scheme.fontFamilyFallback,
                        fontSize: 13.5,
                        height: 1.5,
                        color: AppColors.muted,
                      ),
                    ),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}
