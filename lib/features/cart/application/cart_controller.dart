import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/storage/auth_storage.dart';
import '../domain/cart_item.dart';

/// Multi-provider cart. Each [CartItem] is one service booked for one slot;
/// items are grouped per provider at display + checkout time. Persisted to
/// secure storage so the cart survives app restarts (mirrors [MediaTokenNotifier]).
class CartController extends Notifier<List<CartItem>> {
  static const _storageKey = 'vihi_cart_v1';

  @override
  List<CartItem> build() {
    _hydrate();
    return const [];
  }

  Future<void> _hydrate() async {
    try {
      final raw = await ref.read(secureStorageProvider).read(key: _storageKey);
      if (!ref.mounted || raw == null || raw.isEmpty) return;
      final decoded = jsonDecode(raw);
      if (decoded is! List) return;
      final items = decoded
          .whereType<Map<String, dynamic>>()
          .map(CartItem.fromJson)
          .toList();
      // Only adopt persisted items if nothing was added in this session yet.
      if (state.isEmpty && items.isNotEmpty) state = items;
    } catch (_) {
      // Corrupt/unavailable storage → start with an empty cart.
    }
  }

  void _persist() {
    final raw = jsonEncode(state.map((e) => e.toJson()).toList());
    unawaited(
      ref.read(secureStorageProvider).write(key: _storageKey, value: raw),
    );
  }

  /// Adds one unit. A duplicate (same provider+package+slot) is ignored.
  void add(CartItem item) {
    if (state.any((e) => e.lineId == item.lineId)) return;
    state = [...state, item];
    _persist();
  }

  void removeLine(String lineId) {
    state = state.where((e) => e.lineId != lineId).toList();
    _persist();
  }

  /// Removes the most-recently-added unit of a package (the stepper `-`).
  void removeLastOfPackage(String providerId, String packageId) {
    final idx = state.lastIndexWhere(
      (e) => e.providerId == providerId && e.packageId == packageId,
    );
    if (idx < 0) return;
    final next = [...state]..removeAt(idx);
    state = next;
    _persist();
  }

  void clearProvider(String providerId) {
    state = state.where((e) => e.providerId != providerId).toList();
    _persist();
  }

  void clear() {
    if (state.isEmpty) return;
    state = const [];
    _persist();
  }
}

final cartProvider = NotifierProvider<CartController, List<CartItem>>(
  CartController.new,
);

/// How many units of a given package (for a provider) are in the cart — drives
/// the `+` / `[- n +]` stepper state on package cards.
int cartCountOfPackage(
  List<CartItem> items,
  String providerId,
  String packageId,
) =>
    items
        .where((e) => e.providerId == providerId && e.packageId == packageId)
        .length;

/// Items grouped per provider (insertion order preserved), for the cart screen.
Map<String, List<CartItem>> cartItemsByProvider(List<CartItem> items) {
  final out = <String, List<CartItem>>{};
  for (final item in items) {
    out.putIfAbsent(item.providerId, () => []).add(item);
  }
  return out;
}

/// Total line count (cart badge).
final cartItemCountProvider = Provider<int>((ref) => ref.watch(cartProvider).length);

/// Grand total across all providers, in minor units.
final cartTotalMinorProvider = Provider<int>(
  (ref) => ref.watch(cartProvider).fold<int>(0, (s, e) => s + e.priceMinor),
);
