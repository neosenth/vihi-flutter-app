import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import '../../core/constants/app_animations.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_typography.dart';
import '../../core/router/app_router.dart';
import '../../features/alerts/presentation/providers/notification_providers.dart';
import '../../features/create_post/presentation/providers/video_post_provider.dart';
import '../../features/create_post/presentation/widgets/create_post_dialog.dart';
import '../../l10n/app_localizations.dart';

/// Per-tab icon pair: unselected uses _copy variant, selected uses non-copy.
const List<({IconData unselected, IconData selected})> _navIconConfig = [
  (unselected: Iconsax.home_copy, selected: Iconsax.home_1),
  (unselected: Iconsax.discover_1_copy, selected: Iconsax.discover),
  (unselected: Iconsax.notification_copy, selected: Iconsax.notification),
  (unselected: Iconsax.user_copy, selected: Iconsax.user),
];

class BottomNavBar extends ConsumerWidget {
  final int currentIndex;

  /// When set (e.g. from ShellRoute), tab taps use this instead of context.go.
  /// Index is the nav bar index: 0=feed, 1=discover, 3=alerts, 4=profile (2=add button).
  final void Function(int index)? onTabTap;

  /// When true, uses light background and dark icons (Discover, Alerts, Profile).
  /// When false, uses dark bar with light icons (Feed).
  final bool useLightStyle;

  const BottomNavBar({
    super.key,
    required this.currentIndex,
    this.onTabTap,
    this.useLightStyle = false,
  });

  void _onTap(int index) {
    if (index == 2) return;
    HapticFeedback.lightImpact();
    if (onTabTap != null) {
      onTabTap!(index);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final isPostInProgress = ref.watch(videoPostProvider).isPostInProgress;
    final alertsUnread = ref.watch(alertsUnreadCountProvider);
    final decoration = useLightStyle
        ? BoxDecoration(
            color: AppColors.surface,
            border: Border(top: BorderSide(color: AppColors.divider)),
          )
        : const BoxDecoration(color: Colors.black);
    return Container(
      decoration: decoration,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 2),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _BottomNavItem(
                iconUnselected: _navIconConfig[0].unselected,
                iconSelected: _navIconConfig[0].selected,
                label: l10n.home,
                isSelected: currentIndex == 0,
                useLightStyle: useLightStyle,
                onTap: () =>
                    onTabTap != null ? _onTap(0) : context.go(AppRoutes.feed),
              ),
              _BottomNavItem(
                iconUnselected: _navIconConfig[1].unselected,
                iconSelected: _navIconConfig[1].selected,
                label: l10n.discover,
                isSelected: currentIndex == 1,
                useLightStyle: useLightStyle,
                onTap: () =>
                    onTabTap != null ? _onTap(1) : context.go(AppRoutes.search),
              ),
              Semantics(
                label: l10n.addPost,
                button: true,
                child: InkWell(
                  onTap: () {
                    if (isPostInProgress) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Please wait for current post to finish.',
                          ),
                        ),
                      );
                      return;
                    }
                    HapticFeedback.lightImpact();
                    CreatePostDialog.show(context);
                  },
                  borderRadius: BorderRadius.circular(8),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: 6,
                      horizontal: 16,
                    ),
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
                iconUnselected: _navIconConfig[2].unselected,
                iconSelected: _navIconConfig[2].selected,
                label: l10n.alerts,
                isSelected: currentIndex == 3,
                useLightStyle: useLightStyle,
                badgeCount: alertsUnread,
                onTap: () =>
                    onTabTap != null ? _onTap(3) : context.go(AppRoutes.alerts),
              ),
              _BottomNavItem(
                iconUnselected: _navIconConfig[3].unselected,
                iconSelected: _navIconConfig[3].selected,
                label: l10n.profileTitle,
                isSelected: currentIndex == 4,
                useLightStyle: useLightStyle,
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
  final IconData iconUnselected;
  final IconData iconSelected;
  final String label;
  final bool isSelected;
  final bool useLightStyle;
  final int badgeCount;
  final VoidCallback onTap;

  const _BottomNavItem({
    required this.iconUnselected,
    required this.iconSelected,
    required this.label,
    required this.isSelected,
    required this.useLightStyle,
    this.badgeCount = 0,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final unselectedColor = useLightStyle
        ? AppColors.iconSecondary
        : Colors.white54;
    final selectedColor = useLightStyle
        ? AppColors.textPrimary
        : AppColors.iconOnPrimary;
    final icon = isSelected ? iconSelected : iconUnselected;
    final targetColor = isSelected ? selectedColor : unselectedColor;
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
              tween: ColorTween(begin: unselectedColor, end: targetColor),
              duration: AppAnimations.microInteraction,
              curve: AppAnimations.dialogCurve,
              builder: (context, color, child) {
                final c = color ?? unselectedColor;
                return Column(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Icon(icon, color: c, size: 26),
                        if (badgeCount > 0)
                          Positioned(
                            top: -6,
                            right: -10,
                            child: Container(
                              constraints: const BoxConstraints(
                                minWidth: 16,
                                minHeight: 16,
                              ),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 4,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.error,
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                badgeCount > 99 ? '99+' : '$badgeCount',
                                textAlign: TextAlign.center,
                                style: AppTypography.caption.copyWith(
                                  color: Colors.white,
                                  fontSize: 9,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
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
