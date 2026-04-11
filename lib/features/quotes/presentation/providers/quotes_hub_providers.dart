import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vihi_api/gig/v1/gig.pb.dart' as gigv1;

import '../../../gig/data/repositories/gig_repository.dart';

enum QuotesHubReceivedFilter { all, pending, accepted }

class ReceivedQuoteGigsState {
  const ReceivedQuoteGigsState({
    this.selectedFilter = QuotesHubReceivedFilter.all,
    this.gigs = const [],
    this.totalGigCount = 0,
    this.pendingGigCount = 0,
    this.page = 1,
    this.hasMore = true,
    this.isLoading = false,
    this.isLoadingMore = false,
    this.error,
  });

  final QuotesHubReceivedFilter selectedFilter;
  final List<gigv1.ReceivedQuoteGigSummary> gigs;
  final int totalGigCount;
  final int pendingGigCount;
  final int page;
  final bool hasMore;
  final bool isLoading;
  final bool isLoadingMore;
  final String? error;

  ReceivedQuoteGigsState copyWith({
    QuotesHubReceivedFilter? selectedFilter,
    List<gigv1.ReceivedQuoteGigSummary>? gigs,
    int? totalGigCount,
    int? pendingGigCount,
    int? page,
    bool? hasMore,
    bool? isLoading,
    bool? isLoadingMore,
    String? error,
    bool clearError = false,
  }) {
    return ReceivedQuoteGigsState(
      selectedFilter: selectedFilter ?? this.selectedFilter,
      gigs: gigs ?? this.gigs,
      totalGigCount: totalGigCount ?? this.totalGigCount,
      pendingGigCount: pendingGigCount ?? this.pendingGigCount,
      page: page ?? this.page,
      hasMore: hasMore ?? this.hasMore,
      isLoading: isLoading ?? this.isLoading,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      error: clearError ? null : (error ?? this.error),
    );
  }
}

class ReceivedQuoteGigsNotifier extends Notifier<ReceivedQuoteGigsState> {
  static const int _pageSize = 20;
  int _requestEpoch = 0;

  @override
  ReceivedQuoteGigsState build() {
    Future.microtask(refresh);
    return const ReceivedQuoteGigsState(isLoading: true);
  }

  Future<void> refresh() async {
    final token = ++_requestEpoch;
    state = state.copyWith(
      gigs: const [],
      page: 1,
      hasMore: true,
      isLoading: true,
      isLoadingMore: false,
      clearError: true,
    );
    await _loadPage(page: 1, replace: true, token: token);
  }

  Future<void> switchFilter(QuotesHubReceivedFilter filter) async {
    if (filter == state.selectedFilter) return;
    state = state.copyWith(selectedFilter: filter);
    await refresh();
  }

  Future<void> loadMore() async {
    if (state.isLoading || state.isLoadingMore || !state.hasMore) return;
    final token = _requestEpoch;
    state = state.copyWith(isLoadingMore: true, clearError: true);
    await _loadPage(page: state.page, replace: false, token: token);
  }

