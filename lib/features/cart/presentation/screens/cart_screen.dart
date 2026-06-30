import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:vihi_api/user/v1/user.pb.dart' as userv1;

import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/vihi_colors.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/vihi_primitives.dart';
import '../../../booking/presentation/providers/booking_providers.dart';
import '../../application/cart_controller.dart';
import '../../domain/cart_item.dart';

/// Multi-provider cart: services grouped per pro, one shared address. Checkout
/// hands off to [CheckoutScreen], which holds the slots and takes payment.
class CartScreen extends ConsumerStatefulWidget {
  const CartScreen({super.key});

  @override
  ConsumerState<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends ConsumerState<CartScreen> {
  String? _addressId;

  @override
  void initState() {
    super.initState();
    // Reconcile against the server on entry so slot statuses and any cross-device
    // changes are fresh before the user heads to checkout (single source of truth).
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) ref.read(cartProvider.notifier).refresh();
    });
  }

  /// Open the add-address flow and select the new address on return. The edit
  /// screen returns the saved id and has already invalidated
  /// [clientAddressesProvider], so the refreshed list shows the new entry.
  Future<void> _addAddress() async {
    final savedId = await context.push<String>(AppRoutes.addressEdit);
    if (!mounted) return;
    if (savedId != null && savedId.isNotEmpty) {
      setState(() => _addressId = savedId);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final scheme = context.appFontScheme;
    final l10n = AppLocalizations.of(context)!;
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
        backgroundColor: colors.background,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        title: Text(
          'Your cart',
          style: TextStyle(
            fontFamily: scheme.headingFontFamily,
            fontFamilyFallback: scheme.fontFamilyFallback,
            fontWeight: FontWeight.w600,
            fontSize: 22,
            color: colors.text,
          ),
        ),
        leading: IconButton(
          icon: Icon(Icons.arrow_back_rounded, color: colors.text),
          onPressed: () => context.pop(),
        ),
        actions: [
          if (items.isNotEmpty)
            TextButton(
              onPressed: () => ref.read(cartProvider.notifier).clear(),
              child: Text(l10n.clear, style: TextStyle(color: colors.muted)),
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
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: _NoAddress(onTap: _addAddress),
                      )
                    else ...[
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
                      Padding(
                        padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
                        child: _AddAnotherAddress(onTap: _addAddress),
                      ),
                    ],
                  ],
                ),
                _CheckoutBar(
                  total: total,
                  enabled: _addressId != null && _addressId!.isNotEmpty,
                  onCheckout: () => context.push(
                    AppRoutes.checkout,
                    extra: (items: items, addressId: _addressId!),
                  ),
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
    final colors = context.colors;
    final scheme = context.appFontScheme;
    final subtotal = items.fold<int>(0, (s, e) => s + e.priceMinor);
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 10, 20, 0),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
        border: Border.all(color: colors.line, width: 1),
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
                    color: colors.text,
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
                  color: colors.text,
                ),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Divider(height: 1, color: colors.line),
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
    final colors = context.colors;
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
                    color: colors.text,
                  ),
                ),
                const SizedBox(height: 2),
                Row(
                  children: [
                    Icon(Icons.calendar_today_rounded, size: 12, color: colors.gold),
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
                          color: colors.muted,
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
              color: colors.text,
            ),
          ),
          IconButton(
            visualDensity: VisualDensity.compact,
            icon: Icon(Icons.close_rounded, size: 18, color: colors.muted),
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
    final colors = context.colors;
    final scheme = context.appFontScheme;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 14),
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
          border: Border.all(
            color: selected ? colors.gold : colors.line,
            width: selected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(
              Icons.location_on_outlined,
              size: 20,
              color: selected ? colors.gold : colors.muted,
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
                      color: colors.text,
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
                      color: colors.muted,
                    ),
                  ),
                ],
              ),
            ),
            if (selected)
              Icon(Icons.check_rounded, size: 18, color: colors.gold),
          ],
        ),
      ),
    );
  }
}

class _NoAddress extends StatelessWidget {
  const _NoAddress({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final scheme = context.appFontScheme;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
          border: Border.all(color: colors.line, width: 1),
        ),
        child: Row(
          children: [
            Icon(Icons.add_location_alt_outlined, size: 20, color: colors.gold),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                'Add an address to continue',
                style: TextStyle(
                  fontFamily: scheme.bodyFontFamily,
                  fontFamilyFallback: scheme.fontFamilyFallback,
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                  color: colors.text,
                ),
              ),
            ),
            Icon(Icons.chevron_right_rounded, size: 20, color: colors.muted),
          ],
        ),
      ),
    );
  }
}

/// A compact "add another" affordance shown beneath existing saved addresses so
/// the cart isn't a dead end when the wanted address isn't saved yet.
class _AddAnotherAddress extends StatelessWidget {
  const _AddAnotherAddress({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final scheme = context.appFontScheme;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 13),
        decoration: BoxDecoration(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
          border: Border.all(color: colors.line, width: 1),
        ),
        child: Row(
          children: [
            Icon(Icons.add_rounded, size: 20, color: colors.gold),
            const SizedBox(width: 13),
            Text(
              'Add another address',
              style: TextStyle(
                fontFamily: scheme.bodyFontFamily,
                fontFamilyFallback: scheme.fontFamilyFallback,
                fontWeight: FontWeight.w600,
                fontSize: 14,
                color: colors.gold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CheckoutBar extends StatelessWidget {
  const _CheckoutBar({
    required this.total,
    required this.enabled,
    required this.onCheckout,
  });

  final int total;
  final bool enabled;
  final VoidCallback onCheckout;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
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
            colors: [colors.bg, colors.bg.withValues(alpha: 0)],
            stops: const [0.65, 1.0],
          ),
        ),
        child: VihiPillButton(
          label: 'Checkout · ${vihiFmtMinor(total)}',
          full: true,
          size: VihiPillButtonSize.lg,
          icon: Icons.lock_rounded,
          onPressed: enabled ? onCheckout : null,
        ),
      ),
    );
  }
}
