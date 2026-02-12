import 'package:connectrpc/connect.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vihi_api/common/v1/pagination.pb.dart' as common;
import 'package:vihi_api/search/v1/search.pb.dart';
import 'package:vihi_api/search/v1/search.connect.client.dart';

import '../../../../core/network/api_client.dart';
import '../../domain/entities/discover_result_item.dart';
import '../../domain/entities/hashtag_search_result.dart';
import '../../domain/entities/user_search_result.dart';
import '../../domain/entities/video_search_result.dart';

/// Result wrapper for search operations.
class SearchResult<T> {
  final T? data;
  final String? error;
  final bool isSuccess;

  SearchResult.success(this.data) : error = null, isSuccess = true;
  SearchResult.failure(this.error) : data = null, isSuccess = false;
}

/// Repository for search service (Search + SearchAutocomplete).
class SearchRepository {
  final Transport _transport;

  SearchRepository(this._transport);

  SearchServiceClient get _client => SearchServiceClient(_transport);

  static const int _maxQueryLength = 150;

  /// Unified search; returns all result types (users, videos, hashtags) for discover.
  Future<SearchResult<List<DiscoverResultItem>>> search({
    required String query,
    int page = 1,
    int pageSize = 20,
  }) async {
    var trimmed = query.trim();
    if (trimmed.isEmpty) {
      return SearchResult.success([]);
    }
    if (trimmed.length > _maxQueryLength) {
      trimmed = trimmed.substring(0, _maxQueryLength);
    }
    try {
      final req = SearchRequest(
        query: trimmed,
        pagination: common.PaginationRequest(page: page, pageSize: pageSize),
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
                firstName: u.firstName,
                lastName: u.lastName,
                avatarUrl: u.avatarUrl.isNotEmpty ? u.avatarUrl : null,
              ),
            ),
          );
        } else if (r.hasVideo()) {
          final v = r.video;
          items.add(
            DiscoverResultVideo(
              VideoSearchResult(
                id: v.id,
                userId: v.userId,
                description: v.description,
                thumbnailUrl: v.thumbnailUrl.isNotEmpty ? v.thumbnailUrl : null,
                viewCount: v.viewCount.toInt(),
                likeCount: v.likeCount.toInt(),
                creatorUsername: v.creatorUsername,
                creatorAvatarUrl: v.creatorAvatarUrl.isNotEmpty
                    ? v.creatorAvatarUrl
                    : null,
                publishedAtMs: v.publishedAt.toInt(),
                // When vihi_api VideoResult has FeedVideo-shaped fields, set:
                // commentCount: v.commentCount.toInt(), shareCount: v.shareCount.toInt(),
                // bookmarkCount: v.bookmarkCount.toInt(), isLiked: v.isLiked, isBookmarked: v.isBookmarked,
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
      return SearchResult.success(items);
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
  return SearchRepository(transport);
});
