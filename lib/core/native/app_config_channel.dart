import 'dart:async';

import 'package:flutter/services.dart';

class AppConfigChannel {
  static const MethodChannel _channel = MethodChannel(
    'com.neosenth.vihi/app_config',
  );

  static Future<bool> isMapsApiKeyConfigured() async {
    try {
      final ok = await _channel.invokeMethod<bool>('isMapsApiKeyConfigured');
      return ok ?? false;
    } catch (_) {
      return false;
    }
  }

  static Future<String> getMapsApiKey() async {
    try {
      final value = await _channel.invokeMethod<String>('getMapsApiKey');
      return value?.trim() ?? '';
    } catch (_) {
      return '';
    }
  }
}
