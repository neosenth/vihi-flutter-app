import 'dart:io' show Platform;

import 'package:android_sms_retriever/android_sms_retriever.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:intl_phone_field/intl_phone_field.dart';
import 'package:intl_phone_field/phone_number.dart';

import '../../../../app.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/router/app_router.dart';
import '../../../../shared/widgets/vihi_button.dart';
import '../providers/auth_provider.dart';

void _startSmsOtpListenerIfAndroid(WidgetRef ref) {
  if (!Platform.isAndroid) return;
  final notifier = ref.read(smsOtpAutofillProvider.notifier);
  AndroidSmsRetriever.listenForOneTimeConsent().then((String? message) {
    final code =
        message != null ? otpCodeFromSmsRegex.firstMatch(message)?.group(0) : null;
    if (code != null && code.length == 6) {
      notifier.setOtp(code);
      AndroidSmsRetriever.stopOneTimeConsentListener();
    }
  }).catchError((_) {});
}

class PhoneScreen extends ConsumerStatefulWidget {
  const PhoneScreen({super.key});

  @override
  ConsumerState<PhoneScreen> createState() => _PhoneScreenState();
}

class _PhoneScreenState extends ConsumerState<PhoneScreen> {
  PhoneNumber? _phoneNumber;
  bool _isValid = false;

  @override
  Widget build(BuildContext context) {
    final phoneAuthState = ref.watch(phoneAuthProvider);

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
          _phoneNumber != null) {
        context.push(AppRoutes.otp, extra: _phoneNumber!.completeNumber);
      }
      if (next.error != null) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(next.error!)));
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
                            Iconsax.mobile_copy,
                            size: 48,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ),
              ),
              // Title
              Text(
                context.l10n.phoneScreenTitle,
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                  height: 1.2,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                context.l10n.phoneScreenSubtitle,
                style: const TextStyle(
                  fontSize: 14,
                  color: AppColors.textSecondary,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.xl),
              // Phone input
              IntlPhoneField(
                decoration: InputDecoration(
                  labelText: context.l10n.phoneNumber,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                    borderSide: const BorderSide(color: AppColors.border),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                    borderSide: const BorderSide(color: AppColors.border),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                    borderSide: const BorderSide(
                      color: AppColors.borderFocused,
                      width: 2,
                    ),
                  ),
                ),
                initialCountryCode: 'IN',
                onChanged: (phone) {
                  _phoneNumber = phone;
                  setState(() {
                    _isValid = phone.isValidNumber();
                  });
                },
                onCountryChanged: (country) {},
              ),
              const SizedBox(height: AppSpacing.lg),
              // Continue button
              VihiButton(
                text: context.l10n.continueButton,
                isLoading: phoneAuthState.isLoading,
                onPressed: _isValid && _phoneNumber != null
                    ? () {
                        _startSmsOtpListenerIfAndroid(ref);
                        ref
                            .read(phoneAuthProvider.notifier)
                            .sendOtp(_phoneNumber!.completeNumber);
                      }
                    : null,
              ),
              const SizedBox(height: AppSpacing.lg),
              // Or divider
              Row(
                children: [
                  const Expanded(child: Divider()),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Text(
                      context.l10n.or,
                      style: const TextStyle(color: AppColors.textSecondary),
                    ),
                  ),
                  const Expanded(child: Divider()),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
              // Google Sign In
              VihiSocialButton(
                text: context.l10n.signWithGoogle,
                icon: Image.network(
                  'https://www.google.com/favicon.ico',
                  width: 24,
                  height: 24,
                  errorBuilder: (context, error, stackTrace) =>
                      const Icon(Iconsax.mobile_copy, size: 24),
                ),
                isLoading: ref.watch(googleAuthProvider).isLoading,
                onPressed: () {
                  ref.read(googleAuthProvider.notifier).signIn();
                },
              ),
              const SizedBox(height: AppSpacing.xl),
            ],
          ),
        ),
      ),
    );
  }
}
