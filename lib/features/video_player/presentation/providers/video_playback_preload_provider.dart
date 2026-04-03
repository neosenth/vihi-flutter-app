import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/cache/hls_preload_coordinator.dart';
import '../../../feed/presentation/providers/feed_providers.dart';
import '../../core/video_playback_preload_service.dart';

/// Single [VideoPlaybackPreloadService] shared by all playback surfaces.
final videoPlaybackPreloadServiceProvider =
    Provider<VideoPlaybackPreloadService>((ref) {
      final coordinator = ref.watch(hlsPreloadCoordinatorProvider);
      final resolver = ref.watch(feedPlaybackResolverProvider);
      return VideoPlaybackPreloadService(coordinator, resolver);
    });
