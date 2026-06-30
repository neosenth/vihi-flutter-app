import 'package:flutter/material.dart';

import '../../../core/constants/app_typography.dart';
import '../../../core/theme/vihi_colors.dart';

/// Section heading: a display-serif title with an optional gold "action" link
/// (text + chevron) on the trailing edge. Mirrors `SectionHead`.
class VihiSectionHead extends StatelessWidget {
  const VihiSectionHead({
    super.key,
    required this.title,
    this.action,
    this.onAction,
  });

  final String title;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final scheme = context.appFontScheme;
    final colors = context.colors;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          child: Text(
            title,
            style: TextStyle(
              fontFamily: scheme.headingFontFamily,
              fontFamilyFallback: scheme.fontFamilyFallback,
              fontWeight: FontWeight.w600,
              fontSize: 23,
              letterSpacing: 0.2,
              color: colors.text,
            ),
          ),
        ),
        if (action != null) ...[
          const SizedBox(width: 12),
          InkWell(
            onTap: onAction,
            borderRadius: BorderRadius.circular(8),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 2),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    action!,
                    style: TextStyle(
                      fontFamily: scheme.bodyFontFamily,
                      fontFamilyFallback: scheme.fontFamilyFallback,
                      fontWeight: FontWeight.w600,
                      fontSize: 13.5,
                      color: colors.gold,
                    ),
                  ),
                  Icon(
                    Icons.chevron_right_rounded,
                    size: 16,
                    color: colors.gold,
                  ),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }
}
