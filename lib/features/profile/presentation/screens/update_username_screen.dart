import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:intl/intl.dart';

import '../../../../app.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../../core/cache/api_cache_policy.dart';
import '../../../../core/cache/sqlite_api_cache_service.dart';
import '../../../../shared/providers/auth_state_provider.dart';
import '../../../../shared/widgets/vihi_text_field.dart';
import '../../data/repositories/profile_repository.dart';
import '../providers/current_user_profile_provider.dart';

/// Screen to change username when allowed by backend (30-day cooldown).
/// [extra] from route: { userId, currentUsername, canChangeUsername, nextUsernameChangeAt? }.
class UpdateUsernameScreen extends ConsumerStatefulWidget {
  const UpdateUsernameScreen({super.key, this.extra});

  final Map<String, dynamic>? extra;

  @override
  ConsumerState<UpdateUsernameScreen> createState() =>
      _UpdateUsernameScreenState();
}

class _UpdateUsernameScreenState extends ConsumerState<UpdateUsernameScreen> {
  Timer? _debounce;
  String? _availabilityMessage;
  bool _checking = false;
  bool _saving = false;
  String? _errorMessage;
  final TextEditingController _newUsernameController = TextEditingController();
  final FocusNode _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    _newUsernameController.addListener(_onNewUsernameChanged);
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _newUsernameController.removeListener(_onNewUsernameChanged);
    _newUsernameController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _onNewUsernameChanged() {
    _debounce?.cancel();
    final text = _newUsernameController.text.trim();
    if (text.isEmpty) {
      setState(() {
        _availabilityMessage = null;
        _checking = false;
      });
      return;
    }
    setState(() => _checking = true);
    _debounce = Timer(const Duration(milliseconds: 500), () {
      _checkAvailability(text);
    });
  }

  Future<void> _checkAvailability(String username) async {
    final repo = ref.read(profileRepositoryProvider);
    final result = await repo.checkUsernameAvailability(username);
    if (!mounted) return;
    setState(() {
      _checking = false;
      if (result.isSuccess && result.data != null) {
        _availabilityMessage = result.data!.available
            ? 'Available'
            : (result.data!.message.isNotEmpty
                  ? result.data!.message
                  : 'Not available');
      } else {
        _availabilityMessage = result.error ?? 'Could not check';
      }
    });
  }

  Future<void> _submit() async {
    final userId = widget.extra?['userId'] as String?;
    final canChange = widget.extra?['canChangeUsername'] == true;
    if (userId == null || userId.isEmpty || !canChange) return;
    final newUsername = _newUsernameController.text.trim();
    if (newUsername.isEmpty) {
      setState(() => _errorMessage = 'Enter a username');
      return;
    }
    setState(() {
      _saving = true;
      _errorMessage = null;
    });
    final repo = ref.read(profileRepositoryProvider);
    final result = await repo.updateUsername(userId, newUsername);
    if (!mounted) return;
    setState(() => _saving = false);
    if (!result.isSuccess) {
      setState(() => _errorMessage = result.error ?? 'Update failed');
      return;
    }
    ref.invalidate(currentUserProfileProvider);
    await ref
        .read(sqliteApiCacheServiceProvider)
        .invalidate(
          namespace: ApiCachePolicies.currentUserProfile.namespace,
          userScope: userId,
        );
    final u = result.data?.user;
    if (u != null) {
      await ref
          .read(authStateProvider.notifier)
          .updateUserProfile(
            username: u.username.isNotEmpty ? u.username : null,
          );
    }
    if (mounted) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final currentUsername = widget.extra?['currentUsername'] as String? ?? '';
    final canChange = widget.extra?['canChangeUsername'] == true;
    final nextChangeAt = widget.extra?['nextUsernameChangeAt'];
    final nextDate =
        nextChangeAt != null && nextChangeAt is int && nextChangeAt > 0
        ? DateTime.fromMillisecondsSinceEpoch(nextChangeAt * 1000)
        : null;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(
            Iconsax.arrow_left_2_copy,
            color: AppColors.textPrimary,
          ),
          onPressed: () => context.pop(),
        ),
        centerTitle: true,
        title: Text(
          context.l10n.changeUsername,
          style: TextStyle(
            fontFamily: context.appFontScheme.headingFontFamily,
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.pagePaddingHorizontal,
            vertical: AppSpacing.pagePaddingVertical,
          ),
          child: canChange
              ? _buildAllowedForm(context, currentUsername)
              : _buildNotAllowed(context, currentUsername, nextDate),
        ),
      ),
    );
  }

  Widget _buildAllowedForm(BuildContext context, String currentUsername) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (_errorMessage != null)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.md),
            child: Text(
              _errorMessage!,
              style: TextStyle(color: AppColors.error),
            ),
          ),
        TextFormField(
          readOnly: true,
          initialValue: currentUsername,
          decoration: VihiInputDecorations.standard(
            context,
            labelText: context.l10n.currentUsernameLabel,
            prefixIcon: const Icon(Iconsax.sms_copy),
          ),
        ),
        const SizedBox(height: AppSpacing.xl),
        TextFormField(
          controller: _newUsernameController,
          focusNode: _focusNode,
          decoration: VihiInputDecorations.standard(
            context,
            labelText: context.l10n.newUsernameLabel,
            prefixIcon: const Icon(Iconsax.sms_copy),
            suffixIcon: _checking
                ? const Padding(
                    padding: EdgeInsets.all(12),
                    child: SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  )
                : null,
          ),
          onChanged: (_) {},
        ),
        if (_availabilityMessage != null && !_checking) ...[
          const SizedBox(height: 8),
          Text(
            _availabilityMessage!,
            style: TextStyle(
              fontSize: 13,
              color: _availabilityMessage == 'Available'
                  ? AppColors.success
                  : AppColors.error,
            ),
          ),
        ],
        const SizedBox(height: AppSpacing.xl * 2),
        ElevatedButton(
          onPressed: _saving ? null : _submit,
          style: ElevatedButton.styleFrom(
            elevation: 0,
            backgroundColor: AppColors.primary,
            padding: const EdgeInsets.symmetric(vertical: 14),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(28),
            ),
          ),
          child: _saving
              ? const SizedBox(
                  height: 22,
                  width: 22,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
              : Text(
                  context.l10n.save,
                  style: TextStyle(
                    fontFamily: context.appFontScheme.headingFontFamily,
                    fontSize: 16,
                    color: Colors.white,
                  ),
                ),
        ),
      ],
    );
  }

  Widget _buildNotAllowed(
    BuildContext context,
    String currentUsername,
    DateTime? nextDate,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          context.l10n.usernameChangeLimitMessage,
          style: TextStyle(fontSize: 16, color: Colors.grey[700]),
        ),
        if (nextDate != null) ...[
          const SizedBox(height: 16),
          Text(
            context.l10n.nextUsernameChangeAllowed(
              DateFormat.yMMMd().format(nextDate),
            ),
            style: TextStyle(fontSize: 14, color: Colors.grey[600]),
          ),
        ],
        const SizedBox(height: 24),
        TextFormField(
          readOnly: true,
          initialValue: currentUsername.isEmpty ? '—' : currentUsername,
          decoration: VihiInputDecorations.standard(
            context,
            labelText: context.l10n.currentUsernameLabel,
            prefixIcon: const Icon(Iconsax.sms_copy),
          ),
        ),
      ],
    );
  }
}
