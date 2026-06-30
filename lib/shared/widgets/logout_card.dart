import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

import '../../core/constants/app_spacing.dart';
import '../../core/theme/vihi_colors.dart';
import '../../l10n/app_localizations.dart';
import '../providers/session_teardown_provider.dart';
import 'vihi_pressable.dart';

extension _L10nX on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this)!;
}

/// Confirms then tears down the session (user-initiated logout). Owns the
/// confirmation dialog so any screen can offer logout with one call:
/// `LogoutCard(onTap: () => showLogoutConfirmation(context, ref))`.
Future<void> showLogoutConfirmation(BuildContext context, WidgetRef ref) async {
  await showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (dialogContext) {
      return _LogoutConfirmationDialog(
        onConfirm: () async {
          await ref
              .read(sessionTeardownProvider.notifier)
              .logout(reason: LogoutReason.userInitiated);
        },
      );
    },
  );
}

/// The red "Log out" row. Pair with [showLogoutConfirmation] for the dialog.
class LogoutCard extends StatelessWidget {
  const LogoutCard({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    return Container(
      margin: EdgeInsets.only(top: AppSpacing.lg),
      child: VihiPressable(
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: colors.line),
        ),
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        padding: EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm,
        ),
        child: Row(
          children: [
            Container(
              decoration: BoxDecoration(
                color: colors.error.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(28),
              ),
              padding: const EdgeInsets.all(4),
              child: Icon(
                Iconsax.logout_copy,
                size: 18,
                color: colors.error,
              ),
            ),
            SizedBox(width: AppSpacing.md),
            Text(
              l10n.logout,
              style: TextStyle(
                fontFamily: Theme.of(context).textTheme.bodyMedium?.fontFamily,
                fontSize: 16,
                fontWeight: FontWeight.w400,
                color: colors.error,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LogoutConfirmationDialog extends StatefulWidget {
  const _LogoutConfirmationDialog({required this.onConfirm});

  final Future<void> Function() onConfirm;

  @override
  State<_LogoutConfirmationDialog> createState() =>
      _LogoutConfirmationDialogState();
}

class _LogoutConfirmationDialogState extends State<_LogoutConfirmationDialog> {
  bool _loading = false;

  Future<void> _handleConfirm() async {
    if (_loading) return;
    setState(() => _loading = true);
    var didComplete = false;
    try {
      await widget.onConfirm();
      didComplete = true;
    } finally {
      if (mounted && !didComplete) {
        setState(() => _loading = false);
      }
    }
    if (!mounted) return;
    if (didComplete) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;

    return PopScope(
      canPop: false,
      child: Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
        child: Container(
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: colors.line),
            boxShadow: const [
              BoxShadow(
                color: Color.fromRGBO(0, 0, 0, 0.25),
                offset: Offset(0, 0),
                blurRadius: 10,
              ),
            ],
          ),
          padding: const EdgeInsets.symmetric(vertical: 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      l10n.logoutConfirmTitle,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: colors.text,
                        fontFamily: Theme.of(
                          context,
                        ).textTheme.titleLarge?.fontFamily,
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      l10n.logoutConfirmMessage,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: colors.muted,
                        fontFamily: Theme.of(
                          context,
                        ).textTheme.bodyMedium?.fontFamily,
                        fontSize: 18,
                        fontWeight: FontWeight.w400,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Wrap(
                alignment: WrapAlignment.center,
                runAlignment: WrapAlignment.center,
                spacing: 13,
                runSpacing: 10,
                children: [
                  _DialogPillButton(
                    label: l10n.cancel,
                    textColor: colors.text,
                    bgColor: colors.surface2,
                    icon: Iconsax.close_circle_copy,
                    onTap: _loading ? null : () => Navigator.of(context).pop(),
                  ),
                  _DialogPillButton(
                    label: l10n.logout,
                    textColor: colors.error,
                    bgColor: colors.error.withValues(alpha: 0.12),
                    icon: Iconsax.logout_copy,
                    onTap: _loading ? null : _handleConfirm,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DialogPillButton extends StatelessWidget {
  const _DialogPillButton({
    required this.label,
    required this.textColor,
    required this.bgColor,
    required this.icon,
    required this.onTap,
  });

  final String label;
  final Color textColor;
  final Color bgColor;
  final IconData icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return VihiPressable(
      color: bgColor,
      borderRadius: BorderRadius.circular(28),
      onTap: onTap,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18, color: textColor),
          const SizedBox(width: 8),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 120),
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: textColor,
                fontFamily: Theme.of(context).textTheme.bodyMedium?.fontFamily,
                fontSize: 16,
                fontWeight: FontWeight.w400,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
