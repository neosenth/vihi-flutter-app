import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../shared/widgets/vihi_primitives.dart';

/// A booked provider group: how many services were confirmed for that pro.
typedef CartConfirmEntry = ({String providerName, int count});

/// Shown after a successful cart checkout: a tick + per-provider summary +
/// a CTA into My Bookings. Bookings are already created + escrowed.
class CartConfirmationScreen extends StatelessWidget {
  const CartConfirmationScreen({super.key, required this.summary});

  final List<CartConfirmEntry> summary;

  @override
  Widget build(BuildContext context) {
    final scheme = context.appFontScheme;
    final totalServices = summary.fold<int>(0, (s, e) => s + e.count);
    final proCount = summary.length;
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
          child: Column(
            children: [
              const Spacer(),
              Container(
                width: 84,
                height: 84,
                decoration: const BoxDecoration(
                  color: AppColors.gold,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.check_rounded, size: 44, color: AppColors.onGold),
              ),
              const SizedBox(height: 24),
              Text(
                'You\'re booked!',
                style: TextStyle(
                  fontFamily: scheme.headingFontFamily,
                  fontFamilyFallback: scheme.fontFamilyFallback,
                  fontWeight: FontWeight.w600,
                  fontSize: 28,
                  color: AppColors.text,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                proCount == 1
                    ? '$totalServices ${totalServices == 1 ? 'service' : 'services'} confirmed'
                    : '$totalServices services across $proCount pros confirmed',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: scheme.bodyFontFamily,
                  fontFamilyFallback: scheme.fontFamilyFallback,
                  fontSize: 14.5,
                  color: AppColors.muted,
                ),
              ),
              const SizedBox(height: 24),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
                  border: Border.all(color: AppColors.line, width: 1),
                ),
                child: Column(
                  children: [
                    for (final e in summary)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              e.providerName,
                              style: TextStyle(
                                fontFamily: scheme.bodyFontFamily,
                                fontFamilyFallback: scheme.fontFamilyFallback,
                                fontWeight: FontWeight.w600,
                                fontSize: 14,
                                color: AppColors.text,
                              ),
                            ),
                            Text(
                              '${e.count} ${e.count == 1 ? 'service' : 'services'}',
                              style: TextStyle(
                                fontFamily: scheme.bodyFontFamily,
                                fontFamilyFallback: scheme.fontFamilyFallback,
                                fontSize: 13.5,
                                color: AppColors.muted,
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
              const Spacer(),
              VihiPillButton(
                label: 'View my bookings',
                full: true,
                size: VihiPillButtonSize.lg,
                icon: Icons.calendar_today_rounded,
                onPressed: () => context.go(AppRoutes.bookings),
              ),
              const SizedBox(height: 10),
              TextButton(
                onPressed: () => context.go(AppRoutes.home),
                child: const Text('Back to home', style: TextStyle(color: AppColors.muted)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
