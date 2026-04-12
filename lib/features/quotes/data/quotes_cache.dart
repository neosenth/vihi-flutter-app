import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vihi_api/gig/v1/gig.pb.dart' as gigv1;

import '../../../core/cache/api_cache_policy.dart';
import '../../../core/cache/cache_key_builder.dart';
import '../../../core/cache/proto_cache_codec.dart';
import '../../../core/cache/sqlite_api_cache_service.dart';
import '../../../shared/providers/auth_state_provider.dart';

class ReceivedQuoteGigsCacheSnapshot {
  const ReceivedQuoteGigsCacheSnapshot({
    required this.gigs,
    required this.totalGigCount,
    required this.pendingGigCount,
    required this.page,
    required this.hasMore,
  });

  final List<gigv1.ReceivedQuoteGigSummary> gigs;
  final int totalGigCount;
  final int pendingGigCount;
  final int page;
  final bool hasMore;
}

class PlacedQuotesCacheSnapshot {
  const PlacedQuotesCacheSnapshot({
    required this.quotes,
    required this.totalCount,
    required this.page,
    required this.hasMore,
  });

  final List<gigv1.Quote> quotes;
  final int totalCount;
  final int page;
  final bool hasMore;
}

class ReceivedQuoteGigViewCacheSnapshot {
  const ReceivedQuoteGigViewCacheSnapshot({
    required this.gig,
    required this.quotes,
  });

  final gigv1.Gig gig;
  final List<gigv1.Quote> quotes;
}

class QuotesCache {
  QuotesCache(this._cache);

  final SqliteApiCacheService _cache;

  Future<CachedValue<ReceivedQuoteGigsCacheSnapshot>?> getReceivedQuoteGigs({
    required String viewerId,
    required String filterKey,
  }) {
    final userScope = _userScope(viewerId);
    if (userScope.isEmpty) {
      return Future.value(null);
    }
    final policy = ApiCachePolicies.quotesReceivedList;
    final cacheKey = buildApiCacheKey(
      namespace: policy.namespace,
      userScope: userScope,
      args: {'filter': filterKey},
    );
    return _cache.get<ReceivedQuoteGigsCacheSnapshot>(
      cacheKey: cacheKey,
      namespace: policy.namespace,
      userScope: userScope,
      decode: _decodeReceivedQuoteGigsSnapshot,
    );
  }

  Future<void> putReceivedQuoteGigs({
    required String viewerId,
    required String filterKey,
    required ReceivedQuoteGigsCacheSnapshot snapshot,
  }) {
    final userScope = _userScope(viewerId);
    if (userScope.isEmpty) {
      return Future.value();
    }
    final policy = ApiCachePolicies.quotesReceivedList;
    final cacheKey = buildApiCacheKey(
      namespace: policy.namespace,
      userScope: userScope,
      args: {'filter': filterKey},
    );
    return _cache.put(
      cacheKey: cacheKey,
      namespace: policy.namespace,
      userScope: userScope,
      ttl: policy.ttl,
      version: policy.version,
      payload: _encodeReceivedQuoteGigsSnapshot(snapshot),
    );
  }

  Future<CachedValue<PlacedQuotesCacheSnapshot>?> getPlacedQuotes({
    required String viewerId,
  }) {
    final userScope = _userScope(viewerId);
    if (userScope.isEmpty) {
      return Future.value(null);
    }
    final policy = ApiCachePolicies.quotesPlacedList;
    final cacheKey = buildApiCacheKey(
      namespace: policy.namespace,
      userScope: userScope,
      args: const {'kind': 'list'},
    );
    return _cache.get<PlacedQuotesCacheSnapshot>(
      cacheKey: cacheKey,
      namespace: policy.namespace,
      userScope: userScope,
      decode: _decodePlacedQuotesSnapshot,
    );
  }

