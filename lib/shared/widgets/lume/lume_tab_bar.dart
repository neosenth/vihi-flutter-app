import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/constants/app_typography.dart';

/// One entry in a [LumeTabBar].
class LumeTabItem {
  const LumeTabItem({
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

/// Floating frosted-glass pill tab bar. Gold active icon/label, muted inactive,
/// optional gold badge. Mirrors the design's `TabBar`. Place inside a [Stack]
/// over the screen body (it adds its own bottom-inset padding) — not as a
/// Scaffold.bottomNavigationBar (it is meant to float over content).
class LumeTabBar extends StatelessWidget {
  const LumeTabBar({
    super.key,
    required this.items,
    required this.currentIndex,
    required this.onTap,
  });

  final List<LumeTabItem> items;
  final int currentIndex;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).padding.bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(16, 0, 16, bottomInset > 0 ? bottomInset : 16),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppSpacing.radiusTabBar),
        child: BackdropFilter(
          filter: ui.ImageFilter.blur(sigmaX: 18, sigmaY: 18),
          child: Container(
            height: AppSpacing.tabBarHeight,
            decoration: BoxDecoration(
              color: AppColors.glass,
              borderRadius: BorderRadius.circular(AppSpacing.radiusTabBar),
              border: Border.all(color: AppColors.line, width: 1),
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
                      child: _LumeTabButton(
                        item: items[i],
                        selected: i == currentIndex,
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

class _LumeTabButton extends StatelessWidget {
  const _LumeTabButton({
    required this.item,
    required this.selected,
    required this.onTap,
  });

  final LumeTabItem item;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = context.appFontScheme;
    final iconColor = selected ? AppColors.gold : AppColors.muted;
    final labelColor = selected ? AppColors.text : AppColors.muted;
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
                Icon(icon, size: 23, color: iconColor),
                if (item.badgeCount > 0)
                  Positioned(
                    top: -4,
                    right: -7,
                    child: Container(
                      constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      decoration: BoxDecoration(
                        color: AppColors.gold,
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
                            color: AppColors.onGold,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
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
          ],
        ),
      ),
    );
  }
}
