import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:vihi_api/video/v1/video.pb.dart' as videov1;

import '../../../create_post/data/repositories/video_repository.dart';
import '../../../feed/data/feed_playback_resolver.dart';
import '../../../feed/domain/feed_video.dart';
import '../../../feed/presentation/controllers/feed_player_pool.dart';
import '../../../feed/presentation/widgets/feed_actions_column.dart';
import '../../../feed/presentation/widgets/feed_video_page.dart';
import '../../../feed/presentation/widgets/video_scrubber.dart';
import '../providers/user_videos_list_provider.dart';

/// Full-screen vertical video player for a user's videos (profile Videos tab).
/// Reuses feed player (FeedPlayerPool, FeedVideoPage). Like/comment/share/save
/// are shown but disabled. Loads more when user scrolls near the end.
class ProfileVideoPlayerScreen extends ConsumerStatefulWidget {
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
  ConsumerState<ProfileVideoPlayerScreen> createState() =>
      _ProfileVideoPlayerScreenState();
}

class _ProfileVideoPlayerScreenState
    extends ConsumerState<ProfileVideoPlayerScreen>
    with WidgetsBindingObserver {
  late final PageController _pageController;
  late final FeedPlayerPool _pool;
  final Map<String, FeedVideo> _resolvedById = {};
  StreamSubscription<List<FeedVideo>>? _resolveSub;
  int _currentPageIndex = 0;
  static const int _loadMoreThreshold = 4;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _pageController = PageController(initialPage: widget.initialIndex.clamp(0, 999999));
    _pool = FeedPlayerPool();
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
    _resolveSub?.cancel();
    _pageController.dispose();
    _pool.dispose();
    super.dispose();
  }

  static const SystemUiOverlayStyle _overlayStyle = SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
    statusBarBrightness: Brightness.dark,
    systemNavigationBarColor: Colors.black,
    systemNavigationBarIconBrightness: Brightness.light,
  );

  FeedVideo _feedVideoFromProto(videov1.Video v) {
    final resolved = _resolvedById[v.id];
    final likeCount = v.hasLikeCount() ? v.likeCount.toInt() : 0;
    final commentCount = v.hasCommentCount() ? v.commentCount.toInt() : 0;
    final shareCount = v.hasShareCount() ? v.shareCount.toInt() : 0;
    final saveCount = v.hasSaveCount() ? v.saveCount.toInt() : 0;
    final base = FeedVideo(
      id: v.id,
      thumbnailUrl: v.thumbnailUrl.isNotEmpty ? v.thumbnailUrl : null,
      caption: v.description,
      username: widget.username,
      likeCount: likeCount,
      commentCount: commentCount,
      shareCount: shareCount,
      saveCount: saveCount,
      isResolved: resolved?.isResolved ?? false,
      error: resolved?.error,
      hlsUrl: resolved?.hlsUrl,
      vttUrl: resolved?.vttUrl,
    );
    if (resolved != null) {
      return base.copyWith(
        hlsUrl: resolved.hlsUrl ?? base.hlsUrl,
        thumbnailUrl: resolved.thumbnailUrl ?? base.thumbnailUrl,
        vttUrl: resolved.vttUrl ?? base.vttUrl,
        isResolved: resolved.isResolved,
        error: resolved.error,
      );
    }
    return base;
  }

  void _startResolving(List<String> ids) {
    if (ids.isEmpty) return;
    final resolver = FeedPlaybackResolver(ref.read(videoRepositoryProvider));
    _resolveSub?.cancel();
    _resolveSub = resolver.resolve(ids).listen(
      (list) {
        if (!mounted) return;
        for (var i = 0; i < list.length && i < ids.length; i++) {
          _resolvedById[ids[i]] = list[i];
        }
        setState(() {});
      },
      onDone: () {
        if (mounted) setState(() => _resolveSub = null);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final listState = ref.watch(userVideosListProvider(widget.userId));
    final protoList = listState.videos;
    final feedVideos = protoList.map(_feedVideoFromProto).toList();

    if (protoList.isNotEmpty) {
      final currentIds = protoList.map((v) => v.id).toList();
      final toResolve =
          currentIds.where((id) => !_resolvedById.containsKey(id)).toList();
      if (toResolve.isNotEmpty && _resolveSub == null) {
        _startResolving(toResolve);
      }
    }

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: _overlayStyle,
      child: Scaffold(
        backgroundColor: Colors.black,
        body: Stack(
          children: [
            SafeArea(
              child: IconButton(
                icon: const Icon(Iconsax.arrow_left_copy, color: Colors.white),
                onPressed: () => context.pop(),
              ),
            ),
            feedVideos.isEmpty
                ? Center(
                    child: listState.isLoading
                        ? const CircularProgressIndicator(color: Colors.white)
                        : Text(
                            listState.error ?? 'No videos',
                            style: const TextStyle(color: Colors.white70),
                          ),
                  )
                : _buildPageView(listState, feedVideos),
          ],
        ),
      ),
    );
  }

  Widget _buildPageView(UserVideosListState listState, List<FeedVideo> videos) {
    final clampedIndex =
        _currentPageIndex.clamp(0, videos.isEmpty ? 0 : videos.length - 1);
    _pool.assign(videos, clampedIndex);

    return PageView.builder(
      controller: _pageController,
      scrollDirection: Axis.vertical,
      itemCount: videos.length,
      onPageChanged: (index) {
        setState(() => _currentPageIndex = index);
        _pool.setCurrentIndex(index);
        if (index >= videos.length - _loadMoreThreshold &&
            listState.hasMore &&
            !listState.isLoadingMore) {
          ref.read(userVideosListProvider(widget.userId).notifier).loadMore();
        }
      },
      itemBuilder: (context, index) {
        final video = videos[index];
        return _buildVideoPage(
            video, index, _currentPageIndex.clamp(0, videos.length - 1));
      },
    );
  }

  Widget _buildVideoPage(FeedVideo video, int pageIndex, int currentPageIndex) {
    final placeholder = Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Colors.brown.shade300, Colors.brown.shade600],
        ),
      ),
      child: video.isResolved && video.error != null
          ? Center(
              child: Text(
                video.error!,
                style: const TextStyle(color: Colors.white70),
              ),
            )
          : null,
    );
    return Stack(
      fit: StackFit.expand,
      children: [
        FeedVideoPage(
          video: video,
          pool: _pool,
          pageIndex: pageIndex,
          uploadHlsUrl: null,
          uploadLocalPath: null,
          child: placeholder,
        ),
        Positioned(
          right: 16,
          bottom: 120,
          child: FeedActionsColumn(video: video),
        ),
        Positioned(
          left: 16,
          right: 80,
          bottom: 120,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                video.username.isEmpty ? '@user' : '@${video.username}',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                video.caption.isEmpty ? '' : video.caption,
                style: const TextStyle(color: Colors.white, fontSize: 14),
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
        if (pageIndex == currentPageIndex && video.hasPlayableUrl)
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: VideoScrubber(pool: _pool, video: video),
          ),
      ],
    );
  }
}
