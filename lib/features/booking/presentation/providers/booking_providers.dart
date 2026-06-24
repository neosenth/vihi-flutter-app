import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vihi_api/booking/v1/booking.pb.dart' as bookingv1;
import 'package:vihi_api/user/v1/user.connect.client.dart';
import 'package:vihi_api/user/v1/user.pb.dart' as userv1;

import '../../../../core/network/api_client.dart';
import '../../data/repositories/booking_repository.dart';

/// The caller's bookings, filtered (upcoming/past/all).
final myBookingsProvider = FutureProvider.autoDispose
    .family<List<bookingv1.Booking>, bookingv1.BookingListFilter>((
      ref,
      filter,
    ) async {
      final r = await ref
          .read(bookingRepositoryProvider)
          .listMyBookings(filter: filter);
      if (!r.isSuccess) {
        throw Exception(r.error ?? 'Failed to load bookings');
      }
      return r.data ?? const [];
    });

/// The pro's jobs, filtered (requests/scheduled/completed) — the Jobs tab.
final myJobsProvider = FutureProvider.autoDispose
    .family<List<bookingv1.Booking>, bookingv1.JobListFilter>((
      ref,
      filter,
    ) async {
      final r = await ref.read(bookingRepositoryProvider).listMyJobs(filter: filter);
      if (!r.isSuccess) {
        throw Exception(r.error ?? 'Failed to load jobs');
      }
      return r.data ?? const [];
    });

/// A single booking by id (booking-detail screen).
final bookingProvider = FutureProvider.autoDispose
    .family<bookingv1.Booking, String>((ref, bookingId) async {
      final r = await ref.read(bookingRepositoryProvider).getBooking(bookingId);
      if (!r.isSuccess) {
        throw Exception(r.error ?? 'Failed to load booking');
      }
      return r.data ?? bookingv1.Booking();
    });

typedef AvailabilityArgs = ({
  String providerId,
  String packageId,
  String dateFrom,
  String dateTo,
});

/// Bookable day/slot availability for a pro + service over a date window.
final proAvailabilityProvider = FutureProvider.autoDispose
    .family<List<bookingv1.DayAvailability>, AvailabilityArgs>((
      ref,
      args,
    ) async {
      final r = await ref
          .read(bookingRepositoryProvider)
          .getProAvailability(
            providerId: args.providerId,
            packageId: args.packageId,
            dateFrom: args.dateFrom,
            dateTo: args.dateTo,
          );
      if (!r.isSuccess) {
        throw Exception(r.error ?? 'Failed to load availability');
      }
      return r.data ?? const [];
    });

typedef LatLng = ({double lat, double lng});

/// Serviceability of a location (gates booking — locked decision #6). Out-of-
/// coverage addresses block the Review CTA. Fails OPEN on a transient error
/// (serviced=true) because the backend re-checks authoritatively on
/// CreateBooking; the client gate is a UX courtesy, not the source of truth.
final serviceabilityProvider = FutureProvider.autoDispose
    .family<userv1.CheckServiceabilityResponse, LatLng>((ref, loc) async {
      try {
        return await UserServiceClient(ref.watch(transportProvider))
            .checkServiceability(
              userv1.CheckServiceabilityRequest(lat: loc.lat, lng: loc.lng),
            );
      } catch (_) {
        return userv1.CheckServiceabilityResponse(serviced: true);
      }
    });

/// The caller's saved addresses (for the booking address step). Returns empty
/// on any error so the flow can prompt to add one rather than break.
final clientAddressesProvider =
    FutureProvider.autoDispose<List<userv1.ClientAddress>>((ref) async {
      try {
        final res = await UserServiceClient(
          ref.watch(transportProvider),
        ).listAddresses(userv1.ListAddressesRequest());
        return res.addresses;
      } catch (_) {
        return const [];
      }
    });
