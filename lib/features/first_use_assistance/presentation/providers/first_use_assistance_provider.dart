import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/first_use_assistance_repository.dart';
import '../../domain/first_use_intent.dart';

final firstUseAssistanceProvider =
    AsyncNotifierProvider<FirstUseAssistanceNotifier, FirstUseAssistanceState>(
      FirstUseAssistanceNotifier.new,
    );

final firstUseChoicePendingProvider = Provider<bool>((ref) {
  final state = ref.watch(firstUseAssistanceProvider).asData?.value;
  return state?.isPending ?? false;
});

class FirstUseAssistanceNotifier
    extends AsyncNotifier<FirstUseAssistanceState> {
  @override
  Future<FirstUseAssistanceState> build() {
    return ref.read(firstUseAssistanceRepositoryProvider).load();
  }

  Future<void> selectIntent(FirstUseIntent intent) async {
    state = AsyncData(
      FirstUseAssistanceState(
        roleChoiceSeen: true,
        selectedIntent: intent,
        clientIntroSeen: state.asData?.value.clientIntroSeen ?? false,
        proIntroSeen: state.asData?.value.proIntroSeen ?? false,
      ),
    );
    await ref.read(firstUseAssistanceRepositoryProvider).selectIntent(intent);
  }

  Future<void> returnToRoleChoice() async {
    final current = state.asData?.value ?? FirstUseAssistanceState.initial;
    state = AsyncData(
      FirstUseAssistanceState(
        roleChoiceSeen: false,
        selectedIntent: FirstUseIntent.none,
        clientIntroSeen: current.clientIntroSeen,
        proIntroSeen: current.proIntroSeen,
      ),
    );
    await ref.read(firstUseAssistanceRepositoryProvider).returnToRoleChoice();
  }

  Future<void> markClientIntroSeen() async {
    final current = state.asData?.value ?? FirstUseAssistanceState.initial;
    state = AsyncData(
      FirstUseAssistanceState(
        roleChoiceSeen: current.roleChoiceSeen,
        selectedIntent: current.selectedIntent,
        clientIntroSeen: true,
        proIntroSeen: current.proIntroSeen,
      ),
    );
    await ref.read(firstUseAssistanceRepositoryProvider).markClientIntroSeen();
  }

  Future<void> markProIntroSeen() async {
    final current = state.asData?.value ?? FirstUseAssistanceState.initial;
    state = AsyncData(
      FirstUseAssistanceState(
        roleChoiceSeen: current.roleChoiceSeen,
        selectedIntent: current.selectedIntent,
        clientIntroSeen: current.clientIntroSeen,
        proIntroSeen: true,
      ),
    );
    await ref.read(firstUseAssistanceRepositoryProvider).markProIntroSeen();
  }

  Future<void> resetForDebug() async {
    state = const AsyncLoading();
    await ref.read(firstUseAssistanceRepositoryProvider).reset();
    state = const AsyncData(FirstUseAssistanceState.initial);
  }
}
