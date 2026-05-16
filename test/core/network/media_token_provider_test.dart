import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vihi/core/cache/app_media_cache_manager.dart';
import 'package:vihi/core/network/media_token_provider.dart';
import 'package:vihi/core/storage/auth_storage.dart';

class _FakeAuthStorage extends AuthStorage {
  _FakeAuthStorage() : super(const FlutterSecureStorage());

  @override
  Future<String?> getMediaToken() async => null;
}

void main() {
  tearDown(() {
    MediaTokenAccessor.currentToken = null;
  });

  test('clear resets provider state and media token accessor', () {
    final container = ProviderContainer(
      overrides: [authStorageProvider.overrideWithValue(_FakeAuthStorage())],
    );
    addTearDown(container.dispose);

    final notifier = container.read(mediaTokenProvider.notifier);
    notifier.setToken('token-123');

    expect(container.read(mediaTokenProvider), 'token-123');
    expect(MediaTokenAccessor.currentToken, 'token-123');

    notifier.clear();

    expect(container.read(mediaTokenProvider), isNull);
    expect(MediaTokenAccessor.currentToken, isNull);
  });

  test('setToken does not notify listeners when token is unchanged', () {
    final container = ProviderContainer(
      overrides: [authStorageProvider.overrideWithValue(_FakeAuthStorage())],
    );
    addTearDown(container.dispose);

    var notifications = 0;
    final subscription = container.listen<String?>(
      mediaTokenProvider,
      (_, _) => notifications++,
    );
    addTearDown(subscription.close);

    final notifier = container.read(mediaTokenProvider.notifier);
    notifier.setToken('token-123');
    notifier.setToken('token-123');

    expect(notifications, 1);
    expect(container.read(mediaTokenProvider), 'token-123');
    expect(MediaTokenAccessor.currentToken, 'token-123');
  });
}
