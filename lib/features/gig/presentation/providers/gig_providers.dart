import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vihi_api/gig/v1/gig.pb.dart' as gigv1;

import '../../data/repositories/gig_repository.dart';

/// Fetches a single gig by ID.
final gigDetailProvider = FutureProvider.autoDispose
    .family<GigResult<gigv1.GetGigResponse>?, String>((ref, gigId) async {
      if (gigId.isEmpty) return null;
      final repo = ref.watch(gigRepositoryProvider);
      return repo.getGig(gigId);
    });

/// Fetches current user's quote quota (quotes left today).
final quoteQuotaProvider =
    FutureProvider<GigResult<gigv1.GetMyQuoteQuotaResponse>?>((ref) async {
      final repo = ref.watch(gigRepositoryProvider);
      return repo.getMyQuoteQuota();
    });

/// Fetches the total number of quotes placed by the current user.
final myQuotesCountProvider = FutureProvider.autoDispose<int>((ref) async {
  final repo = ref.watch(gigRepositoryProvider);
  final result = await repo.getMyQuotes(page: 1, pageSize: 1);
  if (!result.isSuccess || result.data == null) {
    return 0;
  }
  return result.data!.pagination.totalItems.toInt();
});

/// Fetches quotes for a gig (for poster: list of quotes with Accept/Reject/Hire).
final gigQuotesProvider = FutureProvider.autoDispose
    .family<GigResult<gigv1.GetGigQuotesResponse>?, String>((ref, gigId) async {
      if (gigId.isEmpty) return null;
      final repo = ref.watch(gigRepositoryProvider);
      return repo.getGigQuotes(gigId);
    });

enum MyQuotesTab { all, hired, pending, rejected }

class MyQuotesState {
  const MyQuotesState({
    this.selectedTab = MyQuotesTab.all,
    this.allQuotes = const [],
    this.visibleQuotes = const [],
    this.page = 1,
    this.hasMore = true,
    this.isLoading = false,
    this.isLoadingMore = false,
    this.error,
    this.withdrawingQuoteIds = const <String>{},
  });

  final MyQuotesTab selectedTab;
  final List<gigv1.Quote> allQuotes;
  final List<gigv1.Quote> visibleQuotes;
  final int page;
  final bool hasMore;
  final bool isLoading;
  final bool isLoadingMore;
  final String? error;
  final Set<String> withdrawingQuoteIds;

  MyQuotesState copyWith({
    MyQuotesTab? selectedTab,
    List<gigv1.Quote>? allQuotes,
    List<gigv1.Quote>? visibleQuotes,
    int? page,
    bool? hasMore,
    bool? isLoading,
    bool? isLoadingMore,
    String? error,
    bool clearError = false,
    Set<String>? withdrawingQuoteIds,
  }) {
    return MyQuotesState(
      selectedTab: selectedTab ?? this.selectedTab,
      allQuotes: allQuotes ?? this.allQuotes,
      visibleQuotes: visibleQuotes ?? this.visibleQuotes,
      page: page ?? this.page,
      hasMore: hasMore ?? this.hasMore,
      isLoading: isLoading ?? this.isLoading,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      error: clearError ? null : (error ?? this.error),
      withdrawingQuoteIds: withdrawingQuoteIds ?? this.withdrawingQuoteIds,
    );
  }
}

class MyQuotesNotifier extends Notifier<MyQuotesState> {
  static const int _pageSize = 20;
  int _requestEpoch = 0;

  @override
  MyQuotesState build() {
    Future.microtask(refresh);
    return const MyQuotesState(isLoading: true);
  }

  Future<void> refresh() async {
    ref.invalidate(quoteQuotaProvider);
    ref.invalidate(myQuotesCountProvider);
    final token = ++_requestEpoch;
    state = state.copyWith(
      allQuotes: const [],
      visibleQuotes: const [],
      page: 1,
      hasMore: true,
      isLoading: true,
      isLoadingMore: false,
      clearError: true,
    );
    await _loadPage(page: 1, replace: true, token: token);
    await _primeFilteredView();
  }

