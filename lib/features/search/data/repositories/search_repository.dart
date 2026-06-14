import 'package:connectrpc/connect.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vihi_api/common/v1/localization.pb.dart' as localizationv1;
import 'package:vihi_api/common/v1/pagination.pb.dart' as common;
import 'package:vihi_api/search/v1/search.pb.dart';
import 'package:vihi_api/search/v1/search.connect.client.dart';

import '../../../../core/l10n/locale_provider.dart';
import '../../../../core/l10n/localized_text_value.dart';
import '../../../../core/network/api_client.dart';
import '../../../gig/domain/gig_type.dart';
import '../../domain/entities/discover_result_item.dart';
import '../../domain/entities/hashtag_search_result.dart';
import '../../domain/entities/user_search_result.dart';
import '../../domain/entities/content_search_result.dart';

/// Result wrapper for search operations.
class SearchResult<T> {
  final T? data;
  final String? error;
  final bool isSuccess;

  SearchResult.success(this.data) : error = null, isSuccess = true;
  SearchResult.failure(this.error) : data = null, isSuccess = false;
}

class SearchPage<T> {
  const SearchPage({
    required this.items,
    this.summary = const SearchPageSummary(),
    this.page = 1,
    this.hasNext = false,
  });

  final T items;
  final SearchPageSummary summary;
  final int page;
  final bool hasNext;
}

class SearchPageSummary {
  const SearchPageSummary({
    this.totalUsers = 0,
    this.totalContents = 0,
    this.totalHashtags = 0,
    this.totalResults = 0,
  });

  final int totalUsers;
  final int totalContents;
  final int totalHashtags;
  final int totalResults;
}

/// Repository for search service (Search + SearchAutocomplete).
class SearchRepository {
  final Transport _transport;
  final String _locale;

  SearchRepository(this._transport, {String locale = defaultAppLocaleTag})
    : _locale = canonicalLocaleTagFromString(locale);

  SearchServiceClient get _client => SearchServiceClient(_transport);

  static const int _maxQueryLength = 150;

  localizationv1.LocaleContext get _localeContext =>
      localizationv1.LocaleContext(locale: _locale);

  /// Unified search; returns all result types (users, videos, hashtags) for discover.
  Future<SearchResult<List<DiscoverResultItem>>> search({
    required String query,
    int page = 1,
    int pageSize = 20,
    List<SearchType> types = const [],
    bool skipAnalytics = false,
  }) async {
    final result = await searchPage(
      query: query,
      page: page,
      pageSize: pageSize,
      types: types,
      skipAnalytics: skipAnalytics,
    );
    if (!result.isSuccess || result.data == null) {
      return SearchResult.failure(result.error);
    }
    return SearchResult.success(result.data!.items);
  }

