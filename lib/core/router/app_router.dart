import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:camera/camera.dart';
import 'package:photo_manager/photo_manager.dart';
import 'package:vihi_api/content/v1/content.pb.dart' as contentv1;
import 'package:vihi_api/feed/v1/feed.pbenum.dart' as feedv1;

import '../../main.dart' show initialAuthStatusProvider;
import '../storage/auth_storage.dart';
import '../../shared/providers/auth_state_provider.dart';
import '../../shared/widgets/vihi_primitives.dart';
import '../../shared/widgets/offline_banner.dart';
import '../theme/vihi_colors.dart';
import '../../l10n/app_localizations.dart';
import '../network/network_recovery_notifier.dart';
import 'shell_branch_index_scope.dart';
import '../../features/video_player/presentation/providers/global_video_player_pool_provider.dart';
import '../../features/video_player/core/playback_lifecycle_coordinator.dart';
import '../../features/video_player/presentation/widgets/content_comments_bottom_sheet.dart';
import '../services/app_shutdown_coordinator.dart';
import '../services/guest_funnel_service.dart';
import '../services/telemetry_service.dart';
import '../../features/auth/presentation/screens/otp_screen.dart';
import '../../features/auth/presentation/screens/phone_screen.dart';
import '../../features/auth/presentation/screens/splash_screen.dart';
import '../../features/onboarding/presentation/screens/onboarding_flow_screen.dart';
import '../../features/location/presentation/providers/active_location_provider.dart';
import '../../features/location/presentation/screens/address_edit_screen.dart';
import '../../features/location/presentation/screens/addresses_screen.dart';
import '../../features/location/presentation/screens/select_city_screen.dart';
import '../../features/feed/presentation/screens/feed_screen.dart';
import '../../features/feed/presentation/screens/guest_takes_player_screen.dart';
import '../../features/feed/presentation/screens/chat_shared_video_feed_screen.dart';
import '../../features/feed/presentation/screens/post_ready_video_overlay_screen.dart';
import '../../features/profile/presentation/screens/profile_screen.dart';
import '../../features/chat/presentation/screens/chat_screen.dart';
import '../../features/chat/presentation/screens/chat_media_preview_screen.dart';
import '../../features/chat/presentation/screens/media_preview_screen.dart';
import '../../features/chat/presentation/screens/chat_location_picker_screen.dart';
import '../../features/chat/presentation/screens/camera_screen.dart';
import '../../features/chat/presentation/screens/inbox_screen.dart';
import 'chat_route_args.dart';
import '../../features/search/presentation/screens/discover_screen.dart';
import '../../features/search/presentation/screens/discover_search_overlay_screen.dart';
import '../../features/search/presentation/screens/discover_section_screen.dart';
import '../../features/search/presentation/discover_route_args.dart';
import '../../features/interaction/presentation/screens/shared_short_link_route_screen.dart';
import '../../features/profile/presentation/screens/settings_screen.dart';
import '../../features/verification/presentation/screens/government_id_verification_screen.dart';
import '../../features/verification/presentation/screens/selfie_verification_screen.dart';
import '../../features/profile/presentation/screens/edit_profile_screen.dart';
import '../../features/provider_account/presentation/screens/add_service_flow_screen.dart';
import '../../features/provider_account/presentation/screens/pro_takes_screen.dart';
import '../../features/provider_account/presentation/screens/pro_public_profile_edit_screen.dart';
import '../../features/provider_account/presentation/screens/pro_service_area_screen.dart';
import '../../features/provider_account/presentation/screens/pro_working_hours_screen.dart';
import '../../features/provider_account/presentation/screens/become_pro_details_flow.dart';
import '../../features/provider_account/presentation/screens/provider_journey_screen.dart';
import '../../features/provider_account/presentation/screens/provider_review_screen.dart';
import '../../features/provider_account/presentation/screens/provider_welcome_screen.dart';
import '../../features/provider_account/presentation/screens/provider_storefront_screen.dart';
import '../../features/shell/presentation/screens/vihi_home_screen.dart';
import '../../features/shell/presentation/screens/bookings_screen.dart';
import '../../features/shell/presentation/screens/pro_shell.dart';
import '../../features/catalog/presentation/screens/category_screen.dart';
import '../../features/catalog/presentation/screens/service_menu_screen.dart';
import '../../features/catalog/presentation/screens/pros_screen.dart';
import '../../features/catalog/presentation/screens/pro_screen.dart';
import '../../features/catalog/presentation/screens/pro_service_screen.dart';
import '../../features/booking/domain/booking_draft.dart';
import '../../features/booking/presentation/screens/booking_screen.dart';
import '../../features/booking/presentation/screens/summary_screen.dart';
import '../../features/booking/presentation/screens/confirmation_screen.dart';
import '../../features/booking/presentation/screens/booking_detail_screen.dart';
import '../../features/booking/presentation/screens/job_detail_screen.dart';
import '../../features/cart/presentation/screens/cart_screen.dart';
import '../../features/cart/presentation/screens/checkout_screen.dart';
import '../../features/cart/presentation/screens/cart_confirmation_screen.dart';
import '../../features/cart/domain/cart_item.dart';
import 'package:vihi_api/booking/v1/booking.pb.dart' as bookingv1;
import 'package:vihi_api/user/v1/user.pb.dart' as userv1;
import '../../features/browse/presentation/screens/category_browse_screen.dart';
import '../../features/client_account/presentation/screens/client_account_screen.dart';
import '../../features/client_account/presentation/screens/saved_providers_screen.dart';
import '../../shared/providers/app_mode_provider.dart';
import '../../features/profile/presentation/screens/shared_profile_route_screen.dart';
import '../../features/profile/presentation/screens/account_deletion_pending_screen.dart';
import '../../features/profile/presentation/screens/delete_account_screen.dart';
import '../../features/profile/presentation/screens/update_username_screen.dart';
import '../../features/profile/presentation/screens/blocked_accounts_screen.dart';
import '../../features/profile/presentation/providers/user_feed_contents_provider.dart'
    show ProfileFeedType;
import '../../features/profile/presentation/screens/profile_video_player_screen.dart';
import '../../features/profile/presentation/screens/profile_saved_video_player_screen.dart';
import '../../features/profile/presentation/screens/followers_following_screen.dart';
import '../../features/profile/presentation/screens/help_and_support_screen.dart';
import '../../features/profile/presentation/screens/contact_support_screen.dart';
import '../../features/profile/presentation/screens/location_screen.dart';
import '../../features/profile/presentation/screens/report_problem_screen.dart';
import '../../features/profile/presentation/screens/terms_and_privacy_screen.dart';
import '../../features/profile/presentation/screens/ratings_reviews_screen.dart';
import '../../features/profile/presentation/screens/app_language_screen.dart'
    as profile_language;
import '../../features/profile/presentation/screens/app_update_screen.dart';
import '../../features/profile/presentation/screens/app_notifications_screen.dart';
import '../../features/profile/presentation/screens/privacy_screen.dart';
import '../../features/notifications/presentation/screens/notifications_screen.dart';
import '../../features/create_post/presentation/screens/add_post_screen.dart';
import '../../features/create_post/presentation/screens/create_post_video_editor_screen.dart';
import '../../features/create_post/presentation/screens/choose_thumbnail_screen.dart';
import '../../features/create_post/presentation/screens/export_and_analysis_progress_screen.dart';
import '../../features/create_post/presentation/screens/new_post_screen.dart';
import '../../features/create_post/presentation/screens/post_location_picker_screen.dart';
import '../../features/create_post/presentation/screens/video_preview_screen.dart';
import '../../features/create_post/domain/entities/create_post_flow.dart';
import '../../features/create_post/domain/entities/post_metadata.dart';
import '../../shared/widgets/location/shared_location_picker_types.dart';
import '../../shared/widgets/media_picker/media_picker_config.dart';

export 'app_routes.dart';

import '../constants/app_animations.dart';
import 'app_routes.dart';
import 'shell_path_holder.dart';

/// Custom slide transition that respects navigation direction
/// Forward: slides in from right
/// Back: slides out to right (reverse)
CustomTransitionPage<T> buildSlideTransition<T>({
  required BuildContext context,
  required GoRouterState state,
  required Widget child,
}) {
  return CustomTransitionPage<T>(
    key: state.pageKey,
    child: child,
    transitionDuration: AppAnimations.pageTransition,
    reverseTransitionDuration: AppAnimations.pageTransition,
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      // This page's animation (entering/leaving)
      // Forward (push): animation goes 0 -> 1, slides from right to center
      // Backward (pop): animation goes 1 -> 0, slides from center to right
      final slideAnimation =
          Tween<Offset>(
            begin: const Offset(1.0, 0.0), // Start from right
            end: Offset.zero, // End at center
          ).animate(
            CurvedAnimation(
              parent: animation,
              curve: AppAnimations.pageCurve,
              reverseCurve: AppAnimations.pageReverseCurve,
            ),
          );

      // When this page is being covered by another page (secondary)
      // or when coming back from being covered
      final secondarySlideAnimation =
          Tween<Offset>(
            begin: Offset.zero,
            end: const Offset(-0.3, 0.0), // Slight parallax to left
          ).animate(
            CurvedAnimation(
              parent: secondaryAnimation,
              curve: AppAnimations.pageCurve,
              reverseCurve: AppAnimations.pageReverseCurve,
            ),
          );

      return SlideTransition(
        position: secondarySlideAnimation,
        child: SlideTransition(position: slideAnimation, child: child),
      );
    },
  );
}

