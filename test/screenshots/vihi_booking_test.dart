import 'package:fixnum/fixnum.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vihi/features/booking/domain/booking_draft.dart';
import 'package:vihi/features/booking/presentation/providers/booking_providers.dart';
import 'package:vihi/features/booking/presentation/screens/booking_detail_screen.dart';
import 'package:vihi/features/booking/presentation/screens/booking_screen.dart';
import 'package:vihi/features/booking/presentation/screens/confirmation_screen.dart';
import 'package:vihi/features/booking/presentation/screens/summary_screen.dart';
import 'package:vihi/features/catalog/presentation/providers/catalog_providers.dart';
import 'package:vihi/features/shell/presentation/screens/bookings_screen.dart';
import 'package:vihi_api/booking/v1/booking.pb.dart' as bookingv1;
import 'package:vihi_api/user/v1/user.pb.dart' as userv1;

import '_catalog_fixtures.dart';
import '_harness.dart';

// Renders the ViHi client booking UX (flow → summary → confirmation → bookings
// list → booking detail) to PNG with provider overrides — backend-free.

final _addresses = [
  userv1.ClientAddress(
    id: 'home',
    label: 'Home',
    line1: '14B Sea Breeze, Carter Rd',
    area: 'Bandra W',
    city: 'Mumbai',
    isDefault: true,
  ),
];

userv1.PublicUser _rina() => userv1.PublicUser(
  id: 'rina',
  username: 'rina',
  firstName: 'Rina',
  lastName: 'Kapoor',
  isProvider: true,
);

bookingv1.Booking _booking(bookingv1.BookingStatus status) => bookingv1.Booking(
  id: 'bk-100482',
  status: status,
  bookingStyle: bookingv1.BookingStyle.BOOKING_STYLE_INSTANT_SLOT,
  serviceTitle: 'Hair Botox',
  provider: _rina(),
  scheduledStart: Int64(DateTime(2026, 6, 20, 10, 30).millisecondsSinceEpoch),
  durationMinutes: 90,
  addressLabel: 'Home',
  addressLine: '14B Sea Breeze, Bandra W',
  currency: 'INR',
  servicePriceMinor: Int64(249900),
  totalMinor: Int64(254800),
  completionCode: '4827',
  paymentState: bookingv1.BookingPaymentState.BOOKING_PAYMENT_STATE_HELD,
);

final _draft = BookingDraft(
  providerId: 'rina',
  providerName: 'Rina Kapoor',
  packageId: 'p-rina',
  subcategoryId: 'hair-botox',
  serviceTitle: 'Hair Botox',
  servicePriceMinor: 249900,
  durationMinutes: 90,
  scheduledStart: Int64(DateTime(2026, 6, 20, 10, 30).millisecondsSinceEpoch),
  slotLabel: 'Fri 20 · 10:30 AM',
  addons: const [
    BookingAddonChoice(id: 'head', name: 'Head massage', priceMinor: 19900, durationMinutes: 15),
  ],
  addressId: 'home',
  addressLabel: 'Home',
  addressLine: '14B Sea Breeze, Bandra W',
);

void main() {
  setUpAll(prepareTestEnv);

  testWidgets('vihi booking flow', (tester) async {
    await captureScreen(
      tester,
      name: 'vihi_30_booking',
      overrides: [
        proStorefrontProvider.overrideWith((ref, id) => sampleStorefront),
        clientAddressesProvider.overrideWith((ref) => _addresses),
        proAvailabilityProvider.overrideWith(
          (ref, args) => const <bookingv1.DayAvailability>[],
        ),
      ],
      child: const BookingScreen(providerId: 'rina', packageId: 'p-rina'),
    );
  });

  testWidgets('vihi booking summary', (tester) async {
    await captureScreen(
      tester,
      name: 'vihi_31_summary',
      child: SummaryScreen(draft: _draft),
    );
  });

  testWidgets('vihi booking confirmation', (tester) async {
    await captureScreen(
      tester,
      name: 'vihi_32_confirm',
      child: ConfirmationScreen(
        booking: _booking(bookingv1.BookingStatus.BOOKING_STATUS_CONFIRMED),
      ),
    );
  });

  testWidgets('vihi bookings list', (tester) async {
    await captureScreen(
      tester,
      name: 'vihi_33_bookings',
      overrides: [
        myBookingsProvider.overrideWith(
          (ref, filter) => [
            _booking(bookingv1.BookingStatus.BOOKING_STATUS_CONFIRMED),
            _booking(bookingv1.BookingStatus.BOOKING_STATUS_PRO_ENROUTE),
          ],
        ),
      ],
      child: const BookingsScreen(),
    );
  });

  testWidgets('vihi booking detail', (tester) async {
    await captureScreen(
      tester,
      name: 'vihi_34_detail',
      overrides: [
        bookingProvider.overrideWith(
          (ref, id) => _booking(bookingv1.BookingStatus.BOOKING_STATUS_CONFIRMED),
        ),
      ],
      child: const BookingDetailScreen(bookingId: 'bk-100482'),
    );
  });
}
