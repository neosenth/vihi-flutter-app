import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/db/app_database.dart';
import '../../domain/localized_content_display_mode.dart';

abstract interface class LocalizedContentDisplayModeStore {
  Future<LocalizedContentDisplayMode> load();
  Future<void> save(LocalizedContentDisplayMode mode);
}

class DriftLocalizedContentDisplayModeStore
    implements LocalizedContentDisplayModeStore {
  const DriftLocalizedContentDisplayModeStore();

  static const preferenceKey = 'localized_content_display_mode';

  @override
  Future<LocalizedContentDisplayMode> load() async {
    final entry = await appDatabaseSingleton.preferencesDao.getEntry(
      preferenceKey,
    );
    return LocalizedContentDisplayMode.fromStorageValue(entry?.stringValue);
  }

  @override
  Future<void> save(LocalizedContentDisplayMode mode) {
    return appDatabaseSingleton.preferencesDao.setString(
      preferenceKey,
      mode.storageValue,
    );
  }
}

final localizedContentDisplayModeStoreProvider =
    Provider<LocalizedContentDisplayModeStore>(
      (ref) => const DriftLocalizedContentDisplayModeStore(),
    );

final localizedContentDisplayModeProvider =
    AsyncNotifierProvider<
      LocalizedContentDisplayModeNotifier,
      LocalizedContentDisplayMode
    >(LocalizedContentDisplayModeNotifier.new);

final localizedContentDisplayModeValueProvider =
    Provider<LocalizedContentDisplayMode>((ref) {
      return ref.watch(localizedContentDisplayModeProvider).value ??
          LocalizedContentDisplayMode.translated;
    });

class LocalizedContentDisplayModeNotifier
    extends AsyncNotifier<LocalizedContentDisplayMode> {
  @override
  Future<LocalizedContentDisplayMode> build() async {
    try {
      return await ref.read(localizedContentDisplayModeStoreProvider).load();
    } catch (_) {
      return LocalizedContentDisplayMode.translated;
    }
  }

  Future<void> setMode(LocalizedContentDisplayMode mode) async {
    state = AsyncData(mode);
    try {
      await ref.read(localizedContentDisplayModeStoreProvider).save(mode);
    } catch (_) {
      // Keep the in-memory choice usable even if persistence is temporarily
      // unavailable; the next app launch will safely fall back to translated.
    }
  }

  Future<void> toggle() {
    final current = state.value ?? LocalizedContentDisplayMode.translated;
    final next = current.showOriginal
        ? LocalizedContentDisplayMode.translated
        : LocalizedContentDisplayMode.original;
    return setMode(next);
  }
}
