import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'shell_path_holder.dart';

/// Custom back button dispatcher that implements shell navigation behavior:
/// - On home: double-tap to exit
/// - On other shell roots (takes, bookings, account): navigate to home
/// - On nested routes: normal pop behavior
class AppBackButtonDispatcher extends RootBackButtonDispatcher {
  AppBackButtonDispatcher({
    required this.getRouter,
    required this.onShowExitSnackbar,
    required this.onRequestExit,
  });

  /// Callback to get the current GoRouter instance
  final GoRouter Function() getRouter;

  /// Callback to show "tap again to exit" snackbar
  final VoidCallback onShowExitSnackbar;

  /// Callback to start app shutdown and exit.
  final Future<void> Function() onRequestExit;

  // Double-tap to exit state
  DateTime? _lastBackTime;
  Timer? _exitTimer;
  static const Duration _exitTimeout = Duration(seconds: 2);

  // Shell root paths (ViHi client tabs)
  static const Set<String> _shellRootPaths = {
    '/home',
    '/takes',
    '/bookings',
    '/account',
  };

  @override
  Future<bool> didPopRoute() async {
    final router = getRouter();

    // DEBUG: confirm back is reaching our dispatcher
    debugPrint('[Back] didPopRoute called');

    // Always attempt a GUARDED pop via Navigator first so route-level
    // PopScope/WillPopScope (discard confirmations, cleanup) can run.
    //
    // IMPORTANT: Do NOT rely on router.canPop() here. With StatefulShellRoute
    // (indexedStack), router.canPop() can be true even at tab roots, which
    // would bypass the shell-root back behavior (double-tap exit / go-to-feed).
    final nav = router.routerDelegate.navigatorKey.currentState;
    final navCanPop = nav?.canPop() ?? false;
    final didPop = await nav?.maybePop() ?? false;

    debugPrint('[Back] navCanPop=$navCanPop, didPop=$didPop');

    // If a pop happened, we're done.
    if (didPop) {
      debugPrint('[Back] pop consumed, returning true');
      return true;
    }

    // If Navigator reported it could pop but didn't (PopScope canPop=false),
    // the route still handled the back gesture (e.g. showed a confirm dialog).
    if (navCanPop) {
      debugPrint(
        '[Back] nav could pop but did not (e.g. PopScope), returning true',
      );
      return true;
    }

    // We're at a root. If the current router path is a non-shell route
    // (for example /v/:videoId deep-link overlay), treat that as active first.
    // Otherwise prefer path from shell builder, then fallback to router config.
    final holderPath = ShellPathHolder.currentPath ?? '';
    final config = router.routerDelegate.currentConfiguration;
    final configPath = _normalizePath(config.uri.path);
    String path;

    if (configPath.isNotEmpty &&
        configPath != '/' &&
        !_shellRootPaths.contains(configPath)) {
      path = configPath;
    } else {
      path = _normalizePath(holderPath);
      if (path.isEmpty || path == '/') {
        path = configPath;
      }
      if (path.isEmpty && config.matches.isNotEmpty) {
        final topMatch = config.matches.last;
        path = _normalizePath(topMatch.matchedLocation);
      }
      if (path.isEmpty && config.uri.pathSegments.isNotEmpty) {
        path = '/${config.uri.pathSegments.first}';
      }
    }

    debugPrint(
      '[Back] at root: ShellPathHolder.currentPath="$holderPath", '
      'config.uri.path="${config.uri.path}", resolved path="$path"',
    );

    // Only intercept on shell tab roots
    if (!_shellRootPaths.contains(path)) {
      debugPrint(
        '[Back] path "$path" not in shell roots, delegating to super.didPopRoute()',
      );
      if (router.canPop()) {
        router.pop();
        return true;
      }
      final fallbackShellPath = _normalizePath(holderPath);
      if (_shellRootPaths.contains(fallbackShellPath)) {
        router.go(fallbackShellPath);
        return true;
      }
      return super.didPopRoute();
    }

    // On home root: double-tap to exit
    if (path == '/home') {
      final now = DateTime.now();
      final withinWindow =
          _lastBackTime != null &&
          now.difference(_lastBackTime!).inMilliseconds <=
              _exitTimeout.inMilliseconds;

      if (withinWindow) {
        debugPrint('[Back] home root: second tap within window -> exiting');
        _exitTimer?.cancel();
        unawaited(onRequestExit());
        return true;
      }

      debugPrint('[Back] home root: first tap -> showing exit snackbar');
      _lastBackTime = now;
      onShowExitSnackbar();

      _exitTimer?.cancel();
      _exitTimer = Timer(_exitTimeout, () {
        _lastBackTime = null;
      });
      return true;
    }

    // On takes/bookings/account root: go to home
    debugPrint('[Back] shell root "$path" -> router.go(/home)');
    router.go('/home');
    return true;
  }

  static String _normalizePath(String path) {
    if (path.endsWith('/') && path.length > 1) {
      return path.substring(0, path.length - 1);
    }
    return path;
  }

  /// Call this when disposing to clean up timers
  void dispose() {
    _exitTimer?.cancel();
  }
}