  Future<void> switchTab(MyQuotesTab tab) async {
    if (tab == state.selectedTab) return;
    state = state.copyWith(
      selectedTab: tab,
      visibleQuotes: _filterQuotes(state.allQuotes, tab),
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

  Future<GigResult<gigv1.WithdrawQuoteResponse>> withdrawQuote(
    String quoteId,
  ) async {
    final trimmed = quoteId.trim();
    if (trimmed.isEmpty) {
      return GigResult.failure('Invalid quote id');
    }

    gigv1.Quote? target;
    for (final quote in state.allQuotes) {
      if (quote.id == trimmed) {
        target = quote;
        break;
      }
    }
    if (target == null) {
      return GigResult.failure('Quote not found');
    }
    if (!_canWithdraw(target.status)) {
      return GigResult.failure('This quote cannot be cancelled');
    }
    if (state.withdrawingQuoteIds.contains(trimmed)) {
      return GigResult.failure('Cancellation already in progress');
    }

    final nextWithdrawing = <String>{...state.withdrawingQuoteIds, trimmed};
    state = state.copyWith(
      withdrawingQuoteIds: nextWithdrawing,
      clearError: true,
    );

    final repo = ref.read(gigRepositoryProvider);
    final result = await repo.withdrawQuote(quoteId: trimmed);
    final afterWithdrawing = <String>{...state.withdrawingQuoteIds}
      ..remove(trimmed);

    if (!result.isSuccess) {
      state = state.copyWith(
        withdrawingQuoteIds: afterWithdrawing,
        error: result.error ?? 'Failed to cancel quote',
      );
      return result;
    }

    final updatedAll = state.allQuotes.map((quote) {
      if (quote.id != trimmed) return quote;
      final next = gigv1.Quote()..mergeFromMessage(quote);
      next.status = gigv1.QuoteStatus.QUOTE_STATUS_WITHDRAWN;
      return next;
    }).toList()..sort((a, b) => b.createdAt.compareTo(a.createdAt));

    state = state.copyWith(
      allQuotes: updatedAll,
      visibleQuotes: _filterQuotes(updatedAll, state.selectedTab),
      withdrawingQuoteIds: afterWithdrawing,
      clearError: true,
    );
    ref.invalidate(quoteQuotaProvider);
    ref.invalidate(myQuotesCountProvider);
    unawaited(refresh());
    return result;
  }

  bool isQuoteWithdrawing(String quoteId) =>
      state.withdrawingQuoteIds.contains(quoteId);

  bool canWithdraw(gigv1.QuoteStatus status) => _canWithdraw(status);

  Future<void> _loadPage({
    required int page,
    required bool replace,
    required int token,
  }) async {
    final repo = ref.read(gigRepositoryProvider);
    final result = await repo.getMyQuotes(page: page, pageSize: _pageSize);
    if (token != _requestEpoch) return;

    if (result.isSuccess && result.data != null) {
      final response = result.data!;
      final fetched = response.quotes.toList()
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

      final merged = replace ? fetched : _mergeDedup(state.allQuotes, fetched);
      final hasNext =
          response.pagination.hasNext || (fetched.length >= _pageSize);

      state = state.copyWith(
        allQuotes: merged,
        visibleQuotes: _filterQuotes(merged, state.selectedTab),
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
      error: result.error ?? 'Failed to load quotes',
    );
  }

  Future<void> _primeFilteredView() async {
    const int maxAutoPages = 3;
    var loaded = 0;
    while (!state.isLoading &&
        !state.isLoadingMore &&
        state.visibleQuotes.isEmpty &&
        state.hasMore &&
        loaded < maxAutoPages) {
      await loadMore();
      loaded++;
    }
  }

  List<gigv1.Quote> _filterQuotes(List<gigv1.Quote> quotes, MyQuotesTab tab) {
    if (tab == MyQuotesTab.all) return quotes;
    if (tab == MyQuotesTab.hired) {
      return quotes
          .where(
            (quote) => quote.status == gigv1.QuoteStatus.QUOTE_STATUS_HIRED,
          )
          .toList();
    }
    if (tab == MyQuotesTab.pending) {
      return quotes
          .where(
            (quote) => quote.status == gigv1.QuoteStatus.QUOTE_STATUS_PENDING,
          )
          .toList();
    }
    return quotes
        .where(
          (quote) => quote.status == gigv1.QuoteStatus.QUOTE_STATUS_REJECTED,
        )
        .toList();
  }

  List<gigv1.Quote> _mergeDedup(
    List<gigv1.Quote> base,
    List<gigv1.Quote> incoming,
  ) {
    final map = <String, gigv1.Quote>{
      for (final quote in base) quote.id: quote,
    };
    for (final quote in incoming) {
      map[quote.id] = quote;
    }
    final merged = map.values.toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return merged;
  }

  bool _canWithdraw(gigv1.QuoteStatus status) {
    return status == gigv1.QuoteStatus.QUOTE_STATUS_PENDING ||
        status == gigv1.QuoteStatus.QUOTE_STATUS_ACCEPTED;
  }
}

final myQuotesProvider =
    NotifierProvider.autoDispose<MyQuotesNotifier, MyQuotesState>(
      MyQuotesNotifier.new,
    );
