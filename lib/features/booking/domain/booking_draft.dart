import 'package:fixnum/fixnum.dart';

/// An add-on the client can attach to a booking. (Add-ons are illustrative in
/// Phase 2 — there is no add-on catalog RPC yet and the backend prices addons
/// at 0; the chosen ids are still passed to CreateBooking.)
class BookingAddonChoice {
  const BookingAddonChoice({
    required this.id,
    required this.name,
    required this.priceMinor,
    required this.durationMinutes,
  });

  final String id;
  final String name;
  final int priceMinor;
  final int durationMinutes;
}

/// The in-progress selection carried from the booking screen to the summary.
/// Passed via GoRouter `extra` (an in-app flow, not deep-linked).
class BookingDraft {
  const BookingDraft({
    required this.providerId,
    required this.providerName,
    this.providerAvatarUrl = '',
    required this.packageId,
    required this.subcategoryId,
    required this.serviceTitle,
    required this.servicePriceMinor,
    required this.durationMinutes,
    required this.scheduledStart,
    required this.slotLabel,
    this.addons = const [],
    this.addressId = '',
    this.addressLabel = '',
    this.addressLine = '',
    this.visitFeeMinor = 4900,
  });

  final String providerId;
  final String providerName;
  final String providerAvatarUrl;
  final String packageId;
  final String subcategoryId;
  final String serviceTitle;
  final int servicePriceMinor;
  final int durationMinutes;
  final Int64 scheduledStart;
  final String slotLabel;
  final List<BookingAddonChoice> addons;
  final String addressId;
  final String addressLabel;
  final String addressLine;
  final int visitFeeMinor;

  int get addonsTotalMinor =>
      addons.fold(0, (sum, a) => sum + a.priceMinor);

  /// Pre-discount subtotal shown on the booking screen (service + add-ons).
  int get subtotalMinor => servicePriceMinor + addonsTotalMinor;

  BookingDraft copyWith({
    List<BookingAddonChoice>? addons,
    Int64? scheduledStart,
    String? slotLabel,
    String? addressId,
    String? addressLabel,
    String? addressLine,
  }) {
    return BookingDraft(
      providerId: providerId,
      providerName: providerName,
      providerAvatarUrl: providerAvatarUrl,
      packageId: packageId,
      subcategoryId: subcategoryId,
      serviceTitle: serviceTitle,
      servicePriceMinor: servicePriceMinor,
      durationMinutes: durationMinutes,
      scheduledStart: scheduledStart ?? this.scheduledStart,
      slotLabel: slotLabel ?? this.slotLabel,
      addons: addons ?? this.addons,
      addressId: addressId ?? this.addressId,
      addressLabel: addressLabel ?? this.addressLabel,
      addressLine: addressLine ?? this.addressLine,
      visitFeeMinor: visitFeeMinor,
    );
  }
}

/// Static add-on options (design-sourced; illustrative until an add-on catalog
/// exists). Prices are minor units (paise).
const List<BookingAddonChoice> kBookingAddons = [
  BookingAddonChoice(id: 'head', name: 'Head massage', priceMinor: 19900, durationMinutes: 15),
  BookingAddonChoice(id: 'serum', name: 'Repair serum', priceMinor: 29900, durationMinutes: 0),
  BookingAddonChoice(id: 'wash', name: 'Wash & blow-dry', priceMinor: 34900, durationMinutes: 25),
];
