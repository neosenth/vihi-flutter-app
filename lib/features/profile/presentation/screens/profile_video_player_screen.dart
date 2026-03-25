import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

import '../../../feed/domain/feed_video.dart';
import '../../../interaction/presentation/video_interaction_callbacks.dart';
import '../../../create_post/domain/entities/create_post_flow.dart';
import '../../../video_player/presentation/widgets/full_screen_video_player.dart';
import '../../../video_player/presentation/widgets/video_comment_bar.dart';
import '../../../create_post/data/repositories/video_repository.dart';
import '../../../../core/router/app_routes.dart';
import '../providers/profile_feed_list_providers.dart';
import '../providers/profile_video_player_pool_provider.dart';
import '../providers/user_feed_videos_provider.dart';
import '../providers/user_videos_list_provider.dart';

/// Full-screen vertical video player for a user's videos (profile tabs).
/// When [feedType] is null, uses creator feed (Videos tab). Otherwise uses
/// Jobs Posted / Jobs Done / Saved feed. Like/comment/share/save are shown but disabled.
class ProfileVideoPlayerScreen extends ConsumerWidget {
  const ProfileVideoPlayerScreen({
    super.key,
    required this.userId,
    this.initialIndex = 0,
    this.username = '',
    this.feedType,
  });

  final String userId;
  final int initialIndex;
  final String username;

  /// When non-null, uses Jobs Posted / Jobs Done / Saved feed instead of creator feed.
  final ProfileFeedType? feedType;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final videosAsync = ref.watch(
      profileFeedVideosProvider((userId: userId, feedType: feedType)),
    );

    void loadMore() {
      if (feedType == null) {
        ref.read(userVideosListProvider(userId).notifier).loadMore();
      } else {
        switch (feedType!) {
          case ProfileFeedType.jobPosted:
            ref.read(jobPostedFeedListProvider(userId).notifier).loadMore();
            break;
          case ProfileFeedType.jobDone:
            ref.read(jobDoneFeedListProvider(userId).notifier).loadMore();
            break;
          case ProfileFeedType.bookmark:
            ref.read(bookmarkFeedListProvider(userId).notifier).loadMore();
            break;
        }
      }
    }

    void refreshList() {
      if (feedType == null) {
        ref.read(userVideosListProvider(userId).notifier).loadInitial();
      } else {
        switch (feedType!) {
          case ProfileFeedType.jobPosted:
            ref.read(jobPostedFeedListProvider(userId).notifier).loadInitial();
            break;
          case ProfileFeedType.jobDone:
            ref.read(jobDoneFeedListProvider(userId).notifier).loadInitial();
            break;
          case ProfileFeedType.bookmark:
            ref.read(bookmarkFeedListProvider(userId).notifier).loadInitial();
            break;
        }
      }
    }

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: _overlayStyle,
      child: Scaffold(
        backgroundColor: Colors.black,
        body: FullScreenVideoPlayer(
          videos: videosAsync,
          poolOwnerId: 'profile',
          initialIndex: initialIndex.clamp(0, 999999),
          reusePool: ref.watch(profileVideoPlayerPoolProvider),
          onLoadMore: loadMore,
          onReport: (context, video, reason, {details}) => ref
              .read(videoInteractionCallbacksProvider)
              .onReportVideo(
                context,
                video.id,
                reason: reason,
                details: details,
              ),
          onReportComment: (context, commentId, reason, {details}) => ref
              .read(videoInteractionCallbacksProvider)
              .onReportComment(
                context,
                commentId,
                reason: reason,
                details: details,
              ),
          onDelete: (video) async {
            final result = await ref
                .read(videoRepositoryProvider)
                .deleteVideo(video.id);
            if (result.isSuccess) {
              refreshList();
              if (context.mounted) {
                ScaffoldMessenger.of(
                  context,
                ).showSnackBar(const SnackBar(content: Text('Video deleted')));
              }
            } else {
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Delete failed: ${result.error}'),
                    backgroundColor: Colors.red,
                  ),
                );
              }
            }
          },
          onEdit: (video) async {
            final result = await ref
                .read(videoRepositoryProvider)
                .getVideo(video.id);
            if (result.isSuccess && result.data != null && context.mounted) {
              context.push(
                AppRoutes.newJobPost,
                extra: PostDescriptionRouteArgs.editExisting(
                  video: result.data!.video,
                ),
              );
            } else if (context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Could not load video for editing'),
                  backgroundColor: Colors.red,
                ),
              );
            }
          },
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
