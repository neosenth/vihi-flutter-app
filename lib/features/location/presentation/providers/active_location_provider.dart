import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vihi_api/user/v1/user.connect.client.dart';
import 'package:vihi_api/user/v1/user.pb.dart' as userv1;

import '../../../../core/network/api_client.dart';
import '../../data/active_location_repository.dart';

final activeLocationProvider =
    AsyncNotifierProvider<ActiveLocationNotifier, ActiveLocationState>(
      ActiveLocationNotifier.new,
    );

/// True while the first-launch location choice has not yet been made (drives the
/// router gate to `/select-city`).
final locationChoicePendingProvider = Provider<bool>((ref) {
  final state = ref.watch(activeLocationProvider).asData?.value;
  return state?.isPending ?? false;
});

class ActiveLocationNotifier extends AsyncNotifier<ActiveLocationState> {
  @override
  Future<ActiveLocationState> build() {
    return ref.read(activeLocationRepositoryProvider).load();
  }

  /// Set the active location and mark the gate satisfied.
  Future<void> setActive(ActiveLocation location) async {
    await ref.read(activeLocationRepositoryProvider).setActive(location);
    state = AsyncData(
      ActiveLocationState(choiceSeen: true, active: location),
    );
  }

  /// Reset (used for debug / sign-out flows).
  Future<void> reset() async {
    state = const AsyncLoading();
    await ref.read(activeLocationRepositoryProvider).clear();
    state = const AsyncData(ActiveLocationState.initial);
  }
}

/// Active serviceable cities for the first-launch city picker. Returns empty on
/// error so the screen can still offer "use current location".
final servedAreasProvider =
    FutureProvider.autoDispose<List<userv1.ServedArea>>((ref) async {
      try {
        final res = await UserServiceClient(
          ref.watch(transportProvider),
        ).listServedAreas(userv1.ListServedAreasRequest());
        return res.areas;
      } catch (_) {
        return const [];
      }
    });
