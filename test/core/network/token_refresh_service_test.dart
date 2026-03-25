import 'dart:async';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vihi/core/network/token_refresh_service.dart';
import 'package:vihi/core/storage/auth_storage.dart';

class _FakeAuthStorage extends AuthStorage {
  _FakeAuthStorage() : super(const FlutterSecureStorage());

  bool clearAllCalled = false;

  @override
  Future<void> clearAll() async {
    clearAllCalled = true;
  }
}

void main() {
  test('logout awaits callback and does not clear storage directly', () async {
    final storage = _FakeAuthStorage();
    final logoutCompleter = Completer<void>();
    final service = TokenRefreshService(
      storage: storage,
      getTransport: () => throw UnimplementedError(),
      onLogout: () => logoutCompleter.future,
    );

    var completed = false;
    final future = service.logout().then((_) => completed = true);

    await Future<void>.delayed(Duration.zero);
    expect(completed, isFalse);
    expect(storage.clearAllCalled, isFalse);

    logoutCompleter.complete();
    await future;

    expect(completed, isTrue);
    expect(storage.clearAllCalled, isFalse);
  });
}
