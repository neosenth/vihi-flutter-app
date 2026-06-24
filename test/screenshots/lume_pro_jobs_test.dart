import 'package:fixnum/fixnum.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vihi/features/booking/presentation/providers/booking_providers.dart';
import 'package:vihi/features/booking/presentation/screens/job_detail_screen.dart';
import 'package:vihi/features/booking/presentation/screens/pro_jobs_screen.dart';
import 'package:vihi_api/booking/v1/booking.pb.dart' as bookingv1;
import 'package:vihi_api/user/v1/user.pb.dart' as userv1;

import '_harness.dart';

// Renders the Lumé pro Jobs UX (jobs list + in-progress job detail with the
// completion-code action) to PNG with provider overrides — backend-free.

bookingv1.Booking _job(
  String id,
  String client,
  String service,
  bookingv1.BookingStatus status,
  int totalMinor,
  int hour,
) => bookingv1.Booking(
  id: id,
  status: status,
  bookingStyle: bookingv1.BookingStyle.BOOKING_STYLE_INSTANT_SLOT,
  serviceTitle: service,
  client: userv1.UserSummary(id: id, displayName: client),
  scheduledStart: Int64(DateTime(2026, 6, 20, hour, 30).millisecondsSinceEpoch),
  durationMinutes: 90,
  addressLabel: 'Home',
  addressLine: '14B Sea Breeze, Bandra W',
  currency: 'INR',
  servicePriceMinor: Int64(totalMinor),
  totalMinor: Int64(totalMinor),
  completionCode: '4827',
);

void main() {
  setUpAll(prepareTestEnv);

  testWidgets('lume pro jobs', (tester) async {
    await captureScreen(
      tester,
      name: 'lume_40_pro_jobs',
      overrides: [
        myJobsProvider.overrideWith(
          (ref, filter) => [
            _job('j1', 'Sneha R.', 'Hair Botox · Advanced',
                bookingv1.BookingStatus.BOOKING_STATUS_CONFIRMED, 329900, 16),
            _job('j2', 'Divya M.', 'Keratin · Premium',
                bookingv1.BookingStatus.BOOKING_STATUS_PRO_ENROUTE, 449900, 11),
            _job('j3', 'Pooja S.', 'Hair Spa',
                bookingv1.BookingStatus.BOOKING_STATUS_IN_PROGRESS, 89900, 14),
          ],
        ),
      ],
      child: const ProJobsScreen(),
    );
  });

  testWidgets('lume job detail in progress', (tester) async {
    await captureScreen(
      tester,
      name: 'lume_41_job_detail',
      overrides: [
        bookingProvider.overrideWith(
          (ref, id) => _job('j3', 'Pooja S.', 'Hair Spa',
              bookingv1.BookingStatus.BOOKING_STATUS_IN_PROGRESS, 89900, 14),
        ),
      ],
      child: const JobDetailScreen(bookingId: 'j3'),
    );
  });
}
