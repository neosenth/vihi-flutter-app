import 'dart:async';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'l10n/app_localizations.dart';

import 'package:vihi_api/user/v1/user.pb.dart';
import 'package:vihi_api/user/v1/user.connect.client.dart';

import 'core/cache/app_media_cache_manager.dart';
import 'core/l10n/locale_provider.dart';
import 'core/network/api_client.dart';
import 'core/network/media_token_provider.dart';
import 'core/storage/auth_storage.dart';
import 'core/router/app_back_button_dispatcher.dart';
import 'core/router/app_router.dart';
import 'core/services/app_realtime_supervisor.dart';
import 'core/services/app_shutdown_coordinator.dart';
import 'core/services/app_update_coordinator.dart';
import 'core/services/app_update_models.dart';
import 'core/services/app_update_policy.dart';
import 'core/services/app_update_service.dart';
import 'core/services/background_media_queue.dart';
import 'core/services/foreground_sync_coordinator.dart';
import 'core/services/notification_service.dart';
import 'core/services/notification_route_resolver.dart';
import 'core/services/permission_service.dart';
import 'core/services/system_ui_styles.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/theme_mode_provider.dart';
import 'features/auth/data/repositories/auth_repository.dart';
import 'features/chat/presentation/providers/in_app_chat_notification_provider.dart';
import 'features/chat/presentation/providers/chat_outbox_provider.dart';
import 'features/chat/presentation/widgets/in_app_chat_notification_banner.dart';
import 'features/notifications/presentation/providers/notification_permission_provider.dart';
import 'features/profile/presentation/providers/current_user_profile_provider.dart';
import 'core/network/action_queue_service.dart';
import 'core/network/network_recovery_notifier.dart';
import 'shared/providers/auth_state_provider.dart';
import 'shared/providers/session_teardown_provider.dart';

class VihiApp extends ConsumerStatefulWidget {
  const VihiApp({super.key});

  @override
  ConsumerState<VihiApp> createState() => _VihiAppState();
}

class _VihiAppState extends ConsumerState<VihiApp> with WidgetsBindingObserver {
  static bool _notificationHandlerRegistered = false;

