import 'dart:async';
import 'dart:io' show Platform;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:otp_autofill/otp_autofill.dart';
import 'package:pin_code_fields/pin_code_fields.dart';

import '../../../../app.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/router/app_router.dart';
import '../../../../shared/providers/auth_state_provider.dart';
import '../../../../shared/widgets/vihi_button.dart';
import '../providers/auth_provider.dart';

class OtpScreen extends ConsumerStatefulWidget {
  final String phoneNumber;

  const OtpScreen({super.key, required this.phoneNumber});

  @override
  ConsumerState<OtpScreen> createState() => _OtpScreenState();
}

/// Regex to extract 6-digit OTP from SMS body (e.g. "Your code is 149800...").
final _otpCodeRegex = RegExp(r'\d{6}');

class _OtpScreenState extends ConsumerState<OtpScreen> {
  final _otpController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  Timer? _resendTimer;
  int _resendSeconds = 30;
  bool _canResend = false;
  bool _timerInitialized = false;
  bool _otpListenInProgress = false;
  late final OTPInteractor _otpInteractor;

  @override
  void initState() {
    super.initState();
    _otpInteractor = OTPInteractor();
    if (Platform.isAndroid) {
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => _startOtpUserConsentListener(),
      );
    }
  }

  void _startResendTimer({int? initialSeconds}) {
    _canResend = false;
    _resendSeconds = initialSeconds ?? 30;
    _resendTimer?.cancel();
    _resendTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      setState(() {
        if (_resendSeconds > 0) {
          _resendSeconds--;
        } else {
          _canResend = true;
          timer.cancel();
        }
      });
    });
  }

  /// Starts listening for OTP via Android SMS User Consent API (otp_autofill).
  /// Shows "Allow app to read this message?" when SMS arrives. Called when OTP screen is shown and on Resend.
  void _startOtpUserConsentListener() {
    if (!Platform.isAndroid || _otpListenInProgress) return;
    _otpListenInProgress = true;
    debugPrint('OTP SMS: starting User Consent listener on OTP screen');
    _otpInteractor
        .startListenUserConsent()
        .then((String? message) {
          if (!mounted) return;
          _otpListenInProgress = false;
          final match = message != null
              ? _otpCodeRegex.firstMatch(message)
              : null;
          final code = match?.group(0);
          if (code != null && code.length == 6) {
            debugPrint('OTP SMS: received code via User Consent');
            ref.read(smsOtpAutofillProvider.notifier).setOtp(code);
            _otpController.text = code;
            setState(() {});
          }
        })
        .catchError((Object e) {
          debugPrint('OTP SMS: User Consent error (timeout or cancelled) $e');
          if (mounted) setState(() => _otpListenInProgress = false);
        });
  }

  @override
  void dispose() {
    if (Platform.isAndroid) {
      _otpInteractor.stopListenForCode();
    }
    _otpController.dispose();
    _resendTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final phoneAuthState = ref.watch(phoneAuthProvider);

    ref.listen<String?>(smsOtpAutofillProvider, (previous, next) {
      if (next == null || next.length != 6 || !mounted) return;
      ref.read(smsOtpAutofillProvider.notifier).setOtp(null);
      _otpController.text = next;
      setState(() {});
    });

    // Start resend timer once with retry_after_seconds from send OTP response (or 30 default)
    if (!_timerInitialized) {
      _timerInitialized = true;
      final seconds = phoneAuthState.retryAfterSeconds ?? 30;
      _resendSeconds = seconds;
      _startResendTimer(initialSeconds: seconds);
    }

    ref.listen<AsyncValue<AuthState>>(authStateProvider, (previous, next) {
      if (!mounted) return;
      final s = next.value;
      if (s == null) return;
      if (s.status == AuthStatus.authenticated) {
        context.go(AppRoutes.feed);
      } else if (s.status == AuthStatus.onboarding) {
        context.go(AppRoutes.onboardingName);
      }
    });

    final isKeyboardVisible = MediaQuery.of(context).viewInsets.bottom > 0;

    return Scaffold(
      backgroundColor: AppColors.background,
      resizeToAvoidBottomInset: true,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        leading: IconButton(
          icon: const Icon(Iconsax.arrow_left_copy),
          onPressed: () => context.pop(),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.pagePaddingHorizontal),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Illustration placeholder - hidden when keyboard is visible
              AnimatedSize(
                duration: const Duration(milliseconds: 200),
                child: isKeyboardVisible
                    ? const SizedBox.shrink()
                    : Container(
                        height: 120,
                        margin: const EdgeInsets.only(bottom: AppSpacing.xl),
                        decoration: BoxDecoration(
                          color: AppColors.backgroundSecondary,
                          borderRadius: BorderRadius.circular(
                            AppSpacing.radiusLg,
                          ),
                        ),
                        child: const Center(
                          child: Icon(
                            Iconsax.sms_copy,
                            size: 48,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ),
              ),
              // Title
              Text(
                context.l10n.otpTitle,
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                context.l10n.otpSubtitle,
                style: const TextStyle(
                  fontSize: 14,
                  color: AppColors.textSecondary,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.xl),
              // OTP Input
              Form(
                key: _formKey,
                child: PinCodeTextField(
                  appContext: context,
                  length: 6,
                  controller: _otpController,
                  obscureText: false,
                  animationType: AnimationType.fade,
                  pinTheme: PinTheme(
                    shape: PinCodeFieldShape.box,
                    borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                    fieldHeight: 56,
                    fieldWidth: 48,
                    activeFillColor: AppColors.background,
                    inactiveFillColor: AppColors.background,
                    selectedFillColor: AppColors.background,
                    activeColor: phoneAuthState.error != null
                        ? AppColors.error
                        : AppColors.borderFocused,
                    inactiveColor: AppColors.border,
                    selectedColor: AppColors.borderFocused,
                    errorBorderColor: AppColors.error,
                  ),
                  textStyle: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: phoneAuthState.error != null
                        ? AppColors.error
                        : AppColors.primary,
                  ),
                  cursorColor: AppColors.primary,
                  animationDuration: const Duration(milliseconds: 300),
                  enableActiveFill: true,
                  keyboardType: TextInputType.number,
                  onCompleted: (code) {
                    ref.read(phoneAuthProvider.notifier).verifyOtp(code);
                  },
                  onChanged: (value) {
                    if (phoneAuthState.error != null) {
                      ref.read(phoneAuthProvider.notifier).clearError();
                    }
                  },
                ),
              ),
              // Error message
              if (phoneAuthState.error != null) ...[
                const SizedBox(height: AppSpacing.sm),
                Text(
                  phoneAuthState.error!,
                  style: const TextStyle(color: AppColors.error, fontSize: 14),
                  textAlign: TextAlign.center,
                ),
              ],
              const SizedBox(height: AppSpacing.md),
              // Resend
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    '${context.l10n.didNotReceiveCode} ',
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 14,
                    ),
                  ),
                  if (_canResend)
                    GestureDetector(
                      onTap: () async {
                        if (Platform.isAndroid) {
                          _otpInteractor.stopListenForCode();
                          _otpListenInProgress = false;
                          _startOtpUserConsentListener();
                        }
                        await ref
                            .read(phoneAuthProvider.notifier)
                            .sendOtp(widget.phoneNumber);
                        if (!mounted) return;
                        final seconds =
                            ref.read(phoneAuthProvider).retryAfterSeconds ?? 30;
                        _startResendTimer(initialSeconds: seconds);
                      },
                      child: Text(
                        context.l10n.resendCode,
                        style: const TextStyle(
                          color: AppColors.primary,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    )
                  else
                    Text(
                      context.l10n.resendCodeIn(_resendSeconds),
                      style: const TextStyle(
                        color: AppColors.textTertiary,
                        fontSize: 14,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.xl),
              // Continue button
              VihiButton(
                text: context.l10n.continueButton,
                isLoading: phoneAuthState.isLoading,
                onPressed: _otpController.text.length == 6
                    ? () {
                        ref
                            .read(phoneAuthProvider.notifier)
                            .verifyOtp(_otpController.text);
                      }
                    : null,
              ),
              const SizedBox(height: AppSpacing.xl),
            ],
          ),
        ),
      ),
    );
  }
}
