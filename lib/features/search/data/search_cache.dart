import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vihi_api/feed/v1/feed.pbenum.dart' as feedv1;

import '../../../core/cache/api_cache_policy.dart';
import '../../../core/cache/cache_key_builder.dart';
import '../../../core/cache/sqlite_api_cache_service.dart';
import '../../../core/db/app_database.dart';
import '../../video_player/core/feed_content_snapshot_codec.dart';
import '../domain/entities/content_search_result.dart';
import '../domain/entities/discover_home_data.dart';
import '../domain/entities/discover_result_item.dart';
import '../domain/entities/hashtag_search_result.dart';
import '../domain/entities/trending_search_query.dart';
import '../domain/entities/user_search_result.dart';
import 'repositories/search_repository.dart';

class SearchResultsCacheSnapshot {
  const SearchResultsCacheSnapshot({
    required this.items,
    required this.summary,
    required this.page,
    required this.hasMore,
  });

  final List<DiscoverResultItem> items;
  final SearchPageSummary summary;
  final int page;
  final bool hasMore;
}

class DiscoverSectionCacheSnapshot {
  const DiscoverSectionCacheSnapshot({
    required this.section,
    required this.page,
    required this.hasMore,
    this.notice,
  });

  final DiscoverHomeSectionData section;
  final int page;
  final bool hasMore;
  final DiscoverNoticeData? notice;
}

class SearchCacheStore {
  SearchCacheStore(this._apiCache, this._database);

  static const _maxResultEntriesPerNamespace = 200;
  static const _maxAutocompleteEntries = 400;
  static const _maxRecentEntries = 10;
  static const _maxDiscoverEntries = 32;
  static const _recentNamespace = 'discover_search_recents';

  final SqliteApiCacheService _apiCache;
  final AppDatabase _database;

  Future<CachedValue<SearchResultsCacheSnapshot>?> getOverlayResults({
    required String viewerId,
    required String query,
    required String tabKey,
  }) {
    return _getResultsSnapshot(
      policy: ApiCachePolicies.searchOverlayResults,
      viewerId: viewerId,
      args: {'query': _normalizeQuery(query), 'tab': tabKey},
    );
  }

  Future<void> putOverlayResults({
    required String viewerId,
    required String query,
    required String tabKey,
    required SearchResultsCacheSnapshot snapshot,
  }) async {
    await _putResultsSnapshot(
      policy: ApiCachePolicies.searchOverlayResults,
      viewerId: viewerId,
      args: {'query': _normalizeQuery(query), 'tab': tabKey},
      snapshot: snapshot,
    );
    await _apiCache.pruneNamespace(
      namespace: ApiCachePolicies.searchOverlayResults.namespace,
      userScope: viewerId.trim(),
      maxEntries: _maxResultEntriesPerNamespace,
    );
  }

  Future<CachedValue<SearchResultsCacheSnapshot>?> getMixedResults({
    required String viewerId,
    required String query,
  }) {
    return _getResultsSnapshot(
      policy: ApiCachePolicies.searchMixedResults,
      viewerId: viewerId,
      args: {'query': _normalizeQuery(query)},
    );
  }

  Future<void> putMixedResults({
    required String viewerId,
    required String query,
    required SearchResultsCacheSnapshot snapshot,
  }) async {
    await _putResultsSnapshot(
      policy: ApiCachePolicies.searchMixedResults,
      viewerId: viewerId,
      args: {'query': _normalizeQuery(query)},
      snapshot: snapshot,
    );
    await _apiCache.pruneNamespace(
      namespace: ApiCachePolicies.searchMixedResults.namespace,
      userScope: viewerId.trim(),
      maxEntries: _maxResultEntriesPerNamespace,
    );
  }

  Future<CachedValue<List<String>>?> getAutocomplete({
    required String viewerId,
    required String query,
  }) {
    final userScope = viewerId.trim();
    if (userScope.isEmpty) {
      return Future.value(null);
    }
    final policy = ApiCachePolicies.searchAutocomplete;
    final cacheKey = buildApiCacheKey(
      namespace: policy.namespace,
      userScope: userScope,
      args: {'query': _normalizeQuery(query)},
    );
    return _apiCache.get<List<String>>(
      cacheKey: cacheKey,
      namespace: policy.namespace,
      userScope: userScope,
      decode: (payload) {
        return (payload['suggestions'] as List<dynamic>? ?? const [])
            .whereType<String>()
            .toList(growable: false);
      },
    );
  }

