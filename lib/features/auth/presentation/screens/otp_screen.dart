import 'dart:async';
import 'dart:io' show Platform;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:otp_autofill/otp_autofill.dart';
import 'package:pin_code_fields/pin_code_fields.dart';

import '../../../../app.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/vihi_colors.dart';
import '../../../../shared/providers/auth_state_provider.dart';
import '../../../../shared/widgets/vihi/vihi_pill_button.dart';
import '../../../../shared/widgets/vihi_pressable.dart';
import '../../data/services/otp_sms_parser.dart';
import '../providers/auth_provider.dart';
import '../widgets/auth_hero_scaffold.dart';

class OtpScreen extends ConsumerStatefulWidget {
  final String phoneNumber;

  const OtpScreen({super.key, required this.phoneNumber});

  @override
  ConsumerState<OtpScreen> createState() => _OtpScreenState();
}

enum _OtpListenMode { retriever, userConsent }

enum _OtpSubmitSource { smsAutofill, fieldCompleted, button }

class _OtpScreenState extends ConsumerState<OtpScreen> {
  final _otpController = TextEditingController();
  late final PinInputController _pinInputController;
  final _formKey = GlobalKey<FormState>();
  Timer? _resendTimer;
  int _resendSeconds = 30;
  bool _canResend = false;
  bool _timerInitialized = false;
  bool _otpListenInProgress = false;
  _OtpListenMode? _otpListenMode;
  int _otpListenSession = 0;
  bool _otpSubmitInProgress = false;
  String? _lastSmsSubmittedOtp;
  String? _smsAutofillCodeBeingApplied;
  late final OTPInteractor _otpInteractor;

