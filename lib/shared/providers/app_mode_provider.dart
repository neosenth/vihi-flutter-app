import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vihi_api/user/v1/user.pb.dart' as userv1;

import '../../core/db/app_database.dart';
import '../../features/profile/presentation/providers/current_user_profile_provider.dart';

/// The two role-aware surfaces of the one ViHi account. Every account is a
/// client by default; the provider facet is unlocked by become-a-provider
/// onboarding (provider_status = LIVE). This is the *selected* display mode,
/// NOT a mutually-exclusive role — one account holds both facets (§5A.2/§5A.3).
enum AppMode {
  client,
  provider;

  String get storageValue => this == AppMode.provider ? 'provider' : 'client';

  static AppMode fromStorageValue(String? value) =>
      value == 'provider' ? AppMode.provider : AppMode.client;
}

/// Whether the current user may use provider mode at all: they must hold a LIVE
/// provider facet. Suspended/onboarding/none providers stay client-only.
final isLiveProviderProvider = Provider<bool>((ref) {
  final user = ref.watch(currentUserProfileProvider).asData?.value;
  if (user == null || !user.isProvider) return false;
  return user.providerProfile.status ==
      userv1.ProviderStatus.PROVIDER_STATUS_LIVE;
});

/// The mode the UI should actually render. It is the persisted *selected* mode,
/// clamped to client whenever the user can't (or no longer can) use provider
/// mode — so a demoted/suspended provider silently falls back to client.
final effectiveAppModeProvider = Provider<AppMode>((ref) {
  final selected = ref.watch(appModeProvider).asData?.value ?? AppMode.client;
  final canPro = ref.watch(isLiveProviderProvider);
  return (selected == AppMode.provider && canPro)
      ? AppMode.provider
      : AppMode.client;
});

/// The user's *selected* mode, persisted to Drift prefs (same store as
/// FirstUseIntent). Default client. Gating + auto-revert live in
/// [effectiveAppModeProvider]; this just remembers the choice.
final appModeProvider = AsyncNotifierProvider<AppModeNotifier, AppMode>(
  AppModeNotifier.new,
);

class AppModeNotifier extends AsyncNotifier<AppMode> {
  static const _modeKey = 'app_mode.v1.selected_mode';

  @override
  Future<AppMode> build() async {
    final entry = await ref
        .read(appDatabaseProvider)
        .preferencesDao
        .getEntry(_modeKey);
    return AppMode.fromStorageValue(entry?.stringValue);
  }

  /// Persists and applies the selected mode. Switching back to the home tab and
  /// invalidating mode-dependent surfaces is handled by the caller (the mode
  /// switch widget) so this stays a pure state+persistence operation.
  Future<void> setMode(AppMode mode) async {
    if (state.asData?.value == mode) return;
    state = AsyncData(mode);
    await ref
        .read(appDatabaseProvider)
        .preferencesDao
        .setString(_modeKey, mode.storageValue);
  }
}
