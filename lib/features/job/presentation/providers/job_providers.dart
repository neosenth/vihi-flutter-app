import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vihi_api/job/v1/job.pb.dart' as jobv1;

import '../../data/repositories/job_repository.dart';

/// Fetches a single job by ID.
final jobDetailProvider = FutureProvider.autoDispose
    .family<JobResult<jobv1.GetJobResponse>?, String>((ref, jobId) async {
      if (jobId.isEmpty) return null;
      final repo = ref.watch(jobRepositoryProvider);
      return repo.getJob(jobId);
    });

/// Fetches current user's bid quota (bids left today).
final bidQuotaProvider =
    FutureProvider<JobResult<jobv1.GetMyBidQuotaResponse>?>((ref) async {
      final repo = ref.watch(jobRepositoryProvider);
      return repo.getMyBidQuota();
    });

/// Fetches bids for a job (for poster: list of bids with Accept/Reject/Hire).
final jobBidsProvider = FutureProvider.autoDispose
    .family<JobResult<jobv1.GetJobBidsResponse>?, String>((ref, jobId) async {
      if (jobId.isEmpty) return null;
      final repo = ref.watch(jobRepositoryProvider);
      return repo.getJobBids(jobId);
    });

enum MyBidsTab { all, hired, pending, rejected }

class MyBidsState {
  const MyBidsState({
    this.selectedTab = MyBidsTab.all,
    this.allBids = const [],
    this.visibleBids = const [],
    this.page = 1,
    this.hasMore = true,
    this.isLoading = false,
    this.isLoadingMore = false,
    this.error,
    this.withdrawingBidIds = const <String>{},
  });

  final MyBidsTab selectedTab;
  final List<jobv1.Bid> allBids;
  final List<jobv1.Bid> visibleBids;
  final int page;
  final bool hasMore;
  final bool isLoading;
  final bool isLoadingMore;
  final String? error;
  final Set<String> withdrawingBidIds;

  MyBidsState copyWith({
    MyBidsTab? selectedTab,
    List<jobv1.Bid>? allBids,
    List<jobv1.Bid>? visibleBids,
    int? page,
    bool? hasMore,
    bool? isLoading,
    bool? isLoadingMore,
    String? error,
    bool clearError = false,
    Set<String>? withdrawingBidIds,
  }) {
    return MyBidsState(
      selectedTab: selectedTab ?? this.selectedTab,
      allBids: allBids ?? this.allBids,
      visibleBids: visibleBids ?? this.visibleBids,
      page: page ?? this.page,
      hasMore: hasMore ?? this.hasMore,
      isLoading: isLoading ?? this.isLoading,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      error: clearError ? null : (error ?? this.error),
      withdrawingBidIds: withdrawingBidIds ?? this.withdrawingBidIds,
    );
  }
}

class MyBidsNotifier extends Notifier<MyBidsState> {
  static const int _pageSize = 20;
  int _requestEpoch = 0;

  @override
  MyBidsState build() {
    Future.microtask(refresh);
    return const MyBidsState(isLoading: true);
  }

  Future<void> refresh() async {
    ref.invalidate(bidQuotaProvider);
    final token = ++_requestEpoch;
    state = state.copyWith(
      allBids: const [],
      visibleBids: const [],
      page: 1,
      hasMore: true,
      isLoading: true,
      isLoadingMore: false,
      clearError: true,
    );
    await _loadPage(page: 1, replace: true, token: token);
    await _primeFilteredView();
  }

  Future<void> switchTab(MyBidsTab tab) async {
    if (tab == state.selectedTab) return;
    state = state.copyWith(
      selectedTab: tab,
      visibleBids: _filterBids(state.allBids, tab),
      clearError: true,
    );
    await _primeFilteredView();
  }

  Future<void> loadMore() async {
    if (state.isLoading || state.isLoadingMore || !state.hasMore) return;
    final token = _requestEpoch;
    state = state.copyWith(isLoadingMore: true, clearError: true);
    await _loadPage(page: state.page, replace: false, token: token);
  }

