import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/util/user_facing_error.dart';
import '../../../../core/scroll/snappy_page_scroll_physics.dart';
import '../../../../shared/providers/auth_state_provider.dart';
import '../../../feed/domain/feed_video.dart';
import '../../../feed/domain/video_comment.dart';
import '../../../interaction/presentation/video_interaction_callbacks.dart';
import '../controllers/video_player_pool.dart';
import 'video_actions_column.dart';
import 'video_comments_bottom_sheet.dart'
    show showVideoCommentsBottomSheet, isVideoCommentSheetOpen;
import 'video_player_default_overlay.dart';
import 'video_player_page.dart';
import 'video_scrubber.dart';

/// Reusable full-screen vertical video player. Receives video list from parent
/// (e.g. [AsyncValue] from feed or profile providers).
/// Owns playback (pool or [reusePool], PageView, scrubber), built-in like/comment/share/save,
/// double-tap to like, and comment bottom sheet.
/// When [reusePool] is provided, the pool is not disposed on route pop so reopening is instant.
class FullScreenVideoPlayer extends ConsumerStatefulWidget {
  const FullScreenVideoPlayer({
    super.key,
    required this.videos,
    this.initialIndex = 0,
    this.onLoadMore,
    this.onLike,
    this.onShare,
    this.onSave,
    this.fetchComments,
    this.postComment,
    this.updateComment,
    this.deleteComment,
    this.currentUsername,
    this.topBar,
    this.bottomBar,
    this.bottomLeadingOverlay,
    this.bottomLeadingOverlayBuilder,
    this.bottomCommentBarBuilder,
    this.uploadHlsUrl,
    this.uploadLocalPath,
    this.placeholderPage,
    this.reusePool,
    this.onRetry,
    this.resumeOnAppLifecycleResumed = true,
    this.isPoolOwnerVisible,
  });

  final AsyncValue<List<FeedVideo>> videos;
  final int initialIndex;
  final VoidCallback? onLoadMore;
  final void Function(FeedVideo video)? onLike;
  final void Function(FeedVideo video)? onShare;
  final void Function(FeedVideo video)? onSave;

  /// When set, comment sheet loads comments from API.
  final Future<List<VideoComment>> Function(String videoId)? fetchComments;

  /// When set, comment sheet can post new comments. Sheet may pass [currentCommentCount] for correct local count.
  final Future<void> Function(
    String videoId,
    String text, {
    int? currentCommentCount,
  })?
  postComment;

  /// When set, comment sheet supports editing own comments.
  final Future<void> Function(String commentId, String text)? updateComment;

  /// When set, comment sheet supports deleting own comments. [videoId] is used to decrement local comment count.
  final Future<void> Function(String commentId, String videoId)? deleteComment;

  /// When set, comment sheet shows Edit/Delete only for comments by this user.
  final String? currentUsername;
  final Widget? topBar;
  final Widget? bottomBar;
  final Widget? bottomLeadingOverlay;
  final Widget Function(FeedVideo currentVideo)? bottomLeadingOverlayBuilder;

  /// When set (e.g. profile), shows a bottom comment bar; scrubber and overlay are positioned above it.
  final Widget Function(FeedVideo video, VoidCallback openComments)?
  bottomCommentBarBuilder;
  final String? uploadHlsUrl;
  final String? uploadLocalPath;
  final Widget? placeholderPage;
  final VideoPlayerPool? reusePool;

  /// Called when user taps retry after a feed/load error. When null, error UI still shows message but no button.
  final VoidCallback? onRetry;

  /// When true (default), [AppLifecycleState.resumed] calls [VideoPlayerPool.playCurrent].
  /// Set to false for feed so playback is only started when feed is visible (router/visibility controller).
  final bool resumeOnAppLifecycleResumed;

  /// When false, [assign] is not called so the pool does not auto-play (e.g. feed tab not visible).
  /// When null or true, behavior is unchanged. Set from feed when feed tab is not visible.
  final bool? isPoolOwnerVisible;

  @override
  ConsumerState<FullScreenVideoPlayer> createState() =>
      _FullScreenVideoPlayerState();
}

