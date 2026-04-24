import 'package:connectrpc/connect.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vihi_api/common/v1/localization.pb.dart' as localizationv1;
import 'package:vihi_api/common/v1/pagination.pb.dart' as common;
import 'package:vihi_api/feed/v1/feed.pb.dart' as feedv1;
import 'package:vihi_api/feed/v1/feed.connect.client.dart';

import '../../../../core/l10n/locale_provider.dart';
import '../../../../core/network/api_client.dart';

/// Result wrapper for feed operations.
class FeedResult<T> {
  final T? data;
  final String? error;
  final bool isSuccess;

  FeedResult.success(this.data) : error = null, isSuccess = true;

  FeedResult.failure(this.error) : data = null, isSuccess = false;
}

/// Repository for feed service (GetForYouFeed, GetFollowingFeed, GetCreatorFeed).
class FeedRepository {
  final Transport _transport;
  final String _locale;

  FeedRepository(this._transport, {String locale = defaultAppLocaleTag})
    : _locale = canonicalLocaleTagFromString(locale);

  FeedServiceClient get _client => FeedServiceClient(_transport);

  localizationv1.LocaleContext get _localeContext =>
      localizationv1.LocaleContext(locale: _locale);

  /// Get For You Page feed.
  Future<FeedResult<feedv1.GetForYouFeedResponse>> getForYouFeed({
    int page = 1,
    int pageSize = 20,
    bool includeSeen = false,
    feedv1.Location? userLocation,
  }) async {
    try {
      final request = feedv1.GetForYouFeedRequest(
        pagination: common.PaginationRequest(page: page, pageSize: pageSize),
        includeSeen: includeSeen,
        userLocation: userLocation,
        localeContext: _localeContext,
      );
      final response = await _client.getForYouFeed(request);
      return FeedResult.success(response);
    } on ConnectException catch (e) {
      return FeedResult.failure(e.message);
    } catch (e) {
      return FeedResult.failure(e.toString());
    }
  }

  /// Get Following feed (videos from followed users).
  Future<FeedResult<feedv1.GetFollowingFeedResponse>> getFollowingFeed({
    int page = 1,
    int pageSize = 20,
    bool includeSeen = false,
    feedv1.Location? userLocation,
  }) async {
    try {
      final request = feedv1.GetFollowingFeedRequest(
        pagination: common.PaginationRequest(page: page, pageSize: pageSize),
        includeSeen: includeSeen,
        userLocation: userLocation,
        localeContext: _localeContext,
      );
      final response = await _client.getFollowingFeed(request);
      return FeedResult.success(response);
    } on ConnectException catch (e) {
      return FeedResult.failure(e.message);
    } catch (e) {
      return FeedResult.failure(e.toString());
    }
  }

  /// Get creator feed (videos from a specific creator). Use for profile video list.
  /// When viewer is the creator, backend returns non-public (processing/draft) as well.
  Future<FeedResult<feedv1.GetCreatorFeedResponse>> getCreatorFeed({
    required String creatorId,
    int page = 1,
    int pageSize = 20,
  }) async {
    if (creatorId.isEmpty) {
      return FeedResult.failure('creator_id is required');
    }
    try {
      final request = feedv1.GetCreatorFeedRequest(
        creatorId: creatorId,
        pagination: common.PaginationRequest(page: page, pageSize: pageSize),
        localeContext: _localeContext,
      );
      final response = await _client.getCreatorFeed(request);
      return FeedResult.success(response);
    } on ConnectException catch (e) {
      return FeedResult.failure(e.message);
    } catch (e) {
      return FeedResult.failure(e.toString());
    }
  }

  Future<FeedResult<feedv1.GetDiscoverHomeResponse>> getDiscoverHome({
    feedv1.Location? userLocation,
    int? page,
    int? pageSize,
  }) async {
    try {
      final request = feedv1.GetDiscoverHomeRequest(
        userLocation: userLocation,
        pagination: (page != null && pageSize != null)
            ? common.PaginationRequest(page: page, pageSize: pageSize)
            : null,
        localeContext: _localeContext,
      );
      final response = await _client.getDiscoverHome(request);
      return FeedResult.success(response);
    } on ConnectException catch (e) {
      return FeedResult.failure(e.message);
    } catch (e) {
      return FeedResult.failure(e.toString());
    }
  }

  Future<FeedResult<feedv1.GetDiscoverSectionResponse>> getDiscoverSection({
    required feedv1.DiscoverSectionType sectionType,
    feedv1.Location? userLocation,
    int page = 1,
    int pageSize = 20,
  }) async {
    try {
      final request = feedv1.GetDiscoverSectionRequest(
        sectionType: sectionType,
        userLocation: userLocation,
        pagination: common.PaginationRequest(page: page, pageSize: pageSize),
        localeContext: _localeContext,
      );
      final response = await _client.getDiscoverSection(request);
      return FeedResult.success(response);
    } on ConnectException catch (e) {
      return FeedResult.failure(e.message);
    } catch (e) {
      return FeedResult.failure(e.toString());
    }
  }