  Future<void> putAutocomplete({
    required String viewerId,
    required String query,
    required List<String> suggestions,
  }) async {
    final userScope = viewerId.trim();
    if (userScope.isEmpty) {
      return;
    }
    final policy = ApiCachePolicies.searchAutocomplete;
    final cacheKey = buildApiCacheKey(
      namespace: policy.namespace,
      userScope: userScope,
      args: {'query': _normalizeQuery(query)},
    );
    await _apiCache.put(
      cacheKey: cacheKey,
      namespace: policy.namespace,
      userScope: userScope,
      ttl: policy.ttl,
      version: policy.version,
      payload: {'suggestions': suggestions},
    );
    await _apiCache.pruneNamespace(
      namespace: policy.namespace,
      userScope: userScope,
      maxEntries: _maxAutocompleteEntries,
    );
  }

  Future<List<String>> getRecentSearches({required String viewerId}) async {
    final userScope = viewerId.trim();
    if (userScope.isEmpty) {
      return const [];
    }
    final row = await _database.featureCacheDao.getEntry(
      namespace: _recentNamespace,
      entryKey: userScope,
    );
    if (row == null) {
      return const [];
    }
    try {
      final payload = jsonDecode(row.payload) as Map<String, dynamic>;
      return (payload['queries'] as List<dynamic>? ?? const [])
          .whereType<String>()
          .map((entry) => entry.trim())
          .where((entry) => entry.isNotEmpty)
          .take(_maxRecentEntries)
          .toList(growable: false);
    } catch (_) {
      return const [];
    }
  }

  Future<void> putRecentSearches({
    required String viewerId,
    required List<String> queries,
  }) async {
    final userScope = viewerId.trim();
    if (userScope.isEmpty) {
      return;
    }
    await _database.featureCacheDao.putEntry(
      namespace: _recentNamespace,
      entryKey: userScope,
      payload: jsonEncode({
        'queries': queries.take(_maxRecentEntries).toList(growable: false),
      }),
      savedAtMs: DateTime.now().millisecondsSinceEpoch,
    );
  }

  Future<CachedValue<DiscoverSectionCacheSnapshot>?> getDiscoverSection({
    required String viewerId,
    required String sectionKey,
    required String locationSignature,
  }) {
    final userScope = viewerId.trim();
    if (userScope.isEmpty) {
      return Future.value(null);
    }
    final policy = ApiCachePolicies.discoverSectionPage;
    final cacheKey = buildApiCacheKey(
      namespace: policy.namespace,
      userScope: userScope,
      args: {'section': sectionKey, 'location': locationSignature},
    );
    return _apiCache.get<DiscoverSectionCacheSnapshot>(
      cacheKey: cacheKey,
      namespace: policy.namespace,
      userScope: userScope,
      decode: _decodeDiscoverSectionSnapshot,
    );
  }

  Future<void> putDiscoverSection({
    required String viewerId,
    required String sectionKey,
    required String locationSignature,
    required DiscoverSectionCacheSnapshot snapshot,
  }) async {
    final userScope = viewerId.trim();
    if (userScope.isEmpty) {
      return;
    }
    final policy = ApiCachePolicies.discoverSectionPage;
    final cacheKey = buildApiCacheKey(
      namespace: policy.namespace,
      userScope: userScope,
      args: {'section': sectionKey, 'location': locationSignature},
    );
    await _apiCache.put(
      cacheKey: cacheKey,
      namespace: policy.namespace,
      userScope: userScope,
      ttl: policy.ttl,
      version: policy.version,
      payload: _encodeDiscoverSectionSnapshot(snapshot),
    );
    await _apiCache.pruneNamespace(
      namespace: policy.namespace,
      userScope: userScope,
      maxEntries: _maxDiscoverEntries,
    );
  }

