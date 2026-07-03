import 'package:connectrpc/connect.dart';
import 'package:fixnum/fixnum.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vihi_api/booking/v1/booking.connect.client.dart';
import 'package:vihi_api/booking/v1/booking.pb.dart' as bookingv1;
import 'package:vihi_api/common/v1/pagination.pb.dart' as common;

import '../../../../core/network/api_client.dart';

/// Result wrapper for booking lifecycle operations (mirrors CatalogResult).
class BookingResult<T> {
  final T? data;
  final String? error;

  /// Connect error code on failure (null on success). Lets callers distinguish
  /// a slot collision (`alreadyExists`) or an expired hold (`failedPrecondition`)
  /// from a generic failure — checkout uses this to fail soft and let the user
  /// re-pick a slot rather than aborting the whole order.
  final Code? code;
  final bool isSuccess;

  BookingResult.success(this.data) : error = null, code = null, isSuccess = true;
  BookingResult.failure(this.error, {this.code})
    : data = null,
      isSuccess = false;
}

/// Client over the booking-service lifecycle surface. Escrow-always: a booking
/// is created (pending_payment), paid via hosted checkout, then confirmed
/// (escrow held); released on completion. NONE of this touches chat.
class BookingRepository {
  BookingRepository(this._transport);

  final Transport _transport;

  BookingServiceClient get _client => BookingServiceClient(_transport);

  Future<BookingResult<bookingv1.CreateBookingResponse>> createBooking({
    required String subcategoryId,
    required String providerId,
    required String packageId,
    required Int64 scheduledStart,
    List<String> addonIds = const [],
    String addressId = '',
    String couponCode = '',
  }) async {
    try {
      final res = await _client.createBooking(
        bookingv1.CreateBookingRequest(
          subcategoryId: subcategoryId,
          providerId: providerId,
          packageId: packageId,
          scheduledStart: scheduledStart,
          addonIds: addonIds,
          addressId: addressId,
          couponCode: couponCode,
        ),
      );
      return BookingResult.success(res);
    } on ConnectException catch (e) {
      return BookingResult.failure(e.message, code: e.code);
    } catch (e) {
      return BookingResult.failure(e.toString());
    }
  }

  Future<BookingResult<bookingv1.Booking>> confirmBookingPayment({
    required String bookingId,
    required String checkoutReturnToken,
  }) async {
    try {
      final res = await _client.confirmBookingPayment(
        bookingv1.ConfirmBookingPaymentRequest(
          bookingId: bookingId,
          checkoutReturnToken: checkoutReturnToken,
        ),
      );
      return BookingResult.success(res.booking);
    } on ConnectException catch (e) {
      return BookingResult.failure(e.message, code: e.code);
    } catch (e) {
      return BookingResult.failure(e.toString());
    }
  }

  Future<BookingResult<bookingv1.Booking>> getBooking(String bookingId) async {
    try {
      final res = await _client.getBooking(
        bookingv1.GetBookingRequest(bookingId: bookingId),
      );
      return BookingResult.success(res.booking);
    } on ConnectException catch (e) {
      return BookingResult.failure(e.message);
    } catch (e) {
      return BookingResult.failure(e.toString());
    }
  }

  Future<BookingResult<List<bookingv1.Booking>>> listMyBookings({
    bookingv1.BookingListFilter filter =
        bookingv1.BookingListFilter.BOOKING_LIST_FILTER_UNSPECIFIED,
    int page = 1,
    int pageSize = 50,
  }) async {
    try {
      final res = await _client.listMyBookings(
        bookingv1.ListMyBookingsRequest(
          filter: filter,
          pagination: common.PaginationRequest(page: page, pageSize: pageSize),
        ),
      );
      return BookingResult.success(res.bookings);
    } on ConnectException catch (e) {
      return BookingResult.failure(e.message);
    } catch (e) {
      return BookingResult.failure(e.toString());
    }
  }

  Future<BookingResult<List<bookingv1.Booking>>> listMyJobs({
    bookingv1.JobListFilter filter =
        bookingv1.JobListFilter.JOB_LIST_FILTER_UNSPECIFIED,
    int page = 1,
    int pageSize = 50,
  }) async {
    try {
      final res = await _client.listMyJobs(
        bookingv1.ListMyJobsRequest(
          filter: filter,
          pagination: common.PaginationRequest(page: page, pageSize: pageSize),
        ),
      );
      return BookingResult.success(res.jobs);
    } on ConnectException catch (e) {
      return BookingResult.failure(e.message);
    } catch (e) {
      return BookingResult.failure(e.toString());
    }
  }

  Future<BookingResult<bookingv1.Booking>> cancelBooking({
    required String bookingId,
    String reason = '',
  }) async {
    try {
      final res = await _client.cancelBooking(
        bookingv1.CancelBookingRequest(bookingId: bookingId, reason: reason),
      );
      return BookingResult.success(res.booking);
    } on ConnectException catch (e) {
      return BookingResult.failure(e.message);
    } catch (e) {
      return BookingResult.failure(e.toString());
    }
  }

