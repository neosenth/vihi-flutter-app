import 'package:flutter/material.dart';

import '../../../../app.dart';
import '../../../../core/theme/vihi_colors.dart';

/// Bottom sheet shown when the client taps "Pay advance to confirm". It reviews
/// the escrow breakdown — the provider's price, the ViHi platform fee, and the
/// total the client pays now — and explains that the money is held safely until
/// the work is done. ViHi DOES move money now (escrow), so this is a real
/// payment review, not the old record-only online/cash picker.
///
/// Returns `true` when the client chooses to proceed to checkout, otherwise
/// `null` (dismissed / not now).
Future<bool?> showEscrowBookingSheet(
  BuildContext context, {
  required String serviceLabel,
  required String feeLabel,
  required String totalLabel,
  required String peerFirstName,
}) {
  return showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    useRootNavigator: true,
    builder: (sheetContext) => _EscrowBookingSheet(
      serviceLabel: serviceLabel,
      feeLabel: feeLabel,
      totalLabel: totalLabel,
      peerFirstName: peerFirstName,
    ),
  );
}

class _EscrowBookingSheet extends StatelessWidget {
  const _EscrowBookingSheet({
    required this.serviceLabel,
    required this.feeLabel,
    required this.totalLabel,
    required this.peerFirstName,
  });

  final String serviceLabel;
  final String feeLabel;
  final String totalLabel;
  final String peerFirstName;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colors = context.colors;
    final hasFee = feeLabel.trim().isNotEmpty;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.escrowBookingTitle,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              l10n.escrowBookingSubtitle(peerFirstName),
              style: theme.textTheme.bodySmall,
            ),
            const SizedBox(height: 18),
            Container(
              decoration: BoxDecoration(
                color: colors.surface,
                borderRadius: BorderRadius.circular(16),
              ),
              padding: const EdgeInsets.all(14),
              child: Column(
                children: [
                  _BreakdownRow(
                    label: l10n.escrowBookingServiceRow,
                    value: serviceLabel,
                  ),
                  if (hasFee) ...[
                    const SizedBox(height: 10),
                    _BreakdownRow(
                      label: l10n.escrowBookingFeeRow,
                      value: feeLabel,
                    ),
                  ],
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 12),
                    child: Divider(height: 1),
                  ),
                  _BreakdownRow(
                    label: l10n.escrowBookingTotalRow,
                    value: totalLabel,
                    emphasize: true,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.lock_rounded,
                  size: 18,
                  color: colors.primary.withValues(alpha: 0.9),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    l10n.escrowBookingProtection(peerFirstName),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colors.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () => Navigator.of(context).pop(true),
                child: Text(l10n.escrowBookingPayCta(totalLabel)),
              ),
            ),
            const SizedBox(height: 4),
            Center(
              child: TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: Text(l10n.notNow),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BreakdownRow extends StatelessWidget {
  const _BreakdownRow({
    required this.label,
    required this.value,
    this.emphasize = false,
  });

  final String label;
  final String value;
  final bool emphasize;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final weight = emphasize ? FontWeight.w800 : FontWeight.w500;
    final size = emphasize ? 16.0 : 14.0;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: size,
            fontWeight: emphasize ? FontWeight.w700 : FontWeight.w500,
            color: emphasize ? colors.textPrimary : colors.textSecondary,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: size,
            fontWeight: weight,
            color: colors.textPrimary,
          ),
        ),
      ],
    );
  }
}
