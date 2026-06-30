import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../shared/widgets/vihi_phone_field.dart';

import '../../../../app.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/storage/auth_storage.dart';
import '../../../../core/theme/vihi_colors.dart';
import '../../data/services/phone_number_hint_service.dart';
import '../../../../shared/widgets/vihi/vihi_pill_button.dart';
import '../providers/auth_provider.dart';
import '../providers/auth_phone_country_provider.dart';
import '../widgets/auth_hero_scaffold.dart';

class PhoneScreen extends ConsumerStatefulWidget {
  const PhoneScreen({super.key});

  @override
  ConsumerState<PhoneScreen> createState() => _PhoneScreenState();
}

class _PhoneScreenState extends ConsumerState<PhoneScreen> {
  late final VihiPhoneFieldController _phoneFieldController;
  VihiPhoneFieldValue? _phoneFieldValue;
  bool _autoPhoneHintAttempted = false;
  bool _phoneHintInFlight = false;

  @override
  void initState() {
    super.initState();
    _phoneFieldController = VihiPhoneFieldController();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _requestPhoneNumberHint(automatic: true);
    });
  }

  @override
  void dispose() {
    _phoneFieldController.dispose();
    super.dispose();
  }

  void _sendOtp([VihiPhoneFieldValue? phoneValue]) {
    final value = phoneValue ?? _phoneFieldValue;
    if (value == null || !value.isValid) return;
    if (ref.read(phoneAuthProvider).isLoading) return;
    ref.read(phoneAuthProvider.notifier).sendOtp(value.e164);
  }

  bool get _isPhoneFieldEmpty =>
      (_phoneFieldValue?.nationalNumber.trim().isEmpty ?? true);

  Future<void> _requestPhoneNumberHint({required bool automatic}) async {
    if (!mounted || _phoneHintInFlight) {
      return;
    }
    if (ref.read(phoneNumberHintPlatformProvider) != TargetPlatform.android) {
      return;
    }
    if (automatic) {
      if (_autoPhoneHintAttempted) {
        return;
      }
      _autoPhoneHintAttempted = true;
      if (!_isPhoneFieldEmpty) {
        return;
      }
    }

    setState(() {
      _phoneHintInFlight = true;
    });

    final result = await ref
        .read(phoneNumberHintServiceProvider)
        .requestPhoneNumberHint();

    if (!mounted) {
      return;
    }

    if (result.hasSelectedPhoneNumber) {
      final applied = _phoneFieldController.setPhoneNumber(result.phoneNumber!);
      if (!applied) {
        debugPrint('Phone number hint selected value could not be parsed');
      }
    } else if (result.status == PhoneNumberHintStatus.error) {
      debugPrint(
        'Phone number hint failed: ${result.diagnosticCode ?? 'unknown'}',
      );
    }

    setState(() {
      _phoneHintInFlight = false;
    });
  }

  void _onPhoneFieldChanged(VihiPhoneFieldValue value) {
    setState(() {
      _phoneFieldValue = value;
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final phoneAuthState = ref.watch(phoneAuthProvider);
    final initialCountryCode = ref.watch(authInitialCountryCodeProvider);
    ref.listen<PhoneAuthState>(phoneAuthProvider, (previous, next) {
      // Only push to OTP when we're on the phone screen and otpSent just became true (after sendOtp success).
      // When user is on OTP screen (resend), the top route is /otp, so we don't push again.
      final config = ref
          .read(appRouterProvider)
          .routerDelegate
          .currentConfiguration;
      final topMatch = config.matches.isNotEmpty ? config.matches.last : null;
      final topPath = topMatch?.matchedLocation ?? '';
      final isOnPhoneScreen =
          topPath == AppRoutes.phone || topPath == '${AppRoutes.phone}/';
      if (isOnPhoneScreen &&
          (previous?.otpSent != true && next.otpSent == true) &&
          _phoneFieldValue?.isValid == true) {
        context.push(AppRoutes.otp, extra: _phoneFieldValue!.e164);
      }
      if (next.error != null) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(next.error!)));
      }
    });

    // Phone is reached as a dismissable login wall from guest CTAs: back out to
    // browsing, or Home if they arrived via a deep-link redirect with no back
    // stack. Backing out abandons the login, so drop any "resume after login"
    // target the wall stored — otherwise it would fire stale if the user later
    // logs in via a different entry (the resume gate is the sole consumer).
    void dismiss() {
      unawaited(ref.read(authStorageProvider).clearPendingResumeRoute());
      context.canPop() ? context.pop() : context.go(AppRoutes.home);
    }

    return PopScope(
      // Route hardware/system back through the same dismiss as the visual back
      // button — otherwise a single-page /phone stack (e.g. a guest cold
      // deep-link to a blocked route) would pop the root route and background
      // the app instead of returning Home.
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        dismiss();
      },
      child: AuthHeroScaffold(
        eyebrow: context.l10n.authEyebrowSecureSignIn,
        headline: context.l10n.phoneScreenTitle,
        wordmarkTagline: context.l10n.authWordmarkTagline,
        onBack: dismiss,
        primary: VihiPillButton(
          label: context.l10n.continueButton,
          size: VihiPillButtonSize.lg,
          full: true,
          loading: phoneAuthState.isLoading,
          onPressed: _phoneFieldValue?.isValid == true
              ? () => _sendOtp()
              : null,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            VihiPhoneField(
              key: ValueKey(initialCountryCode),
              controller: _phoneFieldController,
              initialCountryCode: initialCountryCode,
              showLengthHint: false,
              style: VihiPhoneFieldStyle.underline,
              onChanged: _onPhoneFieldChanged,
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(
              context.l10n.phoneScreenSubtitle,
              style: TextStyle(
                fontSize: 12,
                height: 1.5,
                color: colors.muted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
