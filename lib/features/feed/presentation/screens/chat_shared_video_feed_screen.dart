import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

import '../../../interaction/presentation/video_interaction_callbacks.dart';
import '../../../video_player/presentation/providers/global_video_player_pool_provider.dart';
import '../../../video_player/presentation/controllers/video_player_pool.dart';
import '../../../video_player/presentation/widgets/full_screen_video_player.dart';
import '../../../video_player/presentation/widgets/video_comment_bar.dart';
import 'package:vihi_api/feed/v1/feed.pb.dart' as feedv1;
import '../providers/feed_providers.dart';

/// Full-screen chat entry point for shared platform videos:
/// starts from shared item and allows scrolling into feed videos.
class ChatSharedVideoFeedScreen extends ConsumerStatefulWidget {
  const ChatSharedVideoFeedScreen({
    super.key,
    required this.videoId,
    this.conversationId,
  });

  final String videoId;
  final String? conversationId;

  static const SystemUiOverlayStyle _overlayStyle = SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
    statusBarBrightness: Brightness.dark,
    systemNavigationBarColor: Colors.black,
    systemNavigationBarIconBrightness: Brightness.light,
  );

  @override
  ConsumerState<ChatSharedVideoFeedScreen> createState() =>
      _ChatSharedVideoFeedScreenState();
}

class _ChatSharedVideoFeedScreenState
    extends ConsumerState<ChatSharedVideoFeedScreen> {
  bool _didTrackSharedToFeedTransition = false;

  @override
  Widget build(BuildContext context) {
    final args = ChatSharedFeedTimelineArgs(
      videoId: widget.videoId,
      conversationId: widget.conversationId,
    );
    final videosAsync = ref.watch(chatSharedFeedTimelineProvider(args));
    final timelineState = ref.watch(
      chatSharedFeedTimelineNotifierProvider(args),
    );
    final timelineNotifier = ref.read(
      chatSharedFeedTimelineNotifierProvider(args).notifier,
    );
    final pool = ref.watch(globalVideoPlayerPoolProvider);
    _trackSharedToFeedTransition(
      pool: pool,
      sharedCount: timelineState.sharedVideos.length,
    );

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: ChatSharedVideoFeedScreen._overlayStyle,
      child: Scaffold(
        backgroundColor: Colors.black,
        body: FullScreenVideoPlayer(
          videos: videosAsync,
          initialIndex: 0,
          onLoadMore: timelineNotifier.loadMore,
          onNotInterested: (video, {contentId, contentType, reason}) => ref
              .read(feedFeedNotifierProvider(FeedMode.forYou).notifier)
              .markNotInterested(
                videoId: video.id,
                contentType:
                    contentType ?? feedv1.ContentType.CONTENT_TYPE_VIDEO,
                contentId: contentId,
                reason: reason,
              ),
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
          onRetry: timelineNotifier.refresh,
          reusePool: pool,
          topBar: _ChatSharedTopBar(
            errorText: timelineState.error,
            showRetry: timelineState.error != null,
            onRetry: timelineNotifier.retrySharedLoad,
            onBack: () => context.pop(),
          ),
          bottomCommentBarBuilder: (video, openComments) => VideoCommentBar(
            video: video,
            username: video.username.isNotEmpty ? video.username : 'user',
            onTap: openComments,
          ),
        ),
      ),
    );
  }

  void _trackSharedToFeedTransition({
    required VideoPlayerPool pool,
    required int sharedCount,
  }) {
    if (_didTrackSharedToFeedTransition || sharedCount <= 0) return;
    if (pool.currentIndex < sharedCount) return;
    _didTrackSharedToFeedTransition = true;
    if (kDebugMode) {
      debugPrint(
        '[ChatSharedFeed] transition shared->feed '
        'videoId=${widget.videoId} conversationId=${widget.conversationId ?? ""} '
        'index=${pool.currentIndex} sharedCount=$sharedCount',
      );
    }
  }
}

class _ChatSharedTopBar extends StatelessWidget {
  const _ChatSharedTopBar({
    required this.errorText,
    required this.showRetry,
    required this.onRetry,
    required this.onBack,
  });

  final String? errorText;
  final bool showRetry;
  final VoidCallback onRetry;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              IconButton(
                icon: const Icon(
                  Iconsax.arrow_left_2_copy,
                  color: Colors.white,
                ),
                onPressed: onBack,
              ),
              const SizedBox(width: 4),
              const Text(
                'Shared',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          if (showRetry)
            Container(
              margin: const EdgeInsets.only(left: 12, top: 4),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.45),
                borderRadius: BorderRadius.circular(999),
                border: Border.all(color: Colors.white24),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Iconsax.warning_2_copy,
                    color: Colors.white70,
                    size: 14,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    (errorText == null || errorText!.isEmpty)
                        ? 'Unable to load more shared videos'
                        : 'Shared list sync failed',
                    style: const TextStyle(color: Colors.white70, fontSize: 11),
                  ),
                  const SizedBox(width: 8),
                  GestureDetector(
                    onTap: onRetry,
                    child: const Text(
                      'Retry',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