  Future<BookingResult<bookingv1.Booking>> rescheduleBooking({
    required String bookingId,
    required Int64 newScheduledStart,
  }) async {
    try {
      final res = await _client.rescheduleBooking(
        bookingv1.RescheduleBookingRequest(
          bookingId: bookingId,
          newScheduledStart: newScheduledStart,
        ),
      );
      return BookingResult.success(res.booking);
    } on ConnectException catch (e) {
      return BookingResult.failure(e.message);
    } catch (e) {
      return BookingResult.failure(e.toString());
    }
  }

  Future<BookingResult<bookingv1.Booking>> startBooking({
    required String bookingId,
    required bool enroute,
  }) async {
    try {
      final res = await _client.startBooking(
        bookingv1.StartBookingRequest(bookingId: bookingId, enroute: enroute),
      );
      return BookingResult.success(res.booking);
    } on ConnectException catch (e) {
      return BookingResult.failure(e.message);
    } catch (e) {
      return BookingResult.failure(e.toString());
    }
  }

  Future<BookingResult<bookingv1.Booking>> confirmCompletion({
    required String bookingId,
    required String completionCode,
  }) async {
    try {
      final res = await _client.confirmCompletion(
        bookingv1.ConfirmCompletionRequest(
          bookingId: bookingId,
          completionCode: completionCode,
        ),
      );
      return BookingResult.success(res.booking);
    } on ConnectException catch (e) {
      return BookingResult.failure(e.message);
    } catch (e) {
      return BookingResult.failure(e.toString());
    }
  }

  Future<BookingResult<List<bookingv1.DayAvailability>>> getProAvailability({
    required String providerId,
    required String packageId,
    required String dateFrom,
    required String dateTo,
  }) async {
    try {
      final res = await _client.getProAvailability(
        bookingv1.GetProAvailabilityRequest(
          providerId: providerId,
          packageId: packageId,
          dateFrom: dateFrom,
          dateTo: dateTo,
        ),
      );
      return BookingResult.success(res.days);
    } on ConnectException catch (e) {
      return BookingResult.failure(e.message);
    } catch (e) {
      return BookingResult.failure(e.toString());
    }
  }

  /// The signed-in pro's earnings aggregate (Earnings tab): period totals,
  /// 7-day series and per-job transactions. Stats-only — payout money-truth
  /// stays in payment.v1.
  Future<BookingResult<bookingv1.GetMyEarningsResponse>> getMyEarnings({
    int page = 1,
    int pageSize = 50,
  }) async {
    try {
      final res = await _client.getMyEarnings(
        bookingv1.GetMyEarningsRequest(
          transactionsPagination: common.PaginationRequest(
            page: page,
            pageSize: pageSize,
          ),
        ),
      );
      return BookingResult.success(res);
    } on ConnectException catch (e) {
      return BookingResult.failure(e.message);
    } catch (e) {
      return BookingResult.failure(e.toString());
    }
  }

  /// The signed-in pro's weekly working hours (7 entries, weekday 0 = Sunday).
  Future<BookingResult<bookingv1.WorkingHours>> getMyWorkingHours() async {
    try {
      final res = await _client.getMyWorkingHours(
        bookingv1.GetMyWorkingHoursRequest(),
      );
      return BookingResult.success(res.workingHours);
    } on ConnectException catch (e) {
      return BookingResult.failure(e.message);
    } catch (e) {
      return BookingResult.failure(e.toString());
    }
  }

  Future<BookingResult<bookingv1.WorkingHours>> setMyWorkingHours(
    bookingv1.WorkingHours hours,
  ) async {
    try {
      final res = await _client.setMyWorkingHours(
        bookingv1.SetMyWorkingHoursRequest(workingHours: hours),
      );
      return BookingResult.success(res.workingHours);
    } on ConnectException catch (e) {
      return BookingResult.failure(e.message);
    } catch (e) {
      return BookingResult.failure(e.toString());
    }
  }

  Future<BookingResult<bookingv1.Rating>> submitRating({
    required String bookingId,
    required int score,
    String reviewText = '',
  }) async {
    try {
      final res = await _client.submitRating(
        bookingv1.SubmitRatingRequest(
          bookingId: bookingId,
          score: score,
          reviewText: reviewText,
        ),
      );
      return BookingResult.success(res.rating);
    } on ConnectException catch (e) {
      return BookingResult.failure(e.message);
    } catch (e) {
      return BookingResult.failure(e.toString());
    }
  }
}

final bookingRepositoryProvider = Provider<BookingRepository>((ref) {
  return BookingRepository(ref.watch(transportProvider));
});
