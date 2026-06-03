import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

import '../../../../app.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/router/app_router.dart';
import '../../../../features/auth/data/repositories/auth_repository.dart';
import '../../../../shared/providers/auth_state_provider.dart';
import '../../../../shared/providers/session_teardown_provider.dart';

class DeleteAccountScreen extends ConsumerStatefulWidget {
  const DeleteAccountScreen({super.key});

  @override
  ConsumerState<DeleteAccountScreen> createState() =>
      _DeleteAccountScreenState();
}

class _DeleteAccountScreenState extends ConsumerState<DeleteAccountScreen> {
  bool _isDeleting = false;

  Future<void> _requestDeletion() async {
    if (_isDeleting) return;
    final userId = ref.read(authStateProvider).value?.user?.id.trim() ?? '';
    if (userId.isEmpty) {
      _showMessage(context.l10n.deleteAccountSignInAgain);
      return;
    }

    setState(() => _isDeleting = true);
    final result = await ref
        .read(authRepositoryProvider)
        .requestAccountDeletion(userId: userId);
    if (!mounted) return;

    if (!result.isSuccess) {
      setState(() => _isDeleting = false);
      _showMessage(result.error ?? context.l10n.deleteAccountStartError);
      return;
    }

    await ref
        .read(sessionTeardownProvider.notifier)
        .logout(reason: LogoutReason.userInitiated, attemptRemoteRevoke: false);
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
    );
  }

  Future<void> _showConfirmationDialog() async {
    await showDialog<void>(
      context: context,
      barrierDismissible: !_isDeleting,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(context.l10n.deleteAccountDialogTitle),
          content: Text(context.l10n.deleteAccountConfirmationMessage),
          actions: [
            TextButton(
              onPressed: _isDeleting
                  ? null
                  : () => Navigator.pop(dialogContext),
              child: Text(context.l10n.cancel),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFFDC3545),
              ),
              onPressed: _isDeleting
                  ? null
                  : () {
                      Navigator.pop(dialogContext);
                      _requestDeletion();
                    },
              child: Text(context.l10n.deleteAccountAction),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundSecondary,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: const Icon(
            Iconsax.arrow_left_2_copy,
            color: AppColors.iconPrimary,
          ),
          onPressed: _isDeleting ? null : () => context.go(AppRoutes.settings),
        ),
        centerTitle: true,
        title: Text(
          context.l10n.deleteAccountMenuTitle,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(
            horizontal: AppSpacing.pagePaddingHorizontal,
            vertical: AppSpacing.xl,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const _WarningPanel(),
              const SizedBox(height: AppSpacing.xl),
              _InfoRow(
                icon: Icons.schedule_outlined,
                title: context.l10n.deleteAccountGracePeriodTitle,
                body: context.l10n.deleteAccountGracePeriodBody,
              ),
              _InfoRow(
                icon: Icons.cleaning_services_outlined,
                title: context.l10n.deleteAccountCleanupTitle,
                body: context.l10n.deleteAccountCleanupBody,
              ),
              _InfoRow(
                icon: Icons.restart_alt_outlined,
                title: context.l10n.deleteAccountNewAccountTitle,
                body: context.l10n.deleteAccountNewAccountBody,
              ),
              const SizedBox(height: AppSpacing.xl),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFFDC3545),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  onPressed: _isDeleting ? null : _showConfirmationDialog,
                  icon: _isDeleting
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Iconsax.trash_copy, size: 18),
                  label: Text(
                    _isDeleting
                        ? context.l10n.deleteAccountScheduling
                        : context.l10n.deleteAccountAction,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _WarningPanel extends StatelessWidget {
  const _WarningPanel();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFFFD4D4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Iconsax.warning_2_copy,
            color: Color(0xFFDC3545),
            size: 28,
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            context.l10n.deleteAccountWarningTitle,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            context.l10n.deleteAccountWarningBody,
            style: const TextStyle(
              fontSize: 14,
              height: 1.45,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.icon, required this.title, required this.body});

  final IconData icon;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.lg),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: AppColors.iconPrimary, size: 20),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  body,
                  style: const TextStyle(
                    fontSize: 13,
                    height: 1.4,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
