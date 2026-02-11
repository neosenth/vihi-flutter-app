import 'dart:convert';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'l10n/app_localizations.dart';

import 'core/l10n/locale_provider.dart';
import 'core/network/api_client.dart';
import 'core/router/app_back_button_dispatcher.dart';
import 'core/router/app_router.dart';
import 'core/services/notification_service.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/data/repositories/auth_repository.dart';
import 'features/chat/presentation/providers/chat_providers.dart';
import 'features/chat/presentation/providers/in_app_chat_notification_provider.dart';
import 'features/chat/presentation/widgets/in_app_chat_notification_banner.dart';
import 'shared/providers/auth_state_provider.dart';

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
    ref.read(appLifecycleStateProvider.notifier).state = state;
    final connection = ref.read(chatStreamConnectionProvider);
    if (connection == null) return;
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
  if (data.isEmpty) return;
  final type = data['type'];
  switch (type) {
    case 'chat':
      final userId = data['userId'];
      if (userId == null || userId.isEmpty) break;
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
    case 'message':
      // Backward compatibility: backend may send userId or sender_id for chat open
      final chatUserId = data['userId'] ?? data['sender_id'];
      if (chatUserId != null && chatUserId.isNotEmpty) {
        router.go(AppRoutes.chatWithUser(chatUserId));
      }
      break;
    case 'viewProfile':
      final userId = data['userId'];
      if (userId == null || userId.isEmpty) break;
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
