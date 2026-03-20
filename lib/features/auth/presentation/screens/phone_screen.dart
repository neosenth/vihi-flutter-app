import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:intl_phone_field/phone_number.dart';
import '../../../../shared/widgets/vihi_phone_field.dart';

import '../../../../app.dart';
import '../../../../core/cache/app_media_cache.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/router/app_router.dart';
import '../../../../shared/widgets/vihi_button.dart';
import '../providers/auth_provider.dart';

const _phoneIllustrationAsset = 'assets/images/auth/phone_illustration.png';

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
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final colorScheme = theme.colorScheme;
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
        final completeNumber = _phoneNumber!.completeNumber;
        final formattedNumber = completeNumber.startsWith('+')
            ? completeNumber
            : '+$completeNumber';
        context.push(AppRoutes.otp, extra: formattedNumber);
      }
      if (next.error != null) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(next.error!)));
      }
    });

    ref.listen<GoogleAuthState>(googleAuthProvider, (previous, next) {
      if (next.error != null) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(next.error!)));
      }
    });

    final isKeyboardVisible = MediaQuery.of(context).viewInsets.bottom > 0;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      resizeToAvoidBottomInset: true,
      appBar: AppBar(
        backgroundColor: theme.scaffoldBackgroundColor,
        leading: IconButton(
          icon: const Icon(Iconsax.arrow_left_2_copy),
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
                    : SizedBox(
                        height: 200,
                        child: Image.asset(
                          _phoneIllustrationAsset,
                          fit: BoxFit.contain,
                        ),
                      ),
              ),
              const SizedBox(height: AppSpacing.md),
              // Title
              Text(
                context.l10n.phoneScreenTitle,
                style: textTheme.displayLarge,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                context.l10n.phoneScreenSubtitle,
                style: textTheme.bodySmall,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.xl),
              // Phone input
              VihiPhoneField(
                onChanged: (phone) {
                  _phoneNumber = phone;
                  setState(() {
                    _isValid =
                        phone.number.length >= 7; // Simple validation for now
                  });
                },
              ),
              const SizedBox(height: AppSpacing.lg),
              // Continue button
              VihiButton(
                text: context.l10n.continueButton,
                isLoading: phoneAuthState.isLoading,
                onPressed: _isValid && _phoneNumber != null
                    ? () {
                        final completeNumber = _phoneNumber!.completeNumber;
                        final formattedNumber = completeNumber.startsWith('+')
                            ? completeNumber
                            : '+$completeNumber';
                        ref
                            .read(phoneAuthProvider.notifier)
                            .sendOtp(formattedNumber);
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
                    child: Text(context.l10n.or, style: textTheme.bodyMedium),
                  ),
                  const Expanded(child: Divider()),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
              // Google Sign In
              VihiSocialButton(
                text: context.l10n.signWithGoogle,
                icon: CachedNetworkImage(
                  imageUrl: 'https://www.google.com/favicon.ico',
                  cacheKey: mediaCacheKey('https://www.google.com/favicon.ico'),
                  cacheManager: AppMediaCacheManager.instance,
                  width: 24,
                  height: 24,
                  errorWidget: (_, _, _) => Icon(
                    Iconsax.mobile_copy,
                    size: 24,
                    color: colorScheme.onSurface,
                  ),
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
