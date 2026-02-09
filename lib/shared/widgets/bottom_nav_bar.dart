import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import '../../core/constants/app_animations.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_typography.dart';
import '../../core/router/app_router.dart';
import '../../features/create_post/presentation/widgets/create_post_dialog.dart';
import '../../l10n/app_localizations.dart';

class BottomNavBar extends StatelessWidget {
  final int currentIndex;

  /// When set (e.g. from ShellRoute), tab taps use this instead of context.go.
  /// Index is the nav bar index: 0=feed, 1=discover, 3=alerts, 4=profile (2=add button).
  final void Function(int index)? onTabTap;

  const BottomNavBar({super.key, required this.currentIndex, this.onTabTap});

  void _onTap(int index) {
    if (index == 2) return;
    HapticFeedback.lightImpact();
    if (onTabTap != null) {
      onTabTap!(index);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Container(
      decoration: const BoxDecoration(color: Colors.black),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 2),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _BottomNavItem(
                icon: Iconsax.home_copy,
                label: l10n.home,
                isSelected: currentIndex == 0,
                onTap: () =>
                    onTabTap != null ? _onTap(0) : context.go(AppRoutes.feed),
              ),
              _BottomNavItem(
                icon: Iconsax.discover_1_copy,
                label: l10n.discover,
                isSelected: currentIndex == 1,
                onTap: () =>
                    onTabTap != null ? _onTap(1) : context.go(AppRoutes.search),
              ),
              Semantics(
                label: l10n.addPost,
                button: true,
                child: InkWell(
                  onTap: () {
                    HapticFeedback.lightImpact();
                    CreatePostDialog.show(context);
                  },
                  borderRadius: BorderRadius.circular(8),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                        vertical: 6, horizontal: 16),
                    child: Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(
                        Iconsax.add_copy,
                        color: Colors.white,
                        size: 26,
                      ),
                    ),
                  ),
                ),
              ),
              _BottomNavItem(
                icon: Iconsax.notification_copy,
                label: l10n.alerts,
                isSelected: currentIndex == 3,
                onTap: () =>
                    onTabTap != null ? _onTap(3) : context.go(AppRoutes.alerts),
              ),
              _BottomNavItem(
                icon: Iconsax.user_copy,
                label: l10n.profileTitle,
                isSelected: currentIndex == 4,
                onTap: () => onTabTap != null
                    ? _onTap(4)
                    : context.go(AppRoutes.profile),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BottomNavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _BottomNavItem({
    required this.icon,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: label,
      button: true,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 16),
          child: AnimatedScale(
            scale: isSelected ? 1.1 : 1.0,
            duration: AppAnimations.microInteraction,
            curve: AppAnimations.dialogCurve,
            child: TweenAnimationBuilder<Color?>(
              tween: ColorTween(
                begin: Colors.white54,
                end: isSelected ? AppColors.primary : Colors.white54,
              ),
              duration: AppAnimations.microInteraction,
              curve: AppAnimations.dialogCurve,
              builder: (context, color, child) {
                final c = color ?? Colors.white54;
                return Column(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(icon, color: c, size: 26),
                    const SizedBox(height: 2),
                    Text(
                      label,
                      style: AppTypography.caption.copyWith(
                            color: c,
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