class _InvalidRouteScreen extends StatelessWidget {
  const _InvalidRouteScreen({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            message,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyLarge,
          ),
        ),
      ),
    );
  }
}

/// Shell root paths for back handling (must match [AppBackButtonDispatcher]).
const _shellRootPaths = {
  AppRoutes.home,
  AppRoutes.takes,
  AppRoutes.bookings,
  AppRoutes.account,
};

/// Wraps the shell UI in [PopScope] so back at tab roots is handled when the
/// framework receives the back event (Android predictive back can bypass
/// [BackButtonDispatcher.didPopRoute]).
class _ShellBackHandler extends StatefulWidget {
  const _ShellBackHandler({required this.child, required this.onRequestExit});

  final Widget child;
  final Future<void> Function() onRequestExit;

  @override
  State<_ShellBackHandler> createState() => _ShellBackHandlerState();
}

class _ShellBackHandlerState extends State<_ShellBackHandler> {
  DateTime? _lastBackTime;
  Timer? _exitTimer;
  static const _exitTimeout = Duration(seconds: 2);

  @override
  void dispose() {
    _exitTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (bool didPop, dynamic result) {
        final router = GoRouter.of(context);
        final config = router.routerDelegate.currentConfiguration;
        final routerPath = _normalizePath(config.uri.path);
        debugPrint(
          '[Shell PopScope] onPopInvokedWithResult didPop=$didPop, '
          'currentPath=${ShellPathHolder.currentPath}, routerPath=$routerPath',
        );
        if (didPop) return;
        if (routerPath.isNotEmpty &&
            routerPath != '/' &&
            !_shellRootPaths.contains(routerPath)) {
          debugPrint(
            '[Shell PopScope] non-shell route "$routerPath" is on top, skipping',
          );
          return;
        }
        final path = _normalizePath(ShellPathHolder.currentPath ?? '');
        if (path.isEmpty || !_shellRootPaths.contains(path)) {
          debugPrint(
            '[Shell PopScope] path "$path" not a shell root, skipping',
          );
          return;
        }

        if (path == AppRoutes.home) {
          final now = DateTime.now();
          final withinWindow =
              _lastBackTime != null &&
              now.difference(_lastBackTime!).inMilliseconds <=
                  _exitTimeout.inMilliseconds;
          if (withinWindow) {
            debugPrint('[Shell PopScope] home: second tap -> exiting');
            _exitTimer?.cancel();
            unawaited(widget.onRequestExit());
            return;
          }
          debugPrint('[Shell PopScope] home: first tap -> snackbar');
          _lastBackTime = now;
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  AppLocalizations.of(context)?.tapAgainToExit ??
                      'Tap again to exit',
                ),
                duration: _exitTimeout,
                behavior: SnackBarBehavior.floating,
              ),
            );
          }
          _exitTimer?.cancel();
          _exitTimer = Timer(_exitTimeout, () {
            _lastBackTime = null;
          });
        } else {
          debugPrint('[Shell PopScope] "$path" -> go(${AppRoutes.home})');
          context.go(AppRoutes.home);
        }
      },
      child: widget.child,
    );
  }

  static String _normalizePath(String path) {
    if (path.endsWith('/') && path.length > 1) {
      return path.substring(0, path.length - 1);
    }
    return path;
  }
}

/// Main app shell. Renders the Pro 5-tab shell when the effective app mode is
/// `provider`, otherwise the client 4-tab shell (Home / Takes / Bookings /
/// Account) with the floating ViHi glass tab bar. Shows [OfflineBanner] when
/// connectivity is lost. The effective mode auto-reverts to client for
/// non-live providers (§5A.3).
class _MainShellWithBanner extends ConsumerWidget {
  const _MainShellWithBanner({
    required this.navigationShell,
    required this.lifecycleCoordinator,
  });

  final StatefulNavigationShell navigationShell;
  final PlaybackLifecycleCoordinator lifecycleCoordinator;

  static const List<VihiTabItem> _clientTabs = [
    VihiTabItem(
      icon: Icons.home_outlined,
      activeIcon: Icons.home_rounded,
      label: 'Home',
    ),
    VihiTabItem(
      icon: Icons.play_circle_outline,
      activeIcon: Icons.play_circle_fill_rounded,
      label: 'Takes',
    ),
    VihiTabItem(
      icon: Icons.calendar_today_outlined,
      activeIcon: Icons.calendar_today_rounded,
      label: 'Bookings',
    ),
    VihiTabItem(
      icon: Icons.person_outline_rounded,
      activeIcon: Icons.person_rounded,
      label: 'Account',
    ),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mode = ref.watch(effectiveAppModeProvider);
    final networkRecovery = ref.watch(networkRecoveryServiceProvider);
    return ValueListenableBuilder<bool>(
      valueListenable: networkRecovery.isOfflineNotifier,
      builder: (context, isOffline, _) {
        final content = mode == AppMode.provider
            ? const ProShell()
            : _clientShell(context, isOffline);
        return _ShellBackHandler(
          onRequestExit: () => AppShutdownCoordinator.instance.requestAppExit(),
          child: _FeedVisibilityPauseController(
            lifecycleCoordinator: lifecycleCoordinator,
            child: ValueListenableBuilder<int>(
              valueListenable: ShellPathHolder.currentBranchIndex,
              builder: (_, index, child) =>
                  ShellBranchIndexScope(currentIndex: index, child: child!),
              child: content,
            ),
          ),
        );
      },
    );
  }

  Widget _clientShell(BuildContext context, bool isOffline) {
    final branchIndex = navigationShell.currentIndex;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (isOffline) const OfflineBanner(),
        Expanded(
          child: Scaffold(
            extendBody: true,
            body: Stack(
              children: [
                Positioned.fill(child: navigationShell),
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: _bottomBar(context, branchIndex),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _bottomBar(BuildContext context, int branchIndex) {
    final colors = context.colors;
    // The Takes feed (branch 1) is full-bleed video. There, float a slim
    // icon-only pill with no gradient band and a smaller top inset so the bar
    // sits low and intrudes minimally; every other tab keeps the full labelled
    // bar over its protective gradient. Toggling between the two animates.
    final isImmersive = branchIndex == 1;
    return Stack(
      children: [
        // Protective gradient behind the bar — fades away on the Takes feed.
        Positioned.fill(
          child: IgnorePointer(
            child: AnimatedOpacity(
              duration: kVihiTabBarAnim,
              curve: kVihiTabBarCurve,
              opacity: isImmersive ? 0.0 : 1.0,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                    colors: [colors.bg, colors.bg.withValues(alpha: 0)],
                    stops: const [0.55, 1.0],
                  ),
                ),
              ),
            ),
          ),
        ),
        AnimatedPadding(
          duration: kVihiTabBarAnim,
          curve: kVihiTabBarCurve,
          padding: EdgeInsets.only(top: isImmersive ? 6 : 22),
          child: VihiTabBar(
            items: _clientTabs,
            currentIndex: branchIndex,
            compact: isImmersive,
            onTap: (i) {
              ShellPathHolder.currentBranchIndex.value = i;
              navigationShell.goBranch(i);
            },
          ),
        ),
      ],
    );
  }
}

/// Consumes the single-use "resume after login" route — the SOLE consumer.
///
/// The guest login wall (see `requireAccount`, the guest video player) persists
/// where to come back to. This gate replays it exactly once (clearing first so
/// it never fires twice), but ONLY once the app is settled on a real shell tab —
/// never while the pushed `/otp` is still on top, and never on the `/select-city`
/// location gate (a top-level route where the shell, and so this gate, isn't even
/// mounted). It fires on two triggers so it works regardless of how the user got
/// here:
///  - `initState` — a FRESH shell mount (landing on Home after onboarding, or
///    after picking a city on the location gate).
///  - the auth-status flip to `authenticated` — a guest who was ALREADY inside
///    the shell logs in; the shell never remounts, so `initState` won't re-fire.
/// A guest who never logs in stays a guest, so the gate is a no-op for them.
class _PendingResumeGate extends ConsumerStatefulWidget {
  const _PendingResumeGate({required this.child});

  final Widget child;

  @override
  ConsumerState<_PendingResumeGate> createState() => _PendingResumeGateState();
}

class _PendingResumeGateState extends ConsumerState<_PendingResumeGate> {
  static const _tabRoots = {
    AppRoutes.home,
    AppRoutes.takes,
    AppRoutes.bookings,
    AppRoutes.account,
  };
  bool _consuming = false;

  @override
  void initState() {
    super.initState();
    _scheduleConsume();
  }

  void _scheduleConsume() {
    WidgetsBinding.instance.addPostFrameCallback((_) => _consume());
  }

  Future<void> _consume() async {
    if (!mounted || _consuming) return;
    if (ref.read(authStateProvider).value?.status != AuthStatus.authenticated) {
      return;
    }
    // Only restore when settled on a real shell tab. While `/otp` is mid-dismiss
    // (still on top) or the location gate parked us on `/select-city`, bail — a
    // later trigger (the fresh remount, or the status flip) re-runs us.
    final router = GoRouter.maybeOf(context);
    if (router == null) return;
    final config = router.routerDelegate.currentConfiguration;
    final topPath = config.lastOrNull?.matchedLocation ?? config.uri.path;
    if (!_tabRoots.contains(topPath)) return;

    final storage = ref.read(authStorageProvider);
    final route = await storage.getPendingResumeRoute();
    if (route == null || route.isEmpty || !mounted) return;
    _consuming = true;
    await storage.clearPendingResumeRoute();
    if (!mounted) {
      _consuming = false;
      return;
    }
    // A tab origin (e.g. the Takes feed) → switch tabs; an overlay origin (a
    // pro's service screen for the cart wall, a shared video for the Takes
    // player) → push it on top of the current tab so back returns here.
    if (_tabRoots.contains(route)) {
      router.go(route);
    } else {
      router.push(route);
    }
    _consuming = false;
  }

  @override
  Widget build(BuildContext context) {
    // Guest-already-in-shell path: the shell stays mounted across guest→auth, so
    // initState won't re-fire — restore on the transition to authenticated.
    ref.listen(authStateProvider, (prev, next) {
      if (next.value?.status == AuthStatus.authenticated &&
          prev?.value?.status != AuthStatus.authenticated) {
        _scheduleConsume();
      }
    });
    return widget.child;
  }
}

/// A ChangeNotifier that notifies listeners when the auth status changes.
/// This bridges Riverpod's state management with GoRouter's refreshListenable.
class GoRouterRefreshStream extends ChangeNotifier {
  AuthStatus _status;

  GoRouterRefreshStream(this._status);

  /// Update the status and notify listeners if changed
  void updateStatus(AuthStatus newStatus) {
    if (_status != newStatus) {
      _status = newStatus;
      notifyListeners();
    }
  }

  void refresh() {
    notifyListeners();
  }
}

/// Shown if a booking-flow route is reached without its in-memory state
/// (e.g. a cold deep link to /book-summary). The flow is always entered from a
/// pro's page in-app.
class _BookingFlowExpired extends StatelessWidget {
  const _BookingFlowExpired();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: const VihiPlaceholder(
        icon: Icons.hourglass_empty_rounded,
        title: 'Booking session expired',
        message: "Start again from a pro's page.",
      ),
    );
  }
}