  late final AppBackButtonDispatcher _backDispatcher;
  ProviderSubscription<AsyncValue<AuthState>>? _notificationPromptAuthSub;
  ProviderSubscription<AppLifecycleState>? _notificationPromptLifecycleSub;
  ProviderSubscription<AppLifecycleState>? _updateCheckLifecycleSub;
  Timer? _updateCheckTimer;
  // Dedupes a burst of concurrent guest media-token mints (a gallery of
  // thumbnails can 401 together) into a single IssueGuestMediaToken call.
  Future<void>? _guestMediaMint;
  DateTime? _lastUpdateCheckAt;
  Timer? _notificationPromptTimer;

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
      onRequestExit: () => _requestAppExit(),
    );
    AppShutdownCoordinator.instance.configureExitRequestHandler(
      _requestAppExit,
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
    ref.read(mediaTokenProvider);
    MediaTokenAccessor.onTokenExpired = () async {
      if (AppShutdownCoordinator.instance.isShuttingDown ||
          ref.read(sessionTeardownProvider).inProgress) {
        return;
      }
      // A guest has no session to refresh via GetMe — mint a short-TTL anonymous
      // CDN token instead so public HLS/thumbnails (Takes preview, avatars) load.
      final status = ref.read(authStateProvider).asData?.value.status;
      if (status == AuthStatus.guest) {
        final pending = _guestMediaMint ??= _mintGuestMediaToken();
        try {
          await pending;
        } finally {
          if (identical(_guestMediaMint, pending)) _guestMediaMint = null;
        }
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
      if (AppShutdownCoordinator.instance.isShuttingDown) {
        return;
      }
      ref.read(authRepositoryProvider).updateFcmToken(token);
    });

    _notificationPromptAuthSub = ref.listenManual<AsyncValue<AuthState>>(
      authStateProvider,
      (_, next) => _handleNotificationPermissionAuthState(next),
      fireImmediately: true,
    );
    _notificationPromptLifecycleSub = ref.listenManual<AppLifecycleState>(
      appLifecycleStateProvider,
      (_, next) {
        if (next == AppLifecycleState.resumed) {
          if (_isNotificationPermissionPromptEligible()) {
            _scheduleNotificationPermissionPrompt();
          }
        } else {
          _cancelNotificationPermissionPrompt();
        }
      },
    );
    // Drive the app-update interval timer from the lifecycle provider with
    // fireImmediately so it starts on a COLD START too (didChangeAppLifecycleState
    // is not called for the initial state, so the periodic timer otherwise only
    // started after the first background→foreground cycle).
    _updateCheckLifecycleSub = ref.listenManual<AppLifecycleState>(
      appLifecycleStateProvider,
      _handleUpdateCheckLifecycle,
      fireImmediately: true,
    );
  }

  @override
  void dispose() {
    _updateCheckTimer?.cancel();
    _cancelNotificationPermissionPrompt();
    _notificationPromptAuthSub?.close();
    _notificationPromptLifecycleSub?.close();
    _updateCheckLifecycleSub?.close();
    WidgetsBinding.instance.removeObserver(this);
    _backDispatcher.dispose();
    AppShutdownCoordinator.instance.clearExitRequestHandler();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final shutdownCoordinator = AppShutdownCoordinator.instance;
    shutdownCoordinator.onAppLifecycleStateChanged(state);
    ref.read(appLifecycleStateProvider.notifier).updateState(state);

    if (!shutdownCoordinator.isShuttingDown) {
      ref.read(appRealtimeSupervisorProvider).onAppLifecycleChanged(state);
    }

    // Media processing queue lifecycle
    switch (state) {
      case AppLifecycleState.paused:
      case AppLifecycleState.inactive:
      case AppLifecycleState.detached:
        BackgroundMediaQueue.instance.onAppPaused();
        break;
      case AppLifecycleState.resumed:
        if (!shutdownCoordinator.isShuttingDown) {
          BackgroundMediaQueue.instance.onAppResumed();
        }
        break;
      default:
        break;
    }

    if (state == AppLifecycleState.resumed &&
        !shutdownCoordinator.isShuttingDown) {
      unawaited(
        ref
            .read(foregroundSyncCoordinatorProvider)
            .requestForegroundSync(
              reason: ForegroundSyncReason.foregroundResume,
            ),
      );
    }

    // App update checks (interval timer + cold-start check) are managed by
    // _handleUpdateCheckLifecycle, wired to appLifecycleStateProvider in
    // initState so they also run on a fresh launch.
  }

  /// Manages the periodic app-update timer and the fresh-start check.
  ///
  /// On resume: (re)start the interval timer. On the FIRST fire (cold start —
  /// [previous] is null) it also runs an immediate check so we don't wait a
  /// full interval; subsequent resumes keep the interval-only behaviour.
  /// On background: cancel the timer.
  void _handleUpdateCheckLifecycle(
    AppLifecycleState? previous,
    AppLifecycleState next,
  ) {
    final shutdownCoordinator = AppShutdownCoordinator.instance;
    if (next == AppLifecycleState.resumed &&
        !shutdownCoordinator.isShuttingDown) {
      _updateCheckTimer?.cancel();
      final minutes = _updateCheckIntervalMinutes();
      _updateCheckTimer = Timer.periodic(
        Duration(minutes: minutes),
        (_) => _runUpdateChecks(),
      );
      final isColdStart = previous == null;
      final lastCheckedAt = _lastUpdateCheckAt;
      final isStale =
          lastCheckedAt == null ||
          DateTime.now().difference(lastCheckedAt) >=
              Duration(minutes: minutes);
      if (isColdStart) {
        // Fresh start: check now (deferred to post-frame so the navigator
        // context exists for prompting). refresh() coalesces with the splash
        // startup check via its in-flight guard, so this never double-prompts.
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) _runUpdateChecks();
        });
      } else if (isStale) {
        // Resumed after the interval already elapsed — check immediately rather
        // than waiting another full interval for the periodic timer to fire.
        _runUpdateChecks();
      }
    } else if (next == AppLifecycleState.paused ||
        next == AppLifecycleState.inactive ||
        next == AppLifecycleState.detached) {
      _updateCheckTimer?.cancel();
      _updateCheckTimer = null;
    }
  }

  int _updateCheckIntervalMinutes() {
    final policyMinutes = ref
        .read(appUpdatePolicySourceProvider)
        .currentConfig
        .backgroundCheckIntervalMinutes;
    final raw = dotenv.isInitialized
        ? dotenv.env['APP_UPDATE_CHECK_INTERVAL_MINUTES']?.trim()
        : null;
    if (raw == null || raw.isEmpty) return policyMinutes;
    final parsed = int.tryParse(raw);
    if (parsed == null || parsed < 1) return policyMinutes;
    return parsed.clamp(1, 1440); // 1 min to 24 hours
  }

  void _runUpdateChecks() {
    if (AppShutdownCoordinator.instance.isShuttingDown) {
      return;
    }
    _lastUpdateCheckAt = DateTime.now();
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

  void _handleNotificationPermissionAuthState(AsyncValue<AuthState> authState) {
    if (_isNotificationPermissionPromptEligible(authState)) {
      _scheduleNotificationPermissionPrompt();
    } else {
      _cancelNotificationPermissionPrompt();
    }
  }

  bool _isNotificationPermissionPromptEligible([
    AsyncValue<AuthState>? authState,
  ]) {
    final AsyncValue<AuthState> authValue =
        authState ?? ref.read(authStateProvider);
    final state = authValue.value;
    return state?.status == AuthStatus.authenticated &&
        state?.onboardingCompleted == true;
  }

  void _scheduleNotificationPermissionPrompt() {
    if (!mounted ||
        AppShutdownCoordinator.instance.isShuttingDown ||
        ref.read(appLifecycleStateProvider) != AppLifecycleState.resumed ||
        (_notificationPromptTimer?.isActive ?? false)) {
      return;
    }

    _notificationPromptTimer = Timer(
      ref.read(notificationPermissionAutoPromptDelayProvider),
      () => unawaited(_maybeRequestNotificationPermission()),
    );
  }

  void _cancelNotificationPermissionPrompt() {
    _notificationPromptTimer?.cancel();
    _notificationPromptTimer = null;
  }

  Future<void> _maybeRequestNotificationPermission() async {
    _notificationPromptTimer = null;
    if (!mounted ||
        !_isNotificationPermissionPromptEligible() ||
        AppShutdownCoordinator.instance.isShuttingDown ||
        ref.read(appLifecycleStateProvider) != AppLifecycleState.resumed ||
        PermissionService.isRequestInFlight) {
      return;
    }

    final router = ref.read(appRouterProvider);
    if (_notificationPermissionPromptContext(router) == null) {
      _scheduleNotificationPermissionPrompt();
      return;
    }

    final status = await ref.read(notificationPermissionStatusProvider.future);
    if (!mounted || status.hasAccess || status.isBlocked) {
      return;
    }

    final promptContext = _notificationPermissionPromptContext(router);
    if (promptContext == null || !promptContext.mounted) {
      _scheduleNotificationPermissionPrompt();
      return;
    }

    await ref
        .read(notificationPermissionRequesterProvider)
        .call(promptContext, trigger: PermissionRequestTrigger.proactive);
    ref.invalidate(notificationPermissionStatusProvider);
  }

  bool _isNotificationPermissionPromptRouteEligible(GoRouter router) {
    final path = router.routerDelegate.currentConfiguration.uri.path;
    return const {
      AppRoutes.feed,
      AppRoutes.discover,
      AppRoutes.notifications,
      AppRoutes.profile,
    }.contains(path);
  }

  BuildContext? _notificationPermissionPromptContext(GoRouter router) {
    if (!_isNotificationPermissionPromptRouteEligible(router)) {
      return null;
    }
    final context = router.routerDelegate.navigatorKey.currentContext;
    if (context == null || !context.mounted) {
      return null;
    }
    final navigator = Navigator.maybeOf(context, rootNavigator: true);
    if (navigator?.canPop() ?? false) {
      return null;
    }
    return context;
  }

  void _showExitSnackbar() {
    if (AppShutdownCoordinator.instance.isShuttingDown) {
      return;
    }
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

  Future<void> _requestAppExit() async {
    final shutdownCoordinator = AppShutdownCoordinator.instance;
    await shutdownCoordinator.beginExit(
      beforeExit: () async {
        _updateCheckTimer?.cancel();
        _updateCheckTimer = null;
        ref
            .read(appLifecycleStateProvider.notifier)
            .updateState(AppLifecycleState.inactive);
        ref.read(appRealtimeSupervisorProvider).shutdown();
        BackgroundMediaQueue.instance.onAppPaused();
        await shutdownCoordinator.runShutdownHooks();
        await Future<void>.delayed(const Duration(milliseconds: 200));
      },
      exitApp: () => SystemNavigator.pop(),
    );
  }

  /// Mints an anonymous CDN media token (IssueGuestMediaToken) and pushes it to
  /// the in-memory provider + secure storage, so guest media requests retry with
  /// a valid token. Best-effort; failures just leave media unauthenticated.
  Future<void> _mintGuestMediaToken() async {
    try {
      final transport = ref.read(transportProvider);
      final storage = ref.read(authStorageProvider);
      final deviceId = await storage.getInstallDeviceId() ?? '';
      final res = await UserServiceClient(transport).issueGuestMediaToken(
        IssueGuestMediaTokenRequest(deviceId: deviceId),
      );
      if (res.token.isNotEmpty) {
        await storage.setMediaToken(res.token);
        ref.read(mediaTokenProvider.notifier).setToken(res.token);
      }
    } catch (_) {
      // Best-effort; a failed mint just means media stays unauthenticated.
    }
  }

  @override
  Widget build(BuildContext context) {
    final router = ref.watch(appRouterProvider);
    final localeState = ref.watch(localeProvider).value;
    final activeLocale = localeState?.locale ?? const Locale('en', 'IN');
    final lightTheme = AppTheme.light(activeLocale);
    final darkTheme = AppTheme.dark(activeLocale);
    final themeMode = ref.watch(currentThemeModeProvider);
    // Resolve the theme actually shown so the overlay banner + system chrome
    // match it (MaterialApp resolves themeMode internally for its own subtree).
    final effectiveBrightness = switch (themeMode) {
      ThemeMode.light => Brightness.light,
      ThemeMode.dark => Brightness.dark,
      ThemeMode.system => MediaQuery.platformBrightnessOf(context),
    };
    final theme = effectiveBrightness == Brightness.dark
        ? darkTheme
        : lightTheme;
    final sessionResetState = ref.watch(sessionTeardownProvider);
    final isSessionTeardownInProgress = sessionResetState.inProgress;
    if (!isSessionTeardownInProgress) {
      ref.watch(appRealtimeSupervisorProvider);
    }

    // Initialize ActionQueueService to listen for connectivity and sync offline actions.
    if (!isSessionTeardownInProgress) {
      ref.watch(actionQueueServiceProvider);
      ref.watch(chatOutboxServiceProvider);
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
        // A push landing while the app is open (never tapped) may still carry
        // a server-side profile change (provider decision, verification
        // result) — revalidate the profile immediately so status-driven UI
        // (Become-a-Pro card, pro-mode gate) updates without a restart.
        NotificationService().setForegroundDataMessageHandler((data) {
          if (AppShutdownCoordinator.instance.isShuttingDown) return;
          final type = (data['type'] ?? '').trim().toLowerCase();
          if (profileAffectingPushTypes.contains(type)) {
            ref.invalidate(currentUserProfileProvider);
          }
        });
      });
    }

    // Use individual router parameters to inject custom backButtonDispatcher
    // textDirection so Stack has a Directionality (MaterialApp provides it only for its subtree).
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: VihiSystemUiStyles.forBrightness(effectiveBrightness),
      child: Stack(
        textDirection: TextDirection.ltr,
        children: [
          MaterialApp.router(
            title: 'ViHi',
            debugShowCheckedModeBanner: false,
            theme: lightTheme,
            darkTheme: darkTheme,
            themeMode: themeMode,
            routerDelegate: router.routerDelegate,
            routeInformationParser: router.routeInformationParser,
            routeInformationProvider: router.routeInformationProvider,
            backButtonDispatcher: _backDispatcher,
            locale: activeLocale,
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
                data: theme,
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
      ),
    );
  }

  void _handleNotificationOpen(GoRouter router, NotificationOpenIntent intent) {
    if (AppShutdownCoordinator.instance.isShuttingDown) {
      return;
    }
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
  if (AppShutdownCoordinator.instance.isShuttingDown) {
    return;
  }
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
      AppRoutes.discover,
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