  Future<SearchResult<SearchPage<List<DiscoverResultItem>>>> searchPage({
    required String query,
    int page = 1,
    int pageSize = 20,
    List<SearchType> types = const [],
    bool includeAllTypeSummary = false,
    bool skipAnalytics = false,
  }) async {
    var trimmed = query.trim();
    if (trimmed.isEmpty) {
      return SearchResult.success(
        SearchPage<List<DiscoverResultItem>>(items: const []),
      );
    }
    if (trimmed.length > _maxQueryLength) {
      trimmed = trimmed.substring(0, _maxQueryLength);
    }
    try {
      final req = SearchRequest(
        query: trimmed,
        types: types,
        pagination: common.PaginationRequest(page: page, pageSize: pageSize),
        includeAllTypeSummary: includeAllTypeSummary,
        skipAnalytics: skipAnalytics,
        localeContext: _localeContext,
      );
      final response = await _client.search(req);
      final items = <DiscoverResultItem>[];
      for (final r in response.results) {
        if (r.hasUser()) {
          final u = r.user;
          items.add(
            DiscoverResultUser(
              UserSearchResult(
                id: u.id,
                username: u.username,
                displayName: [
                  u.firstName,
                  u.lastName,
                ].where((value) => value.trim().isNotEmpty).join(' '),
                firstName: u.firstName,
                lastName: u.lastName,
                avatarUrl: u.avatarUrl.isNotEmpty ? u.avatarUrl : null,
              ),
            ),
          );
        } else if (r.hasContent()) {
          final v = r.content;
          // distance_km + gig now arrive directly on the search ContentResult
          // (feed-service SearchContent already computes them; privacy gating
          // happens server-side). Mirror the feed mapper: distance is only
          // surfaced for gig posts, and only when exposable (> 0). When absent
          // (older backend during rollout), gig is unset and distance is null,
          // so the tile degrades gracefully without any per-item re-fetch.
          final hasGig = v.hasGig();
          final gigType = hasGig ? gigTypeKey(v.gig.gigType) : '';
          final distanceKm = hasGig && v.distanceKm > 0 ? v.distanceKm : null;
          items.add(
            DiscoverResultVideo(
              ContentSearchResult(
                id: v.contentId,
                heroMediaAssetId: v.heroMediaAssetId,
                userId: v.userId,
                caption: v.hasBody() ? localizedDisplayText(v.body) : '',
                thumbnailUrl: v.thumbnailUrl.isNotEmpty ? v.thumbnailUrl : null,
                viewCount: v.viewCount.toInt(),
                likeCount: v.likeCount.toInt(),
                creatorUsername: v.creatorUsername,
                creatorAvatarUrl: v.creatorAvatarUrl.isNotEmpty
                    ? v.creatorAvatarUrl
                    : null,
                publishedAtMs: v.publishedAt.toInt(),
                contentType: v.contentType,
                visibilityState: v.visibilityState,
                distanceKm: distanceKm,
                gigType: gigType,
                commentCount: v.commentCount.toInt(),
                shareCount: v.shareCount.toInt(),
                bookmarkCount: v.bookmarkCount.toInt(),
                isLiked: v.isLiked,
                isBookmarked: v.isBookmarked,
              ),
            ),
          );
        } else if (r.hasHashtag()) {
          final h = r.hashtag;
          items.add(
            DiscoverResultHashtag(
              HashtagSearchResult(
                id: h.id,
                name: h.name,
                useCount: h.useCount.toInt(),
              ),
            ),
          );
        }
      }
      return SearchResult.success(
        SearchPage<List<DiscoverResultItem>>(
          items: items,
          summary: SearchPageSummary(
            totalUsers: response.summary.totalUsers.toInt(),
            totalContents: response.summary.totalContents.toInt(),
            totalHashtags: response.summary.totalHashtags.toInt(),
            totalResults: response.summary.totalResults.toInt(),
          ),
          page: response.pagination.page.toInt(),
          hasNext: response.pagination.hasNext,
        ),
      );
    } on ConnectException catch (e) {
      return SearchResult.failure(e.message);
    } catch (e) {
      return SearchResult.failure(e.toString());
    }
  }

  /// Autocomplete suggestions (e.g. for search bar).
  Future<SearchResult<List<String>>> searchAutocomplete({
    required String query,
    int limit = 10,
  }) async {
    var trimmed = query.trim();
    if (trimmed.isEmpty) {
      return SearchResult.success([]);
    }
    if (trimmed.length > _maxQueryLength) {
      trimmed = trimmed.substring(0, _maxQueryLength);
    }
    try {
      final req = SearchAutocompleteRequest(query: trimmed, limit: limit);
      final response = await _client.searchAutocomplete(req);
      return SearchResult.success(response.suggestions.map((s) => s).toList());
    } on ConnectException catch (e) {
      return SearchResult.failure(e.message);
    } catch (e) {
      return SearchResult.failure(e.toString());
    }
  }
}

final searchRepositoryProvider = Provider<SearchRepository>((ref) {
  final transport = ref.watch(transportProvider);
  final locale = canonicalLocaleTag(ref.watch(currentLocaleProvider));
  return SearchRepository(transport, locale: locale);
});
