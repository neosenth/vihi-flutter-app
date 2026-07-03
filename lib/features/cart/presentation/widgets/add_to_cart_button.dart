import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vihi_api/user/v1/user.pb.dart' as userv1;

import '../../../../app.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/vihi_colors.dart';
import '../../../../shared/providers/guest_account_gate.dart';
import '../../application/cart_controller.dart';
import '../../domain/cart_item.dart';
import 'slot_picker_sheet.dart';

/// Opens the add-to-cart flow for [package]: the guest login wall (BEFORE the
/// slot picker, so a guest never sees availability), then the slot picker, then
/// the optimistic cart add. Shared by the [AddToCartButton] `+` and the
/// post-login resume on the pro service screen.
Future<void> openAddToCartFlow(
  BuildContext context,
  WidgetRef ref, {
  required String providerId,
  required String providerName,
  required String providerAvatarUrl,
  required userv1.ServicePackage package,
}) async {
  // Resume target after login: re-open this pro's service screen and re-trigger
  // the same package's slot picker via `?addPkg=`.
  final resumeRoute =
      '${AppRoutes.proServiceWith(providerId, package.subcategoryId)}'
      '?addPkg=${package.id}';
  if (!await requireAccount(ref, context, resumeRoute: resumeRoute)) return;
  if (!context.mounted) return;

  final sel = await showSlotPickerSheet(
    context,
    providerId: providerId,
    packageId: package.id,
    packageTitle: package.title,
  );
  if (sel == null) return;
  ref
      .read(cartProvider.notifier)
      .add(
        CartItem(
          providerId: providerId,
          providerName: providerName,
          providerAvatarUrl: providerAvatarUrl,
          packageId: package.id,
          subcategoryId: package.subcategoryId,
          title: package.title,
          priceMinor: package.priceMinor.toInt(),
          durationMinutes: package.durationMinutes,
          scheduledStart: sel.start,
          slotLabel: sel.label,
        ),
      );
}

/// Add-to-cart control for a package card. Shows a `+` when the package isn't in
/// the cart; once added it becomes a `[- n +]` stepper. `+` always opens the
/// slot picker (each unit gets its own slot); `-` removes the last-added unit.
class AddToCartButton extends ConsumerWidget {
  const AddToCartButton({
    super.key,
    required this.providerId,
    required this.providerName,
    required this.providerAvatarUrl,
    required this.package,
    this.unavailable = false,
  });

  final String providerId;
  final String providerName;
  final String providerAvatarUrl;
  final userv1.ServicePackage package;

  /// Soft-pause: the pro isn't taking new bookings right now (they stay
  /// visible in discovery). The `+` dims and explains instead of opening the
  /// slot picker — the server would reject the booking anyway.
  final bool unavailable;

  Future<void> _addUnit(BuildContext context, WidgetRef ref) {
    if (unavailable) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.proUnavailableSnack)),
      );
      return Future.value();
    }
    return openAddToCartFlow(
      context,
      ref,
      providerId: providerId,
      providerName: providerName,
      providerAvatarUrl: providerAvatarUrl,
      package: package,
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final count = cartCountOfPackage(
      ref.watch(cartProvider),
      providerId,
      package.id,
    );
    if (count == 0) {
      if (unavailable) {
        return Opacity(
          opacity: 0.45,
          child: _AddIcon(onTap: () => _addUnit(context, ref)),
        );
      }
      return _AddIcon(onTap: () => _addUnit(context, ref));
    }
    return _Stepper(
      count: count,
      onRemove: () => ref
          .read(cartProvider.notifier)
          .removeLastOfPackage(providerId, package.id),
      onAdd: () => _addUnit(context, ref),
    );
  }
}

class _AddIcon extends StatelessWidget {
  const _AddIcon({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Material(
      color: colors.gold,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSpacing.radiusFull),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          width: 38,
          height: 38,
          child: Icon(Icons.add_rounded, size: 22, color: colors.onGold),
        ),
      ),
    );
  }
}

class _Stepper extends StatelessWidget {
  const _Stepper({
    required this.count,
    required this.onRemove,
    required this.onAdd,
  });

  final int count;
  final VoidCallback onRemove;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final scheme = context.appFontScheme;
    final colors = context.colors;
    return Container(
      height: 38,
      decoration: BoxDecoration(
        color: colors.gold,
        borderRadius: BorderRadius.circular(AppSpacing.radiusFull),
      ),
      clipBehavior: Clip.antiAlias,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _StepIcon(icon: Icons.remove_rounded, onTap: onRemove),
          SizedBox(
            width: 26,
            child: Text(
              '$count',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: scheme.bodyFontFamily,
                fontFamilyFallback: scheme.fontFamilyFallback,
                fontWeight: FontWeight.w700,
                fontSize: 16,
                color: colors.onGold,
              ),
            ),
          ),
          _StepIcon(icon: Icons.add_rounded, onTap: onAdd),
        ],
      ),
    );
  }
}

class _StepIcon extends StatelessWidget {
  const _StepIcon({required this.icon, required this.onTap});
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: SizedBox(
        width: 38,
        height: 38,
        child: Icon(icon, size: 20, color: context.colors.onGold),
      ),
    );
  }
}
