import '../domain/feed_content.dart';
import '../../profile/data/repositories/profile_repository.dart';
import 'feed_creator_cache.dart';

/// Resolves a list of creator IDs to a map of [CreatorSummary] using
/// [ProfileRepository.getUserSummaries] and [FeedCreatorCache].
class FeedCreatorResolver {
  FeedCreatorResolver(
    this._repository,
    this._viewerId, [
    this._cache,
    bool Function(String viewerId)? isSessionActive,
  ]) : _isSessionActive = isSessionActive;

  final ProfileRepository _repository;
  final String _viewerId;
  final FeedCreatorCache? _cache;
  final bool Function(String viewerId)? _isSessionActive;

  bool get _canUseCache {
    final viewerId = _viewerId.trim();
    if (viewerId.isEmpty) return false;
    final isSessionActive = _isSessionActive;
    return isSessionActive == null ? true : isSessionActive(viewerId);
  }

  /// Resolves [creatorIds] (unique, non-empty) to a map id -> CreatorSummary.
  /// Uses cache first, then batches missing IDs and calls GetUserSummaries.
  Future<Map<String, CreatorSummary>> resolve(List<String> creatorIds) async {
    final distinct = creatorIds.where((id) => id.isNotEmpty).toSet().toList();
    if (distinct.isEmpty) return {};

    final result = <String, CreatorSummary>{};

    final cache = _cache;
    if (cache != null && _canUseCache) {
      for (final id in distinct) {
        final cached = await cache.get(viewerId: _viewerId, creatorId: id);
        if (cached != null) result[id] = cached;
      }
    }

    final missing = distinct.where((id) => !result.containsKey(id)).toList();
    if (missing.isEmpty) return result;

    const batchSize = 100;
    for (var i = 0; i < missing.length; i += batchSize) {
      final batch = missing.skip(i).take(batchSize).toList();
      final apiResult = await _repository.getUserSummaries(batch);
      if (apiResult.isSuccess && apiResult.data != null) {
        final data = apiResult.data!;
        final cache = _cache;
        for (final entry in data.entries) {
          result[entry.key] = entry.value;
          if (cache != null && _canUseCache) {
            await cache.put(viewerId: _viewerId, summary: entry.value);
          }
        }
      }
    }

    return result;
  }
}
