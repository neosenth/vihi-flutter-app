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
import '../providers/user_bookmark_videos_list_provider.dart';
import '../providers/user_feed_videos_provider.dart';

/// Full-screen vertical video player for saved (bookmarked) videos.
class ProfileSavedVideoPlayerScreen extends ConsumerWidget {
  const ProfileSavedVideoPlayerScreen({
    super.key,
    this.initialIndex = 0,
  });

  final int initialIndex;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final videosAsync = ref.watch(userBookmarkFeedVideosProvider);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: _overlayStyle,
      child: Scaffold(
        backgroundColor: Colors.black,
        body: FullScreenVideoPlayer(
          videos: videosAsync,
          poolOwnerId: 'saved',
          initialIndex: initialIndex.clamp(0, 999999),
          reusePool: ref.watch(profileVideoPlayerPoolProvider),
          onLoadMore: () =>
              ref.read(userBookmarkVideosListProvider.notifier).loadMore(),
          onReport: (context, video, reason, {details}) => ref
              .read(videoInteractionCallbacksProvider)
              .onReportVideo(context, video.id, reason: reason, details: details),
          onReportComment: (context, commentId, reason, {details}) => ref
              .read(videoInteractionCallbacksProvider)
              .onReportComment(context, commentId, reason: reason, details: details),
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
          placeholderPage: _placeholder(context, videosAsync),
          bottomCommentBarBuilder:
              (FeedVideo video, VoidCallback openComments) => VideoCommentBar(
                video: video,
                username: video.username.isNotEmpty ? video.username : 'user',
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

  static Widget _placeholder(
    BuildContext context,
    AsyncValue<List<FeedVideo>> videosAsync,
  ) {
    return videosAsync.when(
      data: (videos) => Center(
        child: Text(
          videos.isEmpty ? 'No saved videos' : '',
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
