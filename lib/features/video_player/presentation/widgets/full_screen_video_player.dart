import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:share_plus/share_plus.dart';
import 'package:uuid/uuid.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:video_player/video_player.dart';
import '../../../../app.dart';

import 'package:vihi_api/interaction/v1/interaction.pb.dart' as iv1;
import 'package:vihi_api/feed/v1/feed.pb.dart' as feedv1;

import '../../../../core/config/app_config.dart';
import '../../../../core/network/network_recovery_notifier.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/services/app_shutdown_coordinator.dart';
import '../../../../core/services/shutdown_aware_video_controller.dart';
import '../../../../core/util/user_facing_error.dart';
import '../../../../core/scroll/snappy_page_scroll_physics.dart';
import '../../../../shared/providers/auth_state_provider.dart';
import '../../../../shared/widgets/vihi_image.dart';
import '../../../../shared/widgets/vihi_report_bottom_sheet.dart';
import '../../core/playback_lifecycle_coordinator.dart';
import '../../../feed/domain/feed_content.dart';
import '../../../feed/domain/content_comment.dart';
import '../../../interaction/presentation/content_interaction_overrides.dart';
import '../../../interaction/presentation/content_behavioral_tracker.dart';
import '../../../interaction/presentation/video_interaction_callbacks.dart';
import '../../../chat/presentation/providers/inbox_state_notifier.dart';
import '../../../search/domain/entities/discover_home_data.dart';
import '../../../search/presentation/discover_route_args.dart';
import '../controllers/video_player_pool.dart';
import '../providers/video_playback_preload_provider.dart';
import 'content_comments_bottom_sheet.dart'
    show showContentCommentsBottomSheet, isContentCommentSheetOpen;
import 'video_player_chrome.dart';
import 'video_player_page.dart';
import '../../../interaction/data/repositories/interaction_repository.dart'
    show
        BufferedContentEvent,
        InteractionResult,
        LikeResult,
        TrackContentViewResult,
        interactionRepositoryProvider;

/// Reusable full-screen vertical video player. Receives video list from parent
/// (e.g. [AsyncValue] from feed or profile providers).
/// Owns playback (pool or [reusePool], PageView, scrubber), built-in like/comment/share/save,
/// double-tap to like, and comment bottom sheet.
/// When [reusePool] is provided, the pool is not disposed on route pop so reopening is instant.
class FullScreenVideoPlayer extends ConsumerStatefulWidget {
  const FullScreenVideoPlayer({
    super.key,
    required this.videos,
    required this.poolOwnerId,
    this.initialIndex = 0,
    this.onLoadMore,
    this.onLike,
    this.onShare,
    this.onSave,
    this.onMore,
    this.onNotInterested,
    this.onReport,
    this.fetchComments,
    this.fetchReplies,
    this.fetchAuthoritativeCommentCount,
    this.postComment,
    this.updateComment,
    this.deleteComment,
    this.onReportComment,
    this.onLikeComment,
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
    this.onDelete,
    this.onEdit,
    this.resumeOnAppLifecycleResumed = true,
    this.isPoolOwnerVisible,
    this.startFromBeginningOnSurfaceOpen = true,
  });

  final AsyncValue<List<FeedContent>> videos;
  final String poolOwnerId;
  final int initialIndex;
  final VoidCallback? onLoadMore;
  final void Function(FeedContent video)? onLike;
  final void Function(FeedContent video)? onShare;
  final void Function(FeedContent video)? onSave;
  final void Function(FeedContent video)? onMore;
  final Future<void> Function(
    FeedContent video, {
    feedv1.ContentType? contentType,
    String? contentId,
    String? reason,
  })?
  onNotInterested;
  final Future<void> Function(
    BuildContext context,
    FeedContent video,
    iv1.ContentReportReason reason, {
    String? details,
  })?
  onReport;
  final Future<void> Function(
    BuildContext context,
    String commentId,
    iv1.ContentReportReason reason, {
    String? details,
  })?
  onReportComment;

  /// When set, comment sheet loads comments from API.
  final Future<List<ContentComment>> Function(String videoId)? fetchComments;

  /// When set, comment sheet loads replies from API.
  final Future<List<ContentComment>> Function(String commentId)? fetchReplies;

  /// When set, comment sheet refreshes authoritative visible comment count.
  final Future<int?> Function(String videoId)? fetchAuthoritativeCommentCount;

  /// When set, comment sheet can post new comments. Sheet may pass [currentCommentCount] for correct local count.
  final Future<ContentComment> Function(
    BuildContext context,
    String videoId,
    String text, {
    String? parentId,
    int? currentCommentCount,
  })?
  postComment;

  /// When set, comment sheet supports editing own comments.
  final Future<ContentComment> Function(
    BuildContext context,
    String commentId,
    String videoId,
    String text,
  )?
  updateComment;

  /// When set, comment sheet supports deleting own comments. [videoId] is used to decrement local comment count.
  final Future<void> Function(
    BuildContext context,
    String commentId,
    String videoId, {
    int? amount,
  })?
  deleteComment;

  /// When set, comment sheet supports liking comments.
  final Future<LikeResult?> Function(ContentComment comment)? onLikeComment;

  /// When set, comment sheet shows Edit/Delete only for comments by this user.
  final String? currentUsername;
  final Widget? topBar;
  final Widget? bottomBar;
  final Widget? bottomLeadingOverlay;
  final Widget Function(FeedContent currentVideo)? bottomLeadingOverlayBuilder;

  /// When set (e.g. profile), shows a bottom comment bar; scrubber and overlay are positioned above it.
  final Widget Function(FeedContent video, VoidCallback openComments)?
  bottomCommentBarBuilder;
  final String? uploadHlsUrl;
  final String? uploadLocalPath;
  final Widget? placeholderPage;
  final VideoPlayerPool? reusePool;

  /// Called when user taps retry after a feed/load error. When null, error UI still shows message but no button.
  final VoidCallback? onRetry;

  /// When true (default), [AppLifecycleState.resumed] calls [VideoPlayerPool.playCurrent].
  /// Set to false for feed so playback is only started when feed is visible (router/visibility controller).
  final void Function(FeedContent video)? onDelete;
  final void Function(FeedContent video)? onEdit;

  final bool resumeOnAppLifecycleResumed;

  /// When false, [assign] is not called so the pool does not auto-play (e.g. feed tab not visible).
  /// When null or true, behavior is unchanged. Set from feed when feed tab is not visible.
  final bool? isPoolOwnerVisible;

  /// When true (default), on first visible attach for this surface instance,
  /// current video seeks to start and plays. This keeps reopen behavior
  /// consistent across feed/profile/shared.
  final bool startFromBeginningOnSurfaceOpen;

  @override
  ConsumerState<FullScreenVideoPlayer> createState() =>
      _FullScreenVideoPlayerState();
}

