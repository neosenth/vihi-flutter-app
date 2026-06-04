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
import '../../../../shared/widgets/vihi_button.dart';
import '../../../../shared/widgets/vihi_pressable.dart';
import '../../data/services/otp_sms_parser.dart';
import '../providers/auth_provider.dart';
import '../widgets/auth_step_scaffold.dart';

const _otpIllustrationAsset = 'assets/images/auth/otp_verification_female_mascot.png';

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

      await ref.read(phoneAuthProvider.notifier).verifyOtp(code);
    } finally {
      _otpSubmitInProgress = false;
    }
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
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final colorScheme = theme.colorScheme;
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

    return AuthStepScaffold(
      appBar: AppBar(
        backgroundColor: theme.scaffoldBackgroundColor,
        leading: IconButton(
          icon: const Icon(Iconsax.arrow_left_2_copy),
          onPressed: () => context.pop(),
        ),
      ),
      title: context.l10n.otpTitle,
      subtitle: context.l10n.otpSubtitle,
      illustrationAsset: _otpIllustrationAsset,
      illustrationHeightCompact: 167,
      illustrationHeightRegular: 334,
      bottomAction: VihiButton(
        text: context.l10n.continueButton,
        isLoading: phoneAuthState.isLoading,
        onPressed: _otpController.text.length == neosenthOtpLength
            ? () => unawaited(
                _submitOtp(
                  _otpController.text,
                  source: _OtpSubmitSource.button,
                ),
              )
            : null,
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          return SingleChildScrollView(
            physics: const ClampingScrollPhysics(),
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  LayoutBuilder(
                    builder: (context, constraints) {
                      const spacing = 8.0;
                      const cellCount = 6;
                      const minCellWidth = 36.0;
                      const maxCellWidth = 48.0;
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
                                borderRadius: BorderRadius.circular(
                                  AppSpacing.radiusMd,
                                ),
                                cellSize: Size(cellWidth, 56),
                                spacing: spacing,
                                fillColor: colorScheme.surface,
                                focusedFillColor: colorScheme.surface,
                                filledFillColor: colorScheme.surface,
                                borderColor: colorScheme.outline,
                                focusedBorderColor: colorScheme.primary,
                                filledBorderColor: phoneAuthState.error != null
                                    ? colorScheme.error
                                    : colorScheme.primary,
                                errorColor: colorScheme.error,
                                entryAnimation: MaterialPinAnimation.fade,
                                animationDuration: const Duration(
                                  milliseconds: 300,
                                ),
                                textStyle:
                                    (textTheme.headlineMedium ??
                                            const TextStyle())
                                        .copyWith(
                                          fontWeight: FontWeight.w700,
                                          color: phoneAuthState.error != null
                                              ? colorScheme.error
                                              : colorScheme.onSurface,
                                        ),
                                cursorColor: colorScheme.primary,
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
                                  ref
                                      .read(phoneAuthProvider.notifier)
                                      .clearError();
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
                      style: (textTheme.bodySmall ?? const TextStyle())
                          .copyWith(color: colorScheme.error),
                      textAlign: TextAlign.center,
                    ),
                  ],
                  const SizedBox(height: AppSpacing.md),
                  Wrap(
                    alignment: WrapAlignment.center,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        '${context.l10n.didNotReceiveCode} ',
                        style: textTheme.bodySmall,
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
                                ref.read(phoneAuthProvider).retryAfterSeconds ??
                                30;
                            _startResendTimer(initialSeconds: seconds);
                          },
                          borderRadius: BorderRadius.circular(8),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 4,
                            vertical: 2,
                          ),
                          child: Text(
                            context.l10n.resendCode,
                            style: (textTheme.bodySmall ?? const TextStyle())
                                .copyWith(
                                  color: colorScheme.primary,
                                  fontWeight: FontWeight.w600,
                                ),
                          ),
                        )
                      else
                        Text(
                          context.l10n.resendCodeIn(_resendSeconds),
                          style: (textTheme.bodySmall ?? const TextStyle())
                              .copyWith(color: colorScheme.outline),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
