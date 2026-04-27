import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

enum PhoneNumberHintStatus {
  selected,
  cancelled,
  unavailable,
  unsupported,
  error,
}

@immutable
class PhoneNumberHintResult {
  const PhoneNumberHintResult({
    required this.status,
    this.phoneNumber,
    this.diagnosticCode,
  });

  final PhoneNumberHintStatus status;
  final String? phoneNumber;
  final String? diagnosticCode;

  bool get hasSelectedPhoneNumber =>
      status == PhoneNumberHintStatus.selected &&
      (phoneNumber?.trim().isNotEmpty ?? false);

  factory PhoneNumberHintResult.fromMap(Map<dynamic, dynamic>? map) {
    final statusValue = (map?['status'] as String? ?? '').trim();
    final status = switch (statusValue) {
      'selected' => PhoneNumberHintStatus.selected,
      'cancelled' => PhoneNumberHintStatus.cancelled,
      'unavailable' => PhoneNumberHintStatus.unavailable,
      'unsupported' => PhoneNumberHintStatus.unsupported,
      'error' => PhoneNumberHintStatus.error,
      _ => PhoneNumberHintStatus.error,
    };

    return PhoneNumberHintResult(
      status: status,
      phoneNumber: (map?['phoneNumber'] as String?)?.trim(),
      diagnosticCode: (map?['diagnosticCode'] as String?)?.trim(),
    );
  }
}

abstract interface class PhoneNumberHintService {
  Future<PhoneNumberHintResult> requestPhoneNumberHint();
}

class MethodChannelPhoneNumberHintService implements PhoneNumberHintService {
  const MethodChannelPhoneNumberHintService();

  static const Duration _requestTimeout = Duration(seconds: 45);

  static const MethodChannel _channel = MethodChannel(
    'com.neosenth.vihi/phone_number_hint',
  );

  @override
  Future<PhoneNumberHintResult> requestPhoneNumberHint() async {
    try {
      final raw = await _channel
          .invokeMapMethod<dynamic, dynamic>('requestPhoneNumberHint')
          .timeout(_requestTimeout);
      return PhoneNumberHintResult.fromMap(raw);
    } on TimeoutException {
      return const PhoneNumberHintResult(
        status: PhoneNumberHintStatus.unavailable,
        diagnosticCode: 'timeout',
      );
    } on PlatformException catch (error) {
      return PhoneNumberHintResult(
        status: PhoneNumberHintStatus.error,
        diagnosticCode: error.code,
      );
    } catch (_) {
      return const PhoneNumberHintResult(
        status: PhoneNumberHintStatus.error,
        diagnosticCode: 'unknown',
      );
    }
  }
}

final phoneNumberHintServiceProvider = Provider<PhoneNumberHintService>((ref) {
  return const MethodChannelPhoneNumberHintService();
});

final phoneNumberHintPlatformProvider = Provider<TargetPlatform>((ref) {
  return defaultTargetPlatform;
});
