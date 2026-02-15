import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

import '../../../../core/util/user_facing_error.dart';
import '../../domain/feed_video.dart';
import '../providers/feed_providers.dart';
import '../../../video_player/presentation/widgets/full_screen_video_player.dart';
import '../../../video_player/presentation/providers/global_video_player_pool_provider.dart';

/// Full-screen single video opened from a share link (e.g. https://vihi.neosenth.com/v/:videoId).
/// Uses [FullScreenVideoPlayer] with one video; built-in like/comment/share/save enabled.
class SharedVideoScreen extends ConsumerWidget {
  const SharedVideoScreen({super.key, required this.videoId});

  final String videoId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final videosAsync = ref.watch(singleVideoForShareProvider(videoId));

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: _overlayStyle,
      child: Scaffold(
        backgroundColor: Colors.black,
        body: FullScreenVideoPlayer(
          videos: videosAsync,
          initialIndex: 0,
          reusePool: ref.watch(globalVideoPlayerPoolProvider),
          topBar: SafeArea(
            child: IconButton(
              icon: const Icon(Iconsax.arrow_left_copy, color: Colors.white),
              onPressed: () => context.pop(),
            ),
          ),
          placeholderPage: _placeholder(context, videosAsync),
        ),
      ),
    );
  }

  static const SystemUiOverlayStyle _overlayStyle = SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
    statusBarBrightness: Brightness.dark,
    systemNavigationBarColor: Colors.black,
    systemNavigationBarIconBrightness: Brightness.light,
  );

  static Widget _placeholder(
    BuildContext context,
    AsyncValue<List<FeedVideo>> videosAsync,
  ) {
    return videosAsync.when(
      data: (videos) => videos.isEmpty
          ? Center(
              child: Text(
                'Video not found or unavailable',
                style: const TextStyle(color: Colors.white70),
              ),
            )
          : const SizedBox.shrink(),
      loading: () =>
          const Center(child: CircularProgressIndicator(color: Colors.white)),
      error: (e, _) => Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            userFacingErrorMessage(e, genericMessage: genericVideoLoadError),
            style: const TextStyle(color: Colors.white70),
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}
