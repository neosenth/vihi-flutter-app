import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import '../../core/constants/app_animations.dart';
import '../../core/constants/app_typography.dart';
import '../../core/router/app_router.dart';
import '../../core/theme/vihi_colors.dart';
import '../../features/notifications/presentation/providers/notification_providers.dart';
import '../../features/create_post/presentation/providers/video_post_provider.dart';
import '../../features/create_post/presentation/widgets/create_post_dialog.dart';
import '../../l10n/app_localizations.dart';
import 'vihi_pressable.dart';

/// Per-tab icon pair: unselected uses _copy variant, selected uses non-copy.
const List<({IconData unselected, IconData selected})> _navIconConfig = [
  (unselected: Iconsax.home_copy, selected: Iconsax.home_1),
  (unselected: Iconsax.discover_1_copy, selected: Iconsax.discover),
  (unselected: Iconsax.notification_copy, selected: Iconsax.notification),
  (unselected: Iconsax.user_copy, selected: Iconsax.user),
];

const double _kNavItemVerticalPadding = 6;
const double _kNavItemHorizontalPadding = 4;
const double _kNavIconBoxWidth = 34;
const double _kNavIconBoxHeight = 28;
const double _kNavLabelGap = 2;
const double _kNavLabelSlotHeight = 14;
const double _kNavAddButtonWidth = 54;
const double _kNavAddButtonHeight = 40;
const double _kNavAddBottomSpacer =
    _kNavIconBoxHeight +
    _kNavLabelGap +
    _kNavLabelSlotHeight -
    _kNavAddButtonHeight;

class BottomNavBar extends ConsumerWidget {
  final int currentIndex;

  /// When set (e.g. from ShellRoute), tab taps use this instead of context.go.
  /// Index is the nav bar index: 0=feed, 1=discover, 3=notifications, 4=profile (2=add button).
  final void Function(int index)? onTabTap;

  /// When true, uses light background and dark icons (Discover, Notifications, Profile).
  /// When false, uses dark bar with light icons (Feed).
  final bool useLightStyle;
  final GlobalKey? addButtonKey;

