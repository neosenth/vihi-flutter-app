import 'dart:async';
import 'dart:collection';

import 'package:connectrpc/connect.dart' as connect;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vihi/core/storage/auth_storage.dart';
import 'package:vihi/features/profile/data/repositories/profile_repository.dart';
import 'package:vihi/features/profile/domain/entities/profile_review.dart';
import 'package:vihi/features/profile/presentation/providers/profile_reviews_provider.dart';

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

class _FakeProfileRepository extends ProfileRepository {
  _FakeProfileRepository()
    : super(_FakeTransport(), AuthStorage(const FlutterSecureStorage()));

  final Queue<Future<ProfileResult<ProfileReviewPage>>> _reviewResults =
      Queue();
  final List<({int page, ProfileReviewSortOrder sortOrder})> calls = [];

  void enqueueReviewResult(Future<ProfileResult<ProfileReviewPage>> result) {
    _reviewResults.add(result);
  }

  @override
  Future<ProfileResult<ProfileReviewPage>> getProfileReviews({
    required String userId,
    int page = 1,
    int pageSize = 10,
    bool reviewsOnly = true,
    ProfileReviewSortOrder sortOrder = ProfileReviewSortOrder.newest,
  }) async {
    calls.add((page: page, sortOrder: sortOrder));
    if (_reviewResults.isEmpty) {
      return ProfileResult.success(
        ProfileReviewPage(reviews: [], hasNext: false, totalItems: 0),
      );
    }
    return _reviewResults.removeFirst();
  }
}

ProfileReview _review(
  String id, {
  required String reviewerName,
  required int score,
}) {
  return ProfileReview(
    id: id,
    reviewerUserId: 'reviewer-$id',
    reviewerName: reviewerName,
    score: score,
    createdAt: DateTime(2025, 12, 15),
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
    final repository = _FakeProfileRepository();
    final newestResult = Completer<ProfileResult<ProfileReviewPage>>();
    final oldestResult = Completer<ProfileResult<ProfileReviewPage>>();
    repository
      ..enqueueReviewResult(newestResult.future)
      ..enqueueReviewResult(oldestResult.future);

    final container = ProviderContainer(
      overrides: [profileRepositoryProvider.overrideWith((ref) => repository)],
    );
    addTearDown(container.dispose);

    const query = ProfileReviewListQuery(userId: 'user-1');
    final sub = container.listen(
      profileReviewListControllerProvider(query),
      (_, _) {},
      fireImmediately: true,
    );
    addTearDown(sub.close);

    await _pumpAsync();

    final sortFuture = container
        .read(profileReviewListControllerProvider(query).notifier)
        .setSortOrder(ProfileReviewSortOrder.oldest);

    oldestResult.complete(
      ProfileResult.success(
        ProfileReviewPage(
          reviews: [
            ProfileReview(
              id: 'oldest',
              reviewerUserId: 'reviewer-oldest',
              reviewerName: 'Oldest Reviewer',
              score: 4,
              createdAt: DateTime(2025, 12, 10),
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
      ProfileResult.success(
        ProfileReviewPage(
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
      (page: 1, sortOrder: ProfileReviewSortOrder.newest),
      (page: 1, sortOrder: ProfileReviewSortOrder.oldest),
    ]);
    expect(sub.read().sortOrder, ProfileReviewSortOrder.oldest);
    expect(sub.read().reviews, hasLength(1));
    expect(sub.read().reviews.single.id, 'oldest');
  });

  test('loadMore de-duplicates overlapping review ids', () async {
    final repository = _FakeProfileRepository();
    repository
      ..enqueueReviewResult(
        Future.value(
          ProfileResult.success(
            ProfileReviewPage(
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
          ProfileResult.success(
            ProfileReviewPage(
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
      overrides: [profileRepositoryProvider.overrideWith((ref) => repository)],
    );
    addTearDown(container.dispose);

    const query = ProfileReviewListQuery(userId: 'user-1');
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
