import 'dart:async';
import 'dart:convert';

import 'package:fixnum/fixnum.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../../core/storage/auth_storage.dart';
import '../../../shared/providers/auth_state_provider.dart';
import '../data/cart_repository.dart';
import '../domain/cart_item.dart';

/// Multi-provider cart, **server-authoritative** (booking.v1 Cart RPCs). Because
/// the login wall fires at add-to-cart, only authenticated users ever hold
/// lines, and the cart is durable + cross-device server-side.
///
/// State stays a synchronous `List<CartItem>` so consumers are unchanged: it
/// starts empty, hydrates from the server when authenticated, and every mutation
/// is OPTIMISTIC (local update now) + write-through (serialized server call).
/// The server response is adopted only when no further mutation is queued, so a
/// concurrent remove is never clobbered by an in-flight add's full-cart reply.
class CartController extends Notifier<List<CartItem>> {
  static const _storageKey = 'vihi_cart_v1';
  static const _uuid = Uuid();

  // Number of mutations queued-but-not-yet-settled. We adopt the authoritative
  // server snapshot only when this drops to 1 (the last in the chain).
  int _inflight = 0;
  Future<void> _queue = Future.value();

  @override
  List<CartItem> build() {
    final status = ref.watch(authStateProvider).asData?.value.status;
    if (status == AuthStatus.authenticated) {
      unawaited(_hydrate());
    } else {
      // Guest / unauthenticated never holds a server cart; drop any stale local
      // cache so the next account never inherits a previous session's items.
      unawaited(_deleteLocalCache());
    }
    return const [];
  }

  CartRepository get _repo => ref.read(cartRepositoryProvider);

  /// Pulls the authoritative cart from the server. First run after upgrade also
  /// migrates any pre-server-cart local items once, then deletes the local cache
  /// (server is authoritative from then on — pull-on-hydrate, no local push).
  Future<void> _hydrate() async {
    try {
      final local = await _readLocalCache();
      if (local.isNotEmpty) {
        for (final it in local) {
          final withId =
              it.cartLineId.isEmpty ? it.copyWith(cartLineId: _newId()) : it;
          try {
            await _repo.add(withId);
          } catch (_) {
            // Best-effort migration; a failed item is simply dropped.
          }
        }
        await _deleteLocalCache();
      }
      final server = await _repo.getCart();
      if (ref.mounted) state = server;
    } catch (_) {
      // Offline / error: leave the cart empty; a later mutation or rebuild
      // reconciles against the server.
    }
  }

  /// Re-pulls the authoritative cart from the server so the cart screen reflects
  /// the single source of truth on entry (fresh PAST/TAKEN line statuses +
  /// cross-device changes) before the user proceeds to checkout. Adopts the
  /// snapshot only when no optimistic mutation is mid-flight (so it never
  /// clobbers an in-progress add/remove).
  Future<void> refresh() async {
    if (ref.read(authStateProvider).asData?.value.status !=
        AuthStatus.authenticated) {
      return;
    }
    try {
      final server = await _repo.getCart();
      if (ref.mounted && _inflight == 0) state = server;
    } catch (_) {
      // Offline / error: keep the current state; a later mutation reconciles.
    }
  }

  String _newId() => _uuid.v4();

  /// Adds one unit (optimistic). A duplicate (same provider+package+slot) is a
  /// no-op locally; the server also dedupes. The client mints the stable
  /// cart_line_id so its local identity matches the server's.
  void add(CartItem item) {
    final dup = state.any(
      (e) =>
          e.providerId == item.providerId &&
          e.packageId == item.packageId &&
          e.scheduledStart == item.scheduledStart,
    );
    if (dup) return;
    final withId =
        item.cartLineId.isEmpty ? item.copyWith(cartLineId: _newId()) : item;
    state = [...state, withId];
    _enqueue(() => _repo.add(withId));
  }

  void removeLine(String lineId) {
    if (!state.any((e) => e.lineId == lineId)) return;
    state = state.where((e) => e.lineId != lineId).toList();
    _enqueue(() => _repo.remove(lineId));
  }

  /// Removes the most-recently-added unit of a package (the stepper `-`).
  void removeLastOfPackage(String providerId, String packageId) {
    final idx = state.lastIndexWhere(
      (e) => e.providerId == providerId && e.packageId == packageId,
    );
    if (idx < 0) return;
    final target = state[idx];
    state = [...state]..removeAt(idx);
    _enqueue(() => _repo.remove(target.lineId));
  }

  /// Moves a line to a new slot in place (preserves the line identity). Used by
  /// checkout's collision re-pick.
  void updateSlot(String lineId, Int64 scheduledStart, String slotLabel) {
    if (!state.any((e) => e.lineId == lineId)) return;
    state = state
        .map(
          (e) => e.lineId == lineId
              ? e.copyWith(scheduledStart: scheduledStart, slotLabel: slotLabel)
              : e,
        )
        .toList();
    _enqueue(() => _repo.updateSlot(lineId, scheduledStart, slotLabel));
  }

  void clearProvider(String providerId) {
    if (!state.any((e) => e.providerId == providerId)) return;
    state = state.where((e) => e.providerId != providerId).toList();
    _enqueue(() => _repo.clear(providerId: providerId));
  }

  void clear() {
    if (state.isEmpty) return;
    state = const [];
    _enqueue(() => _repo.clear());
  }

  /// Serializes server writes so mutations apply in order, and adopts the
  /// authoritative server snapshot only for the LAST queued mutation (so an
  /// earlier add's full-cart reply can't resurrect a concurrently-removed line).
  void _enqueue(Future<List<CartItem>> Function() serverCall) {
    _inflight++;
    _queue = _queue.then((_) async {
      try {
        final server = await serverCall();
        if (ref.mounted && _inflight == 1) state = server;
      } catch (_) {
        // Keep the optimistic state on failure; a later read reconciles.
      } finally {
        _inflight--;
      }
    });
  }

  Future<List<CartItem>> _readLocalCache() async {
    try {
      final raw = await ref.read(secureStorageProvider).read(key: _storageKey);
      if (raw == null || raw.isEmpty) return const [];
      final decoded = jsonDecode(raw);
      if (decoded is! List) return const [];
      return decoded
          .whereType<Map<String, dynamic>>()
          .map(CartItem.fromJson)
          .toList();
    } catch (_) {
      return const [];
    }
  }

  Future<void> _deleteLocalCache() async {
    try {
      await ref.read(secureStorageProvider).delete(key: _storageKey);
    } catch (_) {
      // Storage unavailable — nothing to clean up.
    }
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
final cartItemCountProvider = Provider<int>(
  (ref) => ref.watch(cartProvider).length,
);

/// Grand total across all providers, in minor units.
final cartTotalMinorProvider = Provider<int>(
  (ref) => ref.watch(cartProvider).fold<int>(0, (s, e) => s + e.priceMinor),
);
