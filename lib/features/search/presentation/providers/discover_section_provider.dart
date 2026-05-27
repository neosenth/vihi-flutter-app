import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vihi_api/feed/v1/feed.pb.dart' as feedpb;
import 'package:vihi_api/feed/v1/feed.pbenum.dart' as feedv1;

import '../../../../core/services/viewer_location_coordinator.dart';
import '../../../../shared/providers/auth_state_provider.dart';
import '../../../../shared/providers/session_teardown_provider.dart';
import '../../../feed/data/repositories/feed_repository.dart';
import '../../data/search_cache.dart';
import '../../domain/discover_mappers.dart';
import '../../domain/entities/discover_home_data.dart';
import '../../domain/entities/user_search_result.dart';
import 'discover_follow_support.dart';

class DiscoverSectionListState {
  const DiscoverSectionListState({
    this.section,
    this.page = 1,
    this.hasMore = false,
    this.isLoading = false,
    this.isRefreshing = false,
    this.isLoadingMore = false,
    this.error,
    this.notice,
  });

  final DiscoverHomeSectionData? section;
  final int page;
  final bool hasMore;
  final bool isLoading;
  final bool isRefreshing;
  final bool isLoadingMore;
  final String? error;
  final DiscoverNoticeData? notice;

  DiscoverSectionListState copyWith({
    DiscoverHomeSectionData? section,
    int? page,
    bool? hasMore,
    bool? isLoading,
    bool? isRefreshing,
    bool? isLoadingMore,
    String? error,
    DiscoverNoticeData? notice,
  }) {
    return DiscoverSectionListState(
      section: section ?? this.section,
      page: page ?? this.page,
      hasMore: hasMore ?? this.hasMore,
      isLoading: isLoading ?? this.isLoading,
      isRefreshing: isRefreshing ?? this.isRefreshing,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      error: error,
      notice: notice ?? this.notice,
    );
  }
}

class DiscoverSectionListNotifier extends Notifier<DiscoverSectionListState> {
  DiscoverSectionListNotifier(this._sectionType);

  static const int _pageSize = 20;

  final feedv1.DiscoverSectionType _sectionType;
  bool _bootstrapped = false;
  int _generation = 0;
  String _sessionSignature = '';
  bool _refreshedAfterFreshLocation = false;

  @override
  DiscoverSectionListState build() {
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
    if (_bootstrapped && _sessionSignature == sessionSignature) {
      return state;
    }
    if (_sessionSignature != sessionSignature) {
      _sessionSignature = sessionSignature;
      _generation++;
      _bootstrapped = false;
      _refreshedAfterFreshLocation = false;
    }
    if (viewerId.isEmpty || isSessionTeardownInProgress) {
      return const DiscoverSectionListState();
    }
    if (!_bootstrapped) {
      _bootstrapped = true;
      unawaited(_bootstrap());
    }
    return const DiscoverSectionListState(isLoading: true);
  }

  Future<void> _bootstrap() async {
    final generation = _generation;
    final viewerId = _viewerId;
    if (!_isSessionCurrent(generation: generation, viewerId: viewerId)) {
      return;
    }
    final cached = await ref
        .read(searchCacheStoreProvider)
        .getDiscoverSection(
          viewerId: viewerId,
          sectionKey: _sectionType.name,
          locationSignature: _locationSignature(
            ref
                .read(viewerLocationCoordinatorProvider)
                .freshLocationProtoForFeed(),
          ),
        );
    if (!_isSessionCurrent(generation: generation, viewerId: viewerId)) {
      return;
    }
    if (cached != null && cached.value.section.hasContent) {
      state = state.copyWith(
        section: cached.value.section,
        page: cached.value.page,
        hasMore: cached.value.hasMore,
        isLoading: false,
        isRefreshing: false,
        isLoadingMore: false,
        error: null,
        notice: cached.value.notice,
      );
    }
    await _loadPage(page: 1, replace: true);
  }

  Future<void> refresh() async {
    await _loadPage(page: 1, replace: true);
  }

  Future<void> _refreshAfterFreshLocation() async {
    if (!_isSessionCurrent(generation: _generation, viewerId: _viewerId)) {
      return;
    }
    await _loadPage(page: 1, replace: true);
  }

  Future<void> loadMore() async {
    if (state.isLoadingMore ||
        state.isLoading ||
        state.isRefreshing ||
        !state.hasMore) {
      return;
    }
    await _loadPage(page: state.page + 1, replace: false);
  }