  Future<CachedValue<SearchResultsCacheSnapshot>?> _getResultsSnapshot({
    required ApiCachePolicy policy,
    required String viewerId,
    required Map<String, Object?> args,
  }) {
    final userScope = viewerId.trim();
    if (userScope.isEmpty) {
      return Future.value(null);
    }
    final cacheKey = buildApiCacheKey(
      namespace: policy.namespace,
      userScope: userScope,
      args: args,
    );
    return _apiCache.get<SearchResultsCacheSnapshot>(
      cacheKey: cacheKey,
      namespace: policy.namespace,
      userScope: userScope,
      decode: _decodeResultsSnapshot,
    );
  }

  Future<void> _putResultsSnapshot({
    required ApiCachePolicy policy,
    required String viewerId,
    required Map<String, Object?> args,
    required SearchResultsCacheSnapshot snapshot,
  }) {
    final userScope = viewerId.trim();
    if (userScope.isEmpty) {
      return Future.value();
    }
    final cacheKey = buildApiCacheKey(
      namespace: policy.namespace,
      userScope: userScope,
      args: args,
    );
    return _apiCache.put(
      cacheKey: cacheKey,
      namespace: policy.namespace,
      userScope: userScope,
      ttl: policy.ttl,
      version: policy.version,
      payload: _encodeResultsSnapshot(snapshot),
    );
  }

  String _normalizeQuery(String query) => query.trim().toLowerCase();
}

Map<String, dynamic> encodeDiscoverResultItemForCache(DiscoverResultItem item) {
  if (item is DiscoverResultUser) {
    return {
      'type': 'user',
      'id': item.user.id,
      'username': item.user.username,
      'displayName': item.user.displayName,
      'firstName': item.user.firstName,
      'lastName': item.user.lastName,
      'avatarUrl': item.user.avatarUrl,
    };
  }
  if (item is DiscoverResultVideo) {
    return {
      'type': 'video',
      'id': item.video.id,
      'heroMediaAssetId': item.video.heroMediaAssetId,
      'userId': item.video.userId,
      'caption': item.video.caption,
      'thumbnailUrl': item.video.thumbnailUrl,
      'viewCount': item.video.viewCount,
      'likeCount': item.video.likeCount,
      'creatorUsername': item.video.creatorUsername,
      'creatorAvatarUrl': item.video.creatorAvatarUrl,
      'publishedAtMs': item.video.publishedAtMs,
      'contentType': item.video.contentType,
      'visibilityState': item.video.visibilityState,
      'distanceKm': item.video.distanceKm,
      'gigType': item.video.gigType,
      'commentCount': item.video.commentCount,
      'shareCount': item.video.shareCount,
      'bookmarkCount': item.video.bookmarkCount,
      'isLiked': item.video.isLiked,
      'isBookmarked': item.video.isBookmarked,
    };
  }
  final hashtag = (item as DiscoverResultHashtag).hashtag;
  return {
    'type': 'hashtag',
    'id': hashtag.id,
    'name': hashtag.name,
    'useCount': hashtag.useCount,
  };
}

DiscoverResultItem? decodeDiscoverResultItemFromCache(
  Map<String, dynamic> map,
) {
  switch (map['type'] as String? ?? '') {
    case 'user':
      return DiscoverResultUser(
        UserSearchResult(
          id: map['id'] as String? ?? '',
          username: map['username'] as String? ?? '',
          displayName: map['displayName'] as String? ?? '',
          firstName: map['firstName'] as String? ?? '',
          lastName: map['lastName'] as String? ?? '',
          avatarUrl: map['avatarUrl'] as String?,
        ),
      );
    case 'video':
      return DiscoverResultVideo(
        ContentSearchResult(
          id: map['id'] as String? ?? '',
          heroMediaAssetId: map['heroMediaAssetId'] as String? ?? '',
          userId: map['userId'] as String? ?? '',
          caption: map['caption'] as String? ?? '',
          thumbnailUrl: map['thumbnailUrl'] as String?,
          viewCount: (map['viewCount'] as num?)?.toInt() ?? 0,
          likeCount: (map['likeCount'] as num?)?.toInt() ?? 0,
          creatorUsername: map['creatorUsername'] as String? ?? '',
          creatorAvatarUrl: map['creatorAvatarUrl'] as String?,
          publishedAtMs: (map['publishedAtMs'] as num?)?.toInt() ?? 0,
          contentType: map['contentType'] as String? ?? '',
          visibilityState: map['visibilityState'] as String? ?? '',
          distanceKm: (map['distanceKm'] as num?)?.toDouble(),
          gigType: map['gigType'] as String? ?? '',
          commentCount: (map['commentCount'] as num?)?.toInt() ?? 0,
          shareCount: (map['shareCount'] as num?)?.toInt() ?? 0,
          bookmarkCount: (map['bookmarkCount'] as num?)?.toInt() ?? 0,
          isLiked: map['isLiked'] as bool? ?? false,
          isBookmarked: map['isBookmarked'] as bool? ?? false,
        ),
      );
    case 'hashtag':
      return DiscoverResultHashtag(
        HashtagSearchResult(
          id: map['id'] as String? ?? '',
          name: map['name'] as String? ?? '',
          useCount: (map['useCount'] as num?)?.toInt() ?? 0,
        ),
      );
  }
  return null;
}

