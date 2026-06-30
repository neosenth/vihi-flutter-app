import 'package:flutter/material.dart';

import '../../../../core/theme/vihi_colors.dart';

class ReviewRatingStars extends StatelessWidget {
  const ReviewRatingStars({
    super.key,
    required this.score,
    this.size = 16,
    this.spacing = 1,
    this.maxStars = 5,
    this.activeColor,
    this.inactiveColor,
    this.onChanged,
    this.tapPadding = EdgeInsets.zero,
    this.semanticLabel,
  });

  final num score;
  final double size;
  final double spacing;
  final int maxStars;
  final Color? activeColor;
  final Color? inactiveColor;
  final ValueChanged<int>? onChanged;
  final EdgeInsetsGeometry tapPadding;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final resolvedActiveColor = activeColor ?? colors.gold;
    final resolvedInactiveColor = inactiveColor ?? colors.line;
    final filledCount = score.floor().clamp(0, maxStars);
    final stars = List.generate(maxStars, (index) {
      final filled = index < filledCount;
      final icon = Icon(
        Icons.star_rounded,
        size: size,
        color: filled ? resolvedActiveColor : resolvedInactiveColor,
      );
      final star = onChanged == null
          ? icon
          : GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => onChanged!(index + 1),
              child: Padding(padding: tapPadding, child: icon),
            );
      return Padding(
        padding: EdgeInsets.only(right: index == maxStars - 1 ? 0 : spacing),
        child: star,
      );
    });

    return Semantics(
      label: semanticLabel ?? '$filledCount out of $maxStars stars',
      child: Row(mainAxisSize: MainAxisSize.min, children: stars),
    );
  }
}