  Future<JobResult<jobv1.WithdrawBidResponse>> withdrawBid(String bidId) async {
    final trimmed = bidId.trim();
    if (trimmed.isEmpty) {
      return JobResult.failure('Invalid bid id');
    }

    jobv1.Bid? target;
    for (final bid in state.allBids) {
      if (bid.id == trimmed) {
        target = bid;
        break;
      }
    }
    if (target == null) {
      return JobResult.failure('Bid not found');
    }
    if (!_canWithdraw(target.status)) {
      return JobResult.failure('This bid cannot be cancelled');
    }
    if (state.withdrawingBidIds.contains(trimmed)) {
      return JobResult.failure('Cancellation already in progress');
    }

    final nextWithdrawing = <String>{...state.withdrawingBidIds, trimmed};
    state = state.copyWith(
      withdrawingBidIds: nextWithdrawing,
      clearError: true,
    );

    final repo = ref.read(jobRepositoryProvider);
    final result = await repo.withdrawBid(bidId: trimmed);
    final afterWithdrawing = <String>{...state.withdrawingBidIds}
      ..remove(trimmed);

    if (!result.isSuccess) {
      state = state.copyWith(
        withdrawingBidIds: afterWithdrawing,
        error: result.error ?? 'Failed to cancel bid',
      );
      return result;
    }

    final updatedAll = state.allBids.map((bid) {
      if (bid.id != trimmed) return bid;
      final next = jobv1.Bid()..mergeFromMessage(bid);
      next.status = jobv1.BidStatus.BID_STATUS_WITHDRAWN;
      return next;
    }).toList()..sort((a, b) => b.createdAt.compareTo(a.createdAt));

    state = state.copyWith(
      allBids: updatedAll,
      visibleBids: _filterBids(updatedAll, state.selectedTab),
      withdrawingBidIds: afterWithdrawing,
      clearError: true,
    );
    ref.invalidate(bidQuotaProvider);
    unawaited(refresh());
    return result;
  }

  bool isBidWithdrawing(String bidId) =>
      state.withdrawingBidIds.contains(bidId);

  bool canWithdraw(jobv1.BidStatus status) => _canWithdraw(status);

  Future<void> _loadPage({
    required int page,
    required bool replace,
    required int token,
  }) async {
    final repo = ref.read(jobRepositoryProvider);
    final result = await repo.getMyBids(page: page, pageSize: _pageSize);
    if (token != _requestEpoch) return;

    if (result.isSuccess && result.data != null) {
      final response = result.data!;
      final fetched = response.bids.toList()
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

      final merged = replace ? fetched : _mergeDedup(state.allBids, fetched);
      final hasNext =
          response.pagination.hasNext || (fetched.length >= _pageSize);

      state = state.copyWith(
        allBids: merged,
        visibleBids: _filterBids(merged, state.selectedTab),
        page: page + 1,
        hasMore: hasNext,
        isLoading: false,
        isLoadingMore: false,
        clearError: true,
      );
      return;
    }

    state = state.copyWith(
      isLoading: false,
      isLoadingMore: false,
      error: result.error ?? 'Failed to load bids',
    );
  }

  Future<void> _primeFilteredView() async {
    const int maxAutoPages = 3;
    var loaded = 0;
    while (!state.isLoading &&
        !state.isLoadingMore &&
        state.visibleBids.isEmpty &&
        state.hasMore &&
        loaded < maxAutoPages) {
      await loadMore();
      loaded++;
    }
  }

  List<jobv1.Bid> _filterBids(List<jobv1.Bid> bids, MyBidsTab tab) {
    if (tab == MyBidsTab.all) return bids;
    if (tab == MyBidsTab.hired) {
      return bids
          .where((bid) => bid.status == jobv1.BidStatus.BID_STATUS_HIRED)
          .toList();
    }
    if (tab == MyBidsTab.pending) {
      return bids
          .where((bid) => bid.status == jobv1.BidStatus.BID_STATUS_PENDING)
          .toList();
    }
    return bids
        .where((bid) => bid.status == jobv1.BidStatus.BID_STATUS_REJECTED)
        .toList();
  }

  List<jobv1.Bid> _mergeDedup(List<jobv1.Bid> base, List<jobv1.Bid> incoming) {
    final map = <String, jobv1.Bid>{for (final bid in base) bid.id: bid};
    for (final bid in incoming) {
      map[bid.id] = bid;
    }
    final merged = map.values.toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return merged;
  }

  bool _canWithdraw(jobv1.BidStatus status) {
    return status == jobv1.BidStatus.BID_STATUS_PENDING ||
        status == jobv1.BidStatus.BID_STATUS_ACCEPTED;
  }
}

final myBidsProvider =
    NotifierProvider.autoDispose<MyBidsNotifier, MyBidsState>(
      MyBidsNotifier.new,
    );