  @override
  void initState() {
    super.initState();
    _pinInputController = PinInputController(textController: _otpController);
    _otpInteractor = OTPInteractor();
    if (Platform.isAndroid) {
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => _startOtpAutoFetchListener(),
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

  Future<void> _stopOtpAutoFetchListener({required String reason}) async {
    if (!Platform.isAndroid) return;
    _otpListenInProgress = false;
    _otpListenMode = null;
    _otpListenSession++;
    try {
      await _otpInteractor.stopListenForCode();
    } catch (e) {
      debugPrint('OTP SMS: failed to stop listener for $reason $e');
    }
  }

  Future<void> _applyOtpCode(String code, {required bool autoSubmit}) async {
    if (!mounted || code.length != neosenthOtpLength) return;

    if (ref.read(phoneAuthProvider).error != null) {
      ref.read(phoneAuthProvider.notifier).clearError();
    }
    _smsAutofillCodeBeingApplied = autoSubmit ? code : null;
    _otpController.text = code;
    if (mounted) setState(() {});

    if (autoSubmit) {
      try {
        await _submitOtp(code, source: _OtpSubmitSource.smsAutofill);
      } finally {
        if (_smsAutofillCodeBeingApplied == code) {
          _smsAutofillCodeBeingApplied = null;
        }
      }
    }
  }

  bool _applyOtpFromSms(String source, String? message) {
    final code = extractNeosenthOtpCode(message);
    if (code == null) return false;

    debugPrint('OTP SMS: received code via $source');
    unawaited(_applyOtpCode(code, autoSubmit: true));
    return true;
  }

  Future<void> _submitOtp(
    String rawCode, {
    required _OtpSubmitSource source,
  }) async {
    final code = rawCode.trim();
    if (code.length != neosenthOtpLength) return;
    if (_otpSubmitInProgress || ref.read(phoneAuthProvider).isLoading) return;
    if (source == _OtpSubmitSource.smsAutofill &&
        _lastSmsSubmittedOtp == code) {
      return;
    }

    _otpSubmitInProgress = true;

    try {
      if (source == _OtpSubmitSource.smsAutofill) {
        _lastSmsSubmittedOtp = code;
        await _stopOtpAutoFetchListener(reason: 'SMS OTP applied');
      }
      if (!mounted) return;

      if (ref.read(phoneAuthProvider).error != null) {
        ref.read(phoneAuthProvider.notifier).clearError();
      }

      final ok = await ref.read(phoneAuthProvider.notifier).verifyOtp(code);
      if (ok && mounted) {
        _navigateAfterLogin();
      }
    } finally {
      _otpSubmitInProgress = false;
    }
  }

  /// Closes the auth flow after a successful OTP verification.
  ///
  /// The login wall reaches `/phone` + `/otp` via `context.push` (so backing out
  /// returns the guest to whatever they were browsing). On success
  /// `setAuthenticated` flips the auth status and the router's refresh-driven
  /// redirect recomputes — but go_router cannot pop those imperatively pushed
  /// pages from a refresh, so the OTP screen would just sit there. Resetting the
  /// stack with a single `go` clears them; the redirect then routes onward
  /// (onboarding for new accounts, the one-time location gate, etc.) and the
  /// shell's pending-resume gate restores any wall origin. We do NOT touch the
  /// resume route here: clearing/pushing it from a screen that is about to be
  /// disposed races the location gate and drops the target — that is the resume
  /// gate's job, which runs once the shell is settled.
  void _navigateAfterLogin() {
    if (!mounted) return;
    // A widget test may pump OtpScreen without a router — nothing to dismiss.
    final router = GoRouter.maybeOf(context);
    if (router == null) return;
    final status = ref.read(authStateProvider).value?.status;
    // Send new accounts straight to onboarding (avoids a Home flash); everyone
    // else to the shell, where the redirect applies the location gate / routes
    // any other status onward.
    router.go(
      status == AuthStatus.onboarding
          ? AppRoutes.onboardingName
          : AppRoutes.feed,
    );
  }

  Future<void> _startOtpUserConsentFallbackAfterStoppingRetriever(
    int expectedSession,
  ) async {
    try {
      await _otpInteractor.stopListenForCode();
    } catch (e) {
      debugPrint('OTP SMS: failed to stop Retriever before fallback $e');
    }
    if (!mounted || _otpListenSession != expectedSession) return;
    _startOtpUserConsentFallbackListener();
  }

  /// Starts Android OTP auto-fetch with SMS Retriever first, then falls back to
  /// the current SMS User Consent flow if Retriever cannot produce a code.
  void _startOtpAutoFetchListener() {
    if (!Platform.isAndroid || _otpListenInProgress) return;
    _otpListenInProgress = true;
    _otpListenMode = _OtpListenMode.retriever;
    final listenSession = ++_otpListenSession;
    debugPrint('OTP SMS: starting Retriever listener on OTP screen');
    _otpInteractor
        .startListenRetriever()
        .then((String? message) {
          if (!mounted ||
              _otpListenMode != _OtpListenMode.retriever ||
              _otpListenSession != listenSession) {
            return;
          }
          _otpListenInProgress = false;
          _otpListenMode = null;
          final didApplyCode = _applyOtpFromSms('Retriever', message);
          if (!didApplyCode) {
            unawaited(
              _startOtpUserConsentFallbackAfterStoppingRetriever(listenSession),
            );
          }
        })
        .catchError((Object e) {
          debugPrint('OTP SMS: Retriever error (timeout or cancelled) $e');
          if (!mounted ||
              _otpListenMode != _OtpListenMode.retriever ||
              _otpListenSession != listenSession) {
            return;
          }
          _otpListenInProgress = false;
          _otpListenMode = null;
          unawaited(
            _startOtpUserConsentFallbackAfterStoppingRetriever(listenSession),
          );
        });
  }

  /// Fallback listener via Android SMS User Consent API (otp_autofill).
  /// Shows "Allow app to read this message?" when SMS arrives.
  void _startOtpUserConsentFallbackListener() {
    if (!Platform.isAndroid || _otpListenInProgress) return;
    _otpListenInProgress = true;
    _otpListenMode = _OtpListenMode.userConsent;
    final listenSession = ++_otpListenSession;
    debugPrint('OTP SMS: starting User Consent fallback listener');
    _otpInteractor
        .startListenUserConsent()
        .then((String? message) {
          if (!mounted ||
              _otpListenMode != _OtpListenMode.userConsent ||
              _otpListenSession != listenSession) {
            return;
          }
          _otpListenInProgress = false;
          _otpListenMode = null;
          _applyOtpFromSms('User Consent', message);
        })
        .catchError((Object e) {
          debugPrint('OTP SMS: User Consent error (timeout or cancelled) $e');
          if (mounted &&
              _otpListenMode == _OtpListenMode.userConsent &&
              _otpListenSession == listenSession) {
            _otpListenInProgress = false;
            _otpListenMode = null;
            setState(() {});
          }
        });
  }

  @override
  void dispose() {
    if (Platform.isAndroid) {
      unawaited(_stopOtpAutoFetchListener(reason: 'dispose'));
    }
    _otpController.dispose();
    _pinInputController.dispose();
    _resendTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final scheme = context.appFontScheme;
    final phoneAuthState = ref.watch(phoneAuthProvider);
    if (phoneAuthState.error != null) {
      _pinInputController.triggerError();
    } else {
      _pinInputController.clearError();
    }

    ref.listen<String?>(smsOtpAutofillProvider, (previous, next) {
      if (next == null || next.length != neosenthOtpLength || !mounted) return;
      ref.read(smsOtpAutofillProvider.notifier).setOtp(null);
      unawaited(_applyOtpCode(next, autoSubmit: true));
    });

    // Start resend timer once with retry_after_seconds from send OTP response (or 30 default)
    if (!_timerInitialized) {
      _timerInitialized = true;
      final seconds = phoneAuthState.retryAfterSeconds ?? 30;
      _resendSeconds = seconds;
      _startResendTimer(initialSeconds: seconds);
    }

    String prettyPhone(String e164) {
      final digits = e164.replaceAll(RegExp(r'\D'), '');
      if (e164.startsWith('+91') && digits.length == 12) {
        final n = digits.substring(2);
        return '+91 ${n.substring(0, 5)} ${n.substring(5)}';
      }
      return e164;
    }

    return AuthHeroScaffold(
      headline: context.l10n.otpTitle,
      wordmarkTagline: context.l10n.authWordmarkTagline,
      leadingControl: VihiPressable(
        onTap: () => context.pop(),
        semanticLabel: context.l10n.otpChangeNumber,
        borderRadius: BorderRadius.circular(8),
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 12),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Iconsax.arrow_left_2_copy, size: 15, color: colors.muted),
            const SizedBox(width: 5),
            Text(
              context.l10n.otpChangeNumber,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: colors.muted,
              ),
            ),
          ],
        ),
      ),
      primary: VihiPillButton(
        label: context.l10n.continueButton,
        size: VihiPillButtonSize.lg,
        full: true,
        loading: phoneAuthState.isLoading,
        onPressed: _otpController.text.length == neosenthOtpLength
            ? () => unawaited(
                _submitOtp(
                  _otpController.text,
                  source: _OtpSubmitSource.button,
                ),
              )
            : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            context.l10n.otpSentTo(prettyPhone(widget.phoneNumber)),
            style: TextStyle(fontSize: 13.5, height: 1.4, color: colors.muted),
          ),
          const SizedBox(height: AppSpacing.xl),
          LayoutBuilder(
            builder: (context, constraints) {
              const spacing = 8.0;
              const cellCount = 6;
              const minCellWidth = 38.0;
              const maxCellWidth = 50.0;
              final availableWidth = constraints.maxWidth;
              final totalSpacing = (cellCount - 1) * spacing;
              final cellWidth =
                  ((availableWidth - totalSpacing) / cellCount).clamp(
                    minCellWidth,
                    maxCellWidth,
                  );
              final fieldWidth = (cellWidth * cellCount) + totalSpacing;
              return Form(
                key: _formKey,
                child: Center(
                  child: SizedBox(
                    width: fieldWidth,
                    child: MaterialPinField(
                      length: 6,
                      pinController: _pinInputController,
                      obscureText: false,
                      autofillHints: const [AutofillHints.oneTimeCode],
                      theme: MaterialPinTheme(
                        shape: MaterialPinShape.outlined,
                        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
                        cellSize: Size(cellWidth, 60),
                        spacing: spacing,
                        fillColor: colors.surface2,
                        focusedFillColor: colors.surface2,
                        filledFillColor: colors.surface2,
                        borderColor: colors.line,
                        focusedBorderColor: colors.gold,
                        filledBorderColor: phoneAuthState.error != null
                            ? colors.error
                            : colors.line,
                        errorColor: colors.error,
                        entryAnimation: MaterialPinAnimation.fade,
                        animationDuration: const Duration(milliseconds: 300),
                        textStyle: TextStyle(
                          fontFamily: scheme.bodyFontFamily,
                          fontFamilyFallback: scheme.fontFamilyFallback,
                          fontSize: 26,
                          fontWeight: FontWeight.w700,
                          color: phoneAuthState.error != null
                              ? colors.error
                              : colors.text,
                        ),
                        cursorColor: colors.gold,
                      ),
                      keyboardType: TextInputType.number,
                      onCompleted: (code) {
                        if (_smsAutofillCodeBeingApplied == code) {
                          return;
                        }
                        unawaited(
                          _submitOtp(
                            code,
                            source: _OtpSubmitSource.fieldCompleted,
                          ),
                        );
                      },
                      onChanged: (value) {
                        if (phoneAuthState.error != null) {
                          ref.read(phoneAuthProvider.notifier).clearError();
                        }
                      },
                    ),
                  ),
                ),
              );
            },
          ),
          if (phoneAuthState.error != null) ...[
            const SizedBox(height: AppSpacing.sm),
            Text(
              phoneAuthState.error!,
              style: TextStyle(fontSize: 12.5, color: colors.error),
              textAlign: TextAlign.center,
            ),
          ],
          const SizedBox(height: AppSpacing.lg),
          Wrap(
            alignment: WrapAlignment.start,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                '${context.l10n.didNotReceiveCode} ',
                style: TextStyle(fontSize: 13, color: colors.muted),
              ),
              if (_canResend)
                VihiPressable(
                  onTap: () async {
                    _lastSmsSubmittedOtp = null;
                    if (Platform.isAndroid) {
                      await _stopOtpAutoFetchListener(reason: 'resend');
                      if (!mounted) return;
                      _startOtpAutoFetchListener();
                    }
                    await ref
                        .read(phoneAuthProvider.notifier)
                        .sendOtp(widget.phoneNumber);
                    if (!mounted) return;
                    final seconds =
                        ref.read(phoneAuthProvider).retryAfterSeconds ?? 30;
                    _startResendTimer(initialSeconds: seconds);
                  },
                  semanticLabel: context.l10n.resendCode,
                  borderRadius: BorderRadius.circular(8),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 11,
                  ),
                  child: Text(
                    context.l10n.resendCode,
                    style: TextStyle(
                      fontSize: 13,
                      color: colors.gold,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                )
              else
                Text(
                  context.l10n.resendCodeIn(_resendSeconds),
                  style: TextStyle(fontSize: 13, color: colors.muted),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
