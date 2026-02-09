import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/feed_playback_resolver.dart';
import '../../data/mock_feed_ids.dart';
import '../../domain/feed_video.dart';
import '../../../create_post/data/repositories/video_repository.dart';
import '../../../chat/presentation/providers/inbox_state_notifier.dart';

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

final feedPlaybackResolverProvider = Provider<FeedPlaybackResolver>((ref) {
  final repo = ref.watch(videoRepositoryProvider);
  return FeedPlaybackResolver(repo);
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
