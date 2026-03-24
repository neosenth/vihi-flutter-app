import 'package:flutter/material.dart';

class AppUpdateService {
  AppUpdateService._();

  static BuildContext? Function()? rootContextGetter;

  static BuildContext? resolveContext([BuildContext? fallback]) {
    final context =
        (rootContextGetter != null ? rootContextGetter!() : null) ?? fallback;
    if (context == null || !context.mounted) return null;
    return context;
  }
}
