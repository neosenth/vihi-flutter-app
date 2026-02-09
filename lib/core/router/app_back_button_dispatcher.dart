import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

/// Custom back button dispatcher that implements shell navigation behavior:
/// - On feed: double-tap to exit
/// - On other shell roots (search, alerts, profile): navigate to feed
/// - On nested routes: normal pop behavior
class AppBackButtonDispatcher extends RootBackButtonDispatcher {
  AppBackButtonDispatcher({
    required this.getRouter,
    required this.onShowExitSnackbar,
  });

  /// Callback to get the current GoRouter instance
  final GoRouter Function() getRouter;

  /// Callback to show "tap again to exit" snackbar
  final VoidCallback onShowExitSnackbar;

  // Double-tap to exit state
  DateTime? _lastBackTime;
  Timer? _exitTimer;
  static const Duration _exitTimeout = Duration(seconds: 2);

  // Shell root paths
  static const Set<String> _shellRootPaths = {
    '/feed',
    '/search',
    '/alerts',
    '/profile',
  };

  @override
  Future<bool> didPopRoute() async {
    final router = getRouter();

    // If there is a stack to pop (inbox, chat, viewProfile, settings, etc.),
    // always attempt a GUARDED pop first so route-level PopScope/WillPopScope
    // (discard confirmations, cleanup) can run.
    //
    // Important: using router.pop() here bypasses guards, because it is an
    // imperative pop (similar to Navigator.pop) rather than Navigator.maybePop.
    if (router.canPop()) {
      final nav = router.routerDelegate.navigatorKey.currentState;
      final didPop = await nav?.maybePop() ?? false;

      // If a route existed but refused to pop (PopScope canPop=false),
      // it still handled the back gesture (e.g. showed a confirm dialog).
      return didPop || router.canPop();
    }

    // We're at a root. Use topmost match for path (uri.path can be shell path when overlays exist).
    final config = router.routerDelegate.currentConfiguration;
    final topMatch = config.matches.isNotEmpty ? config.matches.last : null;
    final rawPath = topMatch?.matchedLocation ?? config.uri.path;
    final path = _normalizePath(rawPath);

    // Only intercept on shell tab roots
    if (!_shellRootPaths.contains(path)) {
      return super.didPopRoute();
    }

    // On feed root: double-tap to exit
    if (path == '/feed') {
      final now = DateTime.now();
      final withinWindow =
          _lastBackTime != null &&
          now.difference(_lastBackTime!).inMilliseconds <=
              _exitTimeout.inMilliseconds;

      if (withinWindow) {
        _exitTimer?.cancel();
        SystemNavigator.pop();
        return true;
      }

      _lastBackTime = now;
      onShowExitSnackbar();

      _exitTimer?.cancel();
      _exitTimer = Timer(_exitTimeout, () {
        _lastBackTime = null;
      });
      return true;
    }

    // On search/alerts/profile root: go to feed
    router.go('/feed');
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
