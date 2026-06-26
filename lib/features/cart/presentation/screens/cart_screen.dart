import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:vihi_api/user/v1/user.pb.dart' as userv1;

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../shared/widgets/vihi_primitives.dart';
import '../../../booking/data/repositories/booking_repository.dart';
import '../../../booking/presentation/providers/booking_providers.dart';
import '../../application/cart_controller.dart';
import '../../domain/cart_item.dart';

/// Multi-provider cart: services grouped per pro, one shared address, then a
/// single Checkout that creates a booking per line item (each into escrow).
class CartScreen extends ConsumerStatefulWidget {
  const CartScreen({super.key});

  @override
  ConsumerState<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends ConsumerState<CartScreen> {
  String? _addressId;
  bool _busy = false;

  Future<void> _checkout(List<CartItem> items) async {
    final addressId = _addressId;
    if (addressId == null || addressId.isEmpty) {
      _toast('Choose an address first');
      return;
    }
    setState(() => _busy = true);
    final repo = ref.read(bookingRepositoryProvider);

    final confirmedLineIds = <String>[];
    final summary = <({String providerName, int count})>[];
    final byProvider = cartItemsByProvider(items);
    String? firstError;

    for (final entry in byProvider.entries) {
      var okForProvider = 0;
      for (final item in entry.value) {
        final created = await repo.createBooking(
          subcategoryId: item.subcategoryId,
          providerId: item.providerId,
          packageId: item.packageId,
          scheduledStart: item.scheduledStart,
          addressId: addressId,
        );
        if (!created.isSuccess || created.data == null) {
          firstError ??= created.error ?? 'Could not book ${item.title}';
          continue;
        }
        final booking = created.data!.booking;
        final confirmed = await repo.confirmBookingPayment(
          bookingId: booking.id,
          checkoutReturnToken: created.data!.paymentIntentId.isNotEmpty
              ? created.data!.paymentIntentId
              : 'mock-return',
        );
        if (!confirmed.isSuccess) {
          firstError ??= confirmed.error ?? 'Payment failed for ${item.title}';
          continue;
        }
        confirmedLineIds.add(item.lineId);
        okForProvider++;
      }
      if (okForProvider > 0) {
        summary.add((providerName: entry.value.first.providerName, count: okForProvider));
      }
    }

    if (!mounted) return;
    setState(() => _busy = false);

    // Remove only the units that actually booked; the rest stay in the cart.
    final controller = ref.read(cartProvider.notifier);
    for (final id in confirmedLineIds) {
      controller.removeLine(id);
    }

    if (confirmedLineIds.isEmpty) {
      _toast(firstError ?? 'Could not place your bookings');
      return;
    }
    if (firstError != null) {
      _toast('Some services could not be booked — they\'re still in your cart.');
    }
    context.pushReplacement(AppRoutes.cartConfirm, extra: summary);
  }

  void _toast(String m) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));

  @override
  Widget build(BuildContext context) {
    final scheme = context.appFontScheme;
    final items = ref.watch(cartProvider);
    final total = ref.watch(cartTotalMinorProvider);
    final byProvider = cartItemsByProvider(items);
    final addresses = ref.watch(clientAddressesProvider).asData?.value ?? const [];

    // Default the address selection to the first saved address.
    if (_addressId == null && addresses.isNotEmpty) {
      _addressId = addresses.first.id;
    }

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.background,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        title: Text(
          'Your cart',
          style: TextStyle(
            fontFamily: scheme.headingFontFamily,
            fontFamilyFallback: scheme.fontFamilyFallback,
            fontWeight: FontWeight.w600,
            fontSize: 22,
            color: AppColors.text,
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: AppColors.text),
          onPressed: () => context.pop(),
        ),
        actions: [
          if (items.isNotEmpty)
            TextButton(
              onPressed: () => ref.read(cartProvider.notifier).clear(),
              child: const Text('Clear', style: TextStyle(color: AppColors.muted)),
            ),
        ],
      ),
      body: items.isEmpty
          ? const VihiPlaceholder(
              icon: Icons.shopping_cart_outlined,
              title: 'Your cart is empty',
              message: 'Add services from a pro to get started.',
            )
          : Stack(
              children: [
                ListView(
                  padding: const EdgeInsets.only(top: 8, bottom: 150),
                  children: [
                    for (final entry in byProvider.entries)
                      _ProviderGroup(
                        items: entry.value,
                        onRemove: (lineId) =>
                            ref.read(cartProvider.notifier).removeLine(lineId),
                      ),
                    const Padding(
                      padding: EdgeInsets.fromLTRB(20, 14, 20, 12),
                      child: VihiSectionHead(title: 'Where?'),
                    ),
                    if (addresses.isEmpty)
                      const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 20),
                        child: _NoAddress(),
                      )
                    else
                      ...addresses.map(
                        (a) => Padding(
                          padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
                          child: _AddressRow(
                            address: a,
                            selected: a.id == _addressId,
                            onTap: () => setState(() => _addressId = a.id),
                          ),
                        ),
                      ),
                  ],
                ),
                _CheckoutBar(
                  total: total,
                  busy: _busy,
                  enabled: !_busy && _addressId != null && _addressId!.isNotEmpty,
                  onCheckout: () => _checkout(items),
                ),
              ],
            ),
    );
  }
}

class _ProviderGroup extends StatelessWidget {
  const _ProviderGroup({required this.items, required this.onRemove});