/// Routes a guest cannot use without an account (commit + account actions). The
/// Bookings/Account TABS are intentionally NOT blocked — they render logged-out
/// empty states with a login CTA (D3). The in-app action triggers (add-to-cart,
/// checkout, add-address) also wall via `requireAuth`; this denylist is the
/// deep-link / direct-navigation backstop. Viewing `/cart` is allowed (a guest
/// can never have items, so it just shows empty).
bool _isGuestBlockedRoute(String path) {
  const blockedExact = <String>{
    AppRoutes.checkout,
    AppRoutes.cartConfirm,
    AppRoutes.bookingSummary,
    AppRoutes.bookingConfirm,
    AppRoutes.becomeProvider,
    AppRoutes.editProfile,
    AppRoutes.savedProviders,
    AppRoutes.notifications,
  };
  if (blockedExact.contains(path)) return true;
  // Address book (add/edit/manage), settings + sub-screens, booking flow,
  // booking/job detail — all need an account.
  return path.startsWith('/address') ||
      path.startsWith('/settings') ||
      path.startsWith('/book/') ||
      path.startsWith('/book-') ||
      path.startsWith('/booking/') ||
      path.startsWith('/job/');
}

/// App router provider
final Provider<GoRouter> appRouterProvider = Provider<GoRouter>((ref) {
  final authAsync = ref.read(authStateProvider);
  final initialStatus = authAsync.value?.status ?? AuthStatus.initial;
  final refreshNotifier = GoRouterRefreshStream(initialStatus);

  // Pre-loaded auth status from main() - use for initial route
  final preloadedStatus = ref.read(initialAuthStatusProvider);

  ref.listen<AsyncValue<AuthState>>(authStateProvider, (previous, next) {
    final status = next.value?.status;
    if (status != null) refreshNotifier.updateStatus(status);
  });
  ref.listen(activeLocationProvider, (_, _) {
    refreshNotifier.refresh();
  });

  // Ensure the notifier is disposed when the provider is disposed
  ref.onDispose(refreshNotifier.dispose);

  // Everyone starts on the opening splash so the Spotlight animation plays for
  // a brief premium beat before landing — including returning/authenticated
  // users. The SplashScreen reads [preloadedStatus] + the resolved auth state to
  // navigate onward once the minimum dwell elapses. (Cold deep links override
  // initialLocation with the platform route, so they bypass the splash.)
  const String initialLocation = AppRoutes.splash;

  final rootNavigatorKey = GlobalKey<NavigatorState>();
  const playbackLifecycleCoordinator = PlaybackLifecycleCoordinator();

  late final GoRouter router;
  final feedVideoPauseObserver = _FeedContentPauseObserver(
    ref: ref,
    lifecycleCoordinator: playbackLifecycleCoordinator,
    getPath: () {
      final config = router.routerDelegate.currentConfiguration;
      return config.lastOrNull?.matchedLocation ?? config.uri.path;
    },
  );
  final analyticsRouteObserver = _AnalyticsRouteObserver(
    getPath: () {
      final config = router.routerDelegate.currentConfiguration;
      return config.lastOrNull?.matchedLocation ?? config.uri.path;
    },
    onPath: (path) {
      // Guest-only funnel stages. trackStageOnce dedupes per session, so this is
      // bounded regardless of how much the guest navigates.
      if (ref.read(authStateProvider).value?.status != AuthStatus.guest) return;
      final funnel = ref.read(guestFunnelProvider);
      if (path.startsWith(AppRoutes.takes) || path.startsWith('/v/')) {
        funnel.trackStageOnce(GuestFunnelEvents.viewTake);
      } else {
        funnel.trackStageOnce(GuestFunnelEvents.viewCatalog);
      }
    },
  );
  router = GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: initialLocation,
    debugLogDiagnostics: kDebugMode,
    refreshListenable: refreshNotifier,
    observers: [feedVideoPauseObserver, analyticsRouteObserver],
    redirect: (context, state) {
      final authState = ref.read(authStateProvider).value;
      final status = authState?.status ?? preloadedStatus;
      final currentPath = state.uri.path;
      if (status == AuthStatus.initial) {
        return null;
      }

      // The opening splash owns its own exit: never redirect away from it for
      // any auth status. Once auth resolves and the minimum brand dwell elapses,
      // [SplashScreen] navigates to the correct destination itself.
      if (currentPath == AppRoutes.splash) {
        return null;
      }

      // Auth flow routes
      final isAuthRoute =
          currentPath == AppRoutes.splash ||
          currentPath == AppRoutes.phone ||
          currentPath == AppRoutes.otp;

      // Onboarding routes
      final isOnboardingRoute =
          currentPath == AppRoutes.onboardingName ||
          currentPath.startsWith('${AppRoutes.onboardingName}/');
      final isOnboardingSupportRoute = currentPath == AppRoutes.camera;
      final isPublicShareRoute =
          currentPath.startsWith('/v/') ||
          currentPath.startsWith('/u/') ||
          currentPath.startsWith('/s/') ||
          currentPath.startsWith('/provider/');

      if (status == AuthStatus.deletionPending) {
        if (currentPath != AppRoutes.accountDeletionPending) {
          return AppRoutes.accountDeletionPending;
        }
        return null;
      }

      // If unauthenticated, only allow auth routes
      if (status == AuthStatus.unauthenticated) {
        if (!isAuthRoute && !isPublicShareRoute) {
          // Always show splash first for unauthenticated users
          return AppRoutes.splash;
        }
        return null;
      }

      // Guests browse the catalog without an account. They reach the shell tabs
      // + all browse/catalog/cart/select-city routes; the Bookings/Account tabs
      // render logged-out empty states (D3). Onboarding/first-use never apply to
      // a guest. Auth routes (phone/otp) stay open — that is the path
      // to log in. Commit/account routes (checkout, address edit, booking flow/
      // detail, become-provider, settings, notifications) bounce to the login
      // entry (the in-app action triggers also wall via requireAuth; this is the
      // deep-link backstop). The one-time city-pick location gate still applies.
      if (status == AuthStatus.guest) {
        if (isOnboardingRoute) {
          return AppRoutes.feed;
        }
        if (!isAuthRoute && !isPublicShareRoute) {
          final locationValue = ref.read(activeLocationProvider);
          final locationState = locationValue.asData?.value;
          final needsLocation =
              !locationValue.isLoading &&
              (locationState == null || locationState.isPending);
          if (needsLocation) {
            if (currentPath != AppRoutes.selectCity) {
              return AppRoutes.selectCity;
            }
            return null;
          }
          if (currentPath == AppRoutes.selectCity &&
              state.uri.queryParameters['change'] != '1') {
            return AppRoutes.feed;
          }
          if (_isGuestBlockedRoute(currentPath)) {
            return AppRoutes.phone;
          }
        }
        return null;
      }

      // If in onboarding, only allow onboarding routes
      if (status == AuthStatus.onboarding) {
        if (!isOnboardingRoute &&
            !isOnboardingSupportRoute &&
            !isAuthRoute &&
            !isPublicShareRoute) {
          return AppRoutes.onboardingName;
        }
        if (isAuthRoute) {
          return AppRoutes.onboardingName;
        }
        return null;
      }

      // If authenticated, redirect away from auth/onboarding routes and apply
      // the one-time city/location gate before Home.
      if (status == AuthStatus.authenticated) {
        // The /guest-takes player runs in guest mode (no interactions, preview
        // limit). A signed-in user who deep-links in must get the real
        // shared-video feed for that Take instead.
        if (currentPath.startsWith('/guest-takes/')) {
          final cid =
              state.pathParameters['contentId'] ??
              currentPath.substring('/guest-takes/'.length);
          if (cid.isNotEmpty) {
            return AppRoutes.chatSharedVideoFeedWith(cid);
          }
        }
        if (isOnboardingRoute) {
          return AppRoutes.feed;
        }
        // Location gate: require a one-time city/location choice before Home.
        // Public-share routes bypass it.
        if (!isPublicShareRoute) {
          final locationValue = ref.read(activeLocationProvider);
          final locationState = locationValue.asData?.value;
          final needsLocation =
              !locationValue.isLoading &&
              (locationState == null || locationState.isPending);
          if (needsLocation) {
            if (currentPath != AppRoutes.selectCity) {
              return AppRoutes.selectCity;
            }
            return null;
          }
          // Choice already made → don't linger on the forced picker, UNLESS the
          // user opened it deliberately to change their city (?change=1).
          if (currentPath == AppRoutes.selectCity &&
              state.uri.queryParameters['change'] != '1') {
            return AppRoutes.feed;
          }
        }
        if (isAuthRoute) {
          return AppRoutes.feed;
        }
        // Viewing own profile by id → show profile tab (with bottom nav)
        final viewUserId =
            state.pathParameters['userId'] ??
            state.uri.queryParameters['userId'];
        final forceOverlayProfile = state.uri.queryParameters['overlay'] == '1';
        if (viewUserId != null &&
            viewUserId.isNotEmpty &&
            !forceOverlayProfile &&
            (currentPath == '/viewProfile' ||
                currentPath.startsWith('/viewProfile/'))) {
          final currentUserId = authState?.user?.id;
          if (currentUserId != null && viewUserId == currentUserId) {
            return AppRoutes.profile;
          }
        }
        return null;
      }

      return null;
    },
    routes: [
      // Auth routes - Splash has no transition
      GoRoute(
        path: AppRoutes.splash,
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: AppRoutes.phone,
        pageBuilder: (context, state) => buildSlideTransition(
          context: context,
          state: state,
          child: const PhoneScreen(),
        ),
      ),
      GoRoute(
        path: AppRoutes.otp,
        pageBuilder: (context, state) {
          final phone = state.extra as String? ?? '';
          return buildSlideTransition(
            context: context,
            state: state,
            child: OtpScreen(phoneNumber: phone),
          );
        },
      ),

      // Onboarding routes
      GoRoute(
        path: AppRoutes.onboardingName,
        pageBuilder: (context, state) => buildSlideTransition(
          context: context,
          state: state,
          child: const OnboardingFlowScreen(),
        ),
      ),
      GoRoute(
        path: AppRoutes.accountDeletionPending,
        pageBuilder: (context, state) => buildSlideTransition(
          context: context,
          state: state,
          child: const AccountDeletionPendingScreen(),
        ),
      ),
      // Follow suggestions route removed - not used in current flow

      // Main app shell with bottom nav: only feed, search, notifications, profile.
      // All other screens (inbox, settings, viewProfile, chat, create-post, etc.)
      // are top-level overlay routes so bottom nav is hidden.
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          // Sync branch index when builder runs (e.g. initial build, deep link).
          final branchIndex = navigationShell.currentIndex;
          ShellPathHolder.currentBranchIndex.value = branchIndex;

          const tabPaths = [
            AppRoutes.home,
            AppRoutes.takes,
            AppRoutes.bookings,
            AppRoutes.account,
          ];
          if (branchIndex >= 0 && branchIndex < tabPaths.length) {
            ShellPathHolder.currentPath = tabPaths[branchIndex];
            debugPrint(
              '[Shell] builder: currentIndex=$branchIndex, '
              'currentPath=${tabPaths[branchIndex]}',
            );
          }

          return _PendingResumeGate(
            child: _MainShellWithBanner(
              navigationShell: navigationShell,
              lifecycleCoordinator: playbackLifecycleCoordinator,
            ),
          );
        },
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.home,
                builder: (context, state) => const VihiHomeScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.takes,
                // Guests can't see the personalized Takes feed (it requires a
                // user). They get the same swipeable player fed by the capped
                // public watch-pros feed (in guest mode: no tracking,
                // interactions + the preview limit wall to login); authenticated
                // users get the real personalized feed.
                builder: (context, state) => Consumer(
                  builder: (context, ref, _) {
                    final isGuest =
                        ref.watch(authStateProvider).asData?.value.status ==
                        AuthStatus.guest;
                    if (isGuest) {
                      return const GuestTakesPlayerScreen(
                        embeddedInTakesTab: true,
                      );
                    }
                    return const FeedScreen();
                  },
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.bookings,
                builder: (context, state) => const BookingsScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.account,
                builder: (context, state) => const ClientAccountScreen(),
              ),
            ],
          ),
        ],
      ),
      // Discover and Notifications are no longer bottom-nav tabs: they are
      // reached from the Home header (search field + bell). Kept as top-level
      // routes so existing context.go/push calls still resolve.
      GoRoute(
        path: AppRoutes.discover,
        parentNavigatorKey: rootNavigatorKey,
        pageBuilder: (context, state) => buildSlideTransition(
          context: context,
          state: state,
          child: const DiscoverScreen(),
        ),
      ),
      GoRoute(
        path: AppRoutes.notifications,
        parentNavigatorKey: rootNavigatorKey,
        pageBuilder: (context, state) => buildSlideTransition(
          context: context,
          state: state,
          child: const NotificationsScreen(),
        ),
      ),
      // ViHi catalog browse: category → service (pros) → pro storefront.
      GoRoute(
        path: AppRoutes.categoryPath,
        parentNavigatorKey: rootNavigatorKey,
        pageBuilder: (context, state) => buildSlideTransition(
          context: context,
          state: state,
          child: CategoryScreen(
            categoryId: state.pathParameters['categoryId'] ?? '',
          ),
        ),
      ),
      GoRoute(
        path: AppRoutes.serviceMenuPath,
        parentNavigatorKey: rootNavigatorKey,
        pageBuilder: (context, state) => buildSlideTransition(
          context: context,
          state: state,
          child: ServiceMenuScreen(
            subcategoryId: state.pathParameters['subcategoryId'] ?? '',
            subcategoryName: state.extra is String ? state.extra as String : '',
          ),
        ),
      ),
      GoRoute(
        path: AppRoutes.serviceProsPath,
        parentNavigatorKey: rootNavigatorKey,
        pageBuilder: (context, state) {
          // From the category grid: a (name, imageUrl) record for the hero.
          // Null when reached via deep link / browse fallback.
          final svc = state.extra is ({String name, String imageUrl})
              ? state.extra as ({String name, String imageUrl})
              : null;
          return buildSlideTransition(
            context: context,
            state: state,
            child: ProsScreen(
              subcategoryId: state.pathParameters['subcategoryId'] ?? '',
              subcategoryName: svc?.name ?? '',
              imageUrl: svc?.imageUrl ?? '',
            ),
          );
        },
      ),
      GoRoute(
        path: AppRoutes.proStorefrontPath,
        parentNavigatorKey: rootNavigatorKey,
        pageBuilder: (context, state) => buildSlideTransition(
          context: context,
          state: state,
          child: ProScreen(
            providerId: state.pathParameters['providerId'] ?? '',
          ),
        ),
      ),
      GoRoute(
        path: AppRoutes.proServicePath,
        parentNavigatorKey: rootNavigatorKey,
        pageBuilder: (context, state) => buildSlideTransition(
          context: context,
          state: state,
          child: ProServiceScreen(
            providerId: state.pathParameters['providerId'] ?? '',
            subcategoryId: state.pathParameters['subcategoryId'] ?? '',
            subcategoryName: state.extra is String ? state.extra as String : '',
            // Post-login resume: re-open this package's slot picker once.
            autoAddPackageId: state.uri.queryParameters['addPkg'],
          ),
        ),
      ),
      // Multi-provider cart → checkout → confirmation.
      GoRoute(
        path: AppRoutes.cart,
        parentNavigatorKey: rootNavigatorKey,
        pageBuilder: (context, state) => buildSlideTransition(
          context: context,
          state: state,
          child: const CartScreen(),
        ),
      ),
      GoRoute(
        path: AppRoutes.checkout,
        parentNavigatorKey: rootNavigatorKey,
        pageBuilder: (context, state) {
          final extra = state.extra;
          final hasExtra = extra is ({List<CartItem> items, String addressId});
          return buildSlideTransition(
            context: context,
            state: state,
            child: CheckoutScreen(
              items: hasExtra ? extra.items : const [],
              addressId: hasExtra ? extra.addressId : '',
            ),
          );
        },
      ),
      GoRoute(
        path: AppRoutes.cartConfirm,
        parentNavigatorKey: rootNavigatorKey,
        pageBuilder: (context, state) {
          final summary = state.extra;
          return buildSlideTransition(
            context: context,
            state: state,
            child: CartConfirmationScreen(
              summary: summary is List<CartConfirmEntry> ? summary : const [],
            ),
          );
        },
      ),
      // Booking flow (escrow): flow → summary → confirmation; + detail.
      GoRoute(
        path: AppRoutes.bookingFlowPath,
        parentNavigatorKey: rootNavigatorKey,
        pageBuilder: (context, state) => buildSlideTransition(
          context: context,
          state: state,
          child: BookingScreen(
            providerId: state.pathParameters['providerId'] ?? '',
            packageId: state.extra is String ? state.extra as String : '',
          ),
        ),
      ),
      GoRoute(
        path: AppRoutes.bookingSummary,
        parentNavigatorKey: rootNavigatorKey,
        pageBuilder: (context, state) {
          final draft = state.extra;
          return buildSlideTransition(
            context: context,
            state: state,
            child: draft is BookingDraft
                ? SummaryScreen(draft: draft)
                : const _BookingFlowExpired(),
          );
        },
      ),
      GoRoute(
        path: AppRoutes.bookingConfirm,
        parentNavigatorKey: rootNavigatorKey,
        pageBuilder: (context, state) {
          final booking = state.extra;
          return buildSlideTransition(
            context: context,
            state: state,
            child: booking is bookingv1.Booking
                ? ConfirmationScreen(booking: booking)
                : const _BookingFlowExpired(),
          );
        },
      ),
      GoRoute(
        path: AppRoutes.bookingDetailPath,
        parentNavigatorKey: rootNavigatorKey,
        pageBuilder: (context, state) => buildSlideTransition(
          context: context,
          state: state,
          child: BookingDetailScreen(
            bookingId: state.pathParameters['bookingId'] ?? '',
          ),
        ),
      ),
      GoRoute(
        path: AppRoutes.jobDetailPath,
        parentNavigatorKey: rootNavigatorKey,
        pageBuilder: (context, state) => buildSlideTransition(
          context: context,
          state: state,
          child: JobDetailScreen(
            bookingId: state.pathParameters['bookingId'] ?? '',
          ),
        ),
      ),
      // Pro-mode tools (Studio add-a-service + Profile sub-screens).
      GoRoute(
        path: AppRoutes.proAddService,
        parentNavigatorKey: rootNavigatorKey,
        pageBuilder: (context, state) => buildSlideTransition(
          context: context,
          state: state,
          child: const AddServiceFlowScreen(),
        ),
      ),
      GoRoute(
        path: AppRoutes.proTakes,
        parentNavigatorKey: rootNavigatorKey,
        pageBuilder: (context, state) => buildSlideTransition(
          context: context,
          state: state,
          child: const ProTakesScreen(),
        ),
      ),
      GoRoute(
        path: AppRoutes.proWorkingHours,
        parentNavigatorKey: rootNavigatorKey,
        pageBuilder: (context, state) => buildSlideTransition(
          context: context,
          state: state,
          child: const ProWorkingHoursScreen(),
        ),
      ),
      GoRoute(
        path: AppRoutes.proEditPublicProfile,
        parentNavigatorKey: rootNavigatorKey,
        pageBuilder: (context, state) => buildSlideTransition(
          context: context,
          state: state,
          child: const ProPublicProfileEditScreen(),
        ),
      ),
      GoRoute(
        path: AppRoutes.proServiceArea,
        parentNavigatorKey: rootNavigatorKey,
        pageBuilder: (context, state) => buildSlideTransition(
          context: context,
          state: state,
          child: const ProServiceAreaScreen(),
        ),
      ),
      // Full-screen routes outside the shell; bottom nav is hidden.
      // Use the root navigator so back returns to the previous screen.
      GoRoute(
        path: AppRoutes.inbox,
        parentNavigatorKey: rootNavigatorKey,
        pageBuilder: (context, state) => buildSlideTransition(
          context: context,
          state: state,
          child: const InboxScreen(),
        ),
      ),
      GoRoute(
        path: AppRoutes.settings,
        parentNavigatorKey: rootNavigatorKey,
        pageBuilder: (context, state) => buildSlideTransition(
          context: context,
          state: state,
          child: const SettingsScreen(),
        ),
      ),
      GoRoute(
        path: AppRoutes.deleteAccount,
        parentNavigatorKey: rootNavigatorKey,
        pageBuilder: (context, state) => buildSlideTransition(
          context: context,
          state: state,
          child: const DeleteAccountScreen(),
        ),
      ),
      GoRoute(
        path: AppRoutes.selfieVerification,
        parentNavigatorKey: rootNavigatorKey,
        pageBuilder: (context, state) => buildSlideTransition(
          context: context,
          state: state,
          child: const SelfieVerificationScreen(),
        ),
      ),
      GoRoute(
        path: AppRoutes.governmentIdVerification,
        parentNavigatorKey: rootNavigatorKey,
        pageBuilder: (context, state) => buildSlideTransition(
          context: context,
          state: state,
          child: const GovernmentIdVerificationScreen(),
        ),
      ),
      GoRoute(
        path: AppRoutes.search,
        parentNavigatorKey: rootNavigatorKey,
        pageBuilder: (context, state) => buildSlideTransition(
          context: context,
          state: state,
          child: DiscoverSearchOverlayScreen(
            args: state.extra is DiscoverSearchOverlayArgs
                ? state.extra as DiscoverSearchOverlayArgs
                : const DiscoverSearchOverlayArgs(),
          ),
        ),
      ),
      GoRoute(
        path: AppRoutes.discoverSection,
        parentNavigatorKey: rootNavigatorKey,
        pageBuilder: (context, state) => buildSlideTransition(
          context: context,
          state: state,
          child: DiscoverSectionScreen(
            args: state.extra is DiscoverSectionRouteArgs
                ? state.extra as DiscoverSectionRouteArgs
                : const DiscoverSectionRouteArgs(
                    sectionType:
                        feedv1.DiscoverSectionType.DISCOVER_SECTION_TYPE_VIDEOS,
                    title: 'Discover',
                  ),
          ),
        ),
      ),
      GoRoute(
        path: AppRoutes.editProfile,
        parentNavigatorKey: rootNavigatorKey,
        pageBuilder: (context, state) => buildSlideTransition(
          context: context,
          state: state,
          child: const EditProfileScreen(),
        ),
      ),
      GoRoute(
        path: AppRoutes.becomeProvider,
        parentNavigatorKey: rootNavigatorKey,
        pageBuilder: (context, state) => buildSlideTransition(
          context: context,
          state: state,
          child: const ProviderJourneyScreen(),
        ),
      ),
      GoRoute(
        path: AppRoutes.becomeProviderDetails,
        parentNavigatorKey: rootNavigatorKey,
        pageBuilder: (context, state) => buildSlideTransition(
          context: context,
          state: state,
          child: BecomeProDetailsFlow(
            initialPage:
                int.tryParse(state.uri.queryParameters['page'] ?? '0') ?? 0,
          ),
        ),
      ),
      GoRoute(
        path: AppRoutes.becomeProviderReview,
        parentNavigatorKey: rootNavigatorKey,
        pageBuilder: (context, state) => buildSlideTransition(
          context: context,
          state: state,
          child: const ProviderReviewScreen(),
        ),
      ),
      GoRoute(
        path: AppRoutes.providerWelcome,
        parentNavigatorKey: rootNavigatorKey,
        pageBuilder: (context, state) => buildSlideTransition(
          context: context,
          state: state,
          child: const ProviderWelcomeScreen(),
        ),
      ),
      GoRoute(
        path: AppRoutes.providerStorefrontPath,
        parentNavigatorKey: rootNavigatorKey,
        pageBuilder: (context, state) => buildSlideTransition(
          context: context,
          state: state,
          child: ProviderStorefrontScreen(
            userId: state.pathParameters['userId'] ?? '',
          ),
        ),
      ),
      GoRoute(
        path: AppRoutes.categoryBrowse,
        parentNavigatorKey: rootNavigatorKey,
        pageBuilder: (context, state) => buildSlideTransition(
          context: context,
          state: state,
          child: const CategoryBrowseScreen(),
        ),
      ),
      GoRoute(
        path: AppRoutes.savedProviders,
        parentNavigatorKey: rootNavigatorKey,
        pageBuilder: (context, state) => buildSlideTransition(
          context: context,
          state: state,
          child: const SavedProvidersScreen(),
        ),
      ),
      GoRoute(
        path: AppRoutes.updateUsername,
        parentNavigatorKey: rootNavigatorKey,
        pageBuilder: (context, state) => buildSlideTransition(
          context: context,
          state: state,
          child: UpdateUsernameScreen(
            extra: state.extra as Map<String, dynamic>?,
          ),
        ),
      ),
      GoRoute(
        path: AppRoutes.blockedAccounts,
        parentNavigatorKey: rootNavigatorKey,
        pageBuilder: (context, state) => buildSlideTransition(
          context: context,
          state: state,
          child: const BlockedAccountsScreen(),
        ),
      ),
      GoRoute(
        path: AppRoutes.viewProfilePath,
        parentNavigatorKey: rootNavigatorKey,
        pageBuilder: (context, state) {
          final userId = state.pathParameters['userId'];
          return buildSlideTransition(
            context: context,
            state: state,
            child: ProfileScreen(userId: userId),
          );
        },
      ),
      GoRoute(
        path: AppRoutes.appLanguage,
        parentNavigatorKey: rootNavigatorKey,
        pageBuilder: (context, state) => buildSlideTransition(
          context: context,
          state: state,
          child: const profile_language.LanguageScreen(fromProfile: true),
        ),
      ),
      GoRoute(
        path: AppRoutes.appUpdate,
        parentNavigatorKey: rootNavigatorKey,
        pageBuilder: (context, state) => buildSlideTransition(
          context: context,
          state: state,
          child: const AppUpdateScreen(),
        ),
      ),
      GoRoute(
        path: AppRoutes.notificationSettings,
        parentNavigatorKey: rootNavigatorKey,
        pageBuilder: (context, state) => buildSlideTransition(
          context: context,
          state: state,
          child: const AppNotificationsScreen(),
        ),
      ),
      GoRoute(
        path: AppRoutes.privacy,
        parentNavigatorKey: rootNavigatorKey,
        pageBuilder: (context, state) => buildSlideTransition(
          context: context,
          state: state,
          child: const PrivacyScreen(),
        ),
      ),
      GoRoute(
        path: AppRoutes.followersFollowing,
        parentNavigatorKey: rootNavigatorKey,
        pageBuilder: (context, state) {
          final extra = state.extra as Map<String, dynamic>?;
          final username = extra?['username'] as String? ?? '';
          final userId = extra?['userId'] as String?;
          final initialTabString =
              extra?['initialTab'] as String? ?? 'followers';
          final initialTab = initialTabString == 'following'
              ? FollowersTab.following
              : FollowersTab.followers;
          return buildSlideTransition(
            context: context,
            state: state,
            child: FollowersFollowingScreen(
              username: username,
              userId: userId,
              initialTab: initialTab,
            ),
          );
        },
      ),
      GoRoute(
        path: AppRoutes.helpAndSupport,
        parentNavigatorKey: rootNavigatorKey,
        pageBuilder: (context, state) => buildSlideTransition(
          context: context,
          state: state,
          child: const HelpAndSupportScreen(),
        ),
      ),
      GoRoute(
        path: AppRoutes.contactSupport,
        parentNavigatorKey: rootNavigatorKey,
        pageBuilder: (context, state) => buildSlideTransition(
          context: context,
          state: state,
          child: const ContactSupportScreen(),
        ),
      ),
      GoRoute(
        path: AppRoutes.location,
        parentNavigatorKey: rootNavigatorKey,
        pageBuilder: (context, state) => buildSlideTransition(
          context: context,
          state: state,
          child: const LocationScreen(),
        ),
      ),
      GoRoute(
        path: AppRoutes.selectCity,
        parentNavigatorKey: rootNavigatorKey,
        pageBuilder: (context, state) => buildSlideTransition(
          context: context,
          state: state,
          child: SelectCityScreen(
            isChange: state.uri.queryParameters['change'] == '1',
          ),
        ),
      ),
      GoRoute(
        path: AppRoutes.addressEdit,
        parentNavigatorKey: rootNavigatorKey,
        pageBuilder: (context, state) => buildSlideTransition(
          context: context,
          state: state,
          child: AddressEditScreen(
            existing: state.extra is userv1.ClientAddress
                ? state.extra as userv1.ClientAddress
                : null,
          ),
        ),
      ),
      GoRoute(
        path: AppRoutes.addresses,
        parentNavigatorKey: rootNavigatorKey,
        pageBuilder: (context, state) => buildSlideTransition(
          context: context,
          state: state,
          child: const AddressesScreen(),
        ),
      ),
      GoRoute(
        path: AppRoutes.reportProblem,
        parentNavigatorKey: rootNavigatorKey,
        pageBuilder: (context, state) => buildSlideTransition(
          context: context,
          state: state,
          child: const ReportProblemScreen(),
        ),
      ),
      GoRoute(
        path: AppRoutes.termsAndPrivacy,
        parentNavigatorKey: rootNavigatorKey,
        pageBuilder: (context, state) => buildSlideTransition(
          context: context,
          state: state,
          child: const TermsAndPrivacyScreen(),
        ),
      ),
      GoRoute(
        path: AppRoutes.ratingsReviews,
        parentNavigatorKey: rootNavigatorKey,
        pageBuilder: (context, state) {
          final args = state.extra is RatingsReviewsRouteArgs
              ? state.extra as RatingsReviewsRouteArgs
              : const RatingsReviewsRouteArgs(userId: '');
          return buildSlideTransition(
            context: context,
            state: state,
            child: RatingsReviewsScreen(args: args),
          );
        },
      ),
      GoRoute(
        path: AppRoutes.userVideosPath,
        parentNavigatorKey: rootNavigatorKey,
        pageBuilder: (context, state) {
          final userId = state.pathParameters['userId'] ?? '';
          final extra = state.extra as Map<String, dynamic>?;
          final initialIndex = extra?['initialIndex'] as int? ?? 0;
          final username = extra?['username'] as String? ?? '';
          final feedType = extra?['feedType'];
          return buildSlideTransition(
            context: context,
            state: state,
            child: ProfileVideoPlayerScreen(
              userId: userId,
              initialIndex: initialIndex,
              username: username,
              feedType: feedType is ProfileFeedType ? feedType : null,
            ),
          );
        },
      ),
      GoRoute(
        path: AppRoutes.savedVideosPath,
        parentNavigatorKey: rootNavigatorKey,
        pageBuilder: (context, state) {
          final extra = state.extra as Map<String, dynamic>?;
          final initialIndex = extra?['initialIndex'] as int? ?? 0;
          return buildSlideTransition(
            context: context,
            state: state,
            child: ProfileSavedVideoPlayerScreen(initialIndex: initialIndex),
          );
        },
      ),
      // Deep link: single content item from share link (/v/:contentId)
      GoRoute(
        path: AppRoutes.videoSharePath,
        parentNavigatorKey: rootNavigatorKey,
        pageBuilder: (context, state) {
          final contentId = state.pathParameters['contentId'] ?? '';
          return buildSlideTransition(
            context: context,
            state: state,
            child: ChatSharedVideoFeedScreen(contentId: contentId),
          );
        },
      ),
      GoRoute(
        path: AppRoutes.sharedProfilePath,
        parentNavigatorKey: rootNavigatorKey,
        pageBuilder: (context, state) {
          final username = state.pathParameters['username'] ?? '';
          return buildSlideTransition(
            context: context,
            state: state,
            child: SharedProfileRouteScreen(username: username),
          );
        },
      ),
      GoRoute(
        path: AppRoutes.sharedShortLinkPath,
        parentNavigatorKey: rootNavigatorKey,
        pageBuilder: (context, state) {
          final shortCode = state.pathParameters['shortCode'] ?? '';
          return buildSlideTransition(
            context: context,
            state: state,
            child: SharedShortLinkRouteScreen(shortCode: shortCode),
          );
        },
      ),
      GoRoute(
        path: AppRoutes.viewProfile,
        parentNavigatorKey: rootNavigatorKey,
        pageBuilder: (context, state) {
          final userId = state.uri.queryParameters['userId'];
          return buildSlideTransition(
            context: context,
            state: state,
            child: ProfileScreen(userId: userId),
          );
        },
      ),
      // Media preview must be before /chat/:userId so /chat/media-preview is not matched as userId
      GoRoute(
        path: AppRoutes.chatLocationPicker,
        parentNavigatorKey: rootNavigatorKey,
        pageBuilder: (context, state) {
          final args = state.extra is SharedLocationPickerArgs
              ? (state.extra as SharedLocationPickerArgs).forMode(
                  SharedLocationPickerMode.chat,
                )
              : const SharedLocationPickerArgs.chat();
          return buildSlideTransition(
            context: context,
            state: state,
            child: ChatLocationPickerScreen(args: args),
          );
        },
      ),
      GoRoute(
        path: AppRoutes.camera,
        parentNavigatorKey: rootNavigatorKey,
        pageBuilder: (context, state) {
          final extra = state.extra as Map<String, dynamic>?;
          final isAddingMore = extra?['isAddingMore'] as bool? ?? false;
          final initialSelectedPaths =
              (extra?['initialSelectedPaths'] as List?)?.cast<String>() ??
              const [];
          final fromMediaPicker = extra?['fromMediaPicker'] as bool? ?? false;
          final pickerRequestType = extra?['pickerRequestType'] as RequestType?;
          final mediaFlow = extra?['mediaFlow'] as MediaFlow? ?? MediaFlow.chat;
          return buildSlideTransition(
            context: context,
            state: state,
            child: CameraScreen(
              isAddingMore: isAddingMore,
              initialSelectedPaths: initialSelectedPaths,
              showGalleryShortcut: !fromMediaPicker,
              mediaFlow: mediaFlow,
              pickerRequestType: pickerRequestType,
            ),
          );
        },
      ),
      GoRoute(
        path: AppRoutes.mediaPreview,
        parentNavigatorKey: rootNavigatorKey,
        pageBuilder: (context, state) {
          final extra = state.extra as Map<String, dynamic>?;
          final files = (extra?['files'] as List?)?.cast<XFile>() ?? [];
          final isDocument = extra?['isDocument'] as bool? ?? false;
          final source =
              extra?['source'] as MediaPreviewSource? ??
              MediaPreviewSource.gallery;
          final mediaFlow = extra?['mediaFlow'] as MediaFlow? ?? MediaFlow.chat;
          return buildSlideTransition(
            context: context,
            state: state,
            child: MediaPreviewScreen(
              files: files,
              isDocument: isDocument,
              source: source,
              mediaFlow: mediaFlow,
            ),
          );
        },
      ),
      GoRoute(
        path: AppRoutes.chatMediaPreview,
        parentNavigatorKey: rootNavigatorKey,
        pageBuilder: (context, state) {
          final extra = state.extra;
          final mediaItems =
              ChatMediaPreviewScreen.mediaItemsFromExtra(extra) ?? [];
          final initialIndex = ChatMediaPreviewScreen.initialIndexFromExtra(
            extra,
          );
          return buildSlideTransition(
            context: context,
            state: state,
            child: ChatMediaPreviewScreen(
              mediaItems: mediaItems,
              initialIndex: initialIndex,
            ),
          );
        },
      ),
      // Deep-link: /chat/:userId (e.g. from notification tap)
      GoRoute(
        path: AppRoutes.chatSharedVideoFeedPath,
        parentNavigatorKey: rootNavigatorKey,
        pageBuilder: (context, state) {
          final contentId = state.pathParameters['contentId'] ?? '';
          final conversationId = state.uri.queryParameters['conversationId'];
          return buildSlideTransition(
            context: context,
            state: state,
            child: ChatSharedVideoFeedScreen(
              contentId: contentId,
              conversationId: conversationId,
            ),
          );
        },
      ),
      // Guest swipeable Takes player anchored on a tapped "Watch pros at work"
      // card (guests only; logged-in users use the chat-shared feed above).
      GoRoute(
        path: AppRoutes.guestTakesPlayerPath,
        parentNavigatorKey: rootNavigatorKey,
        pageBuilder: (context, state) {
          final contentId = state.pathParameters['contentId'] ?? '';
          return buildSlideTransition(
            context: context,
            state: state,
            child: GuestTakesPlayerScreen(initialContentId: contentId),
          );
        },
      ),
      GoRoute(
        path: AppRoutes.postReadyOverlay,
        parentNavigatorKey: rootNavigatorKey,
        pageBuilder: (context, state) {
          final extra = state.extra;
          if (extra is! PostReadyVideoOverlayArgs) {
            return buildSlideTransition(
              context: context,
              state: state,
              child: const SizedBox.shrink(),
            );
          }
          return buildSlideTransition(
            context: context,
            state: state,
            child: PostReadyVideoOverlayScreen(args: extra),
          );
        },
      ),
      GoRoute(
        path: AppRoutes.chatPath,
        parentNavigatorKey: rootNavigatorKey,
        pageBuilder: (context, state) {
          final userId = state.pathParameters['userId'];
          final q = state.uri.queryParameters;
          // Deep links only have a userId in the path; build a minimal ChatRouteArgs.
          final args = ChatRouteArgs(
            conversationId: q['conversationId']?.trim().isNotEmpty == true
                ? q['conversationId']!.trim()
                : null,
            otherUserId: userId,
            hintDisplayName: q['userName'],
            hintAvatarUrl: q['userAvatar'],
          );
          return buildSlideTransition(
            context: context,
            state: state,
            child: ChatScreen(args: args),
          );
        },
      ),
      // In-app: /chat with ChatRouteArgs extra
      GoRoute(
        path: AppRoutes.chat,
        parentNavigatorKey: rootNavigatorKey,
        pageBuilder: (context, state) {
          // Support both typed ChatRouteArgs and legacy Map extra for call sites
          // not yet migrated. All new code should pass ChatRouteArgs.
          final extra = state.extra;
          final ChatRouteArgs args;
          if (extra is ChatRouteArgs) {
            args = extra;
          } else if (extra is Map<String, dynamic>) {
            final cid = extra['conversationId'] as String?;
            final uid = extra['otherUserId'] as String?;
            // Require at least one valid identifier.
            if ((cid == null || cid.isEmpty) && (uid == null || uid.isEmpty)) {
              return buildSlideTransition(
                context: context,
                state: state,
                child:
                    const SizedBox.shrink(), // invalid nav; should not happen
              );
            }
            args = ChatRouteArgs(
              conversationId: cid?.isNotEmpty == true ? cid : null,
              otherUserId: uid?.isNotEmpty == true ? uid : null,
              hintDisplayName: extra['userName'] as String?,
              hintAvatarUrl: extra['userAvatar'] as String?,
              shareContentId: extra['shareContentId'] as String?,
              shareProfileUserId: extra['shareProfileUserId'] as String?,
            );
          } else {
            return buildSlideTransition(
              context: context,
              state: state,
              child: const SizedBox.shrink(),
            );
          }
          return buildSlideTransition(
            context: context,
            state: state,
            child: ChatScreen(args: args),
          );
        },
      ),

      GoRoute(
        path: AppRoutes.addPost,
        parentNavigatorKey: rootNavigatorKey,
        pageBuilder: (context, state) {
          AddPostRouteArgs args = const AddPostRouteArgs();
          if (state.extra is AddPostRouteArgs) {
            args = state.extra as AddPostRouteArgs;
          } else if (state.extra is Map) {
            final map = state.extra as Map;
            args = AddPostRouteArgs(
              isPicker: map['isPicker'] ?? false,
              flowKind: PostFlowKind.normal,
              allowMultiSelect: map['allowMultiSelect'] ?? false,
              title: map['title'] as String?,
              initialSelectedIds:
                  (map['initialSelectedIds'] as List<dynamic>?)
                      ?.map((e) => e.toString())
                      .toList() ??
                  const [],
            );
          } else if (state.extra is bool) {
            args = AddPostRouteArgs(isPicker: state.extra as bool);
          }
          return buildSlideTransition(
            context: context,
            state: state,
            child: AddPostScreen(
              isPicker: args.isPicker,
              flowKind: args.flowKind,
              allowMultiSelect: args.allowMultiSelect,
              title: args.title,
              initialSelectedIds: args.initialSelectedIds,
            ),
          );
        },
      ),
      GoRoute(
        path: AppRoutes.editPost,
        parentNavigatorKey: rootNavigatorKey,
        pageBuilder: (context, state) {
          PostEditorRouteArgs? args;
          if (state.extra is PostEditorRouteArgs) {
            args = state.extra as PostEditorRouteArgs;
          } else if (state.extra is AssetEntity) {
            args = PostEditorRouteArgs(
              asset: state.extra as AssetEntity,
              flowKind: PostFlowKind.normal,
            );
          } else if (state.extra is Map) {
            final map = state.extra as Map;
            final asset = map['asset'] as AssetEntity?;
            if (asset != null) {
              args = PostEditorRouteArgs(
                asset: asset,
                flowKind: PostFlowKind.normal,
              );
            }
          }
          if (args == null) {
            return buildSlideTransition(
              context: context,
              state: state,
              child: _InvalidRouteScreen(
                message: AppLocalizations.of(context)!.couldNotOpenEditor,
              ),
            );
          }
          return buildSlideTransition(
            context: context,
            state: state,
            child: CreatePostVideoEditorScreen(args: args),
          );
        },
      ),
      GoRoute(
        path: AppRoutes.chooseThumbnail,
        parentNavigatorKey: rootNavigatorKey,
        pageBuilder: (context, state) {
          PostThumbnailRouteArgs? args;
          if (state.extra is PostThumbnailRouteArgs) {
            args = state.extra as PostThumbnailRouteArgs;
          } else if (state.extra is Map) {
            final map = state.extra as Map;
            final asset = map['asset'] as AssetEntity?;
            if (asset != null) {
              args = PostThumbnailRouteArgs(
                asset: asset,
                flowKind: PostFlowKind.normal,
                fromDescription: map['fromDescription'] == true,
              );
            }
          } else if (state.extra is AssetEntity) {
            args = PostThumbnailRouteArgs(
              asset: state.extra as AssetEntity,
              flowKind: PostFlowKind.normal,
            );
          }
          return buildSlideTransition(
            context: context,
            state: state,
            child: ChooseThumbnailScreen(args: args!),
          );
        },
      ),
      GoRoute(
        path: AppRoutes.exportAndAnalysisProgress,
        parentNavigatorKey: rootNavigatorKey,
        pageBuilder: (context, state) {
          PostExportAndAnalysisRouteArgs? args;
          if (state.extra is PostExportAndAnalysisRouteArgs) {
            args = state.extra as PostExportAndAnalysisRouteArgs;
          } else if (state.extra is Map) {
            final map = state.extra as Map;
            final asset = map['asset'] as AssetEntity?;
            if (asset != null) {
              args = PostExportAndAnalysisRouteArgs(
                asset: asset,
                flowKind: PostFlowKind.normal,
              );
            }
          } else if (state.extra is AssetEntity) {
            args = PostExportAndAnalysisRouteArgs(
              asset: state.extra as AssetEntity,
              flowKind: PostFlowKind.normal,
            );
          }
          return buildSlideTransition(
            context: context,
            state: state,
            child: ExportAndAnalysisProgressScreen(args: args!),
          );
        },
      ),
      GoRoute(
        path: AppRoutes.postLocationPicker,
        parentNavigatorKey: rootNavigatorKey,
        pageBuilder: (context, state) {
          final args = state.extra is SharedLocationPickerArgs
              ? (state.extra as SharedLocationPickerArgs).forMode(
                  SharedLocationPickerMode.post,
                )
              : const SharedLocationPickerArgs.post();
          return buildSlideTransition(
            context: context,
            state: state,
            child: PostLocationPickerScreen(args: args),
          );
        },
      ),
      GoRoute(
        path: AppRoutes.newPost,
        parentNavigatorKey: rootNavigatorKey,
        pageBuilder: (context, state) {
          PostDescriptionRouteArgs? args;
          if (state.extra is PostDescriptionRouteArgs) {
            args = state.extra as PostDescriptionRouteArgs;
          } else if (state.extra is Map) {
            final map = state.extra as Map;
            const flowKind = PostFlowKind.normal;
            final extra = map['extra'] ?? map;
            if (extra is VideoEditMetadata) {
              args = PostDescriptionRouteArgs.submit(
                metadata: extra,
                flowKind: flowKind,
              );
            } else if (extra is contentv1.Content) {
              args = PostDescriptionRouteArgs.editExisting(
                content: extra,
                flowKind: flowKind,
              );
            } else if (map['asset'] is AssetEntity) {
              args = PostDescriptionRouteArgs.descriptionFirst(
                asset: map['asset'] as AssetEntity,
                flowKind: flowKind,
              );
            }
          } else if (state.extra is contentv1.Content) {
            args = PostDescriptionRouteArgs.editExisting(
              content: state.extra as contentv1.Content,
            );
          } else if (state.extra is AssetEntity) {
            args = PostDescriptionRouteArgs.descriptionFirst(
              asset: state.extra as AssetEntity,
              flowKind: PostFlowKind.normal,
            );
          } else if (state.extra is VideoEditMetadata) {
            args = PostDescriptionRouteArgs.submit(
              metadata: state.extra as VideoEditMetadata,
              flowKind: PostFlowKind.normal,
            );
          }
          if (args == null) {
            return buildSlideTransition(
              context: context,
              state: state,
              child: _InvalidRouteScreen(
                message: AppLocalizations.of(context)!.couldNotOpenPostDetails,
              ),
            );
          }
          return buildSlideTransition(
            context: context,
            state: state,
            child: NewPostScreen(args: args),
          );
        },
      ),
      GoRoute(
        path: AppRoutes.videoPreview,
        parentNavigatorKey: rootNavigatorKey,
        pageBuilder: (context, state) {
          final path = VideoPreviewScreen.pathFromExtra(state.extra);
          return MaterialPage(
            key: state.pageKey,
            child: VideoPreviewScreen(filePath: path ?? ''),
          );
        },
      ),
    ],
    errorBuilder: (context, state) {
      final l10n = AppLocalizations.of(context);
      final message = l10n?.pageNotFound ?? 'Page not found';
      return Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(message),
              if (state.uri.path.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    state.uri.path,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
            ],
          ),
        ),
      );
    },
  );
  // Pause/play when route changes so feed video pauses for any overlay (inbox,
  // settings, etc.) without per-call-site logic. Use the leaf route's path from
  // the delegate so we see the top route even when pushed on the shell navigator.
  String? lastPath;
  void onRoutePathChanged() {
    if (isContentCommentSheetOpen) return;
    final config = router.routerDelegate.currentConfiguration;
    final topPath = config.lastOrNull?.matchedLocation ?? config.uri.path;
    if (lastPath == topPath) return;
    final pool = ref.read(globalVideoPlayerPoolProvider);
    playbackLifecycleCoordinator.onTopRouteChanged(
      pool: pool,
      ownerId: 'feed',
      currentPath: topPath,
      ownerPath: AppRoutes.takes,
      previousPath: lastPath,
      isCommentSheetOpen: isContentCommentSheetOpen,
      seekToStartOnOwnerResume: true,
    );
    lastPath = topPath;
  }

  router.routerDelegate.addListener(onRoutePathChanged);
  ref.onDispose(() => router.routerDelegate.removeListener(onRoutePathChanged));
  final initialConfig = router.routerDelegate.currentConfiguration;
  lastPath =
      initialConfig.lastOrNull?.matchedLocation ?? initialConfig.uri.path;
  return router;
});

