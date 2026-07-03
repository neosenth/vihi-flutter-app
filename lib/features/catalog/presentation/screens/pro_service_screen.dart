import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:vihi_api/booking/v1/booking.pb.dart' as bookingv1;
import 'package:vihi_api/user/v1/user.pb.dart' as userv1;

import '../../../../core/constants/app_typography.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/vihi_colors.dart';
import '../../../../shared/widgets/vihi_button.dart';
import '../../../../shared/widgets/vihi_primitives.dart';
import '../../../cart/presentation/widgets/add_to_cart_button.dart';
import '../../../cart/presentation/widgets/cart_bars.dart';
import '../catalog_visuals.dart';
import '../providers/catalog_providers.dart';
import '../widgets/package_card.dart';
import '../widgets/pro_takes_rail.dart';

/// Focused "Pro · Service" screen: a compact pro header with a "View full
/// profile" button, then just this pro's packages in the chosen subcategory,
/// each addable to the cart. Reached by tapping a pro on the Service screen.
///
/// [autoAddPackageId] is the post-login resume hook: when a guest hit the cart
/// wall, we bring them back here and re-open that package's slot picker exactly
/// once after the storefront loads.
class ProServiceScreen extends ConsumerStatefulWidget {
  const ProServiceScreen({
    super.key,
    required this.providerId,
    required this.subcategoryId,
    this.subcategoryName = '',
    this.autoAddPackageId,
  });

  final String providerId;
  final String subcategoryId;
  final String subcategoryName;
  final String? autoAddPackageId;

  @override
  ConsumerState<ProServiceScreen> createState() => _ProServiceScreenState();
}

class _ProServiceScreenState extends ConsumerState<ProServiceScreen> {
  bool _autoAddFired = false;

  void _maybeAutoAdd(bookingv1.GetProStorefrontResponse res) {
    final pkgId = widget.autoAddPackageId;
    if (_autoAddFired || pkgId == null || pkgId.isEmpty) return;
    userv1.ServicePackage? pkg;
    for (final p in res.packages) {
      if (p.id == pkgId) {
        pkg = p;
        break;
      }
    }
    if (pkg == null) return;
    // Soft-paused pros can't take new bookings — drop the post-login resume.
    if (!res.provider.providerProfile.acceptingBookings) return;
    _autoAddFired = true;
    final picked = pkg;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      openAddToCartFlow(
        context,
        ref,
        providerId: widget.providerId,
        providerName: publicUserName(res.provider),
        providerAvatarUrl: res.provider.avatarUrl,
        package: picked,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final async = ref.watch(proStorefrontProvider(widget.providerId));
    return Scaffold(
      body: async.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => const VihiPlaceholder(
          icon: Icons.error_outline_rounded,
          title: 'Could not load this pro',
          message: 'Pull back and try again.',
        ),
        data: (res) {
          _maybeAutoAdd(res);
          return _Body(
            res: res,
            subcategoryId: widget.subcategoryId,
            subcategoryName: widget.subcategoryName,
          );
        },
      ),
    );
  }
}

class _Body extends StatelessWidget {
  const _Body({
    required this.res,
    required this.subcategoryId,
    required this.subcategoryName,
  });

  final bookingv1.GetProStorefrontResponse res;
  final String subcategoryId;
  final String subcategoryName;

  @override
  Widget build(BuildContext context) {
    final scheme = context.appFontScheme;
    final colors = context.colors;
    final pro = res.provider;
    final name = publicUserName(pro);
    final summary = res.ratingSummary;
    // Only this pro's packages in the chosen subcategory.
    final scoped =
        res.packages.where((p) => p.subcategoryId == subcategoryId).toList();
    final sectionTitle = subcategoryName.isEmpty
        ? 'Packages'
        : 'Packages in $subcategoryName';

    return Stack(
      children: [
        ListView(
          padding: const EdgeInsets.only(bottom: 130),
          children: [
            _Header(name: name, avatarUrl: pro.avatarUrl),
            Transform.translate(
              offset: const Offset(0, -36),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    VihiProAvatar(
                      name: name,
                      imageUrl: pro.avatarUrl,
                      size: 78,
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
                        fontSize: 28,
                        color: colors.text,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        VihiStars(value: summary.avgRating),
                        const SizedBox(width: 10),
                        Text(
                          '${summary.completedBookings} jobs · ${summary.totalReviews} reviews',
                          style: TextStyle(
                            fontFamily: scheme.bodyFontFamily,
                            fontFamilyFallback: scheme.fontFamilyFallback,
                            fontSize: 12.5,
                            color: colors.muted,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    VihiButton(
                      text: 'View full profile',
                      variant: VihiButtonVariant.outlined,
                      icon: Icons.person_outline_rounded,
                      onPressed: () => context.push(
                        AppRoutes.proStorefrontWith(pro.id),
                      ),
                    ),
                    const SizedBox(height: 24),
                    Text(
                      sectionTitle,
                      style: TextStyle(
                        fontFamily: scheme.headingFontFamily,
                        fontFamilyFallback: scheme.fontFamilyFallback,
                        fontWeight: FontWeight.w600,
                        fontSize: 18,
                        color: colors.text,
                      ),
                    ),
                    const SizedBox(height: 12),
                    if (scoped.isEmpty)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 20),
                        child: VihiPlaceholder(
                          icon: Icons.design_services_rounded,
                          title: 'No packages here',
                          message:
                              'This pro doesn\'t offer this service right now.',
                        ),
                      )
                    else
                      for (final p in scoped)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: PackageCard(
                            package: p,
                            providerId: pro.id,
                            providerName: name,
                            providerAvatarUrl: pro.avatarUrl,
                            unavailable:
                                !pro.providerProfile.acceptingBookings,
                          ),
                        ),
                    const SizedBox(height: 22),
                    ProTakesRail(
                      providerId: pro.id,
                      username: pro.username,
                      title: 'Watch ${name.split(' ').first}\'s work',
                      subcategoryId: subcategoryId,
                      onSeeAll: () =>
                          context.push(AppRoutes.proStorefrontWith(pro.id)),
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
                colors: [colors.bg, colors.bg.withValues(alpha: 0)],
                stops: const [0.6, 1.0],
              ),
            ),
            child: CartBottomBar(
              providerFirstName: name.split(' ').first,
              hasPackages: scoped.isNotEmpty,
            ),
          ),
        ),
      ],
    );
  }
}

/// Compact image header with a back button and cart icon.
class _Header extends StatelessWidget {
  const _Header({required this.name, required this.avatarUrl});

  final String name;
  final String avatarUrl;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 188,
      child: VihiImageFill(
        gradient: serviceGradient(name.hashCode),
        imageUrl: avatarUrl,
        child: Stack(
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [const Color(0x33141009), context.colors.bg],
                ),
              ),
              child: const SizedBox.expand(),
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
                    const CartIconButton(),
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
