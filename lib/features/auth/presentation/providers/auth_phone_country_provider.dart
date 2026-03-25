import 'dart:ui';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl_phone_field/countries.dart';

const _fallbackAuthCountryCode = 'IN';

final authDeviceLocalesProvider = Provider<List<Locale>>((ref) {
  return PlatformDispatcher.instance.locales;
});

String resolveAuthInitialCountryCode(List<Locale> locales) {
  for (final locale in locales) {
    final candidate = locale.countryCode?.trim().toUpperCase();
    if (candidate == null || candidate.isEmpty) {
      continue;
    }
    final isSupported = countries.any((country) => country.code == candidate);
    if (isSupported) {
      return candidate;
    }
  }

  return _fallbackAuthCountryCode;
}

final authInitialCountryCodeProvider = Provider<String>((ref) {
  final locales = ref.watch(authDeviceLocalesProvider);
  return resolveAuthInitialCountryCode(locales);
});