/// True while the Takes tab (shell branch 1, /takes) is the visible surface.
/// This is the tab-visibility signal both Takes players (the authed feed and
/// the guest preview) must feed into [FullScreenVideoPlayer.isPoolOwnerVisible]
/// — an IndexedStack keeps hidden branches mounted with their route still
/// "current", so without it a player keeps playing behind other tabs.
final takesTabVisibleProvider = Provider<bool>((ref) {
  final path = ref.watch(currentRoutePathProvider);
  return ShellPathHolder.currentBranchIndex.value == 1 &&
      path == AppRoutes.takes;
});

/// Current top-level route path (e.g. /feed, /inbox). Uses the leaf route's
/// path so overlays pushed on the shell navigator are reflected.
final Provider<String> currentRoutePathProvider = Provider<String>((ref) {
  final router = ref.watch(appRouterProvider);
  final delegate = router.routerDelegate;
  void listener() {
    ref.invalidateSelf();
  }

  delegate.addListener(listener);
  ref.onDispose(() => delegate.removeListener(listener));
  final config = delegate.currentConfiguration;
  return config.lastOrNull?.matchedLocation ?? config.uri.path;
});

/// Observer that pauses feed video when a route is pushed and seeks + plays
/// when popping back to feed. getPath must return the leaf route path (top of
/// stack) so we only resume when the user is actually on feed, not when e.g.
/// popping from Chat back to Inbox (uri.path can still be /feed in that case).
class _FeedContentPauseObserver extends NavigatorObserver {
  _FeedContentPauseObserver({
    required this.ref,
    required this.getPath,
    required this.lifecycleCoordinator,
  });