  Future<void> putPlacedQuotes({
    required String viewerId,
    required PlacedQuotesCacheSnapshot snapshot,
  }) async {
    final userScope = _userScope(viewerId);
    if (userScope.isEmpty) {
      return;
    }
    final policy = ApiCachePolicies.quotesPlacedList;
    final cacheKey = buildApiCacheKey(
      namespace: policy.namespace,
      userScope: userScope,
      args: const {'kind': 'list'},
    );
    await _cache.put(
      cacheKey: cacheKey,
      namespace: policy.namespace,
      userScope: userScope,
      ttl: policy.ttl,
      version: policy.version,
      payload: _encodePlacedQuotesSnapshot(snapshot),
    );
    await putPlacedQuoteCount(
      viewerId: viewerId,
      totalCount: snapshot.totalCount,
    );
  }

  Future<CachedValue<int>?> getPlacedQuoteCount({required String viewerId}) {
    final userScope = _userScope(viewerId);
    if (userScope.isEmpty) {
      return Future.value(null);
    }
    final policy = ApiCachePolicies.quotesPlacedList;
    final cacheKey = buildApiCacheKey(
      namespace: policy.namespace,
      userScope: userScope,
      args: const {'kind': 'count'},
    );
    return _cache.get<int>(
      cacheKey: cacheKey,
      namespace: policy.namespace,
      userScope: userScope,
      decode: (payload) => (payload['totalCount'] as num?)?.toInt() ?? 0,
    );
  }

  Future<void> putPlacedQuoteCount({
    required String viewerId,
    required int totalCount,
  }) {
    final userScope = _userScope(viewerId);
    if (userScope.isEmpty) {
      return Future.value();
    }
    final policy = ApiCachePolicies.quotesPlacedList;
    final cacheKey = buildApiCacheKey(
      namespace: policy.namespace,
      userScope: userScope,
      args: const {'kind': 'count'},
    );
    return _cache.put(
      cacheKey: cacheKey,
      namespace: policy.namespace,
      userScope: userScope,
      ttl: policy.ttl,
      version: policy.version,
      payload: {'totalCount': totalCount},
    );
  }

  Future<CachedValue<ReceivedQuoteGigViewCacheSnapshot>?> getGigView({
    required String viewerId,
    required String gigId,
  }) {
    final userScope = _userScope(viewerId);
    final normalizedGigId = gigId.trim();
    if (userScope.isEmpty || normalizedGigId.isEmpty) {
      return Future.value(null);
    }
    final policy = ApiCachePolicies.quotesGigView;
    final cacheKey = buildApiCacheKey(
      namespace: policy.namespace,
      userScope: userScope,
      args: {'gigId': normalizedGigId},
    );
    return _cache.get<ReceivedQuoteGigViewCacheSnapshot>(
      cacheKey: cacheKey,
      namespace: policy.namespace,
      userScope: userScope,
      decode: _decodeGigViewSnapshot,
    );
  }

  Future<void> putGigView({
    required String viewerId,
    required String gigId,
    required ReceivedQuoteGigViewCacheSnapshot snapshot,
  }) {
    final userScope = _userScope(viewerId);
    final normalizedGigId = gigId.trim();
    if (userScope.isEmpty || normalizedGigId.isEmpty) {
      return Future.value();
    }
    final policy = ApiCachePolicies.quotesGigView;
    final cacheKey = buildApiCacheKey(
      namespace: policy.namespace,
      userScope: userScope,
      args: {'gigId': normalizedGigId},
    );
    return _cache.put(
      cacheKey: cacheKey,
      namespace: policy.namespace,
      userScope: userScope,
      ttl: policy.ttl,
      version: policy.version,
      payload: _encodeGigViewSnapshot(snapshot),
    );
  }

  Future<void> invalidateAllForViewer({required String viewerId}) async {
    final userScope = _userScope(viewerId);
    if (userScope.isEmpty) {
      return;
    }
    await _cache.invalidate(
      namespace: ApiCachePolicies.quotesReceivedList.namespace,
      userScope: userScope,
    );
    await _cache.invalidate(
      namespace: ApiCachePolicies.quotesPlacedList.namespace,
      userScope: userScope,
    );
    await _cache.invalidate(
      namespace: ApiCachePolicies.quotesGigView.namespace,
      userScope: userScope,
    );
  }

