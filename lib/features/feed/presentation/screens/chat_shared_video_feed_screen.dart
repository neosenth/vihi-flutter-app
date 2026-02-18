import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

import '../../../video_player/presentation/providers/global_video_player_pool_provider.dart';
import '../../../video_player/presentation/controllers/video_player_pool.dart';
import '../../../video_player/presentation/widgets/full_screen_video_player.dart';
import '../../../video_player/presentation/widgets/video_comment_bar.dart';
import '../providers/feed_providers.dart';

/// Full-screen chat entry point for shared platform videos:
/// starts from shared item and allows scrolling into feed videos.
class ChatSharedVideoFeedScreen extends ConsumerWidget {
  const ChatSharedVideoFeedScreen({super.key, required this.videoId});

  final String videoId;

  static const SystemUiOverlayStyle _overlayStyle = SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
    statusBarBrightness: Brightness.dark,
    systemNavigationBarColor: Colors.black,
    systemNavigationBarIconBrightness: Brightness.light,
  );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final videosAsync = ref.watch(chatSharedFeedTimelineProvider(videoId));
    final feedNotifier = ref.read(
      feedFeedNotifierProvider(FeedMode.forYou).notifier,
    );
    final pool = ref.watch(globalVideoPlayerPoolProvider);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: _overlayStyle,
      child: Scaffold(
        backgroundColor: Colors.black,
        body: FullScreenVideoPlayer(
          videos: videosAsync,
          initialIndex: 0,
          onLoadMore: feedNotifier.loadMore,
          onRetry: feedNotifier.refresh,
          reusePool: pool,
          topBar: _ChatSharedTopBar(pool: pool, onBack: () => context.pop()),
          bottomCommentBarBuilder: (video, openComments) => VideoCommentBar(
            video: video,
            username: video.username.isNotEmpty ? video.username : 'user',
            onTap: openComments,
          ),
        ),
      ),
    );
  }
}

class _ChatSharedTopBar extends StatelessWidget {
  const _ChatSharedTopBar({required this.pool, required this.onBack});

  final VideoPlayerPool pool;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: pool,
      builder: (context, _) {
        final inFeed = pool.currentIndex > 0;
        final title = inFeed ? 'Feed' : 'Shared';
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          child: Row(
            children: [
              IconButton(
                icon: const Icon(Iconsax.arrow_left_copy, color: Colors.white),
                onPressed: onBack,
              ),
              const SizedBox(width: 4),
              Text(
                title,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