Map<String, dynamic> _encodeResultsSnapshot(
  SearchResultsCacheSnapshot snapshot,
) {
  return {
    'items': snapshot.items
        .map(encodeDiscoverResultItemForCache)
        .toList(growable: false),
    'summary': {
      'totalUsers': snapshot.summary.totalUsers,
      'totalContents': snapshot.summary.totalContents,
      'totalHashtags': snapshot.summary.totalHashtags,
      'totalResults': snapshot.summary.totalResults,
    },
    'page': snapshot.page,
    'hasMore': snapshot.hasMore,
  };
}

SearchResultsCacheSnapshot _decodeResultsSnapshot(
  Map<String, dynamic> payload,
) {
  final summary = payload['summary'];
  final summaryJson = summary is Map<String, dynamic>
      ? summary
      : summary is Map
      ? summary.cast<String, dynamic>()
      : const <String, dynamic>{};
  return SearchResultsCacheSnapshot(
    items: (payload['items'] as List<dynamic>? ?? const [])
        .whereType<Map>()
        .map(
          (entry) =>
              decodeDiscoverResultItemFromCache(entry.cast<String, dynamic>()),
        )
        .whereType<DiscoverResultItem>()
        .toList(growable: false),
    summary: SearchPageSummary(
      totalUsers: (summaryJson['totalUsers'] as num?)?.toInt() ?? 0,
      totalContents: (summaryJson['totalContents'] as num?)?.toInt() ?? 0,
      totalHashtags: (summaryJson['totalHashtags'] as num?)?.toInt() ?? 0,
      totalResults: (summaryJson['totalResults'] as num?)?.toInt() ?? 0,
    ),
    page: (payload['page'] as num?)?.toInt() ?? 1,
    hasMore: (payload['hasMore'] as bool?) ?? false,
  );
}

Map<String, dynamic> _encodeDiscoverSectionSnapshot(
  DiscoverSectionCacheSnapshot snapshot,
) {
  return {
    'section': {
      'type': snapshot.section.type.value,
      'title': snapshot.section.title,
      'hasMore': snapshot.section.hasMore,
      'feedItems': snapshot.section.feedItems
          .map(encodeFeedContentSnapshot)
          .toList(growable: false),
      'creators': snapshot.section.creators
          .map(
            (creator) => {
              'id': creator.id,
              'username': creator.username,
              'displayName': creator.displayName,
              'firstName': creator.firstName,
              'lastName': creator.lastName,
              'avatarUrl': creator.avatarUrl,
              'isFollowing': creator.isFollowing,
              'followsViewer': creator.followsViewer,
              'isFollowLoading': creator.isFollowLoading,
            },
          )
          .toList(growable: false),
      'hashtags': snapshot.section.hashtags
          .map(
            (hashtag) => {
              'id': hashtag.id,
              'name': hashtag.name,
              'useCount': hashtag.useCount,
            },
          )
          .toList(growable: false),
      'searchQueries': snapshot.section.searchQueries
          .map((query) => {'query': query.query, 'useCount': query.useCount})
          .toList(growable: false),
    },
    'page': snapshot.page,
    'hasMore': snapshot.hasMore,
    'notice': snapshot.notice == null
        ? null
        : {
            'type': snapshot.notice!.type.value,
            'title': snapshot.notice!.title,
            'message': snapshot.notice!.message,
          },
  };
}

