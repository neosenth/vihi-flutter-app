import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vihi_api/verification/v1/verification.pb.dart'
    as verificationv1;

import '../../../../shared/providers/auth_state_provider.dart';
import '../../data/repositories/verification_repository.dart';

class IdentityVerificationState {
  const IdentityVerificationState({
    this.summary,
    this.isLoading = false,
    this.error,
  });

  final verificationv1.UserVerificationSummary? summary;
  final bool isLoading;
  final String? error;

  bool get selfieVerified =>
      summary?.selfieStatus ==
      verificationv1.VerificationStatus.VERIFICATION_STATUS_VERIFIED;

  bool get governmentIdVerified =>
      summary?.governmentIdStatus ==
      verificationv1.VerificationStatus.VERIFICATION_STATUS_VERIFIED;

  /// A verification is still being processed server-side (async) when PENDING /
  /// PROCESSING / MANUAL_REVIEW — the UI should show "verifying…" and poll.
  static bool _isProcessing(verificationv1.VerificationStatus? s) =>
      s == verificationv1.VerificationStatus.VERIFICATION_STATUS_PENDING ||
      s == verificationv1.VerificationStatus.VERIFICATION_STATUS_PROCESSING ||
      s == verificationv1.VerificationStatus.VERIFICATION_STATUS_MANUAL_REVIEW;

  /// A verification reached a terminal failure the user can retry from.
  static bool _isFailed(verificationv1.VerificationStatus? s) =>
      s == verificationv1.VerificationStatus.VERIFICATION_STATUS_FAILED ||
      s == verificationv1.VerificationStatus.VERIFICATION_STATUS_EXPIRED ||
      s == verificationv1.VerificationStatus.VERIFICATION_STATUS_REVOKED;

  bool get selfieProcessing => _isProcessing(summary?.selfieStatus);
  bool get selfieFailed => _isFailed(summary?.selfieStatus);
  bool get governmentIdProcessing => _isProcessing(summary?.governmentIdStatus);
  bool get governmentIdFailed => _isFailed(summary?.governmentIdStatus);

  /// True while any check is mid-processing — drives the hub's polling.
  bool get anyProcessing => selfieProcessing || governmentIdProcessing;

  IdentityVerificationState copyWith({
    verificationv1.UserVerificationSummary? summary,
    bool? isLoading,
    String? error,
    bool clearError = false,
  }) {
    return IdentityVerificationState(
      summary: summary ?? this.summary,
      isLoading: isLoading ?? this.isLoading,
      error: clearError ? null : (error ?? this.error),
    );
  }
}

class IdentityVerificationNotifier extends Notifier<IdentityVerificationState> {
  String _currentUserId = '';
  int _generation = 0;

  VerificationRepository get _repo => ref.read(verificationRepositoryProvider);

  @override
  IdentityVerificationState build() {
    ref.listen<AsyncValue<AuthState>>(authStateProvider, (previous, next) {
      final userId =
          next
              .whenOrNull(
                data: (authState) =>
                    authState.status == AuthStatus.authenticated
                    ? authState.user?.id
                    : null,
              )
              ?.trim() ??
          '';
      if (userId.isEmpty) {
        reset();
        return;
      }
      if (userId != _currentUserId) {
        _startSession(userId);
      }
    });

    final initialUserId =
        ref
            .read(authStateProvider)
            .whenOrNull(
              data: (authState) => authState.status == AuthStatus.authenticated
                  ? authState.user?.id
                  : null,
            )
            ?.trim() ??
        '';

    if (initialUserId.isNotEmpty) {
      _currentUserId = initialUserId;
      _generation++;
      final generation = _generation;
      Future<void>.microtask(() => _load(generation));
      return const IdentityVerificationState(isLoading: true);
    }

    return const IdentityVerificationState();
  }

  void reset() {
    _currentUserId = '';
    _generation++;
    state = const IdentityVerificationState();
  }

  void _startSession(String userId) {
    _currentUserId = userId.trim();
    _generation++;
    state = state.copyWith(isLoading: true, clearError: true);
    final generation = _generation;
    Future<void>.microtask(() => _load(generation));
  }

  Future<void> refresh() async {
    if (_currentUserId.isEmpty) return;
    _generation++;
    final generation = _generation;
    state = state.copyWith(isLoading: true, clearError: true);
    await _load(generation);
  }

  Future<void> _load(int generation) async {
    final result = await _repo.getMyVerificationSummary();
    if (generation != _generation) return;
    if (!result.isSuccess || result.data == null) {
      state = state.copyWith(
        isLoading: false,
        error: result.error ?? 'Could not load verification status',
      );
      return;
    }
    state = IdentityVerificationState(summary: result.data);
  }
}

final identityVerificationProvider =
    NotifierProvider<IdentityVerificationNotifier, IdentityVerificationState>(
      IdentityVerificationNotifier.new,
    );
