import 'package:fixnum/fixnum.dart';

/// Server-computed health of a cart line (mirrors booking.v1.CartLineStatus).
enum CartItemStatus { ok, past, taken }

/// A single unit in the cart: one service package booked for one slot. Quantity
/// of the same package is modelled as multiple [CartItem]s (each with its own
/// slot), since one pro cannot run the same service twice at the same time.
class CartItem {
  const CartItem({
    required this.providerId,
    required this.providerName,
    required this.providerAvatarUrl,
    required this.packageId,
    required this.subcategoryId,
    required this.title,
    required this.priceMinor,
    required this.durationMinutes,
    required this.scheduledStart,
    required this.slotLabel,
    this.cartLineId = '',
    this.status = CartItemStatus.ok,
  });

  /// Stable server identity (uuid). Empty for a line that has not yet been
  /// synced to the server (the controller mints one before the write).
  final String cartLineId;
  final String providerId;
  final String providerName;
  final String providerAvatarUrl;
  final String packageId;
  final String subcategoryId;
  final String title;
  final int priceMinor;
  final int durationMinutes;
  final Int64 scheduledStart;
  final String slotLabel;

  /// Server-computed: ok / past / taken (only meaningful on a validated read).
  final CartItemStatus status;

  /// Stable identity, decoupled from the slot: the server [cartLineId] when set
  /// (so a re-pick that changes the slot keeps the same identity), else a
  /// slot-derived fallback for not-yet-synced lines.
  String get lineId => cartLineId.isNotEmpty
      ? cartLineId
      : '$providerId|$packageId|$scheduledStart';

  /// Returns a copy with selected fields replaced. [scheduledStart]/[slotLabel]
  /// change on a re-pick; [cartLineId] is set when the controller mints/adopts
  /// the server identity.
  CartItem copyWith({
    Int64? scheduledStart,
    String? slotLabel,
    String? cartLineId,
    CartItemStatus? status,
  }) => CartItem(
    providerId: providerId,
    providerName: providerName,
    providerAvatarUrl: providerAvatarUrl,
    packageId: packageId,
    subcategoryId: subcategoryId,
    title: title,
    priceMinor: priceMinor,
    durationMinutes: durationMinutes,
    scheduledStart: scheduledStart ?? this.scheduledStart,
    slotLabel: slotLabel ?? this.slotLabel,
    cartLineId: cartLineId ?? this.cartLineId,
    status: status ?? this.status,
  );

  Map<String, dynamic> toJson() => {
    'cartLineId': cartLineId,
    'providerId': providerId,
    'providerName': providerName,
    'providerAvatarUrl': providerAvatarUrl,
    'packageId': packageId,
    'subcategoryId': subcategoryId,
    'title': title,
    'priceMinor': priceMinor,
    'durationMinutes': durationMinutes,
    'scheduledStart': scheduledStart.toString(),
    'slotLabel': slotLabel,
  };

  factory CartItem.fromJson(Map<String, dynamic> j) => CartItem(
    cartLineId: j['cartLineId'] as String? ?? '',
    providerId: j['providerId'] as String? ?? '',
    providerName: j['providerName'] as String? ?? '',
    providerAvatarUrl: j['providerAvatarUrl'] as String? ?? '',
    packageId: j['packageId'] as String? ?? '',
    subcategoryId: j['subcategoryId'] as String? ?? '',
    title: j['title'] as String? ?? '',
    priceMinor: (j['priceMinor'] as num?)?.toInt() ?? 0,
    durationMinutes: (j['durationMinutes'] as num?)?.toInt() ?? 0,
    scheduledStart: Int64.parseInt(j['scheduledStart'] as String? ?? '0'),
    slotLabel: j['slotLabel'] as String? ?? '',
  );
}