class _FullScreenVideoPlayerState extends ConsumerState<FullScreenVideoPlayer>
    with WidgetsBindingObserver {
  late final PageController _pageController;
  late final VideoPlayerPool _pool;
  final PlaybackLifecycleCoordinator _lifecycleCoordinator =
      const PlaybackLifecycleCoordinator();
  bool _ownsPool = false;
  int _currentPageIndex = 0;
  int _lastPreloadedIndex = -1;
  List<FeedContent> _latestVideos = const [];
  bool _syncScheduled = false;
  List<FeedContent>? _pendingSyncVideos;
  int _pendingSyncIndex = 0;
  bool _pendingSyncVisible = false;
  bool? _lastEffectiveVisibility;
  String? _lastPoolOwnerId;
  bool _didApplySurfaceOpenStart = false;
  static const int _loadMoreThreshold = 4;
  static const Duration _viewProgressThrottle = Duration(seconds: 2);
  static const Uuid _uuid = Uuid();
  int _viewStartSequence = 0;
  int? _pendingViewStartToken;
  String? _pendingViewStartContentId;
  final Map<int, iv1.ContentExitReason> _cancelledViewStartReasons =
      <int, iv1.ContentExitReason>{};
  String? _activeViewId;
  String? _activeViewContentId;
  String? _activeBehavioralSessionId;
  String? _pendingBehavioralSessionId;
  int _activeLoopCount = 0;
  Duration _lastObservedViewPosition = Duration.zero;
  Duration _lastReportedViewPosition = Duration.zero;
  bool _viewTrackingSyncScheduled = false;
  final Object _shutdownHookToken = Object();
  bool _commentOpenTrackedForActiveView = false;
  bool _skipTrackedForActiveView = false;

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
      final networkRecovery = ref.read(networkRecoveryServiceProvider);
      _pool = VideoPlayerPool(
        onConnectivityRestored: networkRecovery.onConnectivityRestored,
      );
      _ownsPool = true;
    }
    _currentPageIndex = widget.initialIndex.clamp(0, 999999);
    _pool.addListener(_scheduleViewTrackingSync);
    _pool.currentPosition.addListener(_scheduleViewTrackingSync);
    _pool.currentDuration.addListener(_scheduleViewTrackingSync);
    AppShutdownCoordinator.instance.registerShutdownHook(
      _shutdownHookToken,
      _pool.shutdown,
    );
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused) {
      unawaited(
        _completeActiveTrackedView(
          exitReason: iv1.ContentExitReason.CONTENT_EXIT_REASON_APP_BACKGROUND,
        ),
      );
      unawaited(_flushBehavioralTracker());
    }
    _lifecycleCoordinator.onAppLifecycleChanged(
      state: state,
      pool: _pool,
      ownerId: widget.poolOwnerId,
      resumeOnForeground: widget.resumeOnAppLifecycleResumed,
      isOwnerVisible: _isSurfaceVisible(),
      isCommentSheetOpen: isContentCommentSheetOpen,
    );
  }

  @override
  void didUpdateWidget(covariant FullScreenVideoPlayer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.poolOwnerId != widget.poolOwnerId) {
      unawaited(
        _completeActiveTrackedView(
          exitReason: iv1.ContentExitReason.CONTENT_EXIT_REASON_OTHER,
        ),
      );
      _pool.releaseOwner(oldWidget.poolOwnerId);
      _lastPoolOwnerId = null;
      _didApplySurfaceOpenStart = false;
    }
    if (oldWidget.initialIndex != widget.initialIndex &&
        !_pageController.hasClients) {
      _currentPageIndex = widget.initialIndex.clamp(0, 999999);
    }
    _schedulePoolSync(
      videos: _latestVideos,
      currentIndex: _currentPageIndex,
      isVisible: _isSurfaceVisible(),
    );
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    AppShutdownCoordinator.instance.unregisterShutdownHook(_shutdownHookToken);
    _pool.removeListener(_scheduleViewTrackingSync);
    _pool.currentPosition.removeListener(_scheduleViewTrackingSync);
    _pool.currentDuration.removeListener(_scheduleViewTrackingSync);
    unawaited(
      _completeActiveTrackedView(
        exitReason: iv1.ContentExitReason.CONTENT_EXIT_REASON_BACK,
      ),
    );
    unawaited(_flushBehavioralTracker());
    _pool.pauseAll(ownerId: widget.poolOwnerId);
    _pool.releaseOwner(widget.poolOwnerId);
    _pageController.dispose();
    if (_ownsPool) {
      if (isAppShuttingDown) {
        unawaited(_pool.shutdown());
      } else {
        _pool.dispose();
      }
    }
    super.dispose();
  }

  void _onScrollEnd(List<FeedContent> videos) {
    final page = _pageController.page;
    if (page == null || videos.isEmpty) return;
    final index = page.round().clamp(0, videos.length - 1);
    if (index != _currentPageIndex && mounted) {
      final exitReason = index > _currentPageIndex
          ? iv1.ContentExitReason.CONTENT_EXIT_REASON_SCROLL_NEXT
          : iv1.ContentExitReason.CONTENT_EXIT_REASON_SCROLL_PREV;
      unawaited(_completeActiveTrackedView(exitReason: exitReason));
      setState(() => _currentPageIndex = index);
      _schedulePoolSync(
        videos: videos,
        currentIndex: index,
        isVisible: _isSurfaceVisible(),
      );
      if (widget.onLoadMore != null &&
          index >= videos.length - _loadMoreThreshold) {
        widget.onLoadMore!();
      }
    }
  }

  bool _isSurfaceVisible() {
    final ownerVisible = widget.isPoolOwnerVisible ?? true;
    final route = ModalRoute.of(context);
    final routeVisible = route?.isCurrent ?? true;
    return ownerVisible && routeVisible;
  }

  void _schedulePoolSync({
    required List<FeedContent>? videos,
    required int currentIndex,
    required bool isVisible,
  }) {
    _pendingSyncVideos = videos;
    _pendingSyncIndex = currentIndex;
    _pendingSyncVisible = isVisible;
    if (_syncScheduled) return;
    _syncScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _syncScheduled = false;
      if (!mounted) return;
      final visible = _pendingSyncVisible;
      final syncVideos = _pendingSyncVideos;
      final syncIndex = _pendingSyncIndex;
      _pendingSyncVideos = null;
      _syncPoolPlayback(
        videos: syncVideos,
        currentIndex: syncIndex,
        isVisible: visible,
      );
    });
  }

  void _syncPoolPlayback({
    required List<FeedContent>? videos,
    required int currentIndex,
    required bool isVisible,
  }) {
    if (_lastPoolOwnerId != widget.poolOwnerId) {
      if (_lastPoolOwnerId != null) {
        _pool.releaseOwner(_lastPoolOwnerId!);
      }
      _lastPoolOwnerId = widget.poolOwnerId;
      _didApplySurfaceOpenStart = false;
    }

    final wasVisible = _lastEffectiveVisibility;
    _lastEffectiveVisibility = isVisible;

    if (!isVisible) {
      if (wasVisible == true) {
        unawaited(
          _completeActiveTrackedView(
            exitReason: iv1.ContentExitReason.CONTENT_EXIT_REASON_EXTERNAL,
          ),
        );
      }
      _pool.suspendOwner(widget.poolOwnerId);
      return;
    }

    final ownerAcquired = _pool.acquireOwner(widget.poolOwnerId);
    final becameVisible = wasVisible != true || ownerAcquired;
    if (videos != null) {
      final clampedIndex = currentIndex.clamp(
        0,
        videos.isEmpty ? 0 : videos.length - 1,
      );
      _pool.assign(videos, clampedIndex, ownerId: widget.poolOwnerId);
      if (videos.isNotEmpty) {
        ref
            .read(videoPlaybackPreloadServiceProvider)
            .preloadAhead(videos, clampedIndex, count: 4);
      }
      if (videos.isEmpty) {
        _lastPreloadedIndex = -1;
      } else {
        _lastPreloadedIndex = clampedIndex;
      }
      if (widget.startFromBeginningOnSurfaceOpen &&
          !_didApplySurfaceOpenStart &&
          videos.isNotEmpty &&
          becameVisible) {
        _didApplySurfaceOpenStart = true;
        _pool.seekTo(Duration.zero, ownerId: widget.poolOwnerId).then((_) {
          _pool.playCurrent(ownerId: widget.poolOwnerId);
        });
      }
    }
    _scheduleViewTrackingSync();
  }

  void _scheduleViewTrackingSync() {
    if (isAppShuttingDown) return;
    if (_viewTrackingSyncScheduled) return;
    _viewTrackingSyncScheduled = true;
    scheduleMicrotask(() async {
      _viewTrackingSyncScheduled = false;
      if (!mounted) return;
      await _syncTrackedViewSession();
    });
  }

  Future<void> _syncTrackedViewSession() async {
    final video = _currentTrackedVideo;
    final currentContentId = video?.contentId.trim() ?? '';
    if (_activeViewContentId != null &&
        currentContentId.isNotEmpty &&
        currentContentId != _activeViewContentId) {
      await _completeActiveTrackedView(
        exitReason: iv1.ContentExitReason.CONTENT_EXIT_REASON_OTHER,
      );
    }
    if (!_isSurfaceVisible() ||
        video == null ||
        !_shouldTrackContentView(video)) {
      return;
    }

    final controllerValue = _currentTrackedControllerValue(video);
    if (controllerValue == null || !controllerValue.isInitialized) {
      return;
    }

    if (_activeViewId != null && _activeViewContentId == currentContentId) {
      _observeTrackedViewLoop(
        position: controllerValue.position,
        duration: controllerValue.duration,
      );
      if (controllerValue.isPlaying) {
        _maybeUpdateTrackedViewProgress(
          position: controllerValue.position,
          duration: controllerValue.duration,
        );
      }
      return;
    }

    if (!controllerValue.isPlaying) {
      return;
    }

    await _startTrackedView(video);
  }

  FeedContent? get _currentTrackedVideo {
    if (_latestVideos.isEmpty) return null;
    final index = _currentPageIndex.clamp(0, _latestVideos.length - 1);
    return _latestVideos[index];
  }

  bool _shouldTrackContentView(FeedContent video) {
    final contentId = video.contentId.trim();
    if (contentId.isEmpty) return false;
    if (video.isDraft || video.isProcessing) return false;
    if (video.localFilePath != null &&
        video.localFilePath!.isNotEmpty &&
        (video.hlsUrl == null || video.hlsUrl!.isEmpty)) {
      return false;
    }
    return true;
  }

  String _viewTrackingSource() {
    if (widget.poolOwnerId.trim().isEmpty) {
      return 'full_screen_player';
    }
    return 'full_screen_${widget.poolOwnerId.trim()}';
  }

  Future<void> _startTrackedView(FeedContent video) async {
    final contentId = video.contentId.trim();
    if (contentId.isEmpty) return;
    if (_activeViewContentId == contentId ||
        _pendingViewStartContentId == contentId) {
      return;
    }
    if (_pendingViewStartToken != null &&
        _pendingViewStartContentId != null &&
        _pendingViewStartContentId != contentId) {
      _cancelPendingTrackedViewStart(
        iv1.ContentExitReason.CONTENT_EXIT_REASON_OTHER,
      );
    }

    final token = ++_viewStartSequence;
    _pendingViewStartToken = token;
    _pendingViewStartContentId = contentId;
    final sessionId = _uuid.v4();
    _pendingBehavioralSessionId = sessionId;

    final interactionRepository = ref.read(interactionRepositoryProvider);
    final result = await interactionRepository.trackContentView(
      contentId,
      sessionId: sessionId,
      source: _viewTrackingSource(),
    );

    final cancelledReason = _cancelledViewStartReasons.remove(token);
    final isCurrentStart =
        mounted &&
        _pendingViewStartToken == token &&
        _pendingViewStartContentId == contentId;

    if (!isCurrentStart) {
      await _completeStaleTrackedViewStart(
        result: result,
        cancelledReason: cancelledReason,
      );
      return;
    }

    _pendingViewStartToken = null;
    _pendingViewStartContentId = null;
    _pendingBehavioralSessionId = null;

    if (!result.isSuccess || result.data == null) {
      return;
    }

    final response = result.data!;
    _activeViewId = response.viewId;
    _activeViewContentId = contentId;
    _activeBehavioralSessionId = sessionId;
    _activeLoopCount = 0;
    _lastObservedViewPosition = _pool.currentPosition.value;
    _lastReportedViewPosition = Duration.zero;
    _commentOpenTrackedForActiveView = false;
    _skipTrackedForActiveView = false;

    if (response.isNewView) {
      ref
          .read(contentInteractionOverridesProvider.notifier)
          .incrementViewCount(contentId, currentCount: video.viewCount);
    }

    _scheduleViewTrackingSync();
  }

  void _cancelPendingTrackedViewStart(iv1.ContentExitReason exitReason) {
    final token = _pendingViewStartToken;
    if (token == null) return;
    _cancelledViewStartReasons[token] = exitReason;
    _pendingViewStartToken = null;
    _pendingViewStartContentId = null;
    _pendingBehavioralSessionId = null;
  }

  Future<void> _completeStaleTrackedViewStart({
    required InteractionResult<TrackContentViewResult> result,
    required iv1.ContentExitReason? cancelledReason,
  }) async {
    if (!result.isSuccess || result.data == null) {
      return;
    }
    final staleViewId = result.data!.viewId.trim();
    if (staleViewId.isEmpty) {
      return;
    }
    final interactionRepository = ref.read(interactionRepositoryProvider);
    await interactionRepository.completeViewSession(
      staleViewId,
      finalWatchTimeMs: 0,
      finalWatchPercentage: 0,
      exitReason:
          cancelledReason ?? iv1.ContentExitReason.CONTENT_EXIT_REASON_OTHER,
    );
  }

  Future<void> _completeActiveTrackedView({
    required iv1.ContentExitReason exitReason,
  }) async {
    _cancelPendingTrackedViewStart(exitReason);

    final activeViewId = _activeViewId?.trim();
    if (activeViewId == null || activeViewId.isEmpty) {
      return;
    }

    final activeContentId = _activeViewContentId?.trim();
    final activeSessionId = _activeBehavioralSessionId?.trim();
    final position = _pool.currentPosition.value;
    final duration = _pool.currentDuration.value;
    final loopCount = _activeLoopCount;
    final skipShouldBeTracked =
        !_skipTrackedForActiveView &&
        activeContentId != null &&
        activeContentId.isNotEmpty &&
        activeSessionId != null &&
        activeSessionId.isNotEmpty &&
        position.inMilliseconds < 2000 &&
        _isSkipExitReason(exitReason);
    _resetActiveTrackedView();

    if (skipShouldBeTracked) {
      _skipTrackedForActiveView = true;
      await _recordBehavioralEventForIds(
        contentId: activeContentId,
        sessionId: activeSessionId,
        eventType: iv1.ContentEventType.CONTENT_EVENT_TYPE_SKIP,
        playbackPositionMs: position.inMilliseconds,
        viewId: activeViewId,
        flushImmediately: true,
      );
    }

    final interactionRepository = ref.read(interactionRepositoryProvider);
    await interactionRepository.completeViewSession(
      activeViewId,
      finalWatchTimeMs: position.inMilliseconds,
      finalWatchPercentage: _watchPercentage(position, duration),
      replayCount: 0,
      loopCount: loopCount,
      exitReason: exitReason,
    );
  }

  void _resetActiveTrackedView() {
    _activeViewId = null;
    _activeViewContentId = null;
    _activeBehavioralSessionId = null;
    _pendingBehavioralSessionId = null;
    _activeLoopCount = 0;
    _lastObservedViewPosition = Duration.zero;
    _lastReportedViewPosition = Duration.zero;
    _commentOpenTrackedForActiveView = false;
    _skipTrackedForActiveView = false;
  }

  void _observeTrackedViewLoop({
    required Duration position,
    required Duration duration,
  }) {
    if (duration <= Duration.zero) {
      _lastObservedViewPosition = position;
      return;
    }
    if (_lastObservedViewPosition > const Duration(seconds: 1) &&
        position + const Duration(seconds: 1) < _lastObservedViewPosition) {
      _activeLoopCount += 1;
      _lastReportedViewPosition = Duration.zero;
      unawaited(
        _recordBehavioralEvent(
          eventType: iv1.ContentEventType.CONTENT_EVENT_TYPE_LOOP,
          playbackPositionMs: position.inMilliseconds,
        ),
      );
    }
    _lastObservedViewPosition = position;
  }

  String _profileOverlayRoute(String creatorId) =>
      '${AppRoutes.viewProfileWithUser(creatorId)}?overlay=1';

  bool _isSkipExitReason(iv1.ContentExitReason exitReason) {
    switch (exitReason) {
      case iv1.ContentExitReason.CONTENT_EXIT_REASON_SCROLL_NEXT:
      case iv1.ContentExitReason.CONTENT_EXIT_REASON_SCROLL_PREV:
      case iv1.ContentExitReason.CONTENT_EXIT_REASON_BACK:
      case iv1.ContentExitReason.CONTENT_EXIT_REASON_EXTERNAL:
      case iv1.ContentExitReason.CONTENT_EXIT_REASON_OTHER:
        return true;
      default:
        return false;
    }
  }

  Future<void> _recordBehavioralEvent({
    required iv1.ContentEventType eventType,
    int? playbackPositionMs,
    Map<String, String> metadata = const {},
    String? dedupeKey,
    Duration? dedupeWindow,
    bool flushImmediately = false,
  }) {
    final contentId = _activeViewContentId?.trim();
    final sessionId =
        (_activeBehavioralSessionId ?? _pendingBehavioralSessionId)?.trim();
    if (contentId == null ||
        contentId.isEmpty ||
        sessionId == null ||
        sessionId.isEmpty) {
      return Future<void>.value();
    }
    return _recordBehavioralEventForIds(
      contentId: contentId,
      sessionId: sessionId,
      eventType: eventType,
      playbackPositionMs: playbackPositionMs,
      metadata: metadata,
      dedupeKey: dedupeKey,
      dedupeWindow: dedupeWindow,
      flushImmediately: flushImmediately,
    );
  }

  Future<void> _recordBehavioralEventForIds({
    required String contentId,
    required String sessionId,
    required iv1.ContentEventType eventType,
    int? playbackPositionMs,
    Map<String, String> metadata = const {},
    String? viewId,
    String? dedupeKey,
    Duration? dedupeWindow,
    bool flushImmediately = false,
  }) async {
    final tracker = ref.read(contentBehavioralTrackerProvider);
    tracker.recordEvent(
      BufferedContentEvent(
        contentId: contentId,
        sessionId: sessionId,
        eventType: eventType,
        timestampMs: DateTime.now().millisecondsSinceEpoch,
        playbackPositionMs: playbackPositionMs,
        metadata: metadata,
        viewId: viewId ?? _activeViewId,
      ),
      dedupeKey: dedupeKey,
      dedupeWindow: dedupeWindow,
      flushImmediately: flushImmediately,
    );
    if (flushImmediately) {
      unawaited(tracker.flush());
    }
  }

  Future<void> _flushBehavioralTracker() {
    return ref.read(contentBehavioralTrackerProvider).flush();
  }

  void _maybeUpdateTrackedViewProgress({
    required Duration position,
    required Duration duration,
  }) {
    final activeViewId = _activeViewId?.trim();
    if (activeViewId == null || activeViewId.isEmpty) {
      return;
    }
    if (position < _lastReportedViewPosition) {
      _lastReportedViewPosition = Duration.zero;
    }
    if (position - _lastReportedViewPosition < _viewProgressThrottle) {
      return;
    }
    _lastReportedViewPosition = position;
    unawaited(
      ref
          .read(interactionRepositoryProvider)
          .updateViewProgress(
            activeViewId,
            watchTimeMs: position.inMilliseconds,
            mediaDurationMs: duration.inMilliseconds,
            watchPercentage: _watchPercentage(position, duration),
            isSoundOn: true,
            isFullscreen: true,
          ),
    );
  }

  double _watchPercentage(Duration position, Duration duration) {
    if (duration.inMilliseconds <= 0) {
      return 0;
    }
    final raw = position.inMilliseconds / duration.inMilliseconds;
    if (raw.isNaN || raw.isInfinite) {
      return 0;
    }
    return raw.clamp(0, 1).toDouble();
  }

  VideoPlayerValue? _currentTrackedControllerValue(FeedContent video) {
    return _pool.getControllerValueForPageIndex(
      _currentPageIndex,
      expectedVideo: video,
      ownerId: widget.poolOwnerId,
    );
  }

  Future<void> _handlePlayPauseToggle(bool wasPlaying) async {
    final eventType = wasPlaying
        ? iv1.ContentEventType.CONTENT_EVENT_TYPE_PAUSE
        : iv1.ContentEventType.CONTENT_EVENT_TYPE_RESUME;
    await _recordBehavioralEvent(
      eventType: eventType,
      playbackPositionMs: _pool.currentPosition.value.inMilliseconds,
    );
  }

  Future<void> _handleSeekCommitted(Duration from, Duration to) async {
    if (from == to) {
      return;
    }
    _lastObservedViewPosition = to;
    if (to < _lastReportedViewPosition) {
      _lastReportedViewPosition = to;
    }
    await _recordBehavioralEvent(
      eventType: iv1.ContentEventType.CONTENT_EVENT_TYPE_SEEK,
      playbackPositionMs: to.inMilliseconds,
      metadata: <String, String>{
        'seek_from_ms': from.inMilliseconds.toString(),
        'seek_to_ms': to.inMilliseconds.toString(),
      },
    );
  }

  Future<void> _handleCommentOpen() async {
    if (_commentOpenTrackedForActiveView) {
      return;
    }
    final sessionId =
        (_activeBehavioralSessionId ?? _pendingBehavioralSessionId)?.trim();
    if (sessionId == null || sessionId.isEmpty) {
      return;
    }
    _commentOpenTrackedForActiveView = true;
    await _recordBehavioralEvent(
      eventType: iv1.ContentEventType.CONTENT_EVENT_TYPE_COMMENT_OPEN,
      playbackPositionMs: _pool.currentPosition.value.inMilliseconds,
    );
  }

  Future<void> _handleShareIntent(FeedContent video) async {
    final contentId = video.contentId.trim();
    if (contentId.isEmpty) {
      return;
    }
    await _recordBehavioralEvent(
      eventType: iv1.ContentEventType.CONTENT_EVENT_TYPE_SHARE_INTENT,
      playbackPositionMs: _pool.currentPosition.value.inMilliseconds,
      flushImmediately: true,
    );
  }

  Future<void> _handleProfileTap(BuildContext context, FeedContent video) async {
    final creatorId = video.creatorId.trim();
    if (creatorId.isEmpty) {
      return;
    }
    await _recordBehavioralEvent(
      eventType: iv1.ContentEventType.CONTENT_EVENT_TYPE_PROFILE_TAP,
      playbackPositionMs: _pool.currentPosition.value.inMilliseconds,
      metadata: <String, String>{'target_user_id': creatorId},
      dedupeKey:
          'profile:${_activeViewId ?? _activeViewContentId ?? video.contentId}:$creatorId',
      dedupeWindow: const Duration(seconds: 2),
      flushImmediately: true,
    );
    if (!context.mounted) {
      return;
    }
    context.push(_profileOverlayRoute(creatorId));
  }

  Future<void> _handleHashtagTap(BuildContext context, String hashtag) async {
    final trimmedHashtag = hashtag.trim();
    if (trimmedHashtag.isEmpty) {
      return;
    }
    await _recordBehavioralEvent(
      eventType: iv1.ContentEventType.CONTENT_EVENT_TYPE_HASHTAG_TAP,
      playbackPositionMs: _pool.currentPosition.value.inMilliseconds,
      metadata: <String, String>{'hashtag': trimmedHashtag},
      dedupeKey:
          'hashtag:${_activeViewId ?? _activeViewContentId ?? _currentTrackedVideo?.contentId}:$trimmedHashtag',
      dedupeWindow: const Duration(seconds: 2),
      flushImmediately: true,
    );
    if (!context.mounted) {
      return;
    }
    context.push(
      AppRoutes.discoverSearchOverlay,
      extra: DiscoverSearchOverlayArgs(
        initialQuery: '#$trimmedHashtag',
        initialTab: DiscoverTab.videos,
        submitOnOpen: true,
      ),
    );
  }

  void _openCommentsSheet(
    FeedContent video, {
    Future<List<ContentComment>> Function(String)? fetchComments,
    Future<List<ContentComment>> Function(String)? fetchReplies,
    Future<int?> Function(String)? fetchAuthoritativeCommentCount,
    Future<ContentComment> Function(
      BuildContext context,
      String videoId,
      String text, {
      String? parentId,
      int? currentCommentCount,
    })?
    postComment,
    Future<ContentComment> Function(
      BuildContext context,
      String commentId,
      String videoId,
      String text,
    )?
    updateComment,
    Future<void> Function(
      BuildContext context,
      String commentId,
      String videoId, {
      int? amount,
    })?
    deleteComment,
    Future<void> Function(
      BuildContext context,
      String commentId,
      iv1.ContentReportReason reason, {
      String? details,
    })?
    onReportComment,
    Future<void> Function(ContentComment)? onLikeComment,
    String? currentUsername,
  }) {
    final authState = ref.read(authStateProvider).value;
    final avatarUrl = authState?.avatarUrl;
    final userId = authState?.user?.id;
    final contentId = video.contentId.trim();
    showContentCommentsBottomSheet(
      context,
      videoId: contentId,
      initialCommentCount: video.commentCount,
      currentUsername: currentUsername ?? widget.currentUsername,
      currentUserId: userId,
      currentUserAvatarUrl: avatarUrl,
      fetchComments: fetchComments ?? widget.fetchComments,
      fetchReplies: fetchReplies ?? widget.fetchReplies,
      fetchAuthoritativeCommentCount:
          fetchAuthoritativeCommentCount ??
          widget.fetchAuthoritativeCommentCount,
      postComment: (postComment ?? widget.postComment) != null
          ? (vid, txt, {parentId, currentCommentCount}) =>
                (postComment ?? widget.postComment)!(
                  context,
                  vid,
                  txt,
                  parentId: parentId,
                  currentCommentCount: currentCommentCount,
                )
          : null,
      updateComment: (updateComment ?? widget.updateComment) != null
          ? (cid, txt) => (updateComment ?? widget.updateComment)!(
              context,
              cid,
              contentId,
              txt,
            )
          : null,
      deleteComment: (deleteComment ?? widget.deleteComment) != null
          ? (cid, vid, {amount}) => (deleteComment ?? widget.deleteComment)!(
              context,
              cid,
              vid,
              amount: amount,
            )
          : null,
      onReportComment: (onReportComment ?? widget.onReportComment) != null
          ? (cid, reason, {String? details}) =>
                (onReportComment ?? widget.onReportComment)!(
                  context,
                  cid,
                  reason,
                  details: details,
                )
          : null,
      onLikeComment: (onLikeComment ?? widget.onLikeComment) != null
          ? (c) async => (onLikeComment ?? widget.onLikeComment)!(c)
          : null,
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

  Widget _buildPageView(BuildContext context, List<FeedContent> videos) {
    final previousVideos = _latestVideos;
    _latestVideos = videos;
    final itemCount = videos.isEmpty ? 1 : videos.length;
    final clampedIndex = _currentPageIndex.clamp(
      0,
      videos.isEmpty ? 0 : videos.length - 1,
    );
    if (clampedIndex != _currentPageIndex && videos.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          setState(() => _currentPageIndex = clampedIndex);
          _pool.setCurrentIndex(clampedIndex, ownerId: widget.poolOwnerId);
          if (_pageController.hasClients) {
            _pageController.jumpToPage(clampedIndex);
          }
        }
      });
    }
    final isVisible = _isSurfaceVisible();
    final shouldSync =
        _lastEffectiveVisibility != isVisible ||
        clampedIndex != _lastPreloadedIndex ||
        !_listMatches(previousVideos, videos);
    if (shouldSync) {
      _schedulePoolSync(
        videos: videos,
        currentIndex: clampedIndex,
        isVisible: isVisible,
      );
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
            ? (FeedContent v) => interactionCallbacks.onLike(context, v)
            : null);
    final effectiveOnShare =
        widget.onShare ??
        (interactionCallbacks != null
            ? (FeedContent v) => interactionCallbacks.onShare(v)
            : null);
    final effectiveOnSave =
        widget.onSave ??
        (interactionCallbacks != null
            ? (FeedContent v) => interactionCallbacks.onSave(context, v)
            : null);
    final effectiveFetchComments =
        widget.fetchComments ?? interactionCallbacks?.fetchComments;
    final effectiveFetchReplies =
        widget.fetchReplies ?? interactionCallbacks?.fetchReplies;
    final effectiveFetchAuthoritativeCommentCount =
        widget.fetchAuthoritativeCommentCount ??
        interactionCallbacks?.fetchAuthoritativeCommentCount;
    final Future<ContentComment> Function(
      BuildContext context,
      String videoId,
      String text, {
      String? parentId,
      int? currentCommentCount,
    })?
    effectivePostComment =
        widget.postComment ??
        (interactionCallbacks != null
            ? (
                BuildContext ctx,
                String vid,
                String txt, {
                String? parentId,
                int? currentCommentCount,
              }) => interactionCallbacks.postComment(
                ctx,
                vid,
                txt,
                parentId: parentId,
                currentCommentCount: currentCommentCount,
              )
            : null);
    final effectiveOnReport = interactionCallbacks != null
        ? (
            BuildContext context,
            FeedContent video,
            iv1.ContentReportReason reason, {
            String? details,
          }) => interactionCallbacks.onReportContent(
            context,
            video.contentId,
            reason: reason,
            details: details,
          )
        : widget.onReport;
    final Future<ContentComment> Function(
      BuildContext context,
      String commentId,
      String videoId,
      String text,
    )?
    effectiveUpdateComment =
        widget.updateComment ??
        (interactionCallbacks != null
            ? (BuildContext ctx, String cid, String vid, String txt) =>
                  interactionCallbacks.updateComment(ctx, cid, vid, txt)
            : null);
    final effectiveDeleteComment = interactionCallbacks != null
        ? (BuildContext ctx, String commentId, String videoId, {int? amount}) =>
              interactionCallbacks.deleteComment(
                ctx,
                commentId,
                videoId: videoId,
                amount: amount,
              )
        : null;
    final effectiveOnLikeComment =
        widget.onLikeComment ?? interactionCallbacks?.onLikeComment;
    final effectiveOnReportComment = interactionCallbacks != null
        ? (
            BuildContext context,
            String cid,
            iv1.ContentReportReason reason, {
            String? details,
          }) => interactionCallbacks.onReportComment(
            context,
            cid,
            reason: reason,
            details: details,
          )
        : widget.onReportComment;
    final effectiveOnNotInterested = interactionCallbacks != null
        ? (
            FeedContent v, {
            feedv1.ContentType? contentType,
            String? contentId,
            String? reason,
          }) => interactionCallbacks.onNotInterested(
            context,
            v.id,
            contentType: contentType ?? feedv1.ContentType.CONTENT_TYPE_VIDEO,
            contentId: contentId,
            reason: reason,
          )
        : widget.onNotInterested;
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
            // Keep more pages alive to reduce controller churn during fast scrolls.
            allowImplicitScrolling: true,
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
                effectiveFetchReplies: effectiveFetchReplies,
                effectiveFetchAuthoritativeCommentCount:
                    effectiveFetchAuthoritativeCommentCount,
                effectivePostComment: effectivePostComment,
                effectiveUpdateComment: effectiveUpdateComment,
                effectiveDeleteComment: effectiveDeleteComment,
                effectiveOnReportComment: effectiveOnReportComment,
                effectiveOnLikeComment: effectiveOnLikeComment,
                effectiveCurrentUsername: effectiveCurrentUsername,
                effectiveOnReport: effectiveOnReport,
                effectiveOnNotInterested: effectiveOnNotInterested,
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
              () {
                unawaited(_handleCommentOpen());
                _openCommentsSheet(
                  currentVideo,
                  fetchComments: effectiveFetchComments,
                  fetchReplies: effectiveFetchReplies,
                  fetchAuthoritativeCommentCount:
                      effectiveFetchAuthoritativeCommentCount,
                  postComment: effectivePostComment,
                  updateComment: effectiveUpdateComment,
                  deleteComment: effectiveDeleteComment,
                  onLikeComment: effectiveOnLikeComment,
                  onReportComment: effectiveOnReportComment,
                  currentUsername: effectiveCurrentUsername,
                );
              },
            ),
          ),
        ],
      );
    }

    return videoStack;
  }

  bool _listMatches(List<FeedContent> a, List<FeedContent> b) {
    if (identical(a, b)) return true;
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i].id != b[i].id ||
          a[i].hlsUrl != b[i].hlsUrl ||
          a[i].localFilePath != b[i].localFilePath ||
          a[i].videoStatus != b[i].videoStatus) {
        return false;
      }
    }
    return true;
  }

  Widget _buildVideoPage(
    BuildContext context,
    FeedContent video,
    int pageIndex,
    int currentPageIndex, {
    required void Function(FeedContent)? effectiveOnLike,
    required void Function(FeedContent)? effectiveOnShare,
    required void Function(FeedContent)? effectiveOnSave,
    required Future<List<ContentComment>> Function(String)?
    effectiveFetchComments,
    required Future<List<ContentComment>> Function(String)?
    effectiveFetchReplies,
    required Future<int?> Function(String)?
    effectiveFetchAuthoritativeCommentCount,
    required Future<ContentComment> Function(
      BuildContext context,
      String videoId,
      String text, {
      String? parentId,
      int? currentCommentCount,
    })?
    effectivePostComment,
    required Future<ContentComment> Function(
      BuildContext context,
      String commentId,
      String videoId,
      String text,
    )?
    effectiveUpdateComment,
    required Future<void> Function(
      BuildContext context,
      String commentId,
      String videoId, {
      int? amount,
    })?
    effectiveDeleteComment,
    required Future<void> Function(
      BuildContext context,
      String commentId,
      iv1.ContentReportReason reason, {
      String? details,
    })?
    effectiveOnReportComment,
    required Future<void> Function(ContentComment)? effectiveOnLikeComment,
    required String? effectiveCurrentUsername,
    required Future<void> Function(
      BuildContext,
      FeedContent,
      iv1.ContentReportReason, {
      String? details,
    })?
    effectiveOnReport,
    required Future<void> Function(
      FeedContent, {
      feedv1.ContentType? contentType,
      String? contentId,
      String? reason,
    })?
    effectiveOnNotInterested,
  }) {
    final placeholder = _buildVideoPlaceholder(context, video);
    final isCurrent = pageIndex == currentPageIndex;
    final showScrubber =
        isCurrent &&
        (video.hasPlayableUrl ||
            widget.uploadHlsUrl != null ||
            widget.uploadLocalPath != null);
    // Always show the overlay so caption & creator info is visible immediately
    // while scrolling — same behaviour as Instagram Reels. The scrubber is
    // still gated to the current page only.
    const showOverlay = true;

    return Stack(
      fit: StackFit.expand,
      children: [
        VideoPlayerPage(
          video: video,
          pool: _pool,
          poolOwnerId: widget.poolOwnerId,
          pageIndex: pageIndex,
          uploadHlsUrl: widget.uploadHlsUrl,
          uploadLocalPath: widget.uploadLocalPath,
          onDoubleTap: effectiveOnLike != null
              ? () {
                  if (video.isLiked != true) effectiveOnLike(video);
                }
              : null,
          onPlayPauseToggled: (wasPlaying) {
            unawaited(_handlePlayPauseToggle(wasPlaying));
          },
          child: placeholder,
        ),
        VideoPlayerChrome(
          video: video,
          pool: _pool,
          poolOwnerId: widget.poolOwnerId,
          showOverlay: showOverlay,
          showScrubber: showScrubber,
          includeBottomSafeAreaPadding: widget.bottomCommentBarBuilder == null,
          bottomLeadingOverlay: widget.bottomLeadingOverlay,
          bottomLeadingOverlayBuilder: widget.bottomLeadingOverlayBuilder,
          onLike: effectiveOnLike != null ? () => effectiveOnLike(video) : null,
          onComment: () {
            unawaited(_handleCommentOpen());
            _openCommentsSheet(
              video,
              fetchComments: effectiveFetchComments,
              fetchReplies: effectiveFetchReplies,
              fetchAuthoritativeCommentCount:
                  effectiveFetchAuthoritativeCommentCount,
              postComment: effectivePostComment,
              updateComment: effectiveUpdateComment,
              deleteComment: effectiveDeleteComment,
              onLikeComment: effectiveOnLikeComment,
              onReportComment: effectiveOnReportComment,
              currentUsername: effectiveCurrentUsername,
            );
          },
          onShare: effectiveOnShare != null
              ? () async {
                  await _handleShareIntent(video);
                  if (!context.mounted) {
                    return;
                  }
                  _showShareOptions(context, video, effectiveOnShare);
                }
              : null,
          onSave: effectiveOnSave != null ? () => effectiveOnSave(video) : null,
          onMore: () => _showMoreOptions(
            context,
            video,
            widget.onMore,
            onReport: effectiveOnReport,
            onNotInterested: effectiveOnNotInterested,
          ),
          onProfileTap: (_) {
            unawaited(_handleProfileTap(context, video));
          },
          onHashtagTap: (hashtag) {
            unawaited(_handleHashtagTap(context, hashtag));
          },
          onSeekCommitted: (from, to) {
            unawaited(_handleSeekCommitted(from, to));
          },
        ),
      ],
    );
  }

  void _showMoreOptions(
    BuildContext context,
    FeedContent video,
    void Function(FeedContent)? onMore, {
    void Function(
      BuildContext,
      FeedContent,
      iv1.ContentReportReason, {
      String? details,
    })?
    onReport,
    void Function(
      FeedContent, {
      feedv1.ContentType? contentType,
      String? contentId,
      String? reason,
    })?
    onNotInterested,
  }) {
    if (onMore != null) {
      onMore(video);
      return;
    }

    final authState = ref.read(authStateProvider).value;
    final currentUserId = authState?.user?.id;
    final isOwner =
        currentUserId != null &&
        currentUserId.isNotEmpty &&
        video.creatorId == currentUserId;

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      useRootNavigator: true,
      builder: (ctx) => Container(
        decoration: const BoxDecoration(
          color: Color(0xFF1E1E1E),
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(28),
            topRight: Radius.circular(28),
          ),
        ),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Drag handle header
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                child: Center(
                  child: Container(
                    width: 36,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.3),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
              ),
              if (isOwner) ...[
                // Owner: Edit Post
                ListTile(
                  dense: true,
                  contentPadding: const EdgeInsets.only(left: 32, right: 26),
                  leading: const Icon(
                    Icons.edit_outlined,
                    color: Colors.white,
                    size: 20,
                  ),
                  title: Text(
                    context.l10n.editPostLabel,
                    style: TextStyle(
                      color: Colors.white,
                      fontFamily: Theme.of(
                        context,
                      ).textTheme.bodyMedium?.fontFamily,
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      height: 1.6,
                      letterSpacing: 0.36,
                    ),
                  ),
                  onTap: () {
                    Navigator.of(ctx).pop();
                    if (widget.onEdit != null) {
                      widget.onEdit!(video);
                    }
                  },
                ),
                Divider(
                  height: 25,
                  thickness: 1,
                  indent: 32,
                  endIndent: 26,
                  color: Colors.white.withValues(alpha: 0.25),
                ),
                // Owner: Delete
                ListTile(
                  dense: true,
                  contentPadding: const EdgeInsets.only(left: 32, right: 26),
                  leading: const Icon(
                    Icons.delete_outline,
                    color: Colors.red,
                    size: 20,
                  ),
                  title: Text(
                    context.l10n.deletePostLabel,
                    style: TextStyle(
                      color: Colors.red,
                      fontFamily: Theme.of(
                        context,
                      ).textTheme.bodyMedium?.fontFamily,
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      height: 1.6,
                      letterSpacing: 0.36,
                    ),
                  ),
                  onTap: () async {
                    Navigator.of(ctx).pop();
                    final confirm = await showDialog<bool>(
                      context: context,
                      builder: (dialogCtx) => AlertDialog(
                        backgroundColor: const Color(0xFF1E1E1E),
                        title: Text(
                          context.l10n.deleteVideoTitle,
                          style: TextStyle(color: Colors.white),
                        ),
                        content: Text(
                          context.l10n.deleteVideoConfirmation,
                          style: TextStyle(color: Colors.white70),
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.of(dialogCtx).pop(false),
                            child: Text(context.l10n.cancel),
                          ),
                          TextButton(
                            onPressed: () => Navigator.of(dialogCtx).pop(true),
                            child: Text(
                              context.l10n.deletePostLabel,
                              style: TextStyle(color: Colors.red),
                            ),
                          ),
                        ],
                      ),
                    );
                    if (confirm == true && widget.onDelete != null) {
                      widget.onDelete!(video);
                    }
                  },
                ),
              ] else ...[
                // Viewer: Interested — commented out for now
                // ListTile(
                //   dense: true,
                //   contentPadding: const EdgeInsets.only(left: 32, right: 26),
                //   leading: const Icon(
                //     Icons.check,
                //     color: Colors.white,
                //     size: 20,
                //   ),
                //   title: Text(
                //     'Interested in this post',
                //     style: TextStyle(
                //       color: Colors.white,
                //       fontFamily: Theme.of(context).textTheme.bodyMedium?.fontFamily,
                //       fontSize: 18,
                //       fontWeight: FontWeight.w600,
                //       height: 1.6,
                //       letterSpacing: 0.36,
                //     ),
                //   ),
                //   onTap: () => Navigator.of(ctx).pop(),
                // ),
                // Divider(
                //   height: 25,
                //   thickness: 1,
                //   indent: 32,
                //   endIndent: 26,
                //   color: Colors.white.withValues(alpha: 0.25),
                // ),
                // Viewer: Not Interested
                ListTile(
                  dense: true,
                  contentPadding: const EdgeInsets.only(left: 32, right: 26),
                  leading: const Icon(
                    Icons.close,
                    color: Colors.white,
                    size: 20,
                  ),
                  title: Text(
                    context.l10n.notInterestedInPost,
                    style: TextStyle(
                      color: Colors.white,
                      fontFamily: Theme.of(
                        context,
                      ).textTheme.bodyMedium?.fontFamily,
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      height: 1.6,
                      letterSpacing: 0.36,
                    ),
                  ),
                  onTap: () {
                    Navigator.of(ctx).pop();
                    _showNotInterestedReasonSheet(
                      context,
                      video,
                      onNotInterested,
                    );
                  },
                ),
                Divider(
                  height: 25,
                  thickness: 1,
                  indent: 32,
                  endIndent: 26,
                  color: Colors.white.withValues(alpha: 0.25),
                ),
                // Viewer: Report
                ListTile(
                  dense: true,
                  contentPadding: const EdgeInsets.only(left: 32, right: 26),
                  leading: const Icon(
                    Icons.info_outline,
                    color: Colors.red,
                    size: 20,
                  ),
                  title: Text(
                    context.l10n.reportLabel,
                    style: TextStyle(
                      color: Colors.red,
                      fontFamily: Theme.of(
                        context,
                      ).textTheme.bodyMedium?.fontFamily,
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      height: 1.6,
                      letterSpacing: 0.36,
                    ),
                  ),
                  onTap: () {
                    Navigator.of(ctx).pop();
                    _showReportReasonSheet(context, video, onReport);
                  },
                ),
              ],
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }

  void _showNotInterestedReasonSheet(
    BuildContext context,
    FeedContent video,
    void Function(
      FeedContent, {
      feedv1.ContentType? contentType,
      String? contentId,
      String? reason,
    })?
    onNotInterested,
  ) {
    final choices = [
      {
        'label': context.l10n.notInterestedInVideo,
        'type': feedv1.ContentType.CONTENT_TYPE_VIDEO,
        'id': video.id,
        'reason': 'dislike_video',
      },
      if (video.username.isNotEmpty)
        {
          'label': context.l10n.notInterestedInCreator(video.username),
          'type': feedv1.ContentType.CONTENT_TYPE_CREATOR,
          'id': video.creatorId,
          'reason': 'dislike_creator',
        },
      {
        'label': context.l10n.alreadySeenVideo,
        'type': feedv1.ContentType.CONTENT_TYPE_VIDEO,
        'id': video.id,
        'reason': 'already_seen',
      },
      {
        'label': context.l10n.otherLabel,
        'type': feedv1.ContentType.CONTENT_TYPE_VIDEO,
        'id': video.id,
        'reason': 'other',
      },
    ];

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      useRootNavigator: true,
      builder: (ctx) => Container(
        decoration: const BoxDecoration(
          color: Color(0xFF1E1E1E),
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(28),
            topRight: Radius.circular(28),
          ),
        ),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  vertical: 20,
                  horizontal: 16,
                ),
                child: Center(
                  child: Text(
                    context.l10n.notInterestedTitle,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
              Divider(
                height: 1,
                thickness: 1,
                color: Colors.white.withValues(alpha: 0.1),
              ),
              ...choices.map((item) {
                final label = item['label'] as String;
                final type = item['type'] as feedv1.ContentType;
                final id = item['id'] as String;
                final reason = item['reason'] as String;

                return ListTile(
                  title: Text(
                    label,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  onTap: () {
                    Navigator.of(ctx).pop();
                    if (onNotInterested != null) {
                      onNotInterested(
                        video,
                        contentType: type,
                        contentId: id,
                        reason: reason,
                      );
                    }
                  },
                );
              }),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  void _showReportReasonSheet(
    BuildContext context,
    FeedContent video,
    void Function(
      BuildContext,
      FeedContent,
      iv1.ContentReportReason, {
      String? details,
    })?
    onReport,
  ) {
    final l10n = context.l10n;
    final reasons = [
      ReportOption(
        label: l10n.reportVideoReasonFake,
        value: iv1.ContentReportReason.CONTENT_REPORT_REASON_FAKE_OR_MISLEADING,
      ),
      ReportOption(
        label: l10n.reportVideoReasonScam,
        value:
            iv1.ContentReportReason.CONTENT_REPORT_REASON_SCAM_OR_FRAUD_ATTEMPT,
      ),
      ReportOption(
        label: l10n.reportVideoReasonInappropriate,
        value: iv1
            .ContentReportReason
            .CONTENT_REPORT_REASON_INAPPROPRIATE_OR_OFFENSIVE_CONTENT,
      ),
      ReportOption(
        label: l10n.reportVideoReasonDangerous,
        value: iv1
            .ContentReportReason
            .CONTENT_REPORT_REASON_DANGEROUS_OR_ILLEGAL_ACTIVITY,
      ),
      ReportOption(
        label: l10n.reportVideoReasonHarassment,
        value: iv1
            .ContentReportReason
            .CONTENT_REPORT_REASON_HARASSMENT_OR_ABUSIVE_LANGUAGE,
      ),
      ReportOption(
        label: l10n.reportVideoReasonNudity,
        value: iv1
            .ContentReportReason
            .CONTENT_REPORT_REASON_NUDITY_OR_SEXUAL_ACTIVITY,
      ),
      ReportOption(
        label: l10n.reportVideoReasonPrivacy,
        value: iv1.ContentReportReason.CONTENT_REPORT_REASON_PRIVACY_VIOLATION,
      ),
    ];

    VihiReportBottomSheet.show<iv1.ContentReportReason>(
      context,
      title: l10n.reportWhyPostTitle,
      subtitle: l10n.reportWhyPostSubtitle,
      options: reasons,
      otherValue: iv1.ContentReportReason.CONTENT_REPORT_REASON_OTHER,
      onReport: (reason, otherText) async {
        if (onReport != null) {
          onReport(context, video, reason, details: otherText);
        }
      },
    );
  }

  void _showShareOptions(
    BuildContext context,
    FeedContent video,
    void Function(FeedContent) onShareLink,
  ) {
    final shareBase = ref.read(appConfigProvider).shareLinkBaseUrl;
    final videoUrl = '$shareBase/v/${video.contentId}';
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      useRootNavigator: true,
      builder: (ctx) => _ShareSheet(
        video: video,
        videoUrl: videoUrl,
        onCopyLink: () {
          Navigator.of(ctx).pop();
          onShareLink(video);
        },
        onSendToChat: () {
          Navigator.of(ctx).pop();
          context.push('${AppRoutes.inbox}?shareContentId=${video.contentId}');
        },
        onShareToApps: () async {
          await SharePlus.instance.share(ShareParams(uri: Uri.parse(videoUrl)));
        },
      ),
    );
  }

  Widget _buildVideoPlaceholder(BuildContext context, FeedContent video) {
    final showError = video.isResolved && video.error != null;
    return Container(
      color: Colors.black,
      child: showError
          ? Center(
              child: Text(
                video.error!,
                style: TextStyle(color: Colors.white70),
              ),
            )
          : null,
    );
  }

  Widget _defaultLoadingPlaceholder(BuildContext context) {
    return Container(
      color: Colors.black,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (kDebugMode) ...[
              const SizedBox(
                width: 48,
                height: 48,
                child: CircularProgressIndicator(
                  color: Colors.white54,
                  strokeWidth: 2,
                ),
              ),
              const SizedBox(height: 16),
            ],
            Text(
              'Loading...',
              style: TextStyle(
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
      color: Colors.black,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Iconsax.video_play, size: 64, color: Colors.white54),
            const SizedBox(height: 16),
            Text(
              'No videos yet',
              style: TextStyle(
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
      color: Colors.black,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Iconsax.warning_2, size: 64, color: Colors.white70),
              const SizedBox(height: 16),
              Text(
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
                  label: Text('Try again'),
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

// ─── Share Sheet ──────────────────────────────────────────────────────────────

class _ShareSheet extends ConsumerStatefulWidget {
  const _ShareSheet({
    required this.video,
    required this.videoUrl,
    required this.onCopyLink,
    required this.onSendToChat,
    required this.onShareToApps,
  });

  final FeedContent video;
  final String videoUrl;
  final VoidCallback onCopyLink;
  final VoidCallback onSendToChat;
  final Future<void> Function() onShareToApps;

  @override
  ConsumerState<_ShareSheet> createState() => _ShareSheetState();
}

class _ShareSheetState extends ConsumerState<_ShareSheet> {
  final _searchController = TextEditingController();
  String _query = '';

  @override
  void initState() {
    super.initState();
    _searchController.addListener(() {
      setState(() => _query = _searchController.text.trim().toLowerCase());
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<Map<String, dynamic>> _contacts(MergedInboxData data) {
    // Prefer pre-formatted disk-cache snapshot (has name, avatarUrl, etc.)
    final raw =
        data.restoredListItems ??
        data.sortedConversations.map((c) {
          final p = c.participants.isNotEmpty ? c.participants.first : null;
          final name = (p?.username.isNotEmpty == true)
              ? p!.username
              : (p?.userId.isNotEmpty == true
                    ? p!.userId
                    : context.l10n.userLabel);
          return <String, dynamic>{
            'name': name,
            'avatarUrl': p?.avatarUrl ?? '',
            'conversationId': c.id,
            'otherUserId': p?.userId ?? '',
          };
        }).toList();
    if (_query.isEmpty) return raw;
    return raw
        .where((m) => (m['name'] as String).toLowerCase().contains(_query))
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final bottomPadding = MediaQuery.of(context).padding.bottom;
    final inboxAsync = ref.watch(inboxMergedProvider);

    return Container(
      decoration: const BoxDecoration(
        color: Color(0xFF1E1E1E),
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // ── Drag handle ──
          const SizedBox(height: 12),
          Container(
            width: 36,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.white24,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 16),

          // ── Search bar ──
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: SizedBox(
              height: 44,
              child: TextField(
                controller: _searchController,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w500,
                ),
                decoration: InputDecoration(
                  hintText: context.l10n.searchHint,
                  hintStyle: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Colors.white.withValues(alpha: 0.4),
                  ),
                  prefixIcon: Icon(
                    Iconsax.search_normal_copy,
                    color: Colors.white.withValues(alpha: 0.45),
                    size: 24 - 4,
                  ),
                  filled: true,
                  fillColor: const Color(0xFF2C2C2C),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 1,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide.none,
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide.none,
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide(
                      color: Colors.white.withValues(alpha: 0.2),
                      width: 1,
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),

          // ── Contact grid ──
          inboxAsync.when(
            data: (data) {
              final contacts = _contacts(data);
              if (contacts.isEmpty) {
                return const SizedBox.shrink();
              }
              return ConstrainedBox(
                constraints: BoxConstraints(maxHeight: screenHeight * 0.4),
                child: GridView.builder(
                  shrinkWrap: true,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    mainAxisSpacing: 20,
                    crossAxisSpacing: 8,
                    childAspectRatio: 0.75,
                  ),
                  itemCount: contacts.length,
                  itemBuilder: (ctx, i) {
                    final contact = contacts[i];
                    final name =
                        contact['name'] as String? ?? context.l10n.userLabel;
                    final avatarUrl = contact['avatarUrl'] as String? ?? '';
                    final otherUserId = contact['otherUserId'] as String? ?? '';
                    return GestureDetector(
                      onTap: () {
                        HapticFeedback.lightImpact();
                        Navigator.of(context).pop();
                        context.push(
                          AppRoutes.chat,
                          extra: {
                            'otherUserId': otherUserId,
                            'userName': name,
                            'userAvatar': avatarUrl,
                            'shareContentId': widget.video.contentId,
                          },
                        );
                      },
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          CircleAvatar(
                            radius: 41,
                            backgroundColor: const Color(0xFF3A3A3A),
                            backgroundImage: avatarUrl.isNotEmpty
                                ? VihiImage.provider(avatarUrl)
                                : null,
                            child: avatarUrl.isEmpty
                                ? Text(
                                    name.isNotEmpty
                                        ? name[0].toUpperCase()
                                        : '?',
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleLarge
                                        ?.copyWith(color: Colors.white),
                                  )
                                : null,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.labelMedium
                                ?.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                  height: 1.4,
                                  letterSpacing: 0.6,
                                ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              );
            },
            loading: () => const Padding(
              padding: EdgeInsets.symmetric(vertical: 20),
              child: Center(
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Colors.white38,
                ),
              ),
            ),
            error: (e, s) => const SizedBox.shrink(),
          ),

          // ── Divider ──
          const Divider(color: Colors.white12, height: 1),

          // ── Bottom app-icon row ──
          SizedBox(
            height: 110 + bottomPadding,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Copy link
                  _AppIconButton(
                    icon: Iconsax.link_copy,
                    label: context.l10n.copyLinkLabel,
                    color: const Color(0xFF3A3A3A),
                    onTap: () async {
                      HapticFeedback.lightImpact();
                      await Clipboard.setData(
                        ClipboardData(text: widget.videoUrl),
                      );
                      if (context.mounted) {
                        Navigator.of(context).pop();
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(context.l10n.linkCopiedMessage),
                            duration: const Duration(seconds: 2),
                            behavior: SnackBarBehavior.floating,
                          ),
                        );
                      }
                    },
                  ),
                  const SizedBox(width: 20),
                  // WhatsApp
                  _AppIconButton(
                    icon: Iconsax.whatsapp_copy,
                    label: context.l10n.whatsappLabel,
                    color: const Color(0xFF25D366),
                    onTap: () async {
                      HapticFeedback.lightImpact();
                      final encoded = Uri.encodeComponent(widget.videoUrl);
                      final uri = Uri.parse('whatsapp://send?text=$encoded');
                      if (!await launchUrl(
                        uri,
                        mode: LaunchMode.externalApplication,
                      )) {
                        await SharePlus.instance.share(
                          ShareParams(uri: Uri.parse(widget.videoUrl)),
                        );
                      }
                    },
                  ),
                  const SizedBox(width: 20),
                  // SMS
                  _AppIconButton(
                    icon: Iconsax.sms_copy,
                    label: context.l10n.smsLabel,
                    color: const Color(0xFF34B7F1),
                    onTap: () async {
                      HapticFeedback.lightImpact();
                      final encoded = Uri.encodeComponent(widget.videoUrl);
                      await launchUrl(
                        Uri.parse('sms:?body=$encoded'),
                        mode: LaunchMode.externalApplication,
                      );
                    },
                  ),
                  const SizedBox(width: 20),
                  // Facebook
                  _AppIconButton(
                    icon: Iconsax.facebook_copy,
                    label: context.l10n.facebookLabel,
                    color: const Color(0xFF1877F2),
                    onTap: () async {
                      HapticFeedback.lightImpact();
                      final encoded = Uri.encodeComponent(widget.videoUrl);
                      final fb = Uri.parse(
                        'https://www.facebook.com/sharer/sharer.php?u=$encoded',
                      );
                      await launchUrl(fb, mode: LaunchMode.externalApplication);
                    },
                  ),
                  const SizedBox(width: 20),
                  // Threads
                  _AppIconButton(
                    icon: Iconsax.instagram_copy,
                    label: context.l10n.threadsLabel,
                    color: const Color(0xFF101010),
                    onTap: () async {
                      HapticFeedback.lightImpact();
                      final encoded = Uri.encodeComponent(widget.videoUrl);
                      final threads = Uri.parse(
                        'https://www.threads.net/intent/post?text=$encoded',
                      );
                      await launchUrl(
                        threads,
                        mode: LaunchMode.externalApplication,
                      );
                    },
                  ),
                  const SizedBox(width: 20),
                  // More (system share)
                  _AppIconButton(
                    icon: Iconsax.more_copy,
                    label: context.l10n.moreShareLabel,
                    color: const Color(0xFF3A3A3A),
                    onTap: () async {
                      HapticFeedback.lightImpact();
                      await widget.onShareToApps();
                    },
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── App Icon Button (bottom row) ────────────────────────────────────────────

class _AppIconButton extends StatelessWidget {
  const _AppIconButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: 72,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
              child: Icon(icon, color: Colors.white, size: 26),
            ),
            const SizedBox(height: 8),
            Text(
              label,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