  final Ref ref;
  final String Function() getPath;
  final PlaybackLifecycleCoordinator lifecycleCoordinator;

  /// Path of the route that was just pushed. In didPush the delegate's
  /// currentConfiguration may still reflect the previous route, so we use
  /// the pushed route's name (GoRouter sets it to the location) or defer.
  static String? _pathFromPushedRoute(Route<dynamic> route) {
    final name = route.settings.name;
    if (name == null || name.isEmpty) return null;
    return Uri.tryParse(name)?.path ?? name;
  }

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    if (isContentCommentSheetOpen) return;
    final path = _pathFromPushedRoute(route);
    if (path == null || path.isEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (isContentCommentSheetOpen) return;
        final p = getPath();
        lifecycleCoordinator.onTopRouteChanged(
          pool: ref.read(globalVideoPlayerPoolProvider),
          ownerId: 'feed',
          currentPath: p,
          ownerPath: AppRoutes.takes,
          isCommentSheetOpen: isContentCommentSheetOpen,
        );
      });
      return;
    }
    lifecycleCoordinator.onTopRouteChanged(
      pool: ref.read(globalVideoPlayerPoolProvider),
      ownerId: 'feed',
      currentPath: path,
      ownerPath: AppRoutes.takes,
      isCommentSheetOpen: isContentCommentSheetOpen,
    );
  }

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) {
    // Only resume when top route is feed (e.g. pop Inbox->Feed). Do not resume
    // when popping to another overlay (e.g. Chat->Inbox) — getPath uses leaf path.
    final topPath = getPath();
    lifecycleCoordinator.onTopRouteChanged(
      pool: ref.read(globalVideoPlayerPoolProvider),
      ownerId: 'feed',
      currentPath: topPath,
      ownerPath: AppRoutes.takes,
      previousPath: _pathFromPushedRoute(route),
      isCommentSheetOpen: isContentCommentSheetOpen,
      seekToStartOnOwnerResume: true,
    );
  }
}

