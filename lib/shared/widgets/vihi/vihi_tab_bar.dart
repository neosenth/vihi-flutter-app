import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../../core/constants/app_spacing.dart';
import '../../../core/constants/app_typography.dart';
import '../../../core/theme/vihi_colors.dart';

/// One entry in a [VihiTabBar].
class VihiTabItem {
  const VihiTabItem({
    required this.icon,
    this.activeIcon,
    required this.label,
    this.badgeCount = 0,
  });

  final IconData icon;

  /// Optional filled/active variant of [icon] used when the tab is selected.
  final IconData? activeIcon;
  final String label;
  final int badgeCount;
}

/// Shared duration/curve for the bar's compact⇄full transition.
const Duration kVihiTabBarAnim = Duration(milliseconds: 260);
const Curve kVihiTabBarCurve = Curves.easeInOutCubic;

/// Floating frosted-glass pill tab bar. Gold active icon/label, muted inactive,
/// optional gold badge. Mirrors the design's `TabBar`. Place inside a [Stack]
/// over the screen body (it adds its own bottom-inset padding) — not as a
/// Scaffold.bottomNavigationBar (it is meant to float over content).
///
/// When [compact] is true the bar slims to an icon-only pill (labels collapse
/// away, height shrinks to [AppSpacing.tabBarHeightCompact]) for immersive
/// surfaces like the Takes feed. The change is animated, so toggling [compact]
/// while switching tabs reads as a smooth morph.
class VihiTabBar extends StatelessWidget {
  const VihiTabBar({
    super.key,
    required this.items,
    required this.currentIndex,
    required this.onTap,
    this.compact = false,
  });

  final List<VihiTabItem> items;
  final int currentIndex;
  final ValueChanged<int> onTap;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final bottomInset = MediaQuery.of(context).padding.bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(16, 0, 16, bottomInset > 0 ? bottomInset : 16),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppSpacing.radiusTabBar),
        child: BackdropFilter(
          filter: ui.ImageFilter.blur(sigmaX: 18, sigmaY: 18),
          child: AnimatedContainer(
            duration: kVihiTabBarAnim,
            curve: kVihiTabBarCurve,
            height: compact
                ? AppSpacing.tabBarHeightCompact
                : AppSpacing.tabBarHeight,
            decoration: BoxDecoration(
              color: colors.glass,
              borderRadius: BorderRadius.circular(AppSpacing.radiusTabBar),
              border: Border.all(color: colors.line, width: 1),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x99000000),
                  blurRadius: 30,
                  offset: Offset(0, 12),
                  spreadRadius: -10,
                ),
              ],
            ),
            child: Material(
              type: MaterialType.transparency,
              child: Row(
                children: [
                  for (var i = 0; i < items.length; i++)
                    Expanded(
                      child: _VihiTabButton(
                        item: items[i],
                        selected: i == currentIndex,
                        compact: compact,
                        onTap: () => onTap(i),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _VihiTabButton extends StatelessWidget {
  const _VihiTabButton({
    required this.item,
    required this.selected,
    required this.onTap,
    this.compact = false,
  });

  final VihiTabItem item;
  final bool selected;
  final bool compact;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = context.appFontScheme;
    final colors = context.colors;
    final iconColor = selected ? colors.gold : colors.muted;
    final labelColor = selected ? colors.text : colors.muted;
    final icon = selected ? (item.activeIcon ?? item.icon) : item.icon;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppSpacing.radiusTabBar),
      child: Semantics(
        button: true,
        selected: selected,
        label: item.label,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                // Icon grows in the compact (icon-only) bar; size animates so
                // the swap between full and compact reads as one smooth morph.
                TweenAnimationBuilder<double>(
                  duration: kVihiTabBarAnim,
                  curve: kVihiTabBarCurve,
                  tween: Tween<double>(
                    end: compact
                        ? AppSpacing.tabBarCompactIconSize
                        : AppSpacing.tabBarIconSize,
                  ),
                  builder: (context, size, _) =>
                      Icon(icon, size: size, color: iconColor),
                ),
                if (item.badgeCount > 0)
                  Positioned(
                    top: -4,
                    right: -7,
                    child: Container(
                      constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      decoration: BoxDecoration(
                        color: colors.gold,
                        borderRadius: BorderRadius.circular(AppSpacing.radiusFull),
                      ),
                      child: Center(
                        child: Text(
                          item.badgeCount > 99 ? '99+' : '${item.badgeCount}',
                          style: TextStyle(
                            fontFamily: scheme.bodyFontFamily,
                            fontFamilyFallback: scheme.fontFamilyFallback,
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                            color: colors.onGold,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            // Label collapses to zero height + fades out in compact mode, so the
            // pill morphs to icon-only smoothly rather than snapping.
            ClipRect(
              child: AnimatedAlign(
                duration: kVihiTabBarAnim,
                curve: kVihiTabBarCurve,
                alignment: Alignment.topCenter,
                heightFactor: compact ? 0.0 : 1.0,
                child: AnimatedOpacity(
                  duration: kVihiTabBarAnim,
                  curve: kVihiTabBarCurve,
                  opacity: compact ? 0.0 : 1.0,
                  child: Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      item.label,
                      maxLines: 1,
                      style: TextStyle(
                        fontFamily: scheme.bodyFontFamily,
                        fontFamilyFallback: scheme.fontFamilyFallback,
                        fontSize: 10.5,
                        fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                        letterSpacing: 0.2,
                        color: labelColor,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
