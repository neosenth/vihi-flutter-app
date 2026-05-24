import 'dart:async';
import 'dart:collection';

import 'package:connectrpc/connect.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vihi/core/network/network_recovery_notifier.dart';
import 'package:vihi/features/feed/data/repositories/feed_repository.dart';
import 'package:vihi/features/profile/presentation/providers/user_gig_done_videos_list_provider.dart';
import 'package:vihi_api/common/v1/pagination.pb.dart' as common;
import 'package:vihi_api/feed/v1/feed.pb.dart' as feedv1;

class _NoopTransport implements Transport {
  @override
  Future<UnaryResponse<I, O>> unary<I extends Object, O extends Object>(
    Spec<I, O> spec,
    I input, [
    CallOptions? options,
  ]) {
    throw UnimplementedError();
  }

  @override
  Future<StreamResponse<I, O>> stream<I extends Object, O extends Object>(
    Spec<I, O> spec,
    Stream<I> input, [
    CallOptions? options,
  ]) {
    throw UnimplementedError();
  }
}

class _FakeFeedRepository extends FeedRepository {
  _FakeFeedRepository() : super(_NoopTransport());

  final Queue<FeedResult<feedv1.GetGigDoneFeedResponse>> _results = Queue();
  final List<int> requestedPages = [];

  void enqueue(FeedResult<feedv1.GetGigDoneFeedResponse> result) {
    _results.add(result);
  }

  @override
  Future<FeedResult<feedv1.GetGigDoneFeedResponse>> getGigDoneFeed({
    required String userId,
    int page = 1,
    int pageSize = 20,
    String? statusFilter,
  }) async {
    requestedPages.add(page);
    if (_results.isEmpty) {
      return FeedResult.success(feedv1.GetGigDoneFeedResponse());
    }
    return _results.removeFirst();
  }
}

class _FakeNetworkRecoveryService implements NetworkRecoveryService {
  @override
  Stream<void> get onConnectivityRestored => const Stream<void>.empty();

  @override
  ValueNotifier<bool> get isOfflineNotifier => ValueNotifier<bool>(false);

  @override
  void markReachable() {}

  @override
  void dispose() {}
}

Future<void> _pumpAsync() async {
  for (var i = 0; i < 6; i++) {
    await Future<void>.delayed(Duration.zero);
  }
}

void main() {
  test(
    'skips empty gig-done pages and keeps loading until visible items arrive',
    () async {
      final repository = _FakeFeedRepository()
        ..enqueue(
          FeedResult.success(
            feedv1.GetGigDoneFeedResponse(
              items: const [],
              pagination: common.PaginationResponse(hasNext: true),
            ),
          ),
        )
        ..enqueue(
          FeedResult.success(
            feedv1.GetGigDoneFeedResponse(
              items: [feedv1.FeedItem(contentId: 'content-2')],
              pagination: common.PaginationResponse(hasNext: false),
            ),
          ),
        );

      final container = ProviderContainer(
        overrides: [
          feedRepositoryProvider.overrideWithValue(repository),
          networkRecoveryServiceProvider.overrideWithValue(
            _FakeNetworkRecoveryService(),
          ),
        ],
      );
      addTearDown(container.dispose);

      final sub = container.listen(
        userGigDoneVideosListProvider('user-1'),
        (_, _) {},
        fireImmediately: true,
      );
      addTearDown(sub.close);

      await _pumpAsync();

      expect(repository.requestedPages, [1, 2]);
      expect(sub.read().videos, hasLength(1));
      expect(sub.read().videos.single.contentId, 'content-2');
      expect(sub.read().page, 3);
      expect(sub.read().hasMore, isFalse);
      expect(sub.read().isLoading, isFalse);
    },
  );
}
