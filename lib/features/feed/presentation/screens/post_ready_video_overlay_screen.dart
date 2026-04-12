import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

import '../../../../shared/providers/auth_state_provider.dart';
import '../../../video_player/presentation/providers/global_video_player_pool_provider.dart';
import '../../../video_player/presentation/widgets/content_comment_bar.dart';
import '../../../video_player/presentation/widgets/full_screen_video_player.dart';
import '../../../interaction/presentation/video_interaction_callbacks.dart';
import '../../domain/feed_content.dart';
import '../widgets/feed_upload_status_banner.dart';

class PostReadyVideoOverlayArgs {
  const PostReadyVideoOverlayArgs({required this.video});

  final FeedContent video;
}

class PostReadyVideoOverlayScreen extends ConsumerWidget {
  const PostReadyVideoOverlayScreen({super.key, required this.args});

  final PostReadyVideoOverlayArgs args;

  static const SystemUiOverlayStyle _overlayStyle = SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
    statusBarBrightness: Brightness.dark,
    systemNavigationBarColor: Colors.black,
    systemNavigationBarIconBrightness: Brightness.light,
  );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pool = ref.watch(globalVideoPlayerPoolProvider);
    final callbacks = ref.watch(videoInteractionCallbacksProvider);
    final authState = ref.watch(authStateProvider).value;
    final username = authState?.username ?? args.video.username;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: _overlayStyle,
      child: Scaffold(
        backgroundColor: Colors.black,
        body: FullScreenVideoPlayer(
          videos: AsyncValue.data([args.video]),
          poolOwnerId: 'post_ready',
          initialIndex: 0,
          reusePool: pool,
          onLike: (video) => callbacks.onLike(context, video),
          onShare: callbacks.onShare,
          onSave: (video) => callbacks.onSave(context, video),
          onReport: (context, video, reason, {details}) =>
              callbacks.onReportContent(
                context,
                video.contentId,
                reason: reason,
                details: details,
              ),
          onReportComment: (context, commentId, reason, {details}) =>
              callbacks.onReportComment(
                context,
                commentId,
                reason: reason,
                details: details,
              ),
          fetchComments: callbacks.fetchComments,
          fetchReplies: callbacks.fetchReplies,
          fetchAuthoritativeCommentCount:
              callbacks.fetchAuthoritativeCommentCount,
          postComment: callbacks.postComment,
          updateComment: callbacks.updateComment,
          deleteComment: (context, commentId, videoId, {amount}) =>
              callbacks.deleteComment(
                context,
                commentId,
                videoId: videoId,
                amount: amount,
              ),
          onLikeComment: (comment) async {
            await callbacks.onLikeComment(comment);
            return null;
          },
          currentUsername: username,
          topBar: _PostReadyTopBar(
            username: username,
            thumbnailUrl: args.video.thumbnailUrl,
          ),
          bottomCommentBarBuilder: (content, openComments) => ContentCommentBar(
            content: content,
            username: username.isNotEmpty ? username : content.username,
            onTap: openComments,
          ),
        ),
      ),
    );
  }
}

class _PostReadyTopBar extends StatefulWidget {
  const _PostReadyTopBar({required this.username, this.thumbnailUrl});

  final String username;
  final String? thumbnailUrl;

  @override
  State<_PostReadyTopBar> createState() => _PostReadyTopBarState();
}

class _PostReadyTopBarState extends State<_PostReadyTopBar> {
  bool _showBanner = true;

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
                onPressed: () {
                  if (context.canPop()) {
                    context.pop();
                  }
                },
              ),
            ],
          ),
          if (_showBanner) ...[
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Dismissible(
                key: const ValueKey('post-ready-status-banner-dismissible'),
                direction: DismissDirection.horizontal,
                resizeDuration: const Duration(milliseconds: 180),
                movementDuration: const Duration(milliseconds: 180),
                onDismissed: (_) {
                  setState(() => _showBanner = false);
                },
                child: FeedUploadStatusBanner(
                  title: buildFeedStatusBannerTitle(
                    username: widget.username,
                    isCompleted: true,
                  ),
                  message: buildFeedStatusBannerMessage(
                    isUploading: false,
                    isProcessing: false,
                    isCompleted: true,
                  ),
                  thumbnailUrl: widget.thumbnailUrl,
                  isCompleted: true,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
