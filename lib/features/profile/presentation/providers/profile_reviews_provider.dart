import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vihi_api/gig/v1/gig.pb.dart' as gigv1;

import '../../data/repositories/profile_repository.dart';
import '../../../reviews/presentation/providers/reviews_providers.dart';

export '../../../reviews/presentation/providers/reviews_providers.dart'
    show
        ReviewListController,
        ReviewListQuery,
        ReviewListState,
        invalidateReviewData,
        myGigReviewProvider,
        reviewListControllerProvider,
        reviewStripProvider,
        reviewSummaryProvider;

typedef ProfileReviewListController = ReviewListController;
typedef ProfileReviewListQuery = ReviewListQuery;
typedef ProfileReviewListState = ReviewListState;

final profileReviewSummaryProvider = reviewSummaryProvider;
final profileReviewStripProvider = reviewStripProvider;
final profileReviewListControllerProvider = reviewListControllerProvider;

final profileGigSummaryProvider = FutureProvider.autoDispose
    .family<gigv1.UserGigSummary, String>((ref, userId) async {
      if (userId.isEmpty) {
        return gigv1.UserGigSummary();
      }
      final repo = ref.read(profileRepositoryProvider);
      final result = await repo.getUserGigSummary(userId);
      if (!result.isSuccess || result.data == null) {
        throw Exception(result.error ?? 'Failed to load gig summary');
      }
      return result.data!;
    });
