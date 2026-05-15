// Google Sign-In is temporarily disabled.
// import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import '../../../../shared/widgets/vihi_phone_field.dart';

import '../../../../app.dart';
// import '../../../../core/cache/app_media_cache.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/router/app_router.dart';
import '../../data/services/phone_number_hint_service.dart';
import '../../../../shared/widgets/vihi_button.dart';
import '../providers/auth_provider.dart';
import '../providers/auth_phone_country_provider.dart';
import '../widgets/auth_step_scaffold.dart';

const _phoneIllustrationAsset = 'assets/images/auth/phone_illustration.png';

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

  void _sendOtp() {
    if (_phoneFieldValue?.isValid != true) return;
    ref.read(phoneAuthProvider.notifier).sendOtp(_phoneFieldValue!.e164);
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

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    // final textTheme = theme.textTheme;
    // final colorScheme = theme.colorScheme;
    final isKeyboardVisible = MediaQuery.of(context).viewInsets.bottom > 0;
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

    ref.listen<GoogleAuthState>(googleAuthProvider, (previous, next) {
      if (next.error != null) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(next.error!)));
      }
    });

    return AuthStepScaffold(
      appBar: AppBar(
        backgroundColor: theme.scaffoldBackgroundColor,
        leading: IconButton(
          icon: const Icon(Iconsax.arrow_left_2_copy),
          onPressed: () => context.pop(),
        ),
      ),
      title: context.l10n.phoneScreenTitle,
      subtitle: context.l10n.phoneScreenSubtitle,
      resizeToAvoidBottomInset: false,
      illustrationAsset: isKeyboardVisible ? null : _phoneIllustrationAsset,
      illustrationHeightCompact: 130,
      illustrationHeightRegular: 260,
      child: SingleChildScrollView(
        physics: const ClampingScrollPhysics(),
        child: Padding(
          padding: EdgeInsets.only(
            bottom: isKeyboardVisible
                ? MediaQuery.of(context).viewInsets.bottom + AppSpacing.lg
                : 0,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              VihiPhoneField(
                key: ValueKey(initialCountryCode),
                controller: _phoneFieldController,
                initialCountryCode: initialCountryCode,
                showLengthHint: false,
                onChanged: (value) {
                  setState(() {
                    _phoneFieldValue = value;
                  });
                },
              ),
              const SizedBox(height: AppSpacing.lg),
              VihiButton(
                text: context.l10n.continueButton,
                isLoading: phoneAuthState.isLoading,
                onPressed: _phoneFieldValue?.isValid == true ? _sendOtp : null,
              ),
              // const SizedBox(height: AppSpacing.xl),
              // Row(
              //   children: [
              //     const Expanded(child: Divider()),
              //     Padding(
              //       padding: const EdgeInsets.symmetric(horizontal: 16),
              //       child: Text(context.l10n.or, style: textTheme.bodyMedium),
              //     ),
              //     const Expanded(child: Divider()),
              //   ],
              // ),
              // const SizedBox(height: AppSpacing.lg),
              // VihiSocialButton(
              //   text: context.l10n.signWithGoogle,
              //   icon: CachedNetworkImage(
              //     imageUrl: 'https://www.google.com/favicon.ico',
              //     cacheKey: mediaCacheKey('https://www.google.com/favicon.ico'),
              //     cacheManager: AppMediaCacheManager.instance,
              //     width: 24,
              //     height: 24,
              //     errorWidget: (_, _, _) => Icon(
              //       Iconsax.mobile_copy,
              //       size: 24,
              //       color: colorScheme.onSurface,
              //     ),
              //   ),
              //   isLoading: ref.watch(googleAuthProvider).isLoading,
              //   onPressed: () {
              //     ref.read(googleAuthProvider.notifier).signIn();
              //   },
              // ),
            ],
          ),
        ),
      ),
    );
  }
}
