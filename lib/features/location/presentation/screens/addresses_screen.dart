import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:vihi_api/user/v1/user.pb.dart' as userv1;

import '../../../../core/constants/app_spacing.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/vihi_colors.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../booking/presentation/providers/booking_providers.dart';
import '../../data/address_mutations.dart';

/// Saved-address book management: list, add, edit, delete the caller's
/// `client_addresses`. Add/Edit reuse [AddressEditScreen] via the
/// `/address/edit` route.
class AddressesScreen extends ConsumerWidget {
  const AddressesScreen({super.key});

  Future<void> _confirmDelete(
    BuildContext context,
    WidgetRef ref,
    userv1.ClientAddress a,
  ) async {
    final colors = context.colors;
    final l10n = AppLocalizations.of(context)!;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: colors.surface,
        title: Text(
          l10n.addressDeleteTitle,
          style: TextStyle(color: colors.text),
        ),
        content: Text(
          'Remove ${a.label.trim().isNotEmpty ? a.label.trim() : a.city}?',
          style: TextStyle(color: colors.muted),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(l10n.cancel, style: TextStyle(color: colors.muted)),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(l10n.delete, style: TextStyle(color: colors.error)),
          ),
        ],
      ),
    );
    if (ok == true) {
      try {
        await ref.read(addressMutationsProvider).delete(a.id);
      } catch (_) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(l10n.addressDeleteError)),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final addressesAsync = ref.watch(clientAddressesProvider);
    final colors = context.colors;
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: colors.bg,
      appBar: AppBar(
        backgroundColor: colors.bg,
        surfaceTintColor: Colors.transparent,
        title: Text(l10n.savedAddressesSection),
        leading: IconButton(
          icon: Icon(Icons.arrow_back_rounded, color: colors.text),
          onPressed: () => context.pop(),
        ),
      ),
      body: SafeArea(
        child: addressesAsync.when(
          loading: () =>
              Center(child: CircularProgressIndicator(color: colors.gold)),
          error: (_, _) => Center(
            child: Text(l10n.addressesLoadError,
                style: TextStyle(color: colors.muted)),
          ),
          data: (addresses) => ListView(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.pagePaddingHorizontal,
              vertical: 12,
            ),
            children: [
              if (addresses.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 40),
                  child: Center(
                    child: Text(
                      l10n.addressesEmpty,
                      style: TextStyle(color: colors.muted),
                    ),
                  ),
                ),
              ...addresses.map(
                (a) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: _AddressTile(
                    address: a,
                    onEdit: () => context.push(AppRoutes.addressEdit, extra: a),
                    onDelete: () => _confirmDelete(context, ref, a),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: () => context.push(AppRoutes.addressEdit),
                style: OutlinedButton.styleFrom(
                  foregroundColor: colors.gold,
                  side: BorderSide(color: colors.line),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
                  ),
                ),
                icon: const Icon(Icons.add_location_alt_outlined),
                label: Text(l10n.addNewAddress),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AddressTile extends StatelessWidget {
  const _AddressTile({
    required this.address,
    required this.onEdit,
    required this.onDelete,
  });

  final userv1.ClientAddress address;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final sub = [address.line1, address.area, address.city]
        .where((s) => s.trim().isNotEmpty)
        .join(', ');
    final colors = context.colors;
    final l10n = AppLocalizations.of(context)!;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        border: Border.all(color: colors.line, width: 1),
      ),
      child: Row(
        children: [
          Icon(Icons.place_outlined, size: 22, color: colors.gold),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        address.label.trim().isNotEmpty ? address.label.trim() : address.city,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: colors.text,
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    if (address.isDefault) ...[
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: colors.gold.withValues(alpha: 0.18),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          'Default',
                          style: TextStyle(color: colors.gold, fontSize: 11, fontWeight: FontWeight.w700),
                        ),
                      ),
                    ],
                  ],
                ),
                if (sub.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    sub,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: colors.muted, fontSize: 13),
                  ),
                ],
              ],
            ),
          ),
          IconButton(
            icon: Icon(Icons.edit_outlined, size: 20, color: colors.muted),
            onPressed: onEdit,
            tooltip: l10n.edit,
          ),
          IconButton(
            icon: Icon(Icons.delete_outline_rounded, size: 20, color: colors.muted),
            onPressed: onDelete,
            tooltip: l10n.delete,
          ),
        ],
      ),
    );
  }
}
