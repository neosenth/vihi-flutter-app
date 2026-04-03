import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

enum AppShutdownState { running, exitRequested, detached }

class AppShutdownCoordinator extends ChangeNotifier {
  AppShutdownCoordinator._();

  static final AppShutdownCoordinator instance = AppShutdownCoordinator._();

  final Map<Object, FutureOr<void> Function()> _shutdownHooks =
      <Object, FutureOr<void> Function()>{};

  AppShutdownState _state = AppShutdownState.running;
  Future<void>? _exitFuture;
  Future<void> Function()? _exitRequestHandler;

  AppShutdownState get state => _state;
  bool get isShuttingDown => _state != AppShutdownState.running;
  bool get isDetached => _state == AppShutdownState.detached;

  void configureExitRequestHandler(Future<void> Function() handler) {
    _exitRequestHandler = handler;
  }

  void clearExitRequestHandler() {
    _exitRequestHandler = null;
  }

  Future<void> requestAppExit() async {
    if (_exitFuture != null) {
      await _exitFuture!;
      return;
    }
    final handler = _exitRequestHandler;
    if (handler == null) return;
    await handler();
  }

  Future<void> beginExit({
    required Future<void> Function() beforeExit,
    required Future<void> Function() exitApp,
  }) {
    if (_exitFuture != null) {
      return _exitFuture!;
    }
    _exitFuture = _runExit(beforeExit: beforeExit, exitApp: exitApp);
    return _exitFuture!;
  }

  Future<void> _runExit({
    required Future<void> Function() beforeExit,
    required Future<void> Function() exitApp,
  }) async {
    if (_state == AppShutdownState.detached) {
      return;
    }
    _setState(AppShutdownState.exitRequested);
    try {
      await beforeExit();
    } finally {
      if (_state != AppShutdownState.detached) {
        await exitApp();
      }
    }
  }

  void onAppLifecycleStateChanged(AppLifecycleState state) {
    if (state == AppLifecycleState.detached) {
      markDetached();
    }
  }

  void markDetached() {
    _setState(AppShutdownState.detached);
  }

  void registerShutdownHook(
    Object token,
    FutureOr<void> Function() callback,
  ) {
    if (_state == AppShutdownState.detached) {
      return;
    }
    _shutdownHooks[token] = callback;
  }

  void unregisterShutdownHook(Object token) {
    _shutdownHooks.remove(token);
  }

  Future<void> runShutdownHooks() async {
    final callbacks = List<FutureOr<void> Function()>.from(
      _shutdownHooks.values,
    );
    for (final callback in callbacks) {
      try {
        await Future<void>.sync(callback);
      } catch (error, stackTrace) {
        debugPrint(
          '[AppShutdownCoordinator] shutdown hook failed: $error\n$stackTrace',
        );
      }
    }
  }

  @visibleForTesting
  void resetForTest() {
    _shutdownHooks.clear();
    _exitFuture = null;
    _exitRequestHandler = null;
    _setState(AppShutdownState.running);
  }

  void _setState(AppShutdownState nextState) {
    if (_state == nextState) {
      return;
    }
    _state = nextState;
    notifyListeners();
  }
}

final appShutdownCoordinatorProvider = Provider<AppShutdownCoordinator>((ref) {
  return AppShutdownCoordinator.instance;
});
