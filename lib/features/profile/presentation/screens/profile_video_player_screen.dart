import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

import '../../../feed/domain/feed_video.dart';
import '../../../interaction/presentation/video_interaction_callbacks.dart';
import '../../../video_player/presentation/widgets/full_screen_video_player.dart';
import '../../../video_player/presentation/widgets/video_comment_bar.dart';
import '../providers/profile_video_player_pool_provider.dart';
import '../providers/user_feed_videos_provider.dart';
import '../providers/user_videos_list_provider.dart';

/// Full-screen vertical video player for a user's videos (profile Videos tab).
/// Uses [FullScreenVideoPlayer] with [userFeedVideosProvider]. Like/comment/share/save
/// are shown but disabled. Loads more when user scrolls near the end.
class ProfileVideoPlayerScreen extends ConsumerWidget {
  const ProfileVideoPlayerScreen({
    super.key,
    required this.userId,
    this.initialIndex = 0,
    this.username = '',
  });

  final String userId;
  final int initialIndex;
  final String username;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final videosAsync = ref.watch(userFeedVideosProvider(userId));

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: _overlayStyle,
      child: Scaffold(
        backgroundColor: Colors.black,
        body: FullScreenVideoPlayer(
          videos: videosAsync,
          initialIndex: initialIndex.clamp(0, 999999),
          reusePool: ref.watch(profileVideoPlayerPoolProvider),
          onLoadMore: () =>
              ref.read(userVideosListProvider(userId).notifier).loadMore(),
          onReport: (video, reason) async {
            final success = await ref
                .read(videoInteractionCallbacksProvider)
                .onReportVideo(video.id, reason: reason);
            if (success && context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text(
                    'Video reported. Thank you for making the community safe.',
                  ),
                ),
              );
            }
          },
          onReportComment: (commentId, reason) => ref
              .read(videoInteractionCallbacksProvider)
              .onReportComment(commentId, reason: reason),
          topBar: SafeArea(
            child: Padding(
              padding: const EdgeInsets.only(top: 12, left: 8),
              child: Align(
                alignment: Alignment.centerLeft,
                child: IconButton(
                  icon: const Icon(
                    Iconsax.arrow_left_2_copy,
                    color: Colors.white,
                  ),
                  onPressed: () => context.pop(),
                ),
              ),
            ),
          ),
          placeholderPage: _profilePlaceholder(context, videosAsync),
          bottomCommentBarBuilder:
              (FeedVideo video, VoidCallback openComments) => VideoCommentBar(
                video: video,
                username: username.isEmpty ? 'user' : username,
                onTap: openComments,
              ),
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

  static Widget _profilePlaceholder(
    BuildContext context,
    AsyncValue<List<FeedVideo>> videosAsync,
  ) {
    return videosAsync.when(
      data: (videos) => Center(
        child: Text(
          videos.isEmpty ? 'No videos' : '',
          style: const TextStyle(color: Colors.white70),
        ),
      ),
      loading: () =>
          const Center(child: CircularProgressIndicator(color: Colors.white)),
      error: (e, _) => Center(
        child: Text(
          e.toString(),
          style: const TextStyle(color: Colors.white70),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}