class _AnalyticsRouteObserver extends NavigatorObserver {
  _AnalyticsRouteObserver({required this.getPath, this.onPath});

  final String Function() getPath;
  final void Function(String path)? onPath;

  Future<void> _logCurrentRoute() async {
    final path = getPath();
    await TelemetryService.instance.logScreenView(path);
    onPath?.call(path);
  }

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _logCurrentRoute();
    });
  }

  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _logCurrentRoute();
    });
  }

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _logCurrentRoute();
    });
  }
}

/// Runs at shell level so it stays mounted when switching tabs or when an
/// overlay (e.g. inbox) is on top. Pauses feed video when feed is not visible
/// and seeks to start + plays when feed becomes visible again.
class _FeedVisibilityPauseController extends ConsumerStatefulWidget {
  const _FeedVisibilityPauseController({
    required this.child,
    required this.lifecycleCoordinator,
  });

  final Widget child;
  final PlaybackLifecycleCoordinator lifecycleCoordinator;

  @override
  ConsumerState<_FeedVisibilityPauseController> createState() =>
      _FeedVisibilityPauseControllerState();
}

class _FeedVisibilityPauseControllerState
    extends ConsumerState<_FeedVisibilityPauseController> {
  bool? _wasFeedVisible; // null = not yet initialized
  bool _listenerAdded = false;
  bool _transitionScheduled = false;
  bool? _pendingWasVisible;
  bool? _pendingIsVisible;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_listenerAdded) {
      _listenerAdded = true;
      ShellPathHolder.currentBranchIndex.addListener(_onBranchIndexChanged);
    }
  }

  @override
  void dispose() {
    if (_listenerAdded) {
      ShellPathHolder.currentBranchIndex.removeListener(_onBranchIndexChanged);
    }
    super.dispose();
  }

  void _onBranchIndexChanged() {
    if (mounted) setState(() {});
  }

  void _scheduleVisibilityTransition() {
    if (_transitionScheduled) return;
    _transitionScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _transitionScheduled = false;
      if (!mounted) return;
      final wasVisible = _pendingWasVisible;
      final isVisible = _pendingIsVisible;
      _pendingWasVisible = null;
      _pendingIsVisible = null;
      if (wasVisible == null || isVisible == null || wasVisible == isVisible) {
        return;
      }
      widget.lifecycleCoordinator.onSurfaceVisibilityChanged(
        pool: ref.read(globalVideoPlayerPoolProvider),
        ownerId: 'feed',
        wasVisible: wasVisible,
        isVisible: isVisible,
        isCommentSheetOpen: isContentCommentSheetOpen,
        seekToStartOnResume: true,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    // Single source of Takes-tab visibility, shared with both Takes players.
    final isFeedVisible = ref.watch(takesTabVisibleProvider);

    final wasFeedVisible = _wasFeedVisible;
    if (wasFeedVisible == null) {
      _wasFeedVisible = isFeedVisible;
    } else if (isFeedVisible != wasFeedVisible) {
      _pendingWasVisible = wasFeedVisible;
      _pendingIsVisible = isFeedVisible;
      _scheduleVisibilityTransition();
      _wasFeedVisible = isFeedVisible;
    }

    return widget.child;
  }
}
