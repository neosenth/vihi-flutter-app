import 'package:flutter/material.dart';
import 'package:vihi_api/gig/v1/gig.pb.dart' as gigv1;

import '../../../../l10n/app_localizations.dart';
import 'gig_urgency_visuals.dart';

class GigUrgencyBadge extends StatelessWidget {
  const GigUrgencyBadge({
    super.key,
    required this.urgency,
    this.showRegular = false,
    this.padding = const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
    this.fontSize = 13,
    this.iconSize = 16,
    this.iconSpacing = 4,
    this.borderRadius = 999,
    this.showShadow = false,
  });

  final gigv1.GigUrgency urgency;
  final bool showRegular;
  final EdgeInsetsGeometry padding;
  final double fontSize;
  final double iconSize;
  final double iconSpacing;
  final double borderRadius;
  final bool showShadow;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final style = _styleForUrgency(
      urgency,
      l10n: l10n,
      showRegular: showRegular,
    );
    if (style == null) return const SizedBox.shrink();

    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: style.backgroundColor,
        borderRadius: BorderRadius.circular(borderRadius),
        boxShadow: showShadow
            ? [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.16),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ]
            : null,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (style.icon != null) ...[
            Icon(style.icon, color: style.foregroundColor, size: iconSize),
            SizedBox(width: iconSpacing),
          ],
          Text(
            style.label,
            style: TextStyle(
              color: style.foregroundColor,
              fontSize: fontSize,
              fontWeight: FontWeight.w700,
              height: 1,
            ),
          ),
        ],
      ),
    );
  }
}

class _GigUrgencyBadgeStyle {
  const _GigUrgencyBadgeStyle({
    required this.label,
    required this.backgroundColor,
    required this.foregroundColor,
    this.icon,
  });

  final String label;
  final Color backgroundColor;
  final Color foregroundColor;
  final IconData? icon;
}

_GigUrgencyBadgeStyle? _styleForUrgency(
  gigv1.GigUrgency urgency, {
  required AppLocalizations l10n,
  required bool showRegular,
}) {
  switch (urgency) {
    case gigv1.GigUrgency.GIG_URGENCY_URGENT:
      return _GigUrgencyBadgeStyle(
        label: l10n.gigDetailsUrgent,
        backgroundColor: Color(0xFFEF3C3C),
        foregroundColor: Colors.white,
        icon: gigUrgencyIcon(gigv1.GigUrgency.GIG_URGENCY_URGENT),
      );
    case gigv1.GigUrgency.GIG_URGENCY_HIGH_PRIORITY:
      return _GigUrgencyBadgeStyle(
        label: l10n.highPriority,
        backgroundColor: Color(0xFFF16D34),
        foregroundColor: Colors.white,
        icon: gigUrgencyIcon(gigv1.GigUrgency.GIG_URGENCY_HIGH_PRIORITY),
      );
    case gigv1.GigUrgency.GIG_URGENCY_REGULAR:
      if (!showRegular) return null;
      return _GigUrgencyBadgeStyle(
        label: l10n.regular,
        backgroundColor: Color(0xFFF3F4F6),
        foregroundColor: Color(0xFF4B5563),
        icon: gigUrgencyIcon(
          gigv1.GigUrgency.GIG_URGENCY_REGULAR,
          showRegular: true,
        ),
      );
    default:
      if (!showRegular) return null;
      return _GigUrgencyBadgeStyle(
        label: l10n.regular,
        backgroundColor: const Color(0xFFF3F4F6),
        foregroundColor: const Color(0xFF4B5563),
        icon: gigUrgencyIcon(urgency, showRegular: true),
      );
  }
}
