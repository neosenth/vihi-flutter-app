import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

import '../../../../app.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/vihi_colors.dart';
import '../../../../features/auth/data/repositories/auth_repository.dart';
import '../../../../shared/providers/auth_state_provider.dart';
import '../../../../shared/providers/session_teardown_provider.dart';

class AccountDeletionPendingScreen extends ConsumerStatefulWidget {
  const AccountDeletionPendingScreen({super.key});

  @override
  ConsumerState<AccountDeletionPendingScreen> createState() =>
      _AccountDeletionPendingScreenState();
}

class _AccountDeletionPendingScreenState
    extends ConsumerState<AccountDeletionPendingScreen> {
  bool _isCancelling = false;
  bool _isSigningOut = false;

  Future<void> _cancelDeletion() async {
    if (_isCancelling || _isSigningOut) return;
    final userId = ref.read(authStateProvider).value?.user?.id.trim() ?? '';
    if (userId.isEmpty) {
      _showMessage('Please sign in again to cancel deletion.');
      return;
    }

    setState(() => _isCancelling = true);
    final repository = ref.read(authRepositoryProvider);
    final result = await repository.cancelAccountDeletion(userId: userId);
    if (!mounted) return;
    if (!result.isSuccess) {
      setState(() => _isCancelling = false);
      _showMessage(result.error ?? 'Could not cancel account deletion.');
      return;
    }

    final me = await repository.getMe();
    if (!mounted) return;
    if (!me.isSuccess || me.data == null) {
      setState(() => _isCancelling = false);
      _showMessage(me.error ?? 'Please sign in again.');
      return;
    }

    await ref
        .read(authStateProvider.notifier)
        .setAuthenticated(user: me.data!.user, isNewUser: false);
    if (mounted) {
      context.go(AppRoutes.feed);
    }
  }

  Future<void> _signOut() async {
    if (_isCancelling || _isSigningOut) return;
    setState(() => _isSigningOut = true);
    await ref
        .read(sessionTeardownProvider.notifier)
        .logout(reason: LogoutReason.userInitiated);
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final user = ref.watch(authStateProvider).value?.user;
    final scheduledAt = user == null
        ? null
        : DateTime.fromMillisecondsSinceEpoch(
            user.deletionScheduledAt.toInt() * 1000,
          );
    final scheduledText =
        scheduledAt == null || user?.deletionScheduledAt.toInt() == 0
        ? 'soon'
        : MaterialLocalizations.of(context).formatMediumDate(scheduledAt);

    return Scaffold(
      // Page background uses `bg` (not surface) so a cold launch's splash
      // dissolve — which fades to `colors.bg` — lands on a matching colour. The
      // inner card below uses `colors.surface` for contrast.
      backgroundColor: colors.bg,
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: AppSpacing.pagePaddingHorizontal,
            vertical: AppSpacing.xl,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Spacer(),
              Container(
                padding: const EdgeInsets.all(AppSpacing.xl),
                decoration: BoxDecoration(
                  color: colors.surface,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  children: [
                    Container(
                      width: 64,
                      height: 64,
                      decoration: BoxDecoration(
                        color: colors.goldTint,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Icon(
                        Iconsax.timer_1_copy,
                        color: colors.error,
                        size: 30,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    Text(
                      context.l10n.accountDeletionPendingTitle,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                        color: colors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      context.l10n.accountDeletionPendingMessage(scheduledText),
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 14,
                        height: 1.45,
                        color: colors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              FilledButton(
                onPressed: _isCancelling || _isSigningOut
                    ? null
                    : _cancelDeletion,
                style: FilledButton.styleFrom(
                  backgroundColor: colors.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: _isCancelling
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : Text(context.l10n.cancelDeletion),
              ),
              const SizedBox(height: AppSpacing.md),
              TextButton(
                onPressed: _isCancelling || _isSigningOut ? null : _signOut,
                child: Text(
                  _isSigningOut
                      ? context.l10n.signingOut
                      : context.l10n.signOut,
                ),
              ),
              const Spacer(),
            ],
          ),
        ),
      ),
    );
  }
}
