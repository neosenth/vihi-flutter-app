import 'dart:async';
import 'package:flutter_dotenv/flutter_dotenv.dart';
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
import 'core/services/app_update_coordinator.dart';
import 'core/services/app_update_models.dart';
import 'core/services/app_update_service.dart';
import 'core/services/background_media_queue.dart';
import 'core/services/foreground_sync_coordinator.dart';
import 'core/services/notification_service.dart';
import 'core/services/notification_route_resolver.dart';
import 'core/theme/app_theme.dart';
import 'features/notifications/presentation/providers/notification_providers.dart';
import 'features/auth/data/repositories/auth_repository.dart';
import 'features/chat/presentation/providers/chat_providers.dart';
import 'features/chat/presentation/providers/in_app_chat_notification_provider.dart';
import 'features/presence/presentation/providers/global_presence_providers.dart';
import 'features/chat/presentation/widgets/in_app_chat_notification_banner.dart';
import 'core/network/action_queue_service.dart';
import 'core/network/network_recovery_notifier.dart';
import 'shared/providers/session_teardown_provider.dart';

class VihiApp extends ConsumerStatefulWidget {
  const VihiApp({super.key});

  @override
  ConsumerState<VihiApp> createState() => _VihiAppState();
}

class _VihiAppState extends ConsumerState<VihiApp> with WidgetsBindingObserver {
  static bool _notificationHandlerRegistered = false;

  late final AppBackButtonDispatcher _backDispatcher;
  Timer? _updateCheckTimer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);

    // Set root context getter for app update service (used when showing dialogs after navigation)
    WidgetsBinding.instance.addPostFrameCallback((_) {
      AppUpdateService.rootContextGetter = () => ref
          .read(appRouterProvider)
          .routerDelegate
          .navigatorKey
          .currentContext;
    });

    // Initialize custom back button dispatcher
    _backDispatcher = AppBackButtonDispatcher(
      getRouter: () => ref.read(appRouterProvider),
      onShowExitSnackbar: _showExitSnackbar,
    );

    // Set the global logout callback for token refresh service
    setGlobalLogoutCallback(() async {
      await ref
          .read(sessionTeardownProvider.notifier)
          .logout(
            reason: LogoutReason.refreshFailure,
            attemptRemoteRevoke: false,
          );
    });

    // Wire up the media token refresh callback so AuthenticatedFileService
    // can recover from 403s by fetching a fresh token via GetMe.
    MediaTokenAccessor.onTokenExpired = () async {
      if (ref.read(sessionTeardownProvider).inProgress) {
        return;
      }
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
    _updateCheckTimer?.cancel();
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

    final globalPresenceConnection = ref.read(globalPresenceConnectionProvider);
    if (globalPresenceConnection != null) {
      switch (state) {
        case AppLifecycleState.paused:
          globalPresenceConnection.pause();
          break;
        case AppLifecycleState.resumed:
          globalPresenceConnection.resume();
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
      ref.read(notificationsNotifierProvider.notifier).onAppPaused();
    } else if (state == AppLifecycleState.resumed) {
      ref.read(notificationsNotifierProvider.notifier).onAppResumed();
      unawaited(
        ref
            .read(foregroundSyncCoordinatorProvider)
            .requestForegroundSync(
              reason: ForegroundSyncReason.foregroundResume,
            ),
      );
    }

    // App update checks: interval from APP_UPDATE_CHECK_INTERVAL_MINUTES (default 30)
    if (state == AppLifecycleState.resumed) {
      _updateCheckTimer?.cancel();
      final minutes = _updateCheckIntervalMinutes();
      _updateCheckTimer = Timer.periodic(
        Duration(minutes: minutes),
        (_) => _runUpdateChecks(),
      );
    } else if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive ||
        state == AppLifecycleState.detached) {
      _updateCheckTimer?.cancel();
      _updateCheckTimer = null;
    }
  }

  int _updateCheckIntervalMinutes() {
    final raw = dotenv.env['APP_UPDATE_CHECK_INTERVAL_MINUTES']?.trim();
    if (raw == null || raw.isEmpty) return 30;
    final parsed = int.tryParse(raw);
    if (parsed == null || parsed < 1) return 30;
    return parsed.clamp(1, 1440); // 1 min to 24 hours
  }

  void _runUpdateChecks() {
    final ctx = ref
        .read(appRouterProvider)
        .routerDelegate
        .navigatorKey
        .currentContext;
    unawaited(
      ref
          .read(appUpdateCoordinatorProvider.notifier)
          .refresh(
            source: UpdateCheckSource.backgroundPrompt,
            promptContext: ctx,
          ),
    );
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
    final sessionResetState = ref.watch(sessionTeardownProvider);
    final isSessionTeardownInProgress = sessionResetState.inProgress;
    // Keep chat stream connection alive when logged in so MessageStream is registered
    // and the user receives real-time messages (inbox + chat screen).
    if (!isSessionTeardownInProgress) {
      ref.watch(chatStreamConnectionProvider);
    }

    if (!isSessionTeardownInProgress) {
      ref.watch(globalPresenceConnectionProvider);
    }

    // Initialize ActionQueueService to listen for connectivity and sync offline actions.
    if (!isSessionTeardownInProgress) {
      ref.watch(actionQueueServiceProvider);
    }

    // Keep NetworkRecoveryService alive so onConnectivityRestored emits when connectivity returns.
    ref.watch(networkRecoveryServiceProvider);
    ref.watch(foregroundSyncCoordinatorProvider);

    // Register notification tap handler once (router is ready after first frame)
    if (!_notificationHandlerRegistered) {
      _notificationHandlerRegistered = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final r = ref.read(appRouterProvider);
        NotificationService().setNavigationHandler(
          (NotificationOpenIntent intent) => _handleNotificationOpen(r, intent),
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
        if (isSessionTeardownInProgress)
          const Positioned.fill(
            child: Directionality(
              textDirection: TextDirection.ltr,
              child: Stack(
                children: [
                  ModalBarrier(
                    dismissible: false,
                    color: Color.fromRGBO(0, 0, 0, 0.26),
                  ),
                  Center(
                    child: SizedBox(
                      width: 28,
                      height: 28,
                      child: CircularProgressIndicator(strokeWidth: 3),
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  void _handleNotificationOpen(GoRouter router, NotificationOpenIntent intent) {
    unawaited(
      ref
          .read(foregroundSyncCoordinatorProvider)
          .requestForegroundSync(
            reason: ForegroundSyncReason.pushOpen,
            pushData: intent.data,
          ),
    );
    _navigateFromNotificationData(router, intent.data);
  }
}

void _navigateFromNotificationData(GoRouter router, Map<String, String> data) {
  final route = resolveNotificationRoute(data);
  if (route != null && route.isNotEmpty) {
    final currentLocation = router.routerDelegate.currentConfiguration.uri
        .toString();
    if (currentLocation == route) {
      return;
    }

    final path = Uri.parse(route).path;
    const shellRoots = {
      AppRoutes.feed,
      AppRoutes.search,
      AppRoutes.notifications,
      AppRoutes.profile,
    };

    if (shellRoots.contains(path)) {
      router.go(route);
      return;
    }

    unawaited(router.push(route));
  }
}

/// Extension for easy access to localizations
extension LocalizationsExt on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this)!;
}
