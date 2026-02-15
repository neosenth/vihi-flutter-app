import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../feed/domain/feed_video.dart';
import '../../../feed/presentation/providers/feed_providers.dart';
import 'user_videos_list_provider.dart';

/// Resolves playback URLs (including thumbnail) for the current user video list
/// via GetPlaybackURLs. Use for grid thumbnails and any URL that must come from the API.
final userVideosResolvedProvider = StreamProvider.autoDispose
    .family<List<FeedVideo>, String>((ref, userId) async* {
      final listState = ref.watch(userVideosListProvider(userId));
      if (listState.videos.isEmpty) {
        yield [];
        return;
      }
      final ids = listState.videos.map((v) => v.videoId).toList();
      final resolver = ref.watch(feedPlaybackResolverProvider);
      yield* resolver.resolve(ids);
    });
