import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/feed_playback_cache.dart';
import '../../data/feed_playback_resolver.dart';
import '../../data/mock_feed_ids.dart';
import '../../domain/feed_video.dart';
import '../../../create_post/data/repositories/video_repository.dart';
import '../../../chat/presentation/providers/inbox_state_notifier.dart';
import '../../../video_player/presentation/controllers/video_player_pool.dart';

enum FeedMode { forYou, following }

class FeedModeNotifier extends Notifier<FeedMode> {
  @override
  FeedMode build() => FeedMode.forYou;

  void setMode(FeedMode value) {
    state = value;
  }
}

final feedModeProvider = NotifierProvider<FeedModeNotifier, FeedMode>(
  FeedModeNotifier.new,
);

final feedPlaybackCacheProvider = Provider<FeedPlaybackCache>((ref) {
  return FeedPlaybackCache(
    ttl: const Duration(hours: 24),
    maxEntries: 300,
  );
});

final feedPlaybackResolverProvider = Provider<FeedPlaybackResolver>((ref) {
  final repo = ref.watch(videoRepositoryProvider);
  final cache = ref.watch(feedPlaybackCacheProvider);
  return FeedPlaybackResolver(repo, cache);
});

/// Single [VideoPlayerPool] for the feed screen. Kept alive by the feed screen so
/// reopening the feed reuses the same pool for instant playback.
final feedVideoPlayerPoolProvider = Provider<VideoPlayerPool>((ref) {
  return VideoPlayerPool();
});

/// List of [FeedVideo] for the current feed mode. Resolves IDs via [VideoRepository.getPlaybackURLs].
/// Emits incrementally as each video is resolved.
final feedVideosProvider = StreamProvider.autoDispose
    .family<List<FeedVideo>, FeedMode>((ref, mode) {
      final resolver = ref.watch(feedPlaybackResolverProvider);
      final ids = mode == FeedMode.forYou ? forYouVideoIds : followingVideoIds;
      return resolver.resolve(ids);
    });

/// Total unread message count across all conversations. Use for inbox badge.
/// Clamp display to 99+ in UI.
final inboxTotalUnreadProvider = Provider.autoDispose<int>((ref) {
  final merged = ref.watch(inboxMergedProvider);
  return merged.when(
    data: (m) {
      final total = m.unreadCounts.values.fold<int>(0, (s, c) => s + c);
      return total;
    },
    loading: () => 0,
    error: (_, __) => 0,
  );
});
