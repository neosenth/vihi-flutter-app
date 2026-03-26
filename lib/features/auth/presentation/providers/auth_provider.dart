import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../../data/repositories/auth_repository.dart';
import '../../../../shared/providers/auth_state_provider.dart';

/// Phone auth state
class PhoneAuthState {
  final bool isLoading;
  final bool otpSent;
  final String? phoneNumber;
  final String? error;
  final int? retryAfterSeconds;

  const PhoneAuthState({
    this.isLoading = false,
    this.otpSent = false,
    this.phoneNumber,
    this.error,
    this.retryAfterSeconds,
  });

  PhoneAuthState copyWith({
    bool? isLoading,
    bool? otpSent,
    String? phoneNumber,
    String? error,
    int? retryAfterSeconds,
  }) {
    return PhoneAuthState(
      isLoading: isLoading ?? this.isLoading,
      otpSent: otpSent ?? this.otpSent,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      error: error,
      retryAfterSeconds: retryAfterSeconds ?? this.retryAfterSeconds,
    );
  }
}

/// Phone auth notifier (Riverpod 3 Notifier; provider is autoDispose)
class PhoneAuthNotifier extends Notifier<PhoneAuthState> {
  @override
  PhoneAuthState build() => const PhoneAuthState();

  Future<bool> sendOtp(String phoneNumber) async {
    state = state.copyWith(
      isLoading: true,
      error: null,
      phoneNumber: phoneNumber,
      otpSent: false,
    );

    final repository = ref.read(authRepositoryProvider);
    final result = await repository.sendPhoneLoginOTP(phoneNumber);

    if (result.isSuccess) {
      state = state.copyWith(
        isLoading: false,
        otpSent: true,
        retryAfterSeconds: result.data?.retryAfterSeconds.toInt(),
      );
      return true;
    } else {
      state = state.copyWith(isLoading: false, error: result.error);
      return false;
    }
  }

  Future<bool> verifyOtp(String code) async {
    if (state.phoneNumber == null) {
      state = state.copyWith(error: 'Phone number not set');
      return false;
    }

    state = state.copyWith(isLoading: true, error: null);

    final repository = ref.read(authRepositoryProvider);
    final authStateNotifier = ref.read(authStateProvider.notifier);

    final result = await repository.verifyPhoneLoginOTP(
      phoneNumber: state.phoneNumber!,
      code: code,
    );

    if (result.isSuccess && result.data != null) {
      state = state.copyWith(isLoading: false);
      await authStateNotifier.setAuthenticated(
        user: result.data!.user,
        isNewUser: result.data!.isNewUser,
      );
      return true;
    } else {
      state = state.copyWith(
        isLoading: false,
        error: result.error ?? 'Wrong Code, please try again',
      );
      return false;
    }
  }

  void clearError() {
    state = state.copyWith(error: null);
  }

  void reset() {
    state = const PhoneAuthState();
  }
}

/// Provider for phone auth
final phoneAuthProvider =
    NotifierProvider.autoDispose<PhoneAuthNotifier, PhoneAuthState>(
      PhoneAuthNotifier.new,
    );

/// Holds OTP received from SMS (User Consent) so the OTP screen can fill the field.
/// Set when SMS is received and user taps Allow; cleared when OTP screen consumes it.
final smsOtpAutofillProvider =
    NotifierProvider<SmsOtpAutofillNotifier, String?>(
      SmsOtpAutofillNotifier.new,
    );

class SmsOtpAutofillNotifier extends Notifier<String?> {
  @override
  String? build() => null;

  void setOtp(String? value) {
    state = value;
  }
}

/// Google Sign-In provider (google_sign_in 7.x uses singleton; call GoogleSignIn.instance.initialize(serverClientId: ...) at app startup)
final googleSignInProvider = Provider<GoogleSignIn>((ref) {
  return GoogleSignIn.instance;
});

/// Google auth state
class GoogleAuthState {
  final bool isLoading;
  final String? error;

  const GoogleAuthState({this.isLoading = false, this.error});

  GoogleAuthState copyWith({bool? isLoading, String? error}) {
    return GoogleAuthState(
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

/// Google auth notifier (Riverpod 3 Notifier)
class GoogleAuthNotifier extends Notifier<GoogleAuthState> {
  @override
  GoogleAuthState build() => const GoogleAuthState();

  Future<bool> signIn() async {
    state = state.copyWith(isLoading: true, error: null);

    final googleSignIn = ref.read(googleSignInProvider);
    final repository = ref.read(authRepositoryProvider);
    final authStateNotifier = ref.read(authStateProvider.notifier);

    try {
      // Native account picker (existing Google accounts on device); no web redirect on Android/iOS
      final account = await googleSignIn.authenticate(
        scopeHint: ['email', 'profile'],
      );
      final auth = account.authentication;
      final idToken = auth.idToken;

      if (idToken == null) {
        state = state.copyWith(
          isLoading: false,
          error: 'Failed to get ID token',
        );
        return false;
      }

      final result = await repository.googleAuth(idToken);

      if (result.isSuccess && result.data != null) {
        state = state.copyWith(isLoading: false);
        await authStateNotifier.setAuthenticated(
          user: result.data!.user,
          isNewUser: result.data!.isNewUser,
        );
        return true;
      } else {
        state = state.copyWith(isLoading: false, error: result.error);
        return false;
      }
    } on GoogleSignInException catch (e) {
      // User cancelled or Credential Manager failed (e.g. "Account reauth failed")
      if (e.code == GoogleSignInExceptionCode.canceled) {
        // Don't show error for user cancellation; avoid raw "Account reauth failed" for config issues
        state = state.copyWith(isLoading: false, error: null);
        return false;
      }
      state = state.copyWith(isLoading: false, error: e.toString());
      return false;
    } on Exception catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
      return false;
    }
  }

  void clearError() {
    state = state.copyWith(error: null);
  }

  void reset() {
    state = const GoogleAuthState();
  }
}

/// Provider for Google auth
final googleAuthProvider =
    NotifierProvider<GoogleAuthNotifier, GoogleAuthState>(
      GoogleAuthNotifier.new,
    );
