import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

import '../../../../shared/widgets/vihi_empty_state.dart';
import '../../../feed/domain/feed_content.dart';
import '../../../interaction/presentation/video_interaction_callbacks.dart';
import '../../../video_player/presentation/widgets/full_screen_video_player.dart';
import '../../../video_player/presentation/widgets/content_comment_bar.dart';
import '../providers/profile_video_player_pool_provider.dart';
import '../providers/user_feed_contents_provider.dart';
import '../providers/user_gig_posted_videos_list_provider.dart';

/// Full-screen vertical video player for gigs posted by [creatorId].
class ProfileGigsPostedVideoPlayerScreen extends ConsumerWidget {
  const ProfileGigsPostedVideoPlayerScreen({
    super.key,
    required this.creatorId,
    this.initialIndex = 0,
    this.username = '',
  });

  final String creatorId;
  final int initialIndex;
  final String username;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final videosAsync = ref.watch(userGigPostedFeedContentsProvider(creatorId));

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: _overlayStyle,
      child: PopScope(
        onPopInvokedWithResult: (didPop, result) {
          if (!didPop) return;
          ref
              .read(userGigPostedVideosListProvider(creatorId).notifier)
              .loadInitial();
        },
        child: Scaffold(
          backgroundColor: Colors.black,
          body: FullScreenVideoPlayer(
            videos: videosAsync,
            poolOwnerId: 'profile_gigs_posted',
            initialIndex: initialIndex.clamp(0, 999999),
            reusePool: ref.watch(profileVideoPlayerPoolProvider),
            onLoadMore: () => ref
                .read(userGigPostedVideosListProvider(creatorId).notifier)
                .loadMore(),
            onReport: (context, video, reason, {details}) => ref
                .read(videoInteractionCallbacksProvider)
                .onReportContent(
                  context,
                  video.contentId,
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
                (FeedContent content, VoidCallback openComments) =>
                    ContentCommentBar(
                      content: content,
                      username: username.isEmpty ? 'user' : username,
                      onTap: openComments,
                    ),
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
    AsyncValue<List<FeedContent>> videosAsync,
  ) {
    return videosAsync.when(
      data: (videos) => Center(
        child: videos.isEmpty
            ? const VihiEmptyState(
                title: 'No gigs posted yet',
                message: 'Posted gigs will show up here.',
                iconBackgroundColor: Color(0x1AFFFFFF),
                iconColor: Color(0x66FFFFFF),
                titleStyle: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
                messageStyle: TextStyle(
                  color: Colors.white70,
                  fontSize: 14,
                  fontWeight: FontWeight.w400,
                  height: 1.4,
                ),
              )
            : const SizedBox.shrink(),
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
