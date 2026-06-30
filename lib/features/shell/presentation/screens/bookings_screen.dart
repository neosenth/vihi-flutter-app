import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:vihi_api/booking/v1/booking.pb.dart' as bookingv1;

import '../../../../app.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/vihi_colors.dart';
import '../../../../shared/providers/auth_state_provider.dart';
import '../../../../shared/widgets/vihi_primitives.dart';
import '../../../auth/presentation/widgets/guest_sign_in_panel.dart';
import '../../../booking/presentation/booking_status.dart';
import '../../../booking/presentation/providers/booking_providers.dart';
import '../../../catalog/presentation/providers/catalog_providers.dart';

/// Client Bookings tab — upcoming/past list from the booking-service. Tapping a
/// row opens the booking detail (status, completion code, actions). No chat.
class BookingsScreen extends ConsumerStatefulWidget {
  const BookingsScreen({super.key});

  @override
  ConsumerState<BookingsScreen> createState() => _BookingsScreenState();
}

class _BookingsScreenState extends ConsumerState<BookingsScreen> {
  bool _upcoming = true;

  @override
  Widget build(BuildContext context) {
    final scheme = context.appFontScheme;
    final colors = context.colors;
    // Guests get a logged-out empty state (D3); return BEFORE watching the
    // auth-required bookings list so a guest never triggers ListMyBookings.
    if (ref.watch(authStateProvider).asData?.value.status == AuthStatus.guest) {
      return Scaffold(
        body: SafeArea(
          child: GuestSignInPanel(
            title: context.l10n.guestBookingsTitle,
            message: context.l10n.guestBookingsMessage,
          ),
        ),
      );
    }
    final filter = _upcoming
        ? bookingv1.BookingListFilter.BOOKING_LIST_FILTER_UPCOMING
        : bookingv1.BookingListFilter.BOOKING_LIST_FILTER_PAST;
    final async = ref.watch(myBookingsProvider(filter));

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
              child: Text(
                'Bookings',
                style: TextStyle(
                  fontFamily: scheme.headingFontFamily,
                  fontFamilyFallback: scheme.fontFamilyFallback,
                  fontWeight: FontWeight.w600,
                  fontSize: 32,
                  color: colors.text,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 4),
              child: Row(
                children: [
                  VihiChip(
                    label: 'Upcoming',
                    active: _upcoming,
                    onTap: () => setState(() => _upcoming = true),
                  ),
                  const SizedBox(width: 8),
                  VihiChip(
                    label: 'Past',
                    active: !_upcoming,
                    onTap: () => setState(() => _upcoming = false),
                  ),
                ],
              ),
            ),
            Expanded(
              child: async.when(
                loading: () => const _Loading(),
                error: (_, _) => const VihiPlaceholder(
                  icon: Icons.error_outline_rounded,
                  title: 'Could not load bookings',
                  message: 'Pull to refresh and try again.',
                ),
                data: (bookings) {
                  if (bookings.isEmpty) {
                    return _Empty(upcoming: _upcoming);
                  }
                  return RefreshIndicator(
                    onRefresh: () async => ref.invalidate(myBookingsProvider(filter)),
                    color: colors.gold,
                    backgroundColor: colors.surface,
                    child: ListView.separated(
                      padding: const EdgeInsets.fromLTRB(20, 14, 20, 120),
                      itemCount: bookings.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 13),
                      itemBuilder: (_, i) => _BookingCard(booking: bookings[i]),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Loading extends StatelessWidget {
  const _Loading();
  @override
  Widget build(BuildContext context) {
    return Center(child: CircularProgressIndicator(color: context.colors.gold));
  }
}

class _Empty extends StatelessWidget {
  const _Empty({required this.upcoming});
  final bool upcoming;
  @override
  Widget build(BuildContext context) {
    return VihiPlaceholder(
      icon: Icons.event_available_rounded,
      title: upcoming ? 'No upcoming bookings' : 'No past bookings',
      message: upcoming
          ? 'Find a pro you love and book your\nfirst at-home session.'
          : 'Your completed appointments will\nappear here.',
    );
  }
}

class _BookingCard extends StatelessWidget {
  const _BookingCard({required this.booking});
  final bookingv1.Booking booking;

  @override
  Widget build(BuildContext context) {
    final scheme = context.appFontScheme;
    final colors = context.colors;
    final proName =
        booking.hasProvider() ? publicUserName(booking.provider) : 'Your pro';
    // Subtitle reads "with <pro>"; the avatar still uses the bare name for
    // initials, and the no-provider fallback stays as-is (no "with").
    final proLabel = booking.hasProvider() ? 'with $proName' : proName;
    final color = bookingStatusColor(colors, booking.status);
    final when = booking.scheduledStart.toInt() > 0
        ? DateFormat('EEE d MMM · h:mm a').format(
            DateTime.fromMillisecondsSinceEpoch(booking.scheduledStart.toInt()),
          )
        : '—';
    return GestureDetector(
      onTap: () => context.push(AppRoutes.bookingDetailWith(booking.id)),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
          border: Border.all(color: colors.line, width: 1),
        ),
        child: Column(
          children: [
            Row(
              children: [
                VihiProAvatar(
                  name: proName,
                  imageUrl: booking.hasProvider() ? booking.provider.avatarUrl : '',
                  size: 48,
                ),
                const SizedBox(width: 13),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        booking.serviceTitle,
                        style: TextStyle(
                          fontFamily: scheme.bodyFontFamily,
                          fontFamilyFallback: scheme.fontFamilyFallback,
                          fontWeight: FontWeight.w700,
                          fontSize: 15,
                          color: colors.text,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        proLabel,
                        style: TextStyle(
                          fontFamily: scheme.bodyFontFamily,
                          fontFamilyFallback: scheme.fontFamilyFallback,
                          fontSize: 12.5,
                          color: colors.muted,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(AppSpacing.radiusFull),
                  ),
                  child: Text(
                    bookingStatusLabel(booking.status),
                    style: TextStyle(
                      fontFamily: scheme.bodyFontFamily,
                      fontFamilyFallback: scheme.fontFamilyFallback,
                      fontWeight: FontWeight.w700,
                      fontSize: 11.5,
                      color: color,
                    ),
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 13),
              child: Divider(height: 1, color: colors.line),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Icon(Icons.calendar_today_rounded, size: 16, color: colors.gold),
                    const SizedBox(width: 7),
                    Text(
                      when,
                      style: TextStyle(
                        fontFamily: scheme.bodyFontFamily,
                        fontFamilyFallback: scheme.fontFamilyFallback,
                        fontSize: 13,
                        color: colors.text,
                      ),
                    ),
                  ],
                ),
                Text(
                  vihiFmtMinor(booking.totalMinor.toInt()),
                  style: TextStyle(
                    fontFamily: scheme.headingFontFamily,
                    fontFamilyFallback: scheme.fontFamilyFallback,
                    fontWeight: FontWeight.w600,
                    fontSize: 17,
                    color: colors.text,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
