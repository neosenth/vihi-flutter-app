import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vihi_api/gig/v1/gig.pb.dart' as gigv1;

import '../../../../shared/providers/auth_state_provider.dart';
import '../../../gig/data/repositories/gig_repository.dart';
import '../../data/quotes_cache.dart';

enum QuotesHubReceivedFilter { all, pending, accepted, rejected }

class ReceivedQuoteGigsState {
  const ReceivedQuoteGigsState({
    this.selectedFilter = QuotesHubReceivedFilter.all,
    this.gigs = const [],
    this.totalGigCount = 0,
    this.pendingGigCount = 0,
    this.page = 1,
    this.hasMore = true,
    this.isLoading = false,
    this.isRefreshing = false,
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
  final bool isRefreshing;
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
    bool? isRefreshing,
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
      isRefreshing: isRefreshing ?? this.isRefreshing,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      error: clearError ? null : (error ?? this.error),
    );
  }
}

class ReceivedQuoteGigsNotifier extends Notifier<ReceivedQuoteGigsState> {
  static const int _pageSize = 20;
  int _requestEpoch = 0;
  bool _disposed = false;

  @override
  ReceivedQuoteGigsState build() {
    _disposed = false;
    ref.onDispose(() {
      _disposed = true;
      _requestEpoch++;
    });
    Future.microtask(() {
      if (!_disposed) {
        unawaited(_bootstrap());
      }
    });
    return const ReceivedQuoteGigsState(isLoading: true);
  }

  Future<void> _bootstrap() async {
    if (_disposed) return;
    final token = ++_requestEpoch;
    final filter = state.selectedFilter;
    await _restoreFromCache(filter: filter, token: token);
    if (_isStale(token)) {
      return;
    }
    await refresh();
  }

  Future<void> refresh() async {
    if (_disposed) return;
    final token = ++_requestEpoch;
    final hasVisibleData = state.gigs.isNotEmpty;
    state = state.copyWith(
      gigs: hasVisibleData ? state.gigs : const [],
      page: hasVisibleData ? state.page : 1,
      hasMore: hasVisibleData ? state.hasMore : true,
      isLoading: !hasVisibleData,
      isRefreshing: hasVisibleData,
      isLoadingMore: false,
      clearError: true,
    );
    await _loadPage(page: 1, replace: true, token: token);
  }

  Future<void> switchFilter(QuotesHubReceivedFilter filter) async {
    if (_disposed) return;
    if (filter == state.selectedFilter) return;
    final token = ++_requestEpoch;
    state = state.copyWith(selectedFilter: filter, clearError: true);
    final restored = await _restoreFromCache(filter: filter, token: token);
    if (_isStale(token)) {
      return;
    }
    if (!restored) {
      state = state.copyWith(
        gigs: const [],
        page: 1,
        hasMore: true,
        isLoading: true,
        isRefreshing: false,
        isLoadingMore: false,
        clearError: true,
      );
    }
    await refresh();
  }

  Future<void> loadMore() async {
    if (_disposed) return;
    if (state.isLoading || state.isLoadingMore || !state.hasMore) return;
    final token = _requestEpoch;
    final page = state.page;
    state = state.copyWith(isLoadingMore: true, clearError: true);
    await _loadPage(page: page, replace: false, token: token);
  }

