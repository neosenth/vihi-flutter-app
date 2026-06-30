import 'package:fixnum/fixnum.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vihi/core/storage/auth_storage.dart';
import 'package:vihi/features/cart/application/cart_controller.dart';
import 'package:vihi/features/cart/data/cart_repository.dart';
import 'package:vihi/features/cart/domain/cart_item.dart';
import 'package:vihi/shared/providers/auth_state_provider.dart';
import 'package:vihi_api/user/v1/user.pb.dart';

/// In-memory stand-in for the server cart. Records call order so we can assert
/// serialization, and dedupes by slot like the real handler.
class _FakeCartRepo implements CartRepository {
  final List<CartItem> server = [];
  final List<String> calls = [];

  @override
  Future<List<CartItem>> getCart({bool validate = false}) async {
    calls.add('getCart');
    return List.of(server);
  }

  @override
  Future<List<CartItem>> add(CartItem it) async {
    calls.add('add:${it.lineId}');
    final dup = server.any(
      (e) =>
          e.providerId == it.providerId &&
          e.packageId == it.packageId &&
          e.scheduledStart == it.scheduledStart,
    );
    if (!dup) server.add(it);
    return List.of(server);
  }

  @override
  Future<List<CartItem>> remove(String cartLineId) async {
    calls.add('remove:$cartLineId');
    server.removeWhere((e) => e.lineId == cartLineId);
    return List.of(server);
  }

  @override
  Future<List<CartItem>> updateSlot(
    String cartLineId,
    Int64 scheduledStart,
    String slotLabel,
  ) async {
    calls.add('updateSlot:$cartLineId');
    final idx = server.indexWhere((e) => e.lineId == cartLineId);
    if (idx >= 0) {
      server[idx] = server[idx].copyWith(
        scheduledStart: scheduledStart,
        slotLabel: slotLabel,
      );
    }
    return List.of(server);
  }

  @override
  Future<List<CartItem>> clear({String providerId = ''}) async {
    calls.add('clear:$providerId');
    if (providerId.isEmpty) {
      server.clear();
    } else {
      server.removeWhere((e) => e.providerId == providerId);
    }
    return List.of(server);
  }
}

class _AuthedNotifier extends AuthStateNotifier {
  @override
  Future<AuthState> build() async => AuthState(
    status: AuthStatus.authenticated,
    onboardingCompleted: true,
    user: User(id: 'u1', username: 'u'),
  );
}

class _NullSecureStorage extends FlutterSecureStorage {
  @override
  Future<String?> read({
    required String key,
    AppleOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    AppleOptions? mOptions,
    WindowsOptions? wOptions,
  }) async => null;

  @override
  Future<void> delete({
    required String key,
    AppleOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    AppleOptions? mOptions,
    WindowsOptions? wOptions,
  }) async {}
}

CartItem _item(String pkg, int slot) => CartItem(
  providerId: 'p1',
  providerName: 'Pro',
  providerAvatarUrl: '',
  packageId: pkg,
  subcategoryId: 's1',
  title: pkg,
  priceMinor: 1000,
  durationMinutes: 60,
  scheduledStart: Int64(slot),
  slotLabel: 'slot$slot',
);

/// Drains microtasks + zero-delay timers (the controller's serialized write
/// queue chains several) without a widget binding.
Future<void> _settle() async {
  for (var i = 0; i < 12; i++) {
    await Future<void>.delayed(Duration.zero);
  }
}

Future<ProviderContainer> _bootContainer(_FakeCartRepo repo) async {
  final container = ProviderContainer(
    overrides: [
      authStateProvider.overrideWith(_AuthedNotifier.new),
      cartRepositoryProvider.overrideWithValue(repo),
      secureStorageProvider.overrideWithValue(_NullSecureStorage()),
    ],
  );
  // Keep the cart alive and let auth resolve + the authenticated hydrate run.
  container.listen(cartProvider, (_, _) {}, fireImmediately: true);
  await container.read(authStateProvider.future);
  await _settle();
  return container;
}

void main() {
  test('add is optimistic and the server snapshot is adopted', () async {
    final repo = _FakeCartRepo();
    final container = await _bootContainer(repo);
    addTearDown(container.dispose);

    container.read(cartProvider.notifier).add(_item('hair', 100));
    // Optimistic: visible before the server round-trip settles.
    expect(container.read(cartProvider).length, 1);

    await _settle();
    expect(container.read(cartProvider).length, 1);
    expect(repo.server.length, 1);
    expect(repo.calls.where((c) => c.startsWith('add:')).length, 1);
  });

  test(
    'a remove followed immediately by an add is serialized and not clobbered',
    () async {
      final repo = _FakeCartRepo();
      final container = await _bootContainer(repo);
      addTearDown(container.dispose);

      final notifier = container.read(cartProvider.notifier);
      notifier.add(_item('hair', 100));
      await _settle();
      final hairLineId = container.read(cartProvider).single.lineId;

      // Back-to-back: remove hair, then add nails — no await between.
      notifier.removeLine(hairLineId);
      notifier.add(_item('nails', 200));
      await _settle();

      // The remove's empty reply must NOT have clobbered the later add.
      final ids = container.read(cartProvider).map((e) => e.packageId).toList();
      expect(ids, ['nails']);
      expect(repo.server.map((e) => e.packageId), ['nails']);
      // Server calls applied in order: the remove ran before the add.
      final removeIdx = repo.calls.indexWhere((c) => c.startsWith('remove:'));
      final addNailsIdx = repo.calls.lastIndexWhere((c) => c.startsWith('add:'));
      expect(removeIdx, lessThan(addNailsIdx));
    },
  );

  test('clear empties the cart locally and on the server', () async {
    final repo = _FakeCartRepo();
    final container = await _bootContainer(repo);
    addTearDown(container.dispose);

    final notifier = container.read(cartProvider.notifier);
    notifier.add(_item('hair', 100));
    notifier.add(_item('nails', 200));
    await _settle();
    expect(container.read(cartProvider).length, 2);

    notifier.clear();
    expect(container.read(cartProvider), isEmpty); // optimistic
    await _settle();
    expect(repo.server, isEmpty);
    expect(repo.calls, contains('clear:'));
  });
}
