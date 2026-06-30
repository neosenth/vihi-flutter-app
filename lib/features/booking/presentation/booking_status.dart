import 'package:flutter/material.dart';
import 'package:vihi_api/booking/v1/booking.pb.dart' as bookingv1;

import '../../../core/theme/vihi_colors.dart';

/// Presentation helpers mapping a [bookingv1.BookingStatus] to label/colour and
/// which lifecycle affordances a screen should show. Keeps the booking screens
/// free of switch-duplication.

String bookingStatusLabel(bookingv1.BookingStatus s) {
  switch (s) {
    case bookingv1.BookingStatus.BOOKING_STATUS_PENDING_PAYMENT:
      return 'Pending payment';
    case bookingv1.BookingStatus.BOOKING_STATUS_CONFIRMED:
      return 'Confirmed';
    case bookingv1.BookingStatus.BOOKING_STATUS_PRO_ENROUTE:
      return 'On the way';
    case bookingv1.BookingStatus.BOOKING_STATUS_IN_PROGRESS:
      return 'In progress';
    case bookingv1.BookingStatus.BOOKING_STATUS_COMPLETED:
      return 'Completed';
    case bookingv1.BookingStatus.BOOKING_STATUS_RELEASED:
      return 'Completed';
    case bookingv1.BookingStatus.BOOKING_STATUS_CANCELLED_BY_CLIENT:
    case bookingv1.BookingStatus.BOOKING_STATUS_CANCELLED_BY_PRO:
      return 'Cancelled';
    case bookingv1.BookingStatus.BOOKING_STATUS_NO_SHOW:
      return 'No-show';
    case bookingv1.BookingStatus.BOOKING_STATUS_DISPUTED:
      return 'Disputed';
    case bookingv1.BookingStatus.BOOKING_STATUS_REFUNDED:
      return 'Refunded';
    default:
      return 'Booking';
  }
}

Color bookingStatusColor(VihiColors colors, bookingv1.BookingStatus s) {
  switch (s) {
    case bookingv1.BookingStatus.BOOKING_STATUS_COMPLETED:
    case bookingv1.BookingStatus.BOOKING_STATUS_RELEASED:
      return colors.success;
    case bookingv1.BookingStatus.BOOKING_STATUS_CANCELLED_BY_CLIENT:
    case bookingv1.BookingStatus.BOOKING_STATUS_CANCELLED_BY_PRO:
    case bookingv1.BookingStatus.BOOKING_STATUS_NO_SHOW:
    case bookingv1.BookingStatus.BOOKING_STATUS_DISPUTED:
    case bookingv1.BookingStatus.BOOKING_STATUS_REFUNDED:
      return colors.error;
    case bookingv1.BookingStatus.BOOKING_STATUS_PENDING_PAYMENT:
      return colors.muted;
    default:
      return colors.gold;
  }
}

/// The client's completion code is shown while the visit is live (confirmed →
/// in-progress) so the pro can enter it to release escrow.
bool bookingShowsCompletionCode(bookingv1.BookingStatus s) {
  return s == bookingv1.BookingStatus.BOOKING_STATUS_CONFIRMED ||
      s == bookingv1.BookingStatus.BOOKING_STATUS_PRO_ENROUTE ||
      s == bookingv1.BookingStatus.BOOKING_STATUS_IN_PROGRESS;
}

bool bookingCanReview(bookingv1.BookingStatus s) {
  return s == bookingv1.BookingStatus.BOOKING_STATUS_COMPLETED ||
      s == bookingv1.BookingStatus.BOOKING_STATUS_RELEASED;
}

bool bookingCanModify(bookingv1.BookingStatus s) {
  return s == bookingv1.BookingStatus.BOOKING_STATUS_CONFIRMED ||
      s == bookingv1.BookingStatus.BOOKING_STATUS_PENDING_PAYMENT;
}

bool bookingIsUpcoming(bookingv1.BookingStatus s) {
  switch (s) {
    case bookingv1.BookingStatus.BOOKING_STATUS_PENDING_PAYMENT:
    case bookingv1.BookingStatus.BOOKING_STATUS_CONFIRMED:
    case bookingv1.BookingStatus.BOOKING_STATUS_PRO_ENROUTE:
    case bookingv1.BookingStatus.BOOKING_STATUS_IN_PROGRESS:
      return true;
    default:
      return false;
  }
}

/// The four-step progress for the in-flight lifecycle (Confirmed → On the way →
/// In progress → Done). Returns -1 for cancelled/refunded/terminal states.
int bookingStep(bookingv1.BookingStatus s) {
  switch (s) {
    case bookingv1.BookingStatus.BOOKING_STATUS_PENDING_PAYMENT:
    case bookingv1.BookingStatus.BOOKING_STATUS_CONFIRMED:
      return 0;
    case bookingv1.BookingStatus.BOOKING_STATUS_PRO_ENROUTE:
      return 1;
    case bookingv1.BookingStatus.BOOKING_STATUS_IN_PROGRESS:
      return 2;
    case bookingv1.BookingStatus.BOOKING_STATUS_COMPLETED:
    case bookingv1.BookingStatus.BOOKING_STATUS_RELEASED:
      return 3;
    default:
      return -1;
  }
}

const List<String> kBookingSteps = ['Confirmed', 'On the way', 'In progress', 'Done'];