DiscoverSectionCacheSnapshot _decodeDiscoverSectionSnapshot(
  Map<String, dynamic> payload,
) {
  final sectionPayload = payload['section'];
  final sectionJson = sectionPayload is Map<String, dynamic>
      ? sectionPayload
      : sectionPayload is Map
      ? sectionPayload.cast<String, dynamic>()
      : const <String, dynamic>{};
  final noticePayload = payload['notice'];
  final noticeJson = noticePayload is Map<String, dynamic>
      ? noticePayload
      : noticePayload is Map
      ? noticePayload.cast<String, dynamic>()
      : null;
  return DiscoverSectionCacheSnapshot(
    section: DiscoverHomeSectionData(
      type:
          feedv1.DiscoverSectionType.valueOf(
            (sectionJson['type'] as num?)?.toInt() ?? 0,
          ) ??
          feedv1.DiscoverSectionType.DISCOVER_SECTION_TYPE_UNSPECIFIED,
      title: sectionJson['title'] as String? ?? '',
      hasMore: sectionJson['hasMore'] as bool? ?? false,
      feedItems: (sectionJson['feedItems'] as List<dynamic>? ?? const [])
          .whereType<Map>()
          .map(
            (entry) => decodeFeedContentSnapshot(entry.cast<String, dynamic>()),
          )
          .where((entry) => entry.id.isNotEmpty)
          .toList(growable: false),
      creators: (sectionJson['creators'] as List<dynamic>? ?? const [])
          .whereType<Map>()
          .map((entry) => entry.cast<String, dynamic>())
          .map(
            (entry) => UserSearchResult(
              id: entry['id'] as String? ?? '',
              username: entry['username'] as String? ?? '',
              displayName: entry['displayName'] as String? ?? '',
              firstName: entry['firstName'] as String? ?? '',
              lastName: entry['lastName'] as String? ?? '',
              avatarUrl: entry['avatarUrl'] as String?,
              isFollowing: entry['isFollowing'] as bool? ?? false,
              followsViewer: entry['followsViewer'] as bool? ?? false,
              isFollowLoading: entry['isFollowLoading'] as bool? ?? false,
            ),
          )
          .where((entry) => entry.id.isNotEmpty)
          .toList(growable: false),
      hashtags: (sectionJson['hashtags'] as List<dynamic>? ?? const [])
          .whereType<Map>()
          .map((entry) => entry.cast<String, dynamic>())
          .map(
            (entry) => HashtagSearchResult(
              id: entry['id'] as String? ?? '',
              name: entry['name'] as String? ?? '',
              useCount: (entry['useCount'] as num?)?.toInt() ?? 0,
            ),
          )
          .where((entry) => entry.id.isNotEmpty)
          .toList(growable: false),
      searchQueries:
          (sectionJson['searchQueries'] as List<dynamic>? ?? const [])
              .whereType<Map>()
              .map((entry) => entry.cast<String, dynamic>())
              .map(
                (entry) => TrendingSearchQuery(
                  query: entry['query'] as String? ?? '',
                  useCount: (entry['useCount'] as num?)?.toInt() ?? 0,
                ),
              )
              .where((entry) => entry.query.trim().isNotEmpty)
              .toList(growable: false),
    ),
    page: (payload['page'] as num?)?.toInt() ?? 1,
    hasMore: (payload['hasMore'] as bool?) ?? false,
    notice: noticeJson == null
        ? null
        : DiscoverNoticeData(
            type:
                feedv1.DiscoverHomeNoticeType.valueOf(
                  (noticeJson['type'] as num?)?.toInt() ?? 0,
                ) ??
                feedv1
                    .DiscoverHomeNoticeType
                    .DISCOVER_HOME_NOTICE_TYPE_UNSPECIFIED,
            title: noticeJson['title'] as String? ?? '',
            message: noticeJson['message'] as String? ?? '',
          ),
  );
}

final searchCacheStoreProvider = Provider<SearchCacheStore>((ref) {
  return SearchCacheStore(
    ref.read(sqliteApiCacheServiceProvider),
    ref.read(appDatabaseProvider),
  );
});
