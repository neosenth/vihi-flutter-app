import 'dart:async';
import 'dart:collection';

import 'package:connectrpc/connect.dart' as connect;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vihi/core/storage/auth_storage.dart';
import 'package:vihi/features/profile/presentation/providers/profile_reviews_provider.dart';
import 'package:vihi/features/reviews/data/repositories/reviews_repository.dart';
import 'package:vihi/features/reviews/domain/entities/review_models.dart';

class _FakeTransport implements connect.Transport {
  @override
  Future<connect.StreamResponse<I, O>> stream<
    I extends Object,
    O extends Object
  >(connect.Spec<I, O> spec, Stream<I> input, [connect.CallOptions? options]) {
    throw UnimplementedError();
  }

  @override
  Future<connect.UnaryResponse<I, O>> unary<I extends Object, O extends Object>(
    connect.Spec<I, O> spec,
    I input, [
    connect.CallOptions? options,
  ]) {
    throw UnimplementedError();
  }
}

class _FakeReviewsRepository extends ReviewsRepository {
  _FakeReviewsRepository()
    : super(_FakeTransport(), AuthStorage(const FlutterSecureStorage()));

  final Queue<Future<ReviewResult<ReviewPage>>> _reviewResults = Queue();
  final List<({int page, ReviewSortOrder sortOrder})> calls = [];

  void enqueueReviewResult(Future<ReviewResult<ReviewPage>> result) {
    _reviewResults.add(result);
  }

  @override
  Future<ReviewResult<ReviewPage>> getReviews({
    required String userId,
    int page = 1,
    int pageSize = 10,
    bool reviewsOnly = true,
    ReviewSortOrder sortOrder = ReviewSortOrder.newest,
  }) async {
    calls.add((page: page, sortOrder: sortOrder));
    if (_reviewResults.isEmpty) {
      return const ReviewResult.success(
        ReviewPage(reviews: [], hasNext: false, totalItems: 0),
      );
    }
    return _reviewResults.removeFirst();
  }
}

Review _review(String id, {required String reviewerName, required int score}) {
  return Review(
    id: id,
    bookingId: 'booking-$id',
    reviewerUserId: 'reviewer-$id',
    ratedUserId: 'user-1',
    reviewerName: reviewerName,
    score: score,
    createdAt: DateTime(2025, 12, 15),
    updatedAt: DateTime(2025, 12, 15),
    reviewText: 'Review $id',
  );
}

Future<void> _pumpAsync() async {
  for (var i = 0; i < 6; i++) {
    await Future<void>.delayed(Duration.zero);
  }
}

void main() {
  test('sort changes ignore stale in-flight responses', () async {
    final repository = _FakeReviewsRepository();
    final newestResult = Completer<ReviewResult<ReviewPage>>();
    final oldestResult = Completer<ReviewResult<ReviewPage>>();
    repository
      ..enqueueReviewResult(newestResult.future)
      ..enqueueReviewResult(oldestResult.future);

    final container = ProviderContainer(
      overrides: [reviewsRepositoryProvider.overrideWith((ref) => repository)],
    );
    addTearDown(container.dispose);

    const query = ReviewListQuery(userId: 'user-1');
    final sub = container.listen(
      profileReviewListControllerProvider(query),
      (_, _) {},
      fireImmediately: true,
    );
    addTearDown(sub.close);

    await _pumpAsync();

    final sortFuture = container
        .read(profileReviewListControllerProvider(query).notifier)
        .setSortOrder(ReviewSortOrder.oldest);

    oldestResult.complete(
      ReviewResult.success(
        ReviewPage(
          reviews: [
            Review(
              id: 'oldest',
              bookingId: 'booking-oldest',
              reviewerUserId: 'reviewer-oldest',
              ratedUserId: 'user-1',
              reviewerName: 'Oldest Reviewer',
              score: 4,
              createdAt: DateTime(2025, 12, 10),
              updatedAt: DateTime(2025, 12, 10),
              reviewText: 'Oldest review',
            ),
          ],
          hasNext: false,
          totalItems: 1,
        ),
      ),
    );
    await sortFuture;

    newestResult.complete(
      ReviewResult.success(
        ReviewPage(
          reviews: [
            _review('newest', reviewerName: 'Newest Reviewer', score: 5),
          ],
          hasNext: false,
          totalItems: 1,
        ),
      ),
    );
    await _pumpAsync();

    expect(repository.calls, [
      (page: 1, sortOrder: ReviewSortOrder.newest),
      (page: 1, sortOrder: ReviewSortOrder.oldest),
    ]);
    expect(sub.read().sortOrder, ReviewSortOrder.oldest);
    expect(sub.read().reviews, hasLength(1));
    expect(sub.read().reviews.single.id, 'oldest');
  });

  test('loadMore de-duplicates overlapping review ids', () async {
    final repository = _FakeReviewsRepository();
    repository
      ..enqueueReviewResult(
        Future.value(
          ReviewResult.success(
            ReviewPage(
              reviews: [
                _review('r1', reviewerName: 'First Reviewer', score: 5),
              ],
              hasNext: true,
              totalItems: 2,
            ),
          ),
        ),
      )
      ..enqueueReviewResult(
        Future.value(
          ReviewResult.success(
            ReviewPage(
              reviews: [
                _review('r1', reviewerName: 'First Reviewer', score: 5),
                _review('r2', reviewerName: 'Second Reviewer', score: 4),
              ],
              hasNext: false,
              totalItems: 2,
            ),
          ),
        ),
      );

    final container = ProviderContainer(
      overrides: [reviewsRepositoryProvider.overrideWith((ref) => repository)],
    );
    addTearDown(container.dispose);

    const query = ReviewListQuery(userId: 'user-1');
    final sub = container.listen(
      profileReviewListControllerProvider(query),
      (_, _) {},
      fireImmediately: true,
    );
    addTearDown(sub.close);

    await _pumpAsync();
    await container
        .read(profileReviewListControllerProvider(query).notifier)
        .loadMore();

    expect(sub.read().reviews.map((review) => review.id).toList(), [
      'r1',
      'r2',
    ]);
    expect(sub.read().hasMore, isFalse);
  });
}
