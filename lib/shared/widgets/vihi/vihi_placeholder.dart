import 'package:flutter/material.dart';

import '../../../core/constants/app_typography.dart';
import '../../../core/theme/vihi_colors.dart';

/// Centered ViHi empty / coming-soon state: a gold-tinted icon medallion, a
/// display-serif title and an optional muted message. Used for placeholder
/// tabs and empty lists.
class VihiPlaceholder extends StatelessWidget {
  const VihiPlaceholder({
    super.key,
    required this.icon,
    required this.title,
    this.message,
  });

  final IconData icon;
  final String title;
  final String? message;

  @override
  Widget build(BuildContext context) {
    final scheme = context.appFontScheme;
    final colors = context.colors;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 76,
              height: 76,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: colors.goldTint,
              ),
              child: Center(child: Icon(icon, size: 34, color: colors.gold)),
            ),
            const SizedBox(height: 20),
            Text(
              title,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: scheme.headingFontFamily,
                fontFamilyFallback: scheme.fontFamilyFallback,
                fontWeight: FontWeight.w600,
                fontSize: 26,
                color: colors.text,
              ),
            ),
            if (message != null)
              Padding(
                padding: const EdgeInsets.only(top: 10),
                child: Text(
                  message!,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: scheme.bodyFontFamily,
                    fontFamilyFallback: scheme.fontFamilyFallback,
                    fontSize: 14.5,
                    height: 1.5,
                    color: colors.muted,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
