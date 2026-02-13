import '../domain/feed_video.dart';
import '../../profile/data/repositories/profile_repository.dart';
import 'feed_creator_cache.dart';

/// Resolves a list of creator IDs to a map of [CreatorSummary] using
/// [ProfileRepository.getUserSummaries] and [FeedCreatorCache].
class FeedCreatorResolver {
  FeedCreatorResolver(this._repository, [this._cache]);

  final ProfileRepository _repository;
  final FeedCreatorCache? _cache;

  /// Resolves [creatorIds] (unique, non-empty) to a map id -> CreatorSummary.
  /// Uses cache first, then batches missing IDs and calls GetUserSummaries.
  Future<Map<String, CreatorSummary>> resolve(List<String> creatorIds) async {
    final distinct =
        creatorIds.where((id) => id.isNotEmpty).toSet().toList();
    if (distinct.isEmpty) return {};

    final result = <String, CreatorSummary>{};

    final cache = _cache;
    if (cache != null) {
      for (final id in distinct) {
        final cached = await cache.get(id);
        if (cached != null) result[id] = cached;
      }
    }

    final missing = distinct.where((id) => !result.containsKey(id)).toList();
    if (missing.isEmpty) return result;

    const batchSize = 100;
    for (var i = 0; i < missing.length; i += batchSize) {
      final batch = missing
          .skip(i)
          .take(batchSize)
          .toList();
      final apiResult = await _repository.getUserSummaries(batch);
      if (apiResult.isSuccess && apiResult.data != null) {
        final data = apiResult.data!;
        final cache = _cache;
        for (final entry in data.entries) {
          result[entry.key] = entry.value;
          if (cache != null) {
            await cache.put(entry.value);
          }
        }
      }
    }

    return result;
  }
}
