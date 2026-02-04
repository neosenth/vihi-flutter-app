import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'l10n/app_localizations.dart';

import 'core/l10n/locale_provider.dart';
import 'core/network/api_client.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'shared/providers/auth_state_provider.dart';

class VihiApp extends ConsumerStatefulWidget {
  const VihiApp({super.key});

  @override
  ConsumerState<VihiApp> createState() => _VihiAppState();
}

class _VihiAppState extends ConsumerState<VihiApp> {
  @override
  void initState() {
    super.initState();
    // Set the global logout callback for token refresh service
    setGlobalLogoutCallback(() async {
      ref.read(authStateProvider.notifier).logout();
    });
  }

  @override
  Widget build(BuildContext context) {
    final router = ref.watch(appRouterProvider);
    final localeState = ref.watch(localeProvider).value;

    return MaterialApp.router(
      title: 'ViHi',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      routerConfig: router,
      locale: localeState?.locale ?? const Locale('en'),
      supportedLocales: supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
    );
  }
}

/// Extension for easy access to localizations
extension LocalizationsExt on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this)!;
}

