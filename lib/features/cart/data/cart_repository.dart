import 'package:connectrpc/connect.dart';
import 'package:fixnum/fixnum.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vihi_api/booking/v1/booking.pb.dart' as bookingv1;
import 'package:vihi_api/booking/v1/booking.connect.client.dart';

import '../../../core/network/api_client.dart';
import '../domain/cart_item.dart';

/// Read/write access to the server-authoritative cart (booking.v1 Cart RPCs).
/// Every call returns the FULL fresh cart so the controller adopts server state.
/// All five RPCs are protected (authenticated-only) — the login wall fires at
/// add-to-cart, so a guest never reaches them.
class CartRepository {
  CartRepository(this._transport);

  final Transport _transport;

  BookingServiceClient get _client => BookingServiceClient(_transport);

  Future<List<CartItem>> getCart({bool validate = false}) async {
    final res = await _client.getCart(
      bookingv1.GetCartRequest(validate: validate),
    );
    return _map(res);
  }

  Future<List<CartItem>> add(CartItem it) async {
    final res = await _client.addCartItem(
      bookingv1.AddCartItemRequest(
        cartLineId: it.cartLineId,
        providerId: it.providerId,
        providerName: it.providerName,
        providerAvatarUrl: it.providerAvatarUrl,
        packageId: it.packageId,
        subcategoryId: it.subcategoryId,
        title: it.title,
        priceMinor: Int64(it.priceMinor),
        durationMinutes: it.durationMinutes,
        scheduledStart: it.scheduledStart,
        slotLabel: it.slotLabel,
      ),
    );
    return _map(res);
  }

  Future<List<CartItem>> remove(String cartLineId) async {
    final res = await _client.removeCartItem(
      bookingv1.RemoveCartItemRequest(cartLineId: cartLineId),
    );
    return _map(res);
  }

  Future<List<CartItem>> updateSlot(
    String cartLineId,
    Int64 scheduledStart,
    String slotLabel,
  ) async {
    final res = await _client.updateCartItemSlot(
      bookingv1.UpdateCartItemSlotRequest(
        cartLineId: cartLineId,
        scheduledStart: scheduledStart,
        slotLabel: slotLabel,
      ),
    );
    return _map(res);
  }

  Future<List<CartItem>> clear({String providerId = ''}) async {
    final res = await _client.clearCart(
      bookingv1.ClearCartRequest(providerId: providerId),
    );
    return _map(res);
  }

  List<CartItem> _map(bookingv1.GetCartResponse res) =>
      res.items.map(_fromProto).toList();

  CartItem _fromProto(bookingv1.CartLine l) => CartItem(
    cartLineId: l.cartLineId,
    providerId: l.providerId,
    providerName: l.providerName,
    providerAvatarUrl: l.providerAvatarUrl,
    packageId: l.packageId,
    subcategoryId: l.subcategoryId,
    title: l.title,
    priceMinor: l.priceMinor.toInt(),
    durationMinutes: l.durationMinutes,
    scheduledStart: l.scheduledStart,
    slotLabel: l.slotLabel,
    status: _statusFromProto(l.status),
  );

  CartItemStatus _statusFromProto(bookingv1.CartLineStatus s) {
    switch (s) {
      case bookingv1.CartLineStatus.CART_LINE_STATUS_PAST:
        return CartItemStatus.past;
      case bookingv1.CartLineStatus.CART_LINE_STATUS_TAKEN:
        return CartItemStatus.taken;
      default:
        return CartItemStatus.ok;
    }
  }
}

final cartRepositoryProvider = Provider<CartRepository>(
  (ref) => CartRepository(ref.watch(transportProvider)),
);
