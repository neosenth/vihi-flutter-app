import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:vihi_api/booking/v1/booking.pb.dart' as bookingv1;

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../shared/widgets/vihi_primitives.dart';
import '../../../catalog/presentation/providers/catalog_providers.dart';

/// Booking flow step 3: confirmation. The pro will arrive at the chosen slot;
/// details are in the Bookings tab — no chat required.
class ConfirmationScreen extends StatelessWidget {
  const ConfirmationScreen({super.key, required this.booking});

  final bookingv1.Booking booking;

  @override
  Widget build(BuildContext context) {
    final scheme = context.appFontScheme;
    final proName = booking.hasProvider()
        ? publicUserName(booking.provider)
        : 'Your pro';
    final when = booking.scheduledStart.toInt() > 0
        ? DateFormat('EEE d MMM · h:mm a').format(
            DateTime.fromMillisecondsSinceEpoch(booking.scheduledStart.toInt()),
          )
        : 'soon';
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 96,
                  height: 96,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.goldTint,
                    border: Border.all(color: AppColors.gold),
                    boxShadow: const [
                      BoxShadow(color: AppColors.goldGlow, blurRadius: 50, spreadRadius: -10),
                    ],
                  ),
                  child: const Icon(Icons.check_rounded, size: 48, color: AppColors.gold),
                ),
              ),
              const SizedBox(height: 26),
              Text(
                'You’re booked!',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: scheme.headingFontFamily,
                  fontFamilyFallback: scheme.fontFamilyFallback,
                  fontWeight: FontWeight.w600,
                  fontSize: 34,
                  color: AppColors.text,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                '${proName.split(' ').first} will arrive on $when. You can track everything from Bookings.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: scheme.bodyFontFamily,
                  fontFamilyFallback: scheme.fontFamilyFallback,
                  fontSize: 15,
                  height: 1.55,
                  color: AppColors.muted,
                ),
              ),
              const SizedBox(height: 26),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
                  border: Border.all(color: AppColors.line, width: 1),
                ),
                child: Row(
                  children: [
                    VihiProAvatar(
                      name: proName,
                      imageUrl: booking.hasProvider() ? booking.provider.avatarUrl : '',
                      size: 44,
                    ),
                    const SizedBox(width: 13),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            proName,
                            style: TextStyle(
                              fontFamily: scheme.bodyFontFamily,
                              fontFamilyFallback: scheme.fontFamilyFallback,
                              fontWeight: FontWeight.w700,
                              fontSize: 14.5,
                              color: AppColors.text,
                            ),
                          ),
                          const SizedBox(height: 1),
                          Text(
                            'Booking #${_shortId(booking.id)} · ${booking.serviceTitle}',
                            style: TextStyle(
                              fontFamily: scheme.bodyFontFamily,
                              fontFamilyFallback: scheme.fontFamilyFallback,
                              fontSize: 12,
                              color: AppColors.muted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 30),
              VihiPillButton(
                label: 'View my bookings',
                full: true,
                size: VihiPillButtonSize.lg,
                onPressed: () => context.go(AppRoutes.bookings),
              ),
              const SizedBox(height: 11),
              VihiPillButton(
                label: 'Back to home',
                full: true,
                variant: VihiPillButtonVariant.ghost,
                onPressed: () => context.go(AppRoutes.home),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _shortId(String id) =>
      id.length <= 8 ? id.toUpperCase() : id.substring(0, 8).toUpperCase();
}