  Future<void> invalidateGigView({
    required String viewerId,
    required String gigId,
  }) async {
    final userScope = _userScope(viewerId);
    if (userScope.isEmpty || gigId.trim().isEmpty) {
      return;
    }
    await _cache.invalidate(
      namespace: ApiCachePolicies.quotesGigView.namespace,
      userScope: userScope,
    );
  }

  String _userScope(String viewerId) => viewerId.trim();
}

Map<String, dynamic> _encodeReceivedQuoteGigsSnapshot(
  ReceivedQuoteGigsCacheSnapshot snapshot,
) {
  return {
    'gigs': encodeProtoMessageListForCache(snapshot.gigs),
    'totalGigCount': snapshot.totalGigCount,
    'pendingGigCount': snapshot.pendingGigCount,
    'page': snapshot.page,
    'hasMore': snapshot.hasMore,
  };
}

ReceivedQuoteGigsCacheSnapshot _decodeReceivedQuoteGigsSnapshot(
  Map<String, dynamic> payload,
) {
  return ReceivedQuoteGigsCacheSnapshot(
    gigs: decodeProtoMessageListFromCache(
      payload['gigs'] as List<dynamic>? ?? const <dynamic>[],
      gigv1.ReceivedQuoteGigSummary.new,
    ),
    totalGigCount: (payload['totalGigCount'] as num?)?.toInt() ?? 0,
    pendingGigCount: (payload['pendingGigCount'] as num?)?.toInt() ?? 0,
    page: (payload['page'] as num?)?.toInt() ?? 1,
    hasMore: (payload['hasMore'] as bool?) ?? false,
  );
}

Map<String, dynamic> _encodePlacedQuotesSnapshot(
  PlacedQuotesCacheSnapshot snapshot,
) {
  return {
    'quotes': encodeProtoMessageListForCache(snapshot.quotes),
    'totalCount': snapshot.totalCount,
    'page': snapshot.page,
    'hasMore': snapshot.hasMore,
  };
}

PlacedQuotesCacheSnapshot _decodePlacedQuotesSnapshot(
  Map<String, dynamic> payload,
) {
  return PlacedQuotesCacheSnapshot(
    quotes: decodeProtoMessageListFromCache(
      payload['quotes'] as List<dynamic>? ?? const <dynamic>[],
      gigv1.Quote.new,
    ),
    totalCount: (payload['totalCount'] as num?)?.toInt() ?? 0,
    page: (payload['page'] as num?)?.toInt() ?? 1,
    hasMore: (payload['hasMore'] as bool?) ?? false,
  );
}

Map<String, dynamic> _encodeGigViewSnapshot(
  ReceivedQuoteGigViewCacheSnapshot snapshot,
) {
  return {
    'gig': encodeProtoMessageForCache(snapshot.gig),
    'quotes': encodeProtoMessageListForCache(snapshot.quotes),
  };
}

ReceivedQuoteGigViewCacheSnapshot _decodeGigViewSnapshot(
  Map<String, dynamic> payload,
) {
  final gig = decodeProtoMessageFromCache(
    payload['gig'] as String?,
    gigv1.Gig.new,
  );
  return ReceivedQuoteGigViewCacheSnapshot(
    gig: gig ?? gigv1.Gig(),
    quotes: decodeProtoMessageListFromCache(
      payload['quotes'] as List<dynamic>? ?? const <dynamic>[],
      gigv1.Quote.new,
    ),
  );
}

final quotesCacheProvider = Provider<QuotesCache>((ref) {
  return QuotesCache(ref.read(sqliteApiCacheServiceProvider));
});

Future<void> invalidateQuotesCacheForCurrentViewer(
  WidgetRef ref, {
  String? gigId,
}) async {
  final authState =
      ref.read(authStateProvider).value ??
      await ref.read(authStateProvider.future);
  if (authState?.status != AuthStatus.authenticated) {
    return;
  }
  final viewerId = authState?.user?.id.trim() ?? '';
  if (viewerId.isEmpty) {
    return;
  }
  final cache = ref.read(quotesCacheProvider);
  await cache.invalidateAllForViewer(viewerId: viewerId);
}
