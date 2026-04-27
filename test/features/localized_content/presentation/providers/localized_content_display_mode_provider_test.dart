import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vihi/features/localized_content/domain/localized_content_display_mode.dart';
import 'package:vihi/features/localized_content/presentation/providers/localized_content_display_mode_provider.dart';

void main() {
  ProviderContainer buildContainer(_FakeDisplayModeStore store) {
    final container = ProviderContainer(
      overrides: [
        localizedContentDisplayModeStoreProvider.overrideWithValue(store),
      ],
    );
    addTearDown(container.dispose);
    return container;
  }

  test('defaults to translated when no preference exists', () async {
    final container = buildContainer(_FakeDisplayModeStore());

    final mode = await container.read(
      localizedContentDisplayModeProvider.future,
    );

    expect(mode, LocalizedContentDisplayMode.translated);
  });

  test('persists original and reloads it', () async {
    final store = _FakeDisplayModeStore();
    final container = buildContainer(store);

    await container
        .read(localizedContentDisplayModeProvider.notifier)
        .setMode(LocalizedContentDisplayMode.original);

    expect(store.rawValue, 'original');

    final reloaded = buildContainer(store);
    final mode = await reloaded.read(
      localizedContentDisplayModeProvider.future,
    );

    expect(mode, LocalizedContentDisplayMode.original);
  });

  test('invalid stored value falls back to translated', () async {
    final container = buildContainer(_FakeDisplayModeStore(rawValue: 'banana'));

    final mode = await container.read(
      localizedContentDisplayModeProvider.future,
    );

    expect(mode, LocalizedContentDisplayMode.translated);
  });
}

class _FakeDisplayModeStore implements LocalizedContentDisplayModeStore {
  _FakeDisplayModeStore({this.rawValue});

  String? rawValue;

  @override
  Future<LocalizedContentDisplayMode> load() async {
    return LocalizedContentDisplayMode.fromStorageValue(rawValue);
  }

  @override
  Future<void> save(LocalizedContentDisplayMode mode) async {
    rawValue = mode.storageValue;
  }
}