  final List<CartItem> items;
  final ValueChanged<String> onRemove;

  @override
  Widget build(BuildContext context) {
    final scheme = context.appFontScheme;
    final subtotal = items.fold<int>(0, (s, e) => s + e.priceMinor);
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 10, 20, 0),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
        border: Border.all(color: AppColors.line, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              VihiProAvatar(
                name: items.first.providerName,
                imageUrl: items.first.providerAvatarUrl,
                size: 38,
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Text(
                  items.first.providerName,
                  style: TextStyle(
                    fontFamily: scheme.bodyFontFamily,
                    fontFamilyFallback: scheme.fontFamilyFallback,
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                    color: AppColors.text,
                  ),
                ),
              ),
              Text(
                vihiFmtMinor(subtotal),
                style: TextStyle(
                  fontFamily: scheme.headingFontFamily,
                  fontFamilyFallback: scheme.fontFamilyFallback,
                  fontWeight: FontWeight.w600,
                  fontSize: 16,
                  color: AppColors.text,
                ),
              ),
            ],
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 12),
            child: Divider(height: 1, color: AppColors.line),
          ),
          for (final item in items)
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: _LineRow(item: item, onRemove: () => onRemove(item.lineId)),
            ),
        ],
      ),
    );
  }
}

class _LineRow extends StatelessWidget {
  const _LineRow({required this.item, required this.onRemove});

  final CartItem item;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final scheme = context.appFontScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.title,
                  style: TextStyle(
                    fontFamily: scheme.bodyFontFamily,
                    fontFamilyFallback: scheme.fontFamilyFallback,
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                    color: AppColors.text,
                  ),
                ),
                const SizedBox(height: 2),
                Row(
                  children: [
                    const Icon(Icons.calendar_today_rounded, size: 12, color: AppColors.gold),
                    const SizedBox(width: 5),
                    Expanded(
                      child: Text(
                        item.slotLabel.isEmpty ? 'Slot to be set' : item.slotLabel,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontFamily: scheme.bodyFontFamily,
                          fontFamilyFallback: scheme.fontFamilyFallback,
                          fontSize: 12,
                          color: AppColors.muted,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Text(
            vihiFmtMinor(item.priceMinor),
            style: TextStyle(
              fontFamily: scheme.bodyFontFamily,
              fontFamilyFallback: scheme.fontFamilyFallback,
              fontWeight: FontWeight.w700,
              fontSize: 14,
              color: AppColors.text,
            ),
          ),
          IconButton(
            visualDensity: VisualDensity.compact,
            icon: const Icon(Icons.close_rounded, size: 18, color: AppColors.muted),
            onPressed: onRemove,
          ),
        ],
      ),
    );
  }
}

class _AddressRow extends StatelessWidget {
  const _AddressRow({required this.address, required this.selected, required this.onTap});

  final userv1.ClientAddress address;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = context.appFontScheme;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 14),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
          border: Border.all(
            color: selected ? AppColors.gold : AppColors.line,
            width: selected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(
              Icons.location_on_outlined,
              size: 20,
              color: selected ? AppColors.gold : AppColors.muted,
            ),
            const SizedBox(width: 13),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    address.label,
                    style: TextStyle(
                      fontFamily: scheme.bodyFontFamily,
                      fontFamilyFallback: scheme.fontFamilyFallback,
                      fontWeight: FontWeight.w700,
                      fontSize: 14.5,
                      color: AppColors.text,
                    ),
                  ),
                  const SizedBox(height: 1),
                  Text(
                    '${address.line1}, ${address.area}'.trim(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: scheme.bodyFontFamily,
                      fontFamilyFallback: scheme.fontFamilyFallback,
                      fontSize: 12.5,
                      color: AppColors.muted,
                    ),
                  ),
                ],
              ),
            ),
            if (selected)
              const Icon(Icons.check_rounded, size: 18, color: AppColors.gold),
          ],
        ),
      ),
    );
  }
}

class _NoAddress extends StatelessWidget {
  const _NoAddress();

  @override
  Widget build(BuildContext context) {
    final scheme = context.appFontScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        border: Border.all(color: AppColors.line, width: 1),
      ),
      child: Row(
        children: [
          const Icon(Icons.add_location_alt_outlined, size: 20, color: AppColors.gold),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'Add an address to continue',
              style: TextStyle(
                fontFamily: scheme.bodyFontFamily,
                fontFamilyFallback: scheme.fontFamilyFallback,
                fontWeight: FontWeight.w600,
                fontSize: 14,
                color: AppColors.text,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CheckoutBar extends StatelessWidget {
  const _CheckoutBar({
    required this.total,
    required this.busy,
    required this.enabled,
    required this.onCheckout,
  });

  final int total;
  final bool busy;
  final bool enabled;
  final VoidCallback onCheckout;

  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: 0,
      right: 0,
      bottom: 0,
      child: Container(
        padding: const EdgeInsets.fromLTRB(20, 22, 20, 30),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.bottomCenter,
            end: Alignment.topCenter,
            colors: [AppColors.bg, AppColors.bg.withValues(alpha: 0)],
            stops: const [0.65, 1.0],
          ),
        ),
        child: VihiPillButton(
          label: busy ? 'Booking…' : 'Checkout · ${vihiFmtMinor(total)}',
          full: true,
          size: VihiPillButtonSize.lg,
          icon: Icons.lock_rounded,
          onPressed: enabled ? onCheckout : null,
        ),
      ),
    );
  }
}
