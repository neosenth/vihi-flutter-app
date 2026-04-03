import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vihi/core/services/app_shutdown_coordinator.dart';

void main() {
  final coordinator = AppShutdownCoordinator.instance;

  setUp(coordinator.resetForTest);
  tearDown(coordinator.resetForTest);

  test('beginExit transitions once and reuses the in-flight future', () async {
    var beforeExitCalls = 0;
    var exitCalls = 0;
    final exitCompleter = Completer<void>();

    final first = coordinator.beginExit(
      beforeExit: () async {
        beforeExitCalls++;
      },
      exitApp: () async {
        exitCalls++;
        await exitCompleter.future;
      },
    );

    expect(coordinator.state, AppShutdownState.exitRequested);

    final second = coordinator.beginExit(
      beforeExit: () async {
        beforeExitCalls++;
      },
      exitApp: () async {
        exitCalls++;
      },
    );

    expect(identical(first, second), isTrue);
    expect(beforeExitCalls, 1);
    await Future<void>.delayed(Duration.zero);
    expect(exitCalls, 1);

    exitCompleter.complete();
    await first;

    expect(beforeExitCalls, 1);
    expect(exitCalls, 1);
    expect(coordinator.state, AppShutdownState.exitRequested);
  });

  test('lifecycle detached marks the coordinator as detached', () {
    expect(coordinator.state, AppShutdownState.running);

    coordinator.onAppLifecycleStateChanged(AppLifecycleState.paused);
    expect(coordinator.state, AppShutdownState.running);

    coordinator.onAppLifecycleStateChanged(AppLifecycleState.detached);
    expect(coordinator.state, AppShutdownState.detached);
    expect(coordinator.isDetached, isTrue);
  });
}