  const BottomNavBar({
    super.key,
    required this.currentIndex,
    this.onTabTap,
    this.useLightStyle = false,
    this.addButtonKey,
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
    final colors = context.colors;
    final l10n = AppLocalizations.of(context)!;
    final isPostInProgress = ref.watch(videoPostProvider).isPostInProgress;
    final notificationsUnread = ref.watch(notificationsUnreadCountProvider);
    final decoration = useLightStyle
        ? BoxDecoration(
            color: colors.surface,
            border: Border(top: BorderSide(color: colors.divider)),
          )
        : const BoxDecoration(color: Colors.black);
    return Container(
      decoration: decoration,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 2),
          child: Row(
            children: [
              Expanded(
                child: _BottomNavItem(
                  iconUnselected: _navIconConfig[0].unselected,
                  iconSelected: _navIconConfig[0].selected,
                  label: l10n.home,
                  isSelected: currentIndex == 0,
                  useLightStyle: useLightStyle,
                  onTap: () =>
                      onTabTap != null ? _onTap(0) : context.go(AppRoutes.feed),
                ),
              ),
              Expanded(
                child: _BottomNavItem(
                  iconUnselected: _navIconConfig[1].unselected,
                  iconSelected: _navIconConfig[1].selected,
                  label: l10n.discover,
                  isSelected: currentIndex == 1,
                  useLightStyle: useLightStyle,
                  onTap: () => onTabTap != null
                      ? _onTap(1)
                      : context.go(AppRoutes.discover),
                ),
              ),
              Expanded(
                child: _BottomNavAddItem(
                  buttonKey: addButtonKey,
                  semanticLabel: l10n.addPost,
                  useLightStyle: useLightStyle,
                  onTap: () {
                    if (isPostInProgress) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(l10n.createPostInProgressMessage),
                        ),
                      );
                      return;
                    }
                    HapticFeedback.lightImpact();
                    CreatePostDialog.show(context);
                  },
                ),
              ),
              Expanded(
                child: _BottomNavItem(
                  iconUnselected: _navIconConfig[2].unselected,
                  iconSelected: _navIconConfig[2].selected,
                  label: l10n.notificationsTitle,
                  isSelected: currentIndex == 3,
                  useLightStyle: useLightStyle,
                  badgeCount: notificationsUnread,
                  onTap: () => onTabTap != null
                      ? _onTap(3)
                      : context.go(AppRoutes.notifications),
                ),
              ),
              Expanded(
                child: _BottomNavItem(
                  iconUnselected: _navIconConfig[3].unselected,
                  iconSelected: _navIconConfig[3].selected,
                  label: l10n.profileTitle,
                  isSelected: currentIndex == 4,
                  useLightStyle: useLightStyle,
                  onTap: () => onTabTap != null
                      ? _onTap(4)
                      : context.go(AppRoutes.profile),
                ),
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
    final colors = context.colors;
    final unselectedColor = useLightStyle
        ? colors.iconSecondary
        : Colors.white54;
    final selectedColor = useLightStyle
        ? colors.textPrimary
        : colors.iconOnPrimary;
    final icon = isSelected ? iconSelected : iconUnselected;
    final targetColor = isSelected ? selectedColor : unselectedColor;
    return VihiPressable(
      semanticLabel: label,
      onTap: onTap,
      tone: useLightStyle
          ? VihiPressableTone.surface
          : VihiPressableTone.inverse,
      borderRadius: BorderRadius.circular(24),
      padding: const EdgeInsets.symmetric(
        vertical: _kNavItemVerticalPadding,
        horizontal: _kNavItemHorizontalPadding,
      ),
      child: SizedBox(
        width: double.infinity,
        child: TweenAnimationBuilder<Color?>(
          tween: ColorTween(begin: unselectedColor, end: targetColor),
          duration: AppAnimations.microInteraction,
          curve: AppAnimations.dialogCurve,
          builder: (context, color, child) {
            final c = color ?? unselectedColor;
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  width: _kNavIconBoxWidth,
                  height: _kNavIconBoxHeight,
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Align(
                        alignment: Alignment.center,
                        child: AnimatedScale(
                          scale: isSelected ? 1.08 : 1.0,
                          duration: AppAnimations.microInteraction,
                          curve: AppAnimations.dialogCurve,
                          child: Icon(icon, color: c, size: 26),
                        ),
                      ),
                      if (badgeCount > 0)
                        Positioned(
                          top: 1,
                          right: 1,
                          child: Container(
                            constraints: const BoxConstraints(
                              minWidth: 16,
                              minHeight: 16,
                            ),
                            padding: const EdgeInsets.symmetric(horizontal: 4),
                            decoration: BoxDecoration(
                              color: colors.error,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              badgeCount > 99 ? '99+' : '$badgeCount',
                              textAlign: TextAlign.center,
                              style: context.appTypography.caption.copyWith(
                                color: Colors.white,
                                fontSize: 9,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: _kNavLabelGap),
                SizedBox(
                  height: _kNavLabelSlotHeight,
                  child: Center(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        label,
                        maxLines: 1,
                        textAlign: TextAlign.center,
                        style: context.appTypography.caption.copyWith(
                          color: c,
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _BottomNavAddItem extends StatelessWidget {
  const _BottomNavAddItem({
    this.buttonKey,
    required this.semanticLabel,
    required this.useLightStyle,
    required this.onTap,
  });

  final GlobalKey? buttonKey;
  final String semanticLabel;
  final bool useLightStyle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return VihiPressable(
      semanticLabel: semanticLabel,
      onTap: onTap,
      tone: useLightStyle
          ? VihiPressableTone.surface
          : VihiPressableTone.inverse,
      borderRadius: BorderRadius.circular(24),
      padding: const EdgeInsets.symmetric(
        vertical: _kNavItemVerticalPadding,
        horizontal: _kNavItemHorizontalPadding,
      ),
      child: SizedBox(
        width: double.infinity,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              key: buttonKey,
              width: _kNavAddButtonWidth,
              height: _kNavAddButtonHeight,
              decoration: BoxDecoration(
                color: Colors.transparent,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: colors.primary, width: 1.5),
              ),
              child: Center(
                child: Icon(
                  Iconsax.add_copy,
                  color: colors.primary,
                  size: 24,
                ),
              ),
            ),
            const SizedBox(height: _kNavAddBottomSpacer),
          ],
        ),
      ),
    );
  }
}
