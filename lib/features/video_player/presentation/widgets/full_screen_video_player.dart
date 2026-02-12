import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

import '../../../../core/scroll/snappy_page_scroll_physics.dart';
import '../../../feed/domain/feed_video.dart';
import '../controllers/video_player_pool.dart';
import 'video_actions_column.dart';
import 'video_comments_bottom_sheet.dart';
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
    this.uploadHlsUrl,
    this.uploadLocalPath,
    this.placeholderPage,
    this.reusePool,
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
  final String? uploadHlsUrl;
  final String? uploadLocalPath;
  final Widget? placeholderPage;
  final VideoPlayerPool? reusePool;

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
        initialPage: widget.initialIndex.clamp(0, 999999));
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
      _pool.pauseAll();
    } else if (state == AppLifecycleState.resumed) {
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
      data: (videos) => _buildPageView(context, videos),
      loading: () =>
          widget.placeholderPage ?? _defaultPlaceholderPage(context),
      error: (_, __) =>
          widget.placeholderPage ?? _defaultPlaceholderPage(context),
    );
  }

  Widget _buildPageView(BuildContext context, List<FeedVideo> videos) {
    final itemCount = videos.isEmpty ? 1 : videos.length;
    final clampedIndex =
        _currentPageIndex.clamp(0, videos.isEmpty ? 0 : videos.length - 1);
    if (videos.isNotEmpty) {
      _pool.assign(videos, clampedIndex);
    }

    return NotificationListener<ScrollEndNotification>(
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
                    _defaultPlaceholderPage(context);
              }
              final video = videos[index];
              return _buildVideoPage(
                context,
                video,
                index,
                clampedIndex,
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
  }

  Widget _buildVideoPage(
    BuildContext context,
    FeedVideo video,
    int pageIndex,
    int currentPageIndex,
  ) {
    final placeholder = _buildVideoPlaceholder(context, video);
    final isCurrent = pageIndex == currentPageIndex;
    final showScrubber = isCurrent &&
        (video.hasPlayableUrl ||
            widget.uploadHlsUrl != null ||
            widget.uploadLocalPath != null);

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
          bottom: 120,
          child: VideoActionsColumn(
            video: video,
            onLike: widget.onLike != null ? () => widget.onLike!(video) : null,
            onComment: () => _openCommentsSheet(video),
            onShare:
                widget.onShare != null ? () => widget.onShare!(video) : null,
            onSave: widget.onSave != null ? () => widget.onSave!(video) : null,
          ),
        ),
        if (widget.bottomLeadingOverlay != null ||
            (widget.bottomLeadingOverlayBuilder != null &&
                pageIndex == currentPageIndex))
          Positioned(
            left: 16,
            right: 80,
            bottom: 120,
            child: widget.bottomLeadingOverlay ??
                widget.bottomLeadingOverlayBuilder!(video),
          ),
        if (showScrubber)
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: VideoScrubber(pool: _pool, video: video),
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

  Widget _defaultPlaceholderPage(BuildContext context) {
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
            const Icon(
              Iconsax.play_circle_copy,
              size: 80,
              color: Colors.white54,
            ),
            const SizedBox(height: 16),
            Text(
              'Video',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
