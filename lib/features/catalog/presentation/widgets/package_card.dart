import 'package:flutter/material.dart';
import 'package:vihi_api/user/v1/user.pb.dart' as userv1;

import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../../core/theme/vihi_colors.dart';
import '../../../../shared/widgets/vihi_primitives.dart';
import '../../../cart/presentation/widgets/add_to_cart_button.dart';

/// A provider service-package row: title + duration·price + perks, with an
/// add-to-cart stepper. Shared by the storefront Services tab and the focused
/// Pro · Service screen so the two never diverge.
class PackageCard extends StatelessWidget {
  const PackageCard({
    super.key,
    required this.package,
    required this.providerId,
    required this.providerName,
    required this.providerAvatarUrl,
    this.unavailable = false,
  });

  final userv1.ServicePackage package;
  final String providerId;
  final String providerName;
  final String providerAvatarUrl;

  /// Soft-pause pass-through: dims the add-to-cart control when the pro isn't
  /// taking new bookings.
  final bool unavailable;

  @override
  Widget build(BuildContext context) {
    final scheme = context.appFontScheme;
    final colors = context.colors;
    final p = package;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        border: Border.all(color: colors.line, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      p.title,
                      style: TextStyle(
                        fontFamily: scheme.bodyFontFamily,
                        fontFamilyFallback: scheme.fontFamilyFallback,
                        fontWeight: FontWeight.w700,
                        fontSize: 15.5,
                        color: colors.text,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(Icons.schedule_rounded,
                            size: 13, color: colors.muted),
                        const SizedBox(width: 4),
                        Text(
                          '${p.durationMinutes} min · ${vihiFmtMinor(p.priceMinor.toInt())}',
                          style: TextStyle(
                            fontFamily: scheme.bodyFontFamily,
                            fontFamilyFallback: scheme.fontFamilyFallback,
                            fontSize: 12.5,
                            color: colors.muted,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              AddToCartButton(
                providerId: providerId,
                providerName: providerName,
                providerAvatarUrl: providerAvatarUrl,
                package: p,
                unavailable: unavailable,
              ),
            ],
          ),
          if (p.perks.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  for (final perk in p.perks)
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: colors.surface2,
                        borderRadius: BorderRadius.circular(AppSpacing.radiusFull),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.check_rounded,
                              size: 11, color: colors.gold),
                          const SizedBox(width: 4),
                          Text(
                            perk,
                            style: TextStyle(
                              fontFamily: scheme.bodyFontFamily,
                              fontFamilyFallback: scheme.fontFamilyFallback,
                              fontSize: 11.5,
                              color: colors.muted,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
