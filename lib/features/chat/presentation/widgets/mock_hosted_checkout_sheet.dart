import 'package:flutter/material.dart';

import '../../../../app.dart';
import '../../../../core/theme/vihi_colors.dart';

/// Simulated PSP hosted-checkout page. In production the [checkoutHandle] is a
/// server-hosted redirect URL the customer authorizes funds on; under the mock
/// rail there is nothing to enter, so this sheet stands in for that redirect:
/// it shows the amount, a clearly-labelled test-mode banner, and a single "Pay"
/// action. The hard boundary (no card/UPI fields ever touch the app) is
/// preserved — a real PSP swaps this sheet for its own SDK behind the same URL.
///
/// Returns an opaque checkout-return token on success (the mock ignores its
/// value; a real adapter verifies it server-side), or `null` if the customer
/// abandons checkout.
Future<String?> showMockHostedCheckoutSheet(
  BuildContext context, {
  required String totalLabel,
  required String checkoutHandle,
  required String peerFirstName,
}) {
  return showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    isDismissible: false,
    useRootNavigator: true,
    builder: (sheetContext) => _MockHostedCheckoutSheet(
      totalLabel: totalLabel,
      checkoutHandle: checkoutHandle,
      peerFirstName: peerFirstName,
    ),
  );
}

class _MockHostedCheckoutSheet extends StatefulWidget {
  const _MockHostedCheckoutSheet({
    required this.totalLabel,
    required this.checkoutHandle,
    required this.peerFirstName,
  });

  final String totalLabel;
  final String checkoutHandle;
  final String peerFirstName;

  @override
  State<_MockHostedCheckoutSheet> createState() =>
      _MockHostedCheckoutSheetState();
}

class _MockHostedCheckoutSheetState extends State<_MockHostedCheckoutSheet> {
  bool _processing = false;

  Future<void> _pay() async {
    if (_processing) return;
    setState(() => _processing = true);
    // Simulate the redirect round-trip the PSP page would take.
    await Future<void>.delayed(const Duration(milliseconds: 650));
    if (!mounted) return;
    Navigator.of(context).pop('mock-checkout-paid');
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colors = context.colors;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.shield_rounded,
                  color: colors.primary,
                  size: 22,
                ),
                const SizedBox(width: 8),
                Text(
                  l10n.mockCheckoutTitle,
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: colors.warning.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                l10n.mockCheckoutTestModeBanner,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: colors.warning,
                ),
              ),
            ),
            const SizedBox(height: 18),
            Center(
              child: Column(
                children: [
                  Text(
                    l10n.mockCheckoutAmountCaption,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    widget.totalLabel,
                    style: theme.textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: _processing ? null : _pay,
                child: _processing
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(l10n.mockCheckoutPayCta(widget.totalLabel)),
              ),
            ),
            const SizedBox(height: 4),
            Center(
              child: TextButton(
                onPressed: _processing
                    ? null
                    : () => Navigator.of(context).pop(),
                child: Text(l10n.mockCheckoutCancel),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
