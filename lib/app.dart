import 'dart:async';
import 'dart:convert';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'l10n/app_localizations.dart';

import 'core/l10n/locale_provider.dart';
import 'core/network/api_client.dart';
import 'core/router/app_router.dart';
import 'core/services/notification_service.dart';
import 'core/theme/app_theme.dart';
import 'shared/providers/auth_state_provider.dart';

class VihiApp extends ConsumerStatefulWidget {
  const VihiApp({super.key});

  @override
  ConsumerState<VihiApp> createState() => _VihiAppState();
}

class _VihiAppState extends ConsumerState<VihiApp> {
  static bool _notificationHandlerRegistered = false;

  // Double-tap to exit state
  DateTime? _lastBackTime;
  Timer? _exitTimer;
  static const Duration _exitTimeout = Duration(seconds: 2);

  // Shell root paths (exact match = root of that tab)
  static const Set<String> _shellRootPaths = {'/feed', '/search', '/alerts', '/profile'};

  @override
  void initState() {
    super.initState();

    // Intercept back button at platform level (requires android:enableOnBackInvokedCallback="false")
    SystemChannels.navigation.setMethodCallHandler(_handleNavigationInvocation);

    // Set the global logout callback for token refresh service
    setGlobalLogoutCallback(() async {
      ref.read(authStateProvider.notifier).logout();
    });
  }

  @override
  void dispose() {
    _exitTimer?.cancel();
    SystemChannels.navigation.setMethodCallHandler(null);
    super.dispose();
  }

  /// Handles platform navigation method calls (including back button).
  Future<dynamic> _handleNavigationInvocation(MethodCall methodCall) async {
    if (methodCall.method == 'popRoute') {
      final handled = await _handleBackPress();
      if (handled) return;

      // Not handled - use GoRouter's pop for nested routes
      final router = ref.read(appRouterProvider);
      if (router.canPop()) {
        router.pop();
      } else {
        SystemNavigator.pop();
      }
    }
  }

  static String _normalizePath(String path) {
    if (path.endsWith('/') && path.length > 1) {
      return path.substring(0, path.length - 1);
    }
    return path;
  }

  /// Handles back button press. Returns true if handled, false to let default handling occur.
  Future<bool> _handleBackPress() async {
    final router = ref.read(appRouterProvider);
    final path = _normalizePath(router.routerDelegate.currentConfiguration.uri.path);

    // Only intercept on shell tab roots
    if (!_shellRootPaths.contains(path)) {
      return false;
    }

    // On feed root: double-tap to exit
    if (path == '/feed') {
      final now = DateTime.now();
      final withinWindow = _lastBackTime != null &&
          now.difference(_lastBackTime!).inMilliseconds <= _exitTimeout.inMilliseconds;

      if (withinWindow) {
        SystemNavigator.pop();
        return true;
      }

      _lastBackTime = now;
      _showExitSnackbar();

      _exitTimer?.cancel();
      _exitTimer = Timer(_exitTimeout, () {
        if (mounted) setState(() => _lastBackTime = null);
      });
      return true;
    }

    // On search/alerts/profile root: go to feed
    router.go('/feed');
    return true;
  }

  void _showExitSnackbar() {
    final router = ref.read(appRouterProvider);
    final ctx = router.routerDelegate.navigatorKey.currentContext;
    if (ctx != null && ctx.mounted) {
      ScaffoldMessenger.of(ctx).showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(ctx)?.tapAgainToExit ?? 'Tap again to exit'),
          duration: const Duration(seconds: 2),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final router = ref.watch(appRouterProvider);
    final localeState = ref.watch(localeProvider).value;

    // Register notification tap handler once (router is ready after first frame)
    if (!_notificationHandlerRegistered) {
      _notificationHandlerRegistered = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final r = ref.read(appRouterProvider);
        NotificationService().setNavigationHandler(
          (RemoteMessage message) => _navigateFromNotification(r, message),
          onPayloadTap: (String? payload) =>
              _navigateFromNotificationPayload(r, payload),
        );
      });
    }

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

/// Builds route from FCM data and navigates.
void _navigateFromNotification(GoRouter router, RemoteMessage message) {
  final data = message.data.map((k, v) => MapEntry(k, v?.toString() ?? ''));
  _navigateFromNotificationData(router, data);
}

/// Parses JSON payload (from local notification tap) and navigates.
void _navigateFromNotificationPayload(GoRouter router, String? payload) {
  if (payload == null || payload.isEmpty) return;
  try {
    final decoded = jsonDecode(payload) as Map<String, dynamic>?;
    if (decoded == null) return;
    final data = decoded.map((k, v) => MapEntry(k, v?.toString() ?? ''));
    _navigateFromNotificationData(router, data);
  } catch (_) {
    // Ignore malformed payload
  }
}

void _navigateFromNotificationData(GoRouter router, Map<String, String> data) {
  if (data.isEmpty) return;
  final type = data['type'];
  final userId = data['userId'];
  if (userId == null || userId.isEmpty) return;
  switch (type) {
    case 'chat':
      final userName = data['userName'];
      final userAvatar = data['userAvatar'];
      String path = AppRoutes.chatWithUser(userId);
      if (userName != null || userAvatar != null) {
        final params = <String, String>{};
        if (userName != null) params['userName'] = userName;
        if (userAvatar != null) params['userAvatar'] = userAvatar;
        path = '$path?${Uri(queryParameters: params).query}';
      }
      router.go(path);
      break;
    case 'viewProfile':
      router.go(AppRoutes.viewProfileWithUser(userId));
      break;
    default:
      break;
  }
}

/// Extension for easy access to localizations
extension LocalizationsExt on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this)!;
}
