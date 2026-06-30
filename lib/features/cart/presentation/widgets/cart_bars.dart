import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/vihi_colors.dart';
import '../../../../shared/widgets/vihi_primitives.dart';
import '../../application/cart_controller.dart';

/// Cart-aware bottom CTA: a "View cart · n · ₹total" pill when the cart holds
/// items, else a disabled hint that the `+` on each package adds to cart.
/// Shared by the storefront and the focused Pro · Service screen.
class CartBottomBar extends ConsumerWidget {
  const CartBottomBar({
    super.key,
    required this.providerFirstName,
    required this.hasPackages,
  });

  final String providerFirstName;
  final bool hasPackages;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final count = ref.watch(cartItemCountProvider);
    final total = ref.watch(cartTotalMinorProvider);
    if (count > 0) {
      return VihiPillButton(
        label:
            'View cart · $count ${count == 1 ? 'item' : 'items'} · ${vihiFmtMinor(total)}',
        full: true,
        size: VihiPillButtonSize.lg,
        icon: Icons.shopping_cart_rounded,
        onPressed: () => context.push(AppRoutes.cart),
      );
    }
    return VihiPillButton(
      label: hasPackages
          ? 'Add a service to book $providerFirstName'
          : 'No services yet',
      full: true,
      size: VihiPillButtonSize.lg,
      icon: Icons.add_rounded,
      onPressed: null,
    );
  }
}

/// Floating "View cart · n · ₹total" pill shown above the shell on the Home
/// tab whenever the cart holds items; collapses to nothing when empty. Tapping
/// opens the cart.
class HomeCartBar extends ConsumerWidget {
  const HomeCartBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final count = ref.watch(cartItemCountProvider);
    final total = ref.watch(cartTotalMinorProvider);
    if (count == 0) return const SizedBox.shrink();
    return VihiPillButton(
      label:
          'View cart · $count ${count == 1 ? 'item' : 'items'} · ${vihiFmtMinor(total)}',
      full: true,
      size: VihiPillButtonSize.lg,
      icon: Icons.shopping_cart_rounded,
      onPressed: () => context.push(AppRoutes.cart),
    );
  }
}

/// Circular cart icon with an item-count badge, for image headers. Routes to
/// the cart.
class CartIconButton extends ConsumerWidget {
  const CartIconButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final count = ref.watch(cartItemCountProvider);
    final colors = context.colors;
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
              const Icon(
                Icons.shopping_cart_outlined,
                size: 20,
                color: Colors.white,
              ),
              if (count > 0)
                Positioned(
                  top: 6,
                  right: 6,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    constraints: const BoxConstraints(
                      minWidth: 16,
                      minHeight: 16,
                    ),
                    decoration: BoxDecoration(
                      color: colors.gold,
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      '$count',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 9,
                        height: 1,
                        color: colors.onGold,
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
