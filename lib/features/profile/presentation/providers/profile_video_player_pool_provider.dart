import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../video_player/presentation/controllers/video_player_pool.dart';

/// One [VideoPlayerPool] per profile user. Keep alive by watching from the profile
/// grid so when the full-screen player is popped the pool stays; reopening is instant.
final profileVideoPlayerPoolProvider =
    Provider.autoDispose.family<VideoPlayerPool, String>((ref, userId) {
  return VideoPlayerPool();
});
