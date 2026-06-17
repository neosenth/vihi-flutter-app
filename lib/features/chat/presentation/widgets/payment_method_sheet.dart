import 'package:flutter/material.dart';
import 'package:vihi_api/gig/v1/gig.pb.dart' as gigv1;

import '../../../../app.dart';
import '../../../../core/constants/app_colors.dart';

/// Bottom sheet shown when the client taps "Pay": records how payment was made
/// (online vs cash). Record-only — the app does not move money, it captures how
/// payment was settled out-of-band. Returns the chosen [gigv1.PaymentMethod], or
/// null when dismissed.
Future<gigv1.PaymentMethod?> showPaymentMethodSheet(
  BuildContext context, {
  required String amountLabel,
  required String peerFirstName,
}) {
  return showModalBottomSheet<gigv1.PaymentMethod>(
    context: context,
    isScrollControlled: true,
    useRootNavigator: true,
    builder: (sheetContext) => _PaymentMethodSheet(
      amountLabel: amountLabel,
      peerFirstName: peerFirstName,
    ),
  );
}

class _PaymentMethodSheet extends StatelessWidget {
  const _PaymentMethodSheet({
    required this.amountLabel,
    required this.peerFirstName,
  });

  final String amountLabel;
  final String peerFirstName;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final amount = amountLabel.trim();
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              amount.isEmpty
                  ? l10n.workflowPaySheetTitle
                  : l10n.workflowPaySheetTitleAmount(amount),
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              l10n.workflowPaySheetSubtitle(peerFirstName),
              style: theme.textTheme.bodySmall,
            ),
            const SizedBox(height: 18),
            _PaymentOption(
              icon: Icons.account_balance_wallet_rounded,
              title: l10n.workflowPayOnline,
              subtitle: l10n.workflowPayOnlineHint,
              onTap: () => Navigator.of(
                context,
              ).pop(gigv1.PaymentMethod.PAYMENT_METHOD_ONLINE),
              footer: const _UpiAppsRow(),
            ),
            const SizedBox(height: 12),
            _PaymentOption(
              icon: Icons.payments_rounded,
              title: l10n.workflowPayCash,
              subtitle: l10n.workflowPayCashHint,
              onTap: () => Navigator.of(
                context,
              ).pop(gigv1.PaymentMethod.PAYMENT_METHOD_CASH),
            ),
            const SizedBox(height: 8),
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

class _PaymentOption extends StatelessWidget {
  const _PaymentOption({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.footer,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.backgroundSecondary,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.12),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(icon, color: AppColors.primary, size: 22),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          subtitle,
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(
                    Icons.chevron_right_rounded,
                    color: AppColors.textSecondary,
                  ),
                ],
              ),
              if (footer != null) ...[const SizedBox(height: 12), footer!],
            ],
          ),
        ),
      ),
    );
  }
}

/// A row of UPI app chips shown under the online option. These are lightweight
/// brand-tinted name chips (no bundled brand logos); drop real logo assets in
/// later if licensing allows.
class _UpiAppsRow extends StatelessWidget {
  const _UpiAppsRow();

  @override
  Widget build(BuildContext context) {
    const apps = <({String name, Color color})>[
      (name: 'GPay', color: Color(0xFF1A73E8)),
      (name: 'PhonePe', color: Color(0xFF5F259F)),
      (name: 'Paytm', color: Color(0xFF00BAF2)),
      (name: 'BHIM', color: Color(0xFF1A8F4C)),
    ];
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final app in apps)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: app.color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: app.color.withValues(alpha: 0.30)),
            ),
            child: Text(
              app.name,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: app.color,
              ),
            ),
          ),
      ],
    );
  }
}
