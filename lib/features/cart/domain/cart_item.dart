import 'package:fixnum/fixnum.dart';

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
  });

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

  /// Stable identity: one unit per (provider, package, slot). Adding the same
  /// package at the same slot is a no-op (deduped by the controller).
  String get lineId => '$providerId|$packageId|$scheduledStart';

  Map<String, dynamic> toJson() => {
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