  Future<void> _loadPage({
    required int page,
    required bool replace,
    required int token,
  }) async {
    if (_isStale(token)) return;
    final repo = ref.read(gigRepositoryProvider);
    final filter = state.selectedFilter;
    final result = await repo.listMyReceivedQuoteGigs(
      stateFilter: _filterToProto(filter),
      page: page,
      pageSize: _pageSize,
    );
    if (_isStale(token)) return;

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
        isRefreshing: false,
        isLoadingMore: false,
        clearError: true,
      );
      await _persistSnapshot(
        token: token,
        filterKey: filter.name,
        gigs: merged.take(_pageSize).toList(growable: false),
        totalGigCount: response.totalGigCount.toInt(),
        pendingGigCount: response.pendingGigCount,
        hasMore: hasNext || response.totalGigCount.toInt() > _pageSize,
      );
      return;
    }

    if (_isStale(token)) return;
    state = state.copyWith(
      isLoading: false,
      isRefreshing: false,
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
      case QuotesHubReceivedFilter.rejected:
        return gigv1.ReceivedQuoteGigState.RECEIVED_QUOTE_GIG_STATE_REJECTED;
    }
  }

  Future<bool> _restoreFromCache({
    required QuotesHubReceivedFilter filter,
    required int token,
  }) async {
    if (_isStale(token)) return false;
    final viewerId = await _viewerId(token);
    if (_isStale(token)) return false;
    if (viewerId.isEmpty) {
      return false;
    }
    final cached = await ref
        .read(quotesCacheProvider)
        .getReceivedQuoteGigs(viewerId: viewerId, filterKey: filter.name);
    if (_isStale(token) || cached == null) {
      return false;
    }
    final restored = cached.value.gigs.toList(growable: false)
      ..sort(_compareReceivedGigSummaries);
    state = state.copyWith(
      selectedFilter: filter,
      gigs: restored,
      totalGigCount: cached.value.totalGigCount,
      pendingGigCount: cached.value.pendingGigCount,
      page: cached.value.page,
      hasMore: cached.value.hasMore,
      isLoading: false,
      isRefreshing: false,
      isLoadingMore: false,
      clearError: true,
    );
    return true;
  }

  Future<void> _persistSnapshot({
    required int token,
    required String filterKey,
    required List<gigv1.ReceivedQuoteGigSummary> gigs,
    required int totalGigCount,
    required int pendingGigCount,
    required bool hasMore,
  }) async {
    if (_isStale(token)) return;
    final viewerId = await _viewerId(token);
    if (_isStale(token)) return;
    if (viewerId.isEmpty) {
      return;
    }
    await ref
        .read(quotesCacheProvider)
        .putReceivedQuoteGigs(
          viewerId: viewerId,
          filterKey: filterKey,
          snapshot: ReceivedQuoteGigsCacheSnapshot(
            gigs: gigs,
            totalGigCount: totalGigCount,
            pendingGigCount: pendingGigCount,
            page: 2,
            hasMore: hasMore,
          ),
        );
  }

  Future<String> _viewerId(int token) async {
    if (_isStale(token)) return '';
    final authState =
        ref.read(authStateProvider).value ??
        await ref.read(authStateProvider.future);
    if (_isStale(token)) return '';
    if (authState?.status != AuthStatus.authenticated) {
      return '';
    }
    return authState?.user?.id.trim() ?? '';
  }

  bool _isStale(int token) => _disposed || token != _requestEpoch;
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
    case gigv1.ReceivedQuoteGigState.RECEIVED_QUOTE_GIG_STATE_REJECTED:
      return 2;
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

final receivedQuoteGigViewProvider = StreamProvider.autoDispose
    .family<GigResult<ReceivedQuoteGigViewData>?, String>((ref, gigId) async* {
      if (gigId.trim().isEmpty) {
        yield GigResult.failure('Invalid gig');
        return;
      }

      final repo = ref.watch(gigRepositoryProvider);
      final authState = await ref.read(authStateProvider.future);
      final viewerId = authState.status == AuthStatus.authenticated
          ? authState.user?.id.trim() ?? ''
          : '';
      final cache = ref.read(quotesCacheProvider);
      final cached = viewerId.isEmpty
          ? null
          : await cache.getGigView(viewerId: viewerId, gigId: gigId);
      if (cached != null && cached.value.gig.id.trim().isNotEmpty) {
        yield GigResult.success(
          ReceivedQuoteGigViewData(
            gig: cached.value.gig,
            quotes: cached.value.quotes,
          ),
        );
      }

      final gigResult = await repo.getGig(gigId);
      if (!gigResult.isSuccess || gigResult.data?.gig == null) {
        if (cached == null) {
          yield GigResult.failure(gigResult.error ?? 'Unable to load gig');
        }
        return;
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
          if (cached == null) {
            yield GigResult.failure(
              quotesResult.error ?? 'Unable to load received quotes',
            );
          }
          return;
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

      if (viewerId.isNotEmpty) {
        await cache.putGigView(
          viewerId: viewerId,
          gigId: gigId,
          snapshot: ReceivedQuoteGigViewCacheSnapshot(
            gig: gigResult.data!.gig,
            quotes: quotes,
          ),
        );
      }
      yield GigResult.success(
        ReceivedQuoteGigViewData(gig: gigResult.data!.gig, quotes: quotes),
      );
    });

bool _isActiveReceivedQuote(gigv1.Quote quote) {
  return quote.status == gigv1.QuoteStatus.QUOTE_STATUS_PENDING ||
      quote.status == gigv1.QuoteStatus.QUOTE_STATUS_ACCEPTED ||
      quote.status == gigv1.QuoteStatus.QUOTE_STATUS_HIRED;
}
