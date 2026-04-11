import 'package:flutter/material.dart';

String? formatTabBadgeCount(int? count) {
  if (count == null || count <= 0) return null;
  if (count <= 99) return '$count';
  if (count <= 999) return '99+';
  if (count < 1000000) return '${count ~/ 1000}K+';
  if (count < 1000000000) return '${count ~/ 1000000}M+';
  return '${count ~/ 1000000000}B+';
}

class VihiTabCountBadge extends StatelessWidget {
  const VihiTabCountBadge({
    super.key,
    required this.count,
    this.backgroundColor = const Color(0xFFE11D48),
    this.textColor = Colors.white,
  });

  final int count;
  final Color backgroundColor;
  final Color textColor;

  @override
  Widget build(BuildContext context) {
    final label = formatTabBadgeCount(count);
    if (label == null) {
      return const SizedBox.shrink();
    }

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: label.length > 2 ? 6 : 4,
        vertical: 2,
      ),
      constraints: const BoxConstraints(minWidth: 18, minHeight: 18),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(999),
      ),
      alignment: Alignment.center,
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.fade,
        softWrap: false,
        style: TextStyle(
          color: textColor,
          fontSize: 10,
          fontWeight: FontWeight.w700,
          height: 1,
        ),
      ),
    );
  }
}
