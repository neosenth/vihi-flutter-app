import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:vihi_api/booking/v1/booking.pb.dart' as bookingv1;

import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/vihi_colors.dart';
import '../../../../shared/widgets/vihi_primitives.dart';
import '../../../cart/presentation/widgets/cart_bars.dart';
import '../catalog_visuals.dart';
import '../providers/catalog_providers.dart';

/// Category → subcategory grid. Picking a service opens the pros list.
class CategoryScreen extends ConsumerWidget {
  const CategoryScreen({super.key, required this.categoryId});

  final String categoryId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(servicesInCategoryProvider(categoryId));
    return Scaffold(
      body: async.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => const VihiPlaceholder(
          icon: Icons.error_outline_rounded,
          title: 'Something went wrong',
          message: 'Could not load services. Pull back and try again.',
        ),
        data: (res) {
          final cat = res.category;
          final subs = res.subcategories;
          return ListView(
            padding: const EdgeInsets.only(bottom: 120),
            children: [
              _Hero(category: cat),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const VihiSectionHead(title: 'Choose a service'),
                    const SizedBox(height: 14),
                    GridView.count(
                      crossAxisCount: 2,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      mainAxisSpacing: 13,
                      crossAxisSpacing: 13,
                      childAspectRatio: 0.86,
                      children: [
                        for (var i = 0; i < subs.length; i++)
                          _ServiceTile(
                            sub: subs[i],
                            index: i,
                            // Land straight on the Service screen (subcategory
                            // header + its pros). The curated catalog "menu"
                            // (ServiceMenuScreen) is kept only for the home
                            // combo deeplink.
                            onTap: () => context.push(
                              AppRoutes.serviceProsWith(subs[i].id),
                              extra: (
                                name: subs[i].name,
                                imageUrl: subs[i].imageUrl,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _Hero extends StatelessWidget {
  const _Hero({required this.category});

  final bookingv1.ServiceCategory category;

  @override
  Widget build(BuildContext context) {
    final scheme = context.appFontScheme;
    return SizedBox(
      // Notch-aware: a fixed content band below the safe area, so the column
      // never overflows the hero regardless of the device's top inset.
      height: MediaQuery.of(context).padding.top + 156,
      child: VihiImageFill(
        gradient: categoryGradient(category.slug),
        imageUrl: category.imageUrl,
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
            // safe-area inset can never push the buttons onto the eyebrow/title.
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
                    if (category.tagline.isNotEmpty)
                      Text(
                        category.tagline.toUpperCase(),
                        style: TextStyle(
                          fontFamily: scheme.bodyFontFamily,
                          fontFamilyFallback: scheme.fontFamilyFallback,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.4,
                          color: const Color(0xCCFFFFFF),
                        ),
                      ),
                    Text(
                      category.name,
                      style: TextStyle(
                        fontFamily: scheme.headingFontFamily,
                        fontFamilyFallback: scheme.fontFamilyFallback,
                        fontSize: 36,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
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

class _ServiceTile extends StatelessWidget {
  const _ServiceTile({
    required this.sub,
    required this.index,
    required this.onTap,
  });

  final bookingv1.ServiceCategory sub;
  final int index;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = context.appFontScheme;
    final colors = context.colors;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
          border: Border.all(color: colors.line, width: 1),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: 104,
              child: VihiImageFill(
                gradient: serviceGradient(index),
                imageUrl: sub.imageUrl,
                label: 'service',
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(13, 11, 13, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    sub.name,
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
                  const SizedBox(height: 5),
                  Row(
                    children: [
                      Text(
                        'See pros',
                        style: TextStyle(
                          fontFamily: scheme.bodyFontFamily,
                          fontFamilyFallback: scheme.fontFamilyFallback,
                          fontSize: 13,
                          color: colors.muted,
                        ),
                      ),
                      Icon(
                        Icons.chevron_right_rounded,
                        size: 16,
                        color: colors.gold,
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