  Future<void> toggleFollow(String userId) async {
    final generation = _generation;
    final viewerId = _viewerId;
    final section = state.section;
    if (!_isSessionCurrent(generation: generation, viewerId: viewerId) ||
        section == null) {
      return;
    }

    UserSearchResult? target;
    for (final creator in section.creators) {
      if (creator.id == userId) {
        target = creator;
        break;
      }
    }
    if (target == null || target.isFollowLoading) {
      return;
    }

    final nextFollowing = !target.isFollowing;
    _patchCreator(
      userId,
      (user) =>
          user.copyWith(isFollowing: nextFollowing, isFollowLoading: true),
    );

    final error = await executeDiscoverFollowMutation(
      ref,
      viewerId: viewerId,
      userId: userId,
      isCurrentlyFollowing: target.isFollowing,
    );

    if (!_isSessionCurrent(generation: generation, viewerId: viewerId)) {
      return;
    }

    _patchCreator(
      userId,
      (user) => user.copyWith(
        isFollowing: error == null ? nextFollowing : target!.isFollowing,
        isFollowLoading: false,
      ),
    );
  }

  Future<void> _loadPage({required int page, required bool replace}) async {
    final generation = _generation;
    final viewerId = _viewerId;
    if (!_isSessionCurrent(generation: generation, viewerId: viewerId)) {
      return;
    }
    final hasVisibleContent = state.section?.hasContent ?? false;
    state = state.copyWith(
      isLoading: replace && !hasVisibleContent,
      isRefreshing: replace && hasVisibleContent,
      isLoadingMore: !replace,
      error: null,
    );

    final viewerLocationCoordinator = ref.read(
      viewerLocationCoordinatorProvider,
    );
    if (replace) {
      await viewerLocationCoordinator.ensureFreshLocationForFeed();
      if (!_isSessionCurrent(generation: generation, viewerId: viewerId)) {
        return;
      }
    }

    final result = await ref
        .read(feedRepositoryProvider)
        .getDiscoverSection(
          sectionType: _sectionType,
          userLocation: viewerLocationCoordinator.freshLocationProtoForFeed(),
          page: page,
          pageSize: _pageSize,
        );
    if (!_isSessionCurrent(generation: generation, viewerId: viewerId)) {
      return;
    }
    if (!result.isSuccess || result.data == null) {
      state = state.copyWith(
        isLoading: false,
        isRefreshing: false,
        isLoadingMore: false,
        error: result.error ?? 'Failed to load section',
      );
      return;
    }

    final mapped = discoverSectionPageFromProto(result.data!);
    final mergedSection = replace || state.section == null
        ? mapped.section
        : DiscoverHomeSectionData(
            type: mapped.section.type,
            title: mapped.section.title,
            hasMore: mapped.section.hasMore,
            feedItems: [
              ...state.section!.feedItems,
              ...mapped.section.feedItems,
            ],
            creators: [...state.section!.creators, ...mapped.section.creators],
            hashtags: [...state.section!.hashtags, ...mapped.section.hashtags],
            searchQueries: [
              ...state.section!.searchQueries,
              ...mapped.section.searchQueries,
            ],
          );
    state = state.copyWith(
      section: mergedSection,
      page: mapped.page,
      hasMore: mapped.hasMore,
      isLoading: false,
      isRefreshing: false,
      isLoadingMore: false,
      error: null,
      notice: mapped.notice,
    );
    if (replace) {
      await ref
          .read(searchCacheStoreProvider)
          .putDiscoverSection(
            viewerId: viewerId,
            sectionKey: _sectionType.name,
            locationSignature: _locationSignature(
              viewerLocationCoordinator.freshLocationProtoForFeed(),
            ),
            snapshot: DiscoverSectionCacheSnapshot(
              section: mapped.section,
              page: mapped.page,
              hasMore: mapped.hasMore,
              notice: mapped.notice,
            ),
          );
    }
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

  String _locationSignature(feedpb.Location? location) {
    if (location == null) {
      return 'none';
    }
    return '${location.latitude.toStringAsFixed(2)}:${location.longitude.toStringAsFixed(2)}';
  }

  void _patchCreator(
    String userId,
    UserSearchResult Function(UserSearchResult user) transform,
  ) {
    final section = state.section;
    if (section == null) {
      return;
    }
    state = state.copyWith(
      section: section.copyWith(
        creators: section.creators
            .map(
              (creator) => creator.id == userId ? transform(creator) : creator,
            )
            .toList(growable: false),
      ),
    );
  }
}

final discoverSectionProvider =
    NotifierProvider.family<
      DiscoverSectionListNotifier,
      DiscoverSectionListState,
      feedv1.DiscoverSectionType
    >((sectionType) => DiscoverSectionListNotifier(sectionType));
