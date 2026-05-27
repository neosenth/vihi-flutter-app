import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/services/viewer_location_coordinator.dart';
import '../../../../shared/providers/auth_state_provider.dart';
import '../../../../shared/providers/session_teardown_provider.dart';
import '../../../feed/data/repositories/feed_repository.dart';
import '../../domain/discover_mappers.dart';
import '../../domain/entities/discover_home_data.dart';
import '../../domain/entities/user_search_result.dart';
import 'discover_follow_support.dart';

class DiscoverHomeNotifier extends AsyncNotifier<DiscoverHomeData> {
  int _generation = 0;
  String _sessionSignature = '';
  bool _refreshedAfterFreshLocation = false;

  @override
  FutureOr<DiscoverHomeData> build() async {
    ref.listen<ViewerLocationFeedStatus>(viewerLocationFeedStatusProvider, (
      previous,
      next,
    ) {
      if ((previous?.hasFreshLocation ?? false) || !next.hasFreshLocation) {
        return;
      }
      if (_refreshedAfterFreshLocation) {
        return;
      }
      _refreshedAfterFreshLocation = true;
      unawaited(_refreshAfterFreshLocation());
    });

    final sessionEpoch = ref.watch(sessionTeardownEpochProvider);
    final isSessionTeardownInProgress = ref.watch(
      sessionTeardownInProgressProvider,
    );
    final authState = ref.watch(authStateProvider).value;
    final viewerId = authState?.status == AuthStatus.authenticated
        ? authState?.user?.id.trim() ?? ''
        : '';
    final sessionSignature =
        '$sessionEpoch|$viewerId|${isSessionTeardownInProgress ? 1 : 0}';
    if (_sessionSignature != sessionSignature) {
      _sessionSignature = sessionSignature;
      _generation++;
      _refreshedAfterFreshLocation = false;
    }
    if (viewerId.isEmpty || isSessionTeardownInProgress) {
      return const DiscoverHomeData();
    }
    return _load(generation: _generation, viewerId: viewerId);
  }

  Future<void> refresh() async {
    final viewerId = _viewerId;
    if (!_isSessionCurrent(generation: _generation, viewerId: viewerId)) {
      return;
    }
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => _load(generation: _generation, viewerId: viewerId),
    );
  }

  Future<void> _refreshAfterFreshLocation() async {
    final generation = _generation;
    final viewerId = _viewerId;
    if (!_isSessionCurrent(generation: generation, viewerId: viewerId)) {
      return;
    }
    try {
      final next = await _load(generation: generation, viewerId: viewerId);
      if (!_isSessionCurrent(generation: generation, viewerId: viewerId)) {
        return;
      }
      state = AsyncData(next);
    } catch (error, stackTrace) {
      if (state.value == null &&
          _isSessionCurrent(generation: generation, viewerId: viewerId)) {
        state = AsyncError(error, stackTrace);
      }
    }
  }

  Future<void> toggleFollow(String userId) async {
    final generation = _generation;
    final viewerId = _viewerId;
    final current = state.value;
    if (!_isSessionCurrent(generation: generation, viewerId: viewerId) ||
        current == null) {
      return;
    }

    final creator = _findCreator(current, userId);
    if (creator == null || creator.isFollowLoading) {
      return;
    }

    final nextFollowing = !creator.isFollowing;
    _patchCreator(
      userId,
      (user) =>
          user.copyWith(isFollowing: nextFollowing, isFollowLoading: true),
    );

    final error = await executeDiscoverFollowMutation(
      ref,
      viewerId: viewerId,
      userId: userId,
      isCurrentlyFollowing: creator.isFollowing,
    );

    if (!_isSessionCurrent(generation: generation, viewerId: viewerId)) {
      return;
    }

    _patchCreator(
      userId,
      (user) => user.copyWith(
        isFollowing: error == null ? nextFollowing : creator.isFollowing,
        isFollowLoading: false,
      ),
    );
  }

  Future<DiscoverHomeData> _load({
    required int generation,
    required String viewerId,
  }) async {
    final viewerLocationCoordinator = ref.read(
      viewerLocationCoordinatorProvider,
    );
    await viewerLocationCoordinator.ensureFreshLocationForFeed();
    if (!_isSessionCurrent(generation: generation, viewerId: viewerId)) {
      return const DiscoverHomeData();
    }

    final result = await ref
        .read(feedRepositoryProvider)
        .getDiscoverHome(
          userLocation: viewerLocationCoordinator.freshLocationProtoForFeed(),
        );
    if (!_isSessionCurrent(generation: generation, viewerId: viewerId)) {
      return const DiscoverHomeData();
    }
    if (!result.isSuccess || result.data == null) {
      throw Exception(result.error ?? 'Failed to load discover');
    }
    return discoverHomeFromProto(result.data!);
  }

  String get _viewerId {
    final authState = ref.read(authStateProvider).value;
    if (authState?.status != AuthStatus.authenticated) {
      return '';
    }
    return authState?.user?.id.trim() ?? '';
  }

  bool _isSessionCurrent({required int generation, required String viewerId}) {
    if (generation != _generation) return false;
    if (viewerId.isEmpty) return false;
    if (ref.read(sessionTeardownInProgressProvider)) return false;
    final authState = ref.read(authStateProvider).value;
    if (authState?.status != AuthStatus.authenticated) return false;
    return (authState?.user?.id.trim() ?? '') == viewerId;
  }

  void _patchCreator(
    String userId,
    UserSearchResult Function(UserSearchResult user) transform,
  ) {
    final current = state.value;
    if (current == null) {
      return;
    }
    state = AsyncData(
      current.copyWith(
        sections: current.sections
            .map(
              (section) => section.copyWith(
                creators: section.creators
                    .map(
                      (creator) =>
                          creator.id == userId ? transform(creator) : creator,
                    )
                    .toList(growable: false),
              ),
            )
            .toList(growable: false),
      ),
    );
  }

  UserSearchResult? _findCreator(DiscoverHomeData home, String userId) {
    for (final section in home.sections) {
      for (final creator in section.creators) {
        if (creator.id == userId) {
          return creator;
        }
      }
    }
    return null;
  }
}

final discoverHomeProvider =
    AsyncNotifierProvider<DiscoverHomeNotifier, DiscoverHomeData>(
      DiscoverHomeNotifier.new,
    );