  /// Get bookmark feed (Saved tab). Auth required.
  Future<FeedResult<feedv1.GetBookmarkFeedResponse>> getBookmarkFeed({
    int page = 1,
    int pageSize = 20,
    String? collectionId,
  }) async {
    try {
      final request = feedv1.GetBookmarkFeedRequest(
        pagination: common.PaginationRequest(page: page, pageSize: pageSize),
        collectionId: collectionId ?? '',
        localeContext: _localeContext,
      );
      final response = await _client.getBookmarkFeed(request);
      return FeedResult.success(response);
    } on ConnectException catch (e) {
      return FeedResult.failure(e.message);
    } catch (e) {
      return FeedResult.failure(e.toString());
    }
  }

  /// Get gig posted feed (Gigs Posted tab). Auth required.
  /// [creatorId] = whose gigs to show (own or viewed user).
  Future<FeedResult<feedv1.GetGigPostedFeedResponse>> getGigPostedFeed({
    required String creatorId,
    int page = 1,
    int pageSize = 20,
    String? statusFilter,
  }) async {
    if (creatorId.isEmpty) {
      return FeedResult.failure('creator_id is required');
    }
    try {
      final request = feedv1.GetGigPostedFeedRequest(
        creatorId: creatorId,
        pagination: common.PaginationRequest(page: page, pageSize: pageSize),
        statusFilter: statusFilter,
        localeContext: _localeContext,
      );
      final response = await _client.getGigPostedFeed(request);
      return FeedResult.success(response);
    } on ConnectException catch (e) {
      return FeedResult.failure(e.message);
    } catch (e) {
      return FeedResult.failure(e.toString());
    }
  }

  /// Get gig done feed (Gigs Done tab). Auth required.
  /// [userId] = whose completed gigs as the hired pro to show (own or viewed user).
  Future<FeedResult<feedv1.GetGigDoneFeedResponse>> getGigDoneFeed({
    required String userId,
    int page = 1,
    int pageSize = 20,
    String? statusFilter,
  }) async {
    if (userId.isEmpty) {
      return FeedResult.failure('user_id is required');
    }
    try {
      final request = feedv1.GetGigDoneFeedRequest(
        userId: userId,
        pagination: common.PaginationRequest(page: page, pageSize: pageSize),
        statusFilter: statusFilter,
        localeContext: _localeContext,
      );
      final response = await _client.getGigDoneFeed(request);
      return FeedResult.success(response);
    } on ConnectException catch (e) {
      return FeedResult.failure(e.message);
    } catch (e) {
      return FeedResult.failure(e.toString());
    }
  }

  Future<FeedResult<feedv1.GetFeedItemResponse>> getFeedItem(
    String contentId,
  ) async {
    if (contentId.isEmpty) {
      return FeedResult.failure('content_id is required');
    }
    try {
      final response = await _client.getFeedItem(
        feedv1.GetFeedItemRequest(
          contentId: contentId,
          localeContext: _localeContext,
        ),
      );
      return FeedResult.success(response);
    } on ConnectException catch (e) {
      return FeedResult.failure(e.message);
    } catch (e) {
      return FeedResult.failure(e.toString());
    }
  }

  Future<FeedResult<feedv1.UpdateLocationResponse>> updateLocation({
    required feedv1.Location location,
  }) async {
    try {
      final response = await _client.updateLocation(
        feedv1.UpdateLocationRequest(location: location),
      );
      return FeedResult.success(response);
    } on ConnectException catch (e) {
      return FeedResult.failure(e.message);
    } catch (e) {
      return FeedResult.failure(e.toString());
    }
  }

  /// Mark content as "not interested".
  Future<FeedResult<feedv1.NotInterestedResponse>> notInterested({
    required feedv1.ContentType contentType,
    required String contentId,
    String? reason,
  }) async {
    try {
      final request = feedv1.NotInterestedRequest(
        contentType: contentType,
        contentId: contentId,
        reason: reason ?? '',
      );
      final response = await _client.notInterested(request);
      return FeedResult.success(response);
    } on ConnectException catch (e) {
      return FeedResult.failure(e.message);
    } catch (e) {
      return FeedResult.failure(e.toString());
    }
  }
}

/// Provider for FeedRepository.
final feedRepositoryProvider = Provider<FeedRepository>((ref) {
  final transport = ref.watch(transportProvider);
  final locale = canonicalLocaleTag(ref.watch(currentLocaleProvider));
  return FeedRepository(transport, locale: locale);
});