  Future<void> _loadPage({
    required int page,
    required bool replace,
    required int token,
  }) async {
    final repo = ref.read(gigRepositoryProvider);
    final result = await repo.listMyReceivedQuoteGigs(
      stateFilter: _filterToProto(state.selectedFilter),
      page: page,
      pageSize: _pageSize,
    );
    if (token != _requestEpoch) return;

    if (result.isSuccess && result.data != null) {
      final response = result.data!;
      final fetched = response.gigs.toList();
      final merged = replace ? fetched : _mergeDedup(state.gigs, fetched);
      final hasNext =
          response.pagination.hasNext || fetched.length >= _pageSize;

      state = state.copyWith(
        gigs: merged,
        totalGigCount: response.totalGigCount.toInt(),
        pendingGigCount: response.pendingGigCount,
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
      error: result.error ?? 'Failed to load received quotes',
    );
  }

  List<gigv1.ReceivedQuoteGigSummary> _mergeDedup(
    List<gigv1.ReceivedQuoteGigSummary> base,
    List<gigv1.ReceivedQuoteGigSummary> incoming,
  ) {
    final byId = <String, gigv1.ReceivedQuoteGigSummary>{
      for (final item in base) item.gigId: item,
    };
    for (final item in incoming) {
      byId[item.gigId] = item;
    }
    final merged = byId.values.toList()..sort(_compareReceivedGigSummaries);
    return merged;
  }

  gigv1.ReceivedQuoteGigState? _filterToProto(QuotesHubReceivedFilter filter) {
    switch (filter) {
      case QuotesHubReceivedFilter.all:
        return null;
      case QuotesHubReceivedFilter.pending:
        return gigv1.ReceivedQuoteGigState.RECEIVED_QUOTE_GIG_STATE_PENDING;
      case QuotesHubReceivedFilter.accepted:
        return gigv1.ReceivedQuoteGigState.RECEIVED_QUOTE_GIG_STATE_ACCEPTED;
    }
  }
}

int _compareReceivedGigSummaries(
  gigv1.ReceivedQuoteGigSummary a,
  gigv1.ReceivedQuoteGigSummary b,
) {
  final stateOrder = _receivedGigStateSortOrder(
    a.state,
  ).compareTo(_receivedGigStateSortOrder(b.state));
  if (stateOrder != 0) return stateOrder;

  final latestOrder = b.latestQuoteAt.compareTo(a.latestQuoteAt);
  if (latestOrder != 0) return latestOrder;

  return a.gigId.compareTo(b.gigId);
}

int _receivedGigStateSortOrder(gigv1.ReceivedQuoteGigState state) {
  switch (state) {
    case gigv1.ReceivedQuoteGigState.RECEIVED_QUOTE_GIG_STATE_PENDING:
    case gigv1.ReceivedQuoteGigState.RECEIVED_QUOTE_GIG_STATE_UNSPECIFIED:
      return 0;
    case gigv1.ReceivedQuoteGigState.RECEIVED_QUOTE_GIG_STATE_ACCEPTED:
      return 1;
  }
  return 0;
}

final receivedQuoteGigsProvider =
    NotifierProvider.autoDispose<
      ReceivedQuoteGigsNotifier,
      ReceivedQuoteGigsState
    >(ReceivedQuoteGigsNotifier.new);

class ReceivedQuoteGigViewData {
  const ReceivedQuoteGigViewData({required this.gig, required this.quotes});

  final gigv1.Gig gig;
  final List<gigv1.Quote> quotes;
}

final receivedQuoteGigViewProvider = FutureProvider.autoDispose
    .family<GigResult<ReceivedQuoteGigViewData>?, String>((ref, gigId) async {
      if (gigId.trim().isEmpty) {
        return GigResult.failure('Invalid gig');
      }

      final repo = ref.watch(gigRepositoryProvider);
      final gigResult = await repo.getGig(gigId);
      if (!gigResult.isSuccess || gigResult.data?.gig == null) {
        return GigResult.failure(gigResult.error ?? 'Unable to load gig');
      }

      const pageSize = 50;
      const maxPages = 20;
      final quotesById = <String, gigv1.Quote>{};
      var page = 1;
      var hasNext = true;

      while (hasNext && page <= maxPages) {
        final quotesResult = await repo.getGigQuotes(
          gigId,
          page: page,
          pageSize: pageSize,
        );
        if (!quotesResult.isSuccess || quotesResult.data == null) {
          return GigResult.failure(
            quotesResult.error ?? 'Unable to load received quotes',
          );
        }

        final response = quotesResult.data!;
        for (final quote in response.quotes.where(_isActiveReceivedQuote)) {
          quotesById[quote.id] = quote;
        }
        hasNext = response.pagination.hasNext;
        page++;
      }

      final quotes = quotesById.values.toList()
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

      return GigResult.success(
        ReceivedQuoteGigViewData(gig: gigResult.data!.gig, quotes: quotes),
      );
    });

bool _isActiveReceivedQuote(gigv1.Quote quote) {
  return quote.status == gigv1.QuoteStatus.QUOTE_STATUS_PENDING ||
      quote.status == gigv1.QuoteStatus.QUOTE_STATUS_ACCEPTED ||
      quote.status == gigv1.QuoteStatus.QUOTE_STATUS_HIRED;
}
