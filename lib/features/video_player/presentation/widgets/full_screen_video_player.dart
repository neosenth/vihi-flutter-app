import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

import '../../../../core/scroll/snappy_page_scroll_physics.dart';
import '../../../feed/domain/feed_video.dart';
import '../controllers/video_player_pool.dart';
import 'video_actions_column.dart';
import 'video_comments_bottom_sheet.dart'
    show showVideoCommentsBottomSheet, isVideoCommentSheetOpen;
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
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive) {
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

  void _openCommentsSheet(FeedVideo video) {
    showVideoCommentsBottomSheet(
      context,
      videoId: video.id,
      fetchComments: null,
      postComment: null,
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
          _defaultErrorPlaceholder(context, error.toString(), widget.onRetry),
    );
  }

  Widget _buildPageView(BuildContext context, List<FeedVideo> videos) {
    final itemCount = videos.isEmpty ? 1 : videos.length;
    final clampedIndex = _currentPageIndex.clamp(
      0,
      videos.isEmpty ? 0 : videos.length - 1,
    );
    if (videos.isNotEmpty &&
        (widget.isPoolOwnerVisible == null || widget.isPoolOwnerVisible!)) {
      _pool.assign(videos, clampedIndex);
    }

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
              return _buildVideoPage(context, video, index, clampedIndex);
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
      return Column(
        children: [
          Expanded(child: videoStack),
          SafeArea(
            top: false,
            child: widget.bottomCommentBarBuilder!(
              currentVideo,
              () => _openCommentsSheet(currentVideo),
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
    int currentPageIndex,
  ) {
    final placeholder = _buildVideoPlaceholder(context, video);
    final isCurrent = pageIndex == currentPageIndex;
    final showScrubber =
        isCurrent &&
        (video.hasPlayableUrl ||
            widget.uploadHlsUrl != null ||
            widget.uploadLocalPath != null);

    const overlayBottomOffset = 120.0;

    return Stack(
      fit: StackFit.expand,
      children: [
        VideoPlayerPage(
          video: video,
          pool: _pool,
          pageIndex: pageIndex,
          uploadHlsUrl: widget.uploadHlsUrl,
          uploadLocalPath: widget.uploadLocalPath,
          onDoubleTap: widget.onLike != null
              ? () => widget.onLike!(video)
              : null,
          child: placeholder,
        ),
        Positioned(
          right: 16,
          bottom: overlayBottomOffset,
          child: VideoActionsColumn(
            video: video,
            onLike: widget.onLike != null ? () => widget.onLike!(video) : null,
            onComment: () => _openCommentsSheet(video),
            onShare: widget.onShare != null
                ? () => widget.onShare!(video)
                : null,
            onSave: widget.onSave != null ? () => widget.onSave!(video) : null,
          ),
        ),
        if (widget.bottomLeadingOverlay != null ||
            (widget.bottomLeadingOverlayBuilder != null &&
                pageIndex == currentPageIndex))
          Positioned(
            left: 16,
            right: 80,
            bottom: overlayBottomOffset,
            child:
                widget.bottomLeadingOverlay ??
                widget.bottomLeadingOverlayBuilder!(video),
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
