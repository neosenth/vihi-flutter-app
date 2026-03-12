import 'dart:convert';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'l10n/app_localizations.dart';

import 'package:vihi_api/user/v1/user.pb.dart';
import 'package:vihi_api/user/v1/user.connect.client.dart';

import 'core/cache/app_media_cache_manager.dart';
import 'core/l10n/locale_provider.dart';
import 'core/network/api_client.dart';
import 'core/router/app_back_button_dispatcher.dart';
import 'core/router/app_router.dart';
import 'core/services/background_media_queue.dart';
import 'core/services/notification_service.dart';
import 'core/services/notification_route_resolver.dart';
import 'core/theme/app_theme.dart';
import 'features/alerts/presentation/providers/notification_providers.dart';
import 'features/auth/data/repositories/auth_repository.dart';
import 'features/chat/presentation/providers/chat_providers.dart';
import 'features/chat/presentation/providers/in_app_chat_notification_provider.dart';
import 'features/chat/presentation/widgets/in_app_chat_notification_banner.dart';
import 'shared/providers/auth_state_provider.dart';
import 'core/network/action_queue_service.dart';

class VihiApp extends ConsumerStatefulWidget {
  const VihiApp({super.key});

  @override
  ConsumerState<VihiApp> createState() => _VihiAppState();
}

class _VihiAppState extends ConsumerState<VihiApp> with WidgetsBindingObserver {
  static bool _notificationHandlerRegistered = false;

  late final AppBackButtonDispatcher _backDispatcher;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);

    // Initialize custom back button dispatcher
    _backDispatcher = AppBackButtonDispatcher(
      getRouter: () => ref.read(appRouterProvider),
      onShowExitSnackbar: _showExitSnackbar,
    );

    // Set the global logout callback for token refresh service
    setGlobalLogoutCallback(() async {
      ref.read(authStateProvider.notifier).logout();
    });

    // Wire up the media token refresh callback so AuthenticatedFileService
    // can recover from 403s by fetching a fresh token via GetMe.
    MediaTokenAccessor.onTokenExpired = () async {
      try {
        final transport = ref.read(transportProvider);
        await UserServiceClient(transport).getMe(GetMeRequest());
      } catch (_) {
        // Best-effort; if GetMe fails the image load will surface the error.
      }
    };

    // Send FCM token to backend when obtained or refreshed (e.g. after user grants notification).
    // setTokenRefreshCallback flushes any token received in initialize() before the app was ready.
    NotificationService().setTokenRefreshCallback((String token) {
      ref.read(authRepositoryProvider).updateFcmToken(token);
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _backDispatcher.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    ref.read(appLifecycleStateProvider.notifier).updateState(state);

    // Chat stream lifecycle
    final connection = ref.read(chatStreamConnectionProvider);
    if (connection != null) {
      switch (state) {
        case AppLifecycleState.paused:
          connection.pause();
          break;
        case AppLifecycleState.resumed:
          connection.resume();
          break;
        default:
          break;
      }
    }

    // Media processing queue lifecycle
    switch (state) {
      case AppLifecycleState.paused:
        BackgroundMediaQueue.instance.onAppPaused();
        break;
      case AppLifecycleState.resumed:
        BackgroundMediaQueue.instance.onAppResumed();
        break;
      default:
        break;
    }

    // Alerts stream lifecycle
    if (state == AppLifecycleState.paused) {
      ref.read(alertsNotifierProvider.notifier).onAppPaused();
    } else if (state == AppLifecycleState.resumed) {
      ref.read(alertsNotifierProvider.notifier).onAppResumed();
    }
  }

  void _showExitSnackbar() {
    final router = ref.read(appRouterProvider);
    final ctx = router.routerDelegate.navigatorKey.currentContext;
    if (ctx != null && ctx.mounted) {
      ScaffoldMessenger.of(ctx).showSnackBar(
        SnackBar(
          content: Text(
            AppLocalizations.of(ctx)?.tapAgainToExit ?? 'Tap again to exit',
          ),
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
    // Keep chat stream connection alive when logged in so MessageStream is registered
    // and the user receives real-time messages (inbox + chat screen).
    ref.watch(chatStreamConnectionProvider);

    // Initialize ActionQueueService to listen for connectivity and sync offline actions.
    ref.watch(actionQueueServiceProvider);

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

    // Use individual router parameters to inject custom backButtonDispatcher
    // textDirection so Stack has a Directionality (MaterialApp provides it only for its subtree).
    return Stack(
      textDirection: TextDirection.ltr,
      children: [
        MaterialApp.router(
          title: 'ViHi',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.lightTheme,
          routerDelegate: router.routerDelegate,
          routeInformationParser: router.routeInformationParser,
          routeInformationProvider: router.routeInformationProvider,
          backButtonDispatcher: _backDispatcher,
          locale: localeState?.locale ?? const Locale('en'),
          supportedLocales: supportedLocales,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
        ),
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: Theme(
              data: AppTheme.lightTheme,
              child: const InAppChatNotificationBanner(),
            ),
          ),
        ),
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
  final route = resolveNotificationRoute(data);
  if (route != null && route.isNotEmpty) {
    router.go(route);
  }
}

/// Extension for easy access to localizations
extension LocalizationsExt on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this)!;
}