class _FullScreenVideoPlayerState extends ConsumerState<FullScreenVideoPlayer>
    with WidgetsBindingObserver {
  late final PageController _pageController;
  late final VideoPlayerPool _pool;
  bool _ownsPool = false;
  int _currentPageIndex = 0;
  static const int _loadMoreThreshold = 4;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _pageController = PageController(
      initialPage: widget.initialIndex.clamp(0, 999999),
    );
    if (widget.reusePool != null) {
      _pool = widget.reusePool!;
      _ownsPool = false;
    } else {
      _pool = VideoPlayerPool();
      _ownsPool = true;
    }
    _currentPageIndex = widget.initialIndex.clamp(0, 999999);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Only pause when app goes to background (paused). Do not pause on inactive
    // (e.g. status bar / notification shade open) so playback continues.
    if (state == AppLifecycleState.paused) {
      if (!isVideoCommentSheetOpen) {
        _pool.pauseAll();
      }
    } else if (state == AppLifecycleState.resumed &&
        widget.resumeOnAppLifecycleResumed) {
      _pool.playCurrent();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _pool.pauseAll();
    _pageController.dispose();
    if (_ownsPool) {
      final pool = _pool;
      SchedulerBinding.instance.addPostFrameCallback((_) {
        pool.dispose();
      });
    }
    super.dispose();
  }

  void _onScrollEnd(List<FeedVideo> videos) {
    final page = _pageController.page;
    if (page == null || videos.isEmpty) return;
    final index = page.round().clamp(0, videos.length - 1);
    if (index != _currentPageIndex && mounted) {
      setState(() => _currentPageIndex = index);
      _pool.setCurrentIndex(index);
      if (widget.onLoadMore != null &&
          index >= videos.length - _loadMoreThreshold) {
        widget.onLoadMore!();
      }
    }
  }

  void _openCommentsSheet(
    FeedVideo video, {
    Future<List<VideoComment>> Function(String)? fetchComments,
    Future<void> Function(String, String, {int? currentCommentCount})?
    postComment,
    Future<void> Function(String, String)? updateComment,
    Future<void> Function(String, String)? deleteComment,
    String? currentUsername,
  }) {
    showVideoCommentsBottomSheet(
      context,
      videoId: video.id,
      currentUsername: currentUsername ?? widget.currentUsername,
      fetchComments: fetchComments ?? widget.fetchComments,
      postComment: postComment ?? widget.postComment,
      updateComment: updateComment ?? widget.updateComment,
      deleteComment: deleteComment ?? widget.deleteComment,
    );
  }

  @override
  Widget build(BuildContext context) {
    return widget.videos.when(
      data: (videos) => videos.isEmpty
          ? (widget.placeholderPage ?? _defaultEmptyPlaceholder(context))
          : _buildPageView(context, videos),
      loading: () =>
          widget.placeholderPage ?? _defaultLoadingPlaceholder(context),
      error: (error, _) =>
          widget.placeholderPage ??
          _defaultErrorPlaceholder(
            context,
            userFacingErrorMessage(error, genericMessage: genericFeedError),
            widget.onRetry,
          ),
    );
  }

  Widget _buildPageView(BuildContext context, List<FeedVideo> videos) {
    final itemCount = videos.isEmpty ? 1 : videos.length;
    final clampedIndex = _currentPageIndex.clamp(
      0,
      videos.isEmpty ? 0 : videos.length - 1,
    );
    if (clampedIndex != _currentPageIndex && videos.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          setState(() => _currentPageIndex = clampedIndex);
          _pool.setCurrentIndex(clampedIndex);
          if (_pageController.hasClients) {
            _pageController.jumpToPage(clampedIndex);
          }
        }
      });
    }
    if (videos.isNotEmpty &&
        (widget.isPoolOwnerVisible == null || widget.isPoolOwnerVisible!)) {
      _pool.assign(videos, clampedIndex);
    }

    final useBuiltIn = widget.onLike == null;
    final interactionCallbacks = useBuiltIn
        ? ref.watch(videoInteractionCallbacksProvider)
        : null;
    final builtInUsername = useBuiltIn
        ? ref.watch(authStateProvider).value?.username
        : null;

    final effectiveOnLike =
        widget.onLike ??
        (interactionCallbacks != null
            ? (FeedVideo v) => interactionCallbacks.onLike(v)
            : null);
    final effectiveOnShare =
        widget.onShare ??
        (interactionCallbacks != null
            ? (FeedVideo v) => interactionCallbacks.onShare(v)
            : null);
    final effectiveOnSave =
        widget.onSave ??
        (interactionCallbacks != null
            ? (FeedVideo v) => interactionCallbacks.onSave(v)
            : null);
    final effectiveFetchComments =
        widget.fetchComments ?? interactionCallbacks?.fetchComments;
    final effectivePostComment =
        widget.postComment ?? interactionCallbacks?.postComment;
    final effectiveUpdateComment =
        widget.updateComment ?? interactionCallbacks?.updateComment;
    final effectiveDeleteComment =
        widget.deleteComment ??
        (interactionCallbacks != null
            ? (String commentId, String videoId) => interactionCallbacks
                  .deleteComment(commentId, videoId: videoId)
            : null);
    final effectiveCurrentUsername = widget.currentUsername ?? builtInUsername;

    final videoStack = NotificationListener<ScrollEndNotification>(
      onNotification: (ScrollEndNotification notification) {
        _onScrollEnd(videos);
        return false;
      },
      child: Stack(
        fit: StackFit.expand,
        children: [
          PageView.builder(
            controller: _pageController,
            scrollDirection: Axis.vertical,
            physics: const SnappyPageScrollPhysics(),
            itemCount: itemCount,
            itemBuilder: (context, index) {
              if (videos.isEmpty) {
                return widget.placeholderPage ??
                    _defaultEmptyPlaceholder(context);
              }
              final video = videos[index];
              return _buildVideoPage(
                context,
                video,
                index,
                clampedIndex,
                effectiveOnLike: effectiveOnLike,
                effectiveOnShare: effectiveOnShare,
                effectiveOnSave: effectiveOnSave,
                effectiveFetchComments: effectiveFetchComments,
                effectivePostComment: effectivePostComment,
                effectiveUpdateComment: effectiveUpdateComment,
                effectiveDeleteComment: effectiveDeleteComment,
                effectiveCurrentUsername: effectiveCurrentUsername,
              );
            },
          ),
          if (widget.topBar != null)
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: SafeArea(child: widget.topBar!),
            ),
          if (widget.bottomBar != null)
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: SafeArea(child: widget.bottomBar!),
            ),
        ],
      ),
    );

    if (widget.bottomCommentBarBuilder != null && videos.isNotEmpty) {
      final currentVideo = videos[clampedIndex];
      final commentBarBuilder = widget.bottomCommentBarBuilder!;
      return Column(
        children: [
          Expanded(child: videoStack),
          SafeArea(
            top: false,
            child: commentBarBuilder(
              currentVideo,
              () => _openCommentsSheet(
                currentVideo,
                fetchComments: effectiveFetchComments,
                postComment: effectivePostComment,
                updateComment: effectiveUpdateComment,
                deleteComment: effectiveDeleteComment,
                currentUsername: effectiveCurrentUsername,
              ),
            ),
          ),
        ],
      );
    }

    return videoStack;
  }

  Widget _buildVideoPage(
    BuildContext context,
    FeedVideo video,
    int pageIndex,
    int currentPageIndex, {
    required void Function(FeedVideo)? effectiveOnLike,
    required void Function(FeedVideo)? effectiveOnShare,
    required void Function(FeedVideo)? effectiveOnSave,
    required Future<List<VideoComment>> Function(String)?
    effectiveFetchComments,
    required Future<void> Function(String, String, {int? currentCommentCount})?
    effectivePostComment,
    required Future<void> Function(String, String)? effectiveUpdateComment,
    required Future<void> Function(String, String)? effectiveDeleteComment,
    required String? effectiveCurrentUsername,
  }) {
    final placeholder = _buildVideoPlaceholder(context, video);
    final isCurrent = pageIndex == currentPageIndex;
    final showScrubber =
        isCurrent &&
        (video.hasPlayableUrl ||
            widget.uploadHlsUrl != null ||
            widget.uploadLocalPath != null);

    // When comment bar is present (profile), place overlay near scrubber; otherwise leave room.
    final overlayBottomOffset = widget.bottomCommentBarBuilder != null
        ? 8.0
        : 120.0;

    final showOverlay = pageIndex == currentPageIndex;
    final overlayChild =
        widget.bottomLeadingOverlay ??
        (widget.bottomLeadingOverlayBuilder != null
            ? widget.bottomLeadingOverlayBuilder!(video)
            : VideoPlayerDefaultOverlay(video: video));

    return Stack(
      fit: StackFit.expand,
      children: [
        VideoPlayerPage(
          video: video,
          pool: _pool,
          pageIndex: pageIndex,
          uploadHlsUrl: widget.uploadHlsUrl,
          uploadLocalPath: widget.uploadLocalPath,
          onDoubleTap: effectiveOnLike != null
              ? () {
                  if (video.isLiked != true) effectiveOnLike(video);
                }
              : null,
          child: placeholder,
        ),
        Positioned(
          right: 16,
          bottom: overlayBottomOffset,
          child: VideoActionsColumn(
            video: video,
            onLike: effectiveOnLike != null
                ? () => effectiveOnLike(video)
                : null,
            onComment: () => _openCommentsSheet(
              video,
              fetchComments: effectiveFetchComments,
              postComment: effectivePostComment,
              updateComment: effectiveUpdateComment,
              deleteComment: effectiveDeleteComment,
              currentUsername: effectiveCurrentUsername,
            ),
            onShare: effectiveOnShare != null
                ? () => _showShareOptions(context, video, effectiveOnShare)
                : null,
            onSave: effectiveOnSave != null
                ? () => effectiveOnSave(video)
                : null,
          ),
        ),
        if (showOverlay)
          Positioned(
            left: 16,
            right: 80,
            bottom: overlayBottomOffset,
            child: overlayChild,
          ),
        if (showScrubber)
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: VideoScrubber(
              pool: _pool,
              video: video,
              includeBottomSafeAreaPadding:
                  widget.bottomCommentBarBuilder == null,
            ),
          ),
      ],
    );
  }

  void _showShareOptions(
    BuildContext context,
    FeedVideo video,
    void Function(FeedVideo) onShareLink,
  ) {
    showModalBottomSheet<void>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Iconsax.link_copy),
                title: const Text('Copy link'),
                onTap: () {
                  Navigator.of(ctx).pop();
                  onShareLink(video);
                },
              ),
              ListTile(
                leading: const Icon(Iconsax.message_copy),
                title: const Text('Share to ViHi chat'),
                onTap: () {
                  Navigator.of(ctx).pop();
                  context.push('${AppRoutes.inbox}?shareVideoId=${video.id}');
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildVideoPlaceholder(BuildContext context, FeedVideo video) {
    final showError = video.isResolved && video.error != null;
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Colors.brown.shade300, Colors.brown.shade600],
        ),
      ),
      child: showError
          ? Center(
              child: Text(
                video.error!,
                style: const TextStyle(color: Colors.white70),
              ),
            )
          : null,
    );
  }

  Widget _defaultLoadingPlaceholder(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Colors.brown.shade300, Colors.brown.shade600],
        ),
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const SizedBox(
              width: 48,
              height: 48,
              child: CircularProgressIndicator(
                color: Colors.white54,
                strokeWidth: 2,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Loading...',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _defaultEmptyPlaceholder(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Colors.brown.shade300, Colors.brown.shade600],
        ),
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Iconsax.video_play, size: 64, color: Colors.white54),
            const SizedBox(height: 16),
            Text(
              'No videos yet',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Check back later or follow people to see their posts',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.8),
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _defaultErrorPlaceholder(
    BuildContext context,
    String message,
    VoidCallback? onRetry,
  ) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Colors.brown.shade300, Colors.brown.shade600],
        ),
      ),
      child: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Iconsax.warning_2, size: 64, color: Colors.white70),
              const SizedBox(height: 16),
              const Text(
                'Couldn\'t load feed',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                message,
                textAlign: TextAlign.center,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.9),
                  fontSize: 14,
                ),
              ),
              if (onRetry != null) ...[
                const SizedBox(height: 24),
                FilledButton.icon(
                  onPressed: onRetry,
                  icon: const Icon(Iconsax.refresh, size: 20),
                  label: const Text('Try again'),
                  style: FilledButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: Colors.brown.shade700,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
