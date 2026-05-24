import 'dart:async';

import 'package:connectivity_plus_platform_interface/connectivity_plus_platform_interface.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vihi/core/network/network_recovery_notifier.dart';

class _FakeConnectivityPlatform extends ConnectivityPlatform {
  _FakeConnectivityPlatform(this._current);

  List<ConnectivityResult> _current;
  final StreamController<List<ConnectivityResult>> _controller =
      StreamController<List<ConnectivityResult>>.broadcast();

  @override
  Future<List<ConnectivityResult>> checkConnectivity() async => _current;

  @override
  Stream<List<ConnectivityResult>> get onConnectivityChanged =>
      _controller.stream;

  void emit(List<ConnectivityResult> results) {
    _current = results;
    _controller.add(results);
  }

  Future<void> dispose() => _controller.close();
}

void main() {
  late ConnectivityPlatform originalPlatform;
  late _FakeConnectivityPlatform fakePlatform;

  setUp(() {
    originalPlatform = ConnectivityPlatform.instance;
    fakePlatform = _FakeConnectivityPlatform(const <ConnectivityResult>[
      ConnectivityResult.wifi,
    ]);
    ConnectivityPlatform.instance = fakePlatform;
  });

  tearDown(() async {
    ConnectivityPlatform.instance = originalPlatform;
    await fakePlatform.dispose();
  });

  test('does not show offline for transient none events', () async {
    final service = NetworkRecoveryService(
      offlineConfirmationDelay: const Duration(milliseconds: 30),
      reachableGracePeriod: Duration.zero,
    );
    addTearDown(service.dispose);

    await Future<void>.delayed(Duration.zero);
    expect(service.isOfflineNotifier.value, isFalse);

    fakePlatform.emit(const <ConnectivityResult>[ConnectivityResult.none]);
    await Future<void>.delayed(const Duration(milliseconds: 10));
    fakePlatform.emit(const <ConnectivityResult>[ConnectivityResult.wifi]);
    await Future<void>.delayed(const Duration(milliseconds: 40));

    expect(service.isOfflineNotifier.value, isFalse);
  });

  test('successful API reachability suppresses stale offline hints', () async {
    final service = NetworkRecoveryService(
      offlineConfirmationDelay: const Duration(milliseconds: 10),
      reachableGracePeriod: const Duration(milliseconds: 80),
    );
    addTearDown(service.dispose);

    await Future<void>.delayed(Duration.zero);
    fakePlatform.emit(const <ConnectivityResult>[ConnectivityResult.none]);
    await Future<void>.delayed(const Duration(milliseconds: 5));
    service.markReachable();
    await Future<void>.delayed(const Duration(milliseconds: 40));

    expect(service.isOfflineNotifier.value, isFalse);
  });

  test('emits restored after confirmed offline state returns online', () async {
    final service = NetworkRecoveryService(
      offlineConfirmationDelay: const Duration(milliseconds: 10),
      reachableGracePeriod: Duration.zero,
    );
    addTearDown(service.dispose);

    var restoredCount = 0;
    final sub = service.onConnectivityRestored.listen((_) => restoredCount++);
    addTearDown(sub.cancel);

    await Future<void>.delayed(Duration.zero);
    fakePlatform.emit(const <ConnectivityResult>[ConnectivityResult.none]);
    await Future<void>.delayed(const Duration(milliseconds: 30));
    expect(service.isOfflineNotifier.value, isTrue);

    fakePlatform.emit(const <ConnectivityResult>[ConnectivityResult.mobile]);
    await Future<void>.delayed(Duration.zero);

    expect(service.isOfflineNotifier.value, isFalse);
    expect(restoredCount, 1);
  });
}
