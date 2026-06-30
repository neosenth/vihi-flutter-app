import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:uuid/uuid.dart';
import 'package:video_player/video_player.dart';
import '../../../../app.dart';

import 'package:vihi_api/common/v1/localization.pb.dart' as localizationv1;
import 'package:vihi_api/interaction/v1/interaction.pb.dart' as iv1;
import 'package:vihi_api/feed/v1/feed.pb.dart' as feedv1;

import '../../../../core/l10n/locale_provider.dart';
import '../../../../core/network/network_recovery_notifier.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/services/app_shutdown_coordinator.dart';
import '../../../../core/services/video_controller.dart';
import '../../../../core/util/user_facing_error.dart';
import '../../../../core/scroll/snappy_page_scroll_physics.dart';
import '../../../../shared/providers/auth_state_provider.dart';
import '../../../../shared/widgets/skeletons.dart';
import '../../../../shared/widgets/vihi_empty_state.dart';
import '../../../../shared/widgets/vihi_report_bottom_sheet.dart';
import '../../core/playback_lifecycle_coordinator.dart';
import '../../core/video_playback_preload_service.dart';
import '../../../feed/domain/feed_content.dart';
import '../../../feed/domain/content_comment.dart';
import '../../../feed/presentation/providers/feed_providers.dart'
    show feedPlaybackResolverProvider;
import '../../../feed/data/repositories/feed_repository.dart'
    show feedRepositoryProvider;
import '../../../interaction/presentation/content_interaction_overrides.dart';
import '../../../interaction/presentation/content_behavioral_tracker.dart';
import '../../../interaction/presentation/video_interaction_callbacks.dart';
import '../../../search/domain/entities/discover_home_data.dart';
import '../../../search/presentation/discover_route_args.dart';
import '../../../interaction/presentation/widgets/unified_share_sheet.dart';
import '../controllers/video_player_pool.dart';
import '../providers/video_captions_provider.dart';
import '../providers/video_playback_preload_provider.dart';
import '../../domain/feed_content_mappers.dart';
import 'content_comments_bottom_sheet.dart'
    show showContentCommentsBottomSheet, isContentCommentSheetOpen;
import 'playback_bottom_sheet_actions.dart';
import 'video_player_chrome.dart';
import 'video_player_page.dart';
import '../../../interaction/data/repositories/interaction_repository.dart'
    show
        BufferedContentEvent,
        InteractionRepository,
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
    this.onRefresh,
    this.isRefreshing = false,
    this.isLoadingMore = false,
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
    this.coachTranslationToggleKey,
    this.coachCcButtonKey,
    this.isGuest = false,
    this.onGuestInteraction,
    this.onReachedEnd,
  });

  final AsyncValue<List<FeedContent>> videos;
  final String poolOwnerId;
  final int initialIndex;
  final Future<void> Function()? onRefresh;
  final bool isRefreshing;
  final bool isLoadingMore;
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
  final GlobalKey? coachTranslationToggleKey;
  final GlobalKey? coachCcButtonKey;

  /// Guest (no-account) mode. Skips all view/behavioral tracking RPCs (which a
  /// guest cannot make) and routes every interaction control
  /// (like/comment/share/save/more/profile/double-tap) to [onGuestInteraction]
  /// so the parent can show a login wall instead of hitting an authed endpoint.
  final bool isGuest;

  /// Called when a guest taps an interaction control (see [isGuest]).
  final VoidCallback? onGuestInteraction;

  /// Called when the viewer reaches the LAST item in [videos]. Used by the guest
  /// preview to surface a "log in to keep watching" popup at the limit.
  final VoidCallback? onReachedEnd;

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
  bool _readinessPollingPaused = false;
  bool _readinessSyncScheduled = false;
  List<FeedContent> _pendingReadinessVideos = const [];
  int _pendingReadinessIndex = 0;
  String _pendingReadinessLocale = defaultAppLocaleTag;
  bool _pendingReadinessImmediateCurrent = false;
  String _readinessLocale = defaultAppLocaleTag;
  final Map<String, FeedContent> _readinessOverrides = <String, FeedContent>{};
  final Map<String, Timer> _readinessTimers = <String, Timer>{};
  final Map<String, int> _readinessAttempts = <String, int>{};
  final Set<String> _readinessInFlight = <String>{};
  final Set<String> _watchedReadinessKeys = <String>{};
  static const int _loadMoreThreshold = 4;
  static const double _edgeRefreshTriggerExtent = 88;
  static const double _edgeRefreshMaxExtent = 128;
  static const double _edgeRefreshResistance = 0.62;
  static const int _readinessNeighborRadius = 1;
  static const List<Duration> _readinessBackoff = <Duration>[
    Duration(seconds: 5),
    Duration(seconds: 15),
    Duration(seconds: 45),
    Duration(minutes: 2),
    Duration(minutes: 5),
  ];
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
  double _edgeRefreshPullExtent = 0;
  bool _edgeRefreshArmed = false;
  bool _edgeRefreshInFlight = false;
  late final InteractionRepository _interactionRepository;
  late final ContentBehavioralTracker _behavioralTracker;
  late final ContentInteractionOverridesNotifier _contentInteractionOverrides;
  late final VideoPlaybackPreloadService _videoPlaybackPreloadService;
  late final CaptionTrackPreloadService _captionTrackPreloadService;
  // Inputs of the last caption-track preload, so we can skip re-running it on
  // every rebuild (it must not be a synchronous side effect inside build()).
  VideoCaptionsState? _lastCaptionPreloadState;
  int _lastCaptionPreloadIndex = -1;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _interactionRepository = ref.read(interactionRepositoryProvider);
    _behavioralTracker = ref.read(contentBehavioralTrackerProvider);
    _contentInteractionOverrides = ref.read(
      contentInteractionOverridesProvider.notifier,
    );
    _videoPlaybackPreloadService = ref.read(
      videoPlaybackPreloadServiceProvider,
    );
    _captionTrackPreloadService = ref.read(captionTrackPreloadServiceProvider);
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
      _readinessPollingPaused = true;
      _cancelReadinessTimers();
    } else if (state == AppLifecycleState.resumed) {
      _readinessPollingPaused = false;
      _scheduleReadinessSync(
        videos: _latestVideos,
        currentIndex: _currentPageIndex,
        locale: _readinessLocale,
        immediateCurrent: true,
      );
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
    _cancelReadinessTimers();
    _readinessInFlight.clear();
    _watchedReadinessKeys.clear();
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
      // Reached the last item (e.g. the guest preview limit) → let the parent
      // surface a "log in to keep watching" popup.
      if (widget.onReachedEnd != null && index >= videos.length - 1) {
        widget.onReachedEnd!();
      }
    }
  }

  bool _handleVideoScrollNotification(
    ScrollNotification notification,
    List<FeedContent> videos,
  ) {
    if (notification.metrics.axis != Axis.vertical) {
      return false;
    }

    if (notification is OverscrollNotification) {
      _handleTopEdgeOverscroll(notification.overscroll, videos);
    } else if (notification is ScrollEndNotification) {
      _finishEdgeRefreshGesture();
      _onScrollEnd(videos);
    }

    return false;
  }

  void _handleTopEdgeOverscroll(double overscroll, List<FeedContent> videos) {
    final canRefresh =
        widget.onRefresh != null &&
        videos.isNotEmpty &&
        _currentPageIndex == 0 &&
        overscroll < 0 &&
        !_edgeRefreshInFlight &&
        !widget.isRefreshing;
    if (!canRefresh) return;

    final nextExtent =
        (_edgeRefreshPullExtent + (-overscroll * _edgeRefreshResistance)).clamp(
          0.0,
          _edgeRefreshMaxExtent,
        );
    final nextArmed = nextExtent >= _edgeRefreshTriggerExtent;
    if (nextArmed && !_edgeRefreshArmed) {
      unawaited(HapticFeedback.selectionClick());
    }
    if (nextExtent == _edgeRefreshPullExtent &&
        nextArmed == _edgeRefreshArmed) {
      return;
    }
    setState(() {
      _edgeRefreshPullExtent = nextExtent;
      _edgeRefreshArmed = nextArmed;
    });
  }

  void _finishEdgeRefreshGesture() {
    if (_edgeRefreshPullExtent <= 0 ||
        _edgeRefreshInFlight ||
        widget.isRefreshing) {
      return;
    }
    if (!_edgeRefreshArmed || widget.onRefresh == null) {
      _resetEdgeRefreshPull();
      return;
    }

    unawaited(HapticFeedback.mediumImpact());
    setState(() {
      _edgeRefreshInFlight = true;
      _edgeRefreshPullExtent = _edgeRefreshTriggerExtent;
      _edgeRefreshArmed = false;
    });

    final refresh = widget.onRefresh!;
    unawaited(() async {
      try {
        await refresh();
      } catch (error, stackTrace) {
        if (kDebugMode) {
          debugPrint('[VideoFeedRefresh] refresh failed: $error');
          debugPrint('$stackTrace');
        }
      } finally {
        if (mounted) {
          setState(() {
            _edgeRefreshInFlight = false;
            _edgeRefreshPullExtent = 0;
            _edgeRefreshArmed = false;
          });
        }
      }
    }());
  }

  void _resetEdgeRefreshPull() {
    if (_edgeRefreshPullExtent == 0 && !_edgeRefreshArmed) return;
    setState(() {
      _edgeRefreshPullExtent = 0;
      _edgeRefreshArmed = false;
    });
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
        _videoPlaybackPreloadService.preloadAhead(
          videos,
          clampedIndex,
          count: 4,
        );
        // Caption-track preload is handled by the gated path in _buildPageView.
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

  void _scheduleReadinessSync({
    required List<FeedContent> videos,
    required int currentIndex,
    required String locale,
    bool immediateCurrent = false,
  }) {
    // Guests have no user token: the readiness pipeline resolves localized
    // captions / playback URLs via authed feed calls (getFeedItem,
    // getPlaybackURLs). Guest Takes already arrive pre-resolved with inline HLS
    // from the public watch-pros feed, so there is nothing to refresh — skip the
    // whole machinery to avoid pointless 401s, retry storms, and timers.
    if (widget.isGuest) return;
    _pendingReadinessVideos = videos;
    _pendingReadinessIndex = currentIndex;
    _pendingReadinessLocale = _normalizeLocaleCode(locale).isEmpty
        ? defaultAppLocaleTag
        : _normalizeLocaleCode(locale);
    _pendingReadinessImmediateCurrent =
        _pendingReadinessImmediateCurrent || immediateCurrent;
    if (_readinessSyncScheduled) return;
    _readinessSyncScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _readinessSyncScheduled = false;
      if (!mounted) return;
      final syncVideos = _pendingReadinessVideos;
      final syncIndex = _pendingReadinessIndex;
      final syncLocale = _pendingReadinessLocale;
      final immediate = _pendingReadinessImmediateCurrent;
      _pendingReadinessVideos = const [];
      _pendingReadinessImmediateCurrent = false;
      _syncReadinessRefresh(
        videos: syncVideos,
        currentIndex: syncIndex,
        locale: syncLocale,
        immediateCurrent: immediate,
      );
    });
  }

  void _syncReadinessLocale(String locale) {
    final normalized = _normalizeLocaleCode(locale);
    final nextLocale = normalized.isEmpty ? defaultAppLocaleTag : normalized;
    if (_readinessLocale == nextLocale) return;
    _readinessLocale = nextLocale;
    _cancelReadinessTimers();
    _readinessAttempts.clear();
    _readinessInFlight.clear();
    _watchedReadinessKeys.clear();
    _readinessOverrides.clear();
  }

  void _syncReadinessRefresh({
    required List<FeedContent> videos,
    required int currentIndex,
    required String locale,
    required bool immediateCurrent,
  }) {
    _syncReadinessLocale(locale);
    if (_readinessPollingPaused) {
      _cancelReadinessTimers();
      return;
    }
    if (videos.isEmpty) {
      _cancelReadinessTimers();
      _watchedReadinessKeys.clear();
      return;
    }
    final clampedIndex = currentIndex.clamp(0, videos.length - 1).toInt();
    final start = (clampedIndex - _readinessNeighborRadius)
        .clamp(0, videos.length - 1)
        .toInt();
    final end = (clampedIndex + _readinessNeighborRadius)
        .clamp(0, videos.length - 1)
        .toInt();
    final nextWatched = <String>{};
    final activeIds = videos.map(_readinessIdentity).toSet();
    _readinessOverrides.removeWhere((key, _) => !activeIds.contains(key));

    for (var i = start; i <= end; i++) {
      final video = videos[i];
      final key = _readinessKey(video, _readinessLocale);
      if (key.isEmpty) continue;
      nextWatched.add(key);
      if (!_needsReadinessRefresh(video, _readinessLocale)) {
        _clearReadinessTimer(key);
        _readinessAttempts.remove(key);
        continue;
      }
      final attempt = _readinessAttempts[key] ?? 0;
      if (attempt >= _readinessBackoff.length) {
        _clearReadinessTimer(key);
        continue;
      }
      final delay = immediateCurrent && i == clampedIndex
          ? Duration.zero
          : _readinessDelayForAttempt(key, attempt);
      _scheduleReadinessTimer(key, video, _readinessLocale, delay);
    }

    for (final key in _watchedReadinessKeys.difference(nextWatched)) {
      _clearReadinessTimer(key);
    }
    _watchedReadinessKeys
      ..clear()
      ..addAll(nextWatched);
  }

  void _scheduleReadinessTimer(
    String key,
    FeedContent video,
    String locale,
    Duration delay,
  ) {
    if (_readinessTimers.containsKey(key) || _readinessInFlight.contains(key)) {
      return;
    }
    _readinessTimers[key] = Timer(delay, () {
      _readinessTimers.remove(key);
      unawaited(_refreshReadiness(key, video, locale));
    });
  }

  Future<void> _refreshReadiness(
    String key,
    FeedContent snapshot,
    String locale,
  ) async {
    if (!mounted ||
        locale != _readinessLocale ||
        !_watchedReadinessKeys.contains(key) ||
        _readinessInFlight.contains(key)) {
      return;
    }
    var current = _currentReadinessVideo(key) ?? snapshot;
    if (!_needsReadinessRefresh(current, locale)) {
      _readinessAttempts.remove(key);
      return;
    }

    _readinessInFlight.add(key);
    final attempt = _readinessAttempts[key] ?? 0;
    var merged = current;

    try {
      if (current.needsTextLocalizationRefresh(locale) &&
          current.contentId.trim().isNotEmpty) {
        final result = await ref
            .read(feedRepositoryProvider)
            .getFeedItem(current.contentId.trim());
        if (result.isSuccess && result.data != null) {
          merged = _mergeReadinessMetadata(
            merged,
            feedProtoToDomain(result.data!.item),
          );
        }
      }

      current = _mergeReadinessMetadata(current, merged);
      if (_needsCaptionTrackRefresh(current)) {
        final resolved = await ref
            .read(feedPlaybackResolverProvider)
            .refreshOne(current.playbackIdentity);
        merged = _mergeReadinessMetadata(merged, resolved);
      }
    } catch (error) {
      if (kDebugMode) {
        debugPrint('[VideoReadiness] refresh failed key=$key: $error');
      }
    } finally {
      _readinessInFlight.remove(key);
    }

    if (!mounted ||
        locale != _readinessLocale ||
        !_watchedReadinessKeys.contains(key)) {
      return;
    }

    final previous =
        _readinessOverrides[_readinessIdentity(current)] ?? current;
    final next = _mergeReadinessMetadata(previous, merged);
    if (!_readinessEquivalent(previous, next)) {
      setState(() {
        _readinessOverrides[_readinessIdentity(current)] = next;
      });
    }

    final stillNeeds = _needsReadinessRefresh(next, locale);
    if (!stillNeeds) {
      _readinessAttempts.remove(key);
      _clearReadinessTimer(key);
      return;
    }
    final nextAttempt = attempt + 1;
    _readinessAttempts[key] = nextAttempt;
    if (nextAttempt < _readinessBackoff.length) {
      _scheduleReadinessTimer(
        key,
        next,
        locale,
        _readinessDelayForAttempt(key, nextAttempt),
      );
    }
  }

  FeedContent? _currentReadinessVideo(String key) {
    for (final video in _latestVideos) {
      if (_readinessKey(video, _readinessLocale) == key) {
        return video;
      }
    }
    return null;
  }

  bool _needsReadinessRefresh(FeedContent video, String locale) {
    return video.needsTextLocalizationRefresh(locale) ||
        _needsCaptionTrackRefresh(video);
  }

  bool _needsCaptionTrackRefresh(FeedContent video) {
    return video.hasPlayableUrl &&
        video.captionTracks.isEmpty &&
        video.playbackIdentity.trim().isNotEmpty &&
        !video.isProcessing &&
        !video.isDraft;
  }

  Duration _readinessDelayForAttempt(String key, int attempt) {
    final clampedAttempt = attempt
        .clamp(0, _readinessBackoff.length - 1)
        .toInt();
    final base = _readinessBackoff[clampedAttempt];
    final jitterMs = key.hashCode & 0x3ff;
    return base + Duration(milliseconds: jitterMs);
  }

  List<FeedContent> _applyReadinessOverrides(List<FeedContent> videos) {
    if (_readinessOverrides.isEmpty) return videos;
    var changed = false;
    final out = videos
        .map((video) {
          final override = _readinessOverrides[_readinessIdentity(video)];
          if (override == null) return video;
          final merged = _mergeReadinessMetadata(video, override);
          changed = changed || !_readinessEquivalent(video, merged);
          return merged;
        })
        .toList(growable: false);
    return changed ? out : videos;
  }

  FeedContent _mergeReadinessMetadata(FeedContent base, FeedContent fresh) {
    final hasFreshCaption =
        fresh.caption.trim().isNotEmpty ||
        fresh.sourceCaption.trim().isNotEmpty ||
        fresh.captionAvailability !=
            localizationv1
                .TranslationAvailability
                .TRANSLATION_AVAILABILITY_UNSPECIFIED;
    return base.copyWith(
      hlsUrl: base.hlsUrl ?? fresh.hlsUrl,
      playbackUrlSource: base.playbackUrlSource ?? fresh.playbackUrlSource,
      thumbnailUrl: base.thumbnailUrl ?? fresh.thumbnailUrl,
      caption: hasFreshCaption && fresh.caption.trim().isNotEmpty
          ? fresh.caption
          : base.caption,
      sourceCaption: hasFreshCaption && fresh.sourceCaption.trim().isNotEmpty
          ? fresh.sourceCaption
          : base.sourceCaption,
      isCaptionTranslated: hasFreshCaption
          ? fresh.isCaptionTranslated
          : base.isCaptionTranslated,
      captionSourceLocale: fresh.captionSourceLocale.trim().isNotEmpty
          ? fresh.captionSourceLocale
          : base.captionSourceLocale,
      captionDisplayLocale: fresh.captionDisplayLocale.trim().isNotEmpty
          ? fresh.captionDisplayLocale
          : base.captionDisplayLocale,
      captionAvailability: hasFreshCaption
          ? fresh.captionAvailability
          : base.captionAvailability,
      captionTracks: fresh.captionTracks.isNotEmpty
          ? fresh.captionTracks
          : base.captionTracks,
      isResolved: base.isResolved || fresh.isResolved,
    );
  }

  bool _readinessEquivalent(FeedContent a, FeedContent b) {
    return a.caption == b.caption &&
        a.sourceCaption == b.sourceCaption &&
        a.isCaptionTranslated == b.isCaptionTranslated &&
        a.captionSourceLocale == b.captionSourceLocale &&
        a.captionDisplayLocale == b.captionDisplayLocale &&
        a.captionAvailability == b.captionAvailability &&
        _captionTracksEquivalent(a.captionTracks, b.captionTracks);
  }

  bool _captionTracksEquivalent(
    List<VideoCaptionTrack> a,
    List<VideoCaptionTrack> b,
  ) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i].locale != b[i].locale ||
          a[i].url != b[i].url ||
          a[i].format != b[i].format ||
          a[i].status != b[i].status ||
          a[i].isSource != b[i].isSource) {
        return false;
      }
    }
    return true;
  }

  String _readinessIdentity(FeedContent video) {
    final contentId = video.contentId.trim();
    if (contentId.isNotEmpty) return contentId;
    return video.playbackIdentity.trim();
  }

  String _readinessKey(FeedContent video, String locale) {
    final id = _readinessIdentity(video);
    if (id.isEmpty) return '';
    return '$id|${_normalizeLocaleCode(locale)}';
  }

  void _cancelReadinessTimers() {
    for (final timer in _readinessTimers.values) {
      timer.cancel();
    }
    _readinessTimers.clear();
  }

  void _clearReadinessTimer(String key) {
    _readinessTimers.remove(key)?.cancel();
  }

  String _normalizeLocaleCode(String locale) {
    return canonicalLocaleTagOrEmpty(locale);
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
    // Guests have no user session, so view-session RPCs (trackContentView /
    // updateViewProgress / completeViewSession) would 401. Never start tracking.
    if (widget.isGuest) return false;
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

    final result = await _interactionRepository.trackContentView(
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
      _contentInteractionOverrides.incrementViewCount(
        contentId,
        currentCount: video.viewCount,
      );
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
    await _interactionRepository.completeViewSession(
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

    await _interactionRepository.completeViewSession(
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
    // Behavioral events (pause/resume/seek/share-intent/...) are authed RPCs.
    if (widget.isGuest) return;
    _behavioralTracker.recordEvent(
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
      unawaited(_behavioralTracker.flush());
    }
  }

  Future<void> _flushBehavioralTracker() {
    return _behavioralTracker.flush();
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
      _interactionRepository.updateViewProgress(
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

  Future<void> _handleProfileTap(
    BuildContext context,
    FeedContent video,
  ) async {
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
      AppRoutes.search,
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
    final currentLocale = ref.watch(currentLocaleProvider).toLanguageTag();
    final captionsState = ref.watch(videoCaptionsProvider);
    _syncReadinessLocale(currentLocale);
    return widget.videos.when(
      data: (videos) {
        final effectiveVideos = _applyReadinessOverrides(videos);
        return effectiveVideos.isEmpty
            ? (widget.placeholderPage ?? _defaultEmptyPlaceholder(context))
            : _buildPageView(
                context,
                effectiveVideos,
                currentLocale,
                captionsState,
              );
      },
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

  Widget _buildPageView(
    BuildContext context,
    List<FeedContent> videos,
    String currentLocale,
    VideoCaptionsState captionsState,
  ) {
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
    _scheduleReadinessSync(
      videos: videos,
      currentIndex: clampedIndex,
      locale: currentLocale,
    );
    // Caption-track preload is reactive to caption settings + the visible
    // window. Run it off the build (post-frame) and only when its inputs
    // actually change, so the resolution-time rebuild storm on fresh open
    // doesn't re-fire it on every frame.
    final captionInputsChanged =
        !identical(_lastCaptionPreloadState, captionsState) ||
        clampedIndex != _lastCaptionPreloadIndex ||
        !_listMatches(previousVideos, videos);
    if (captionInputsChanged) {
      _lastCaptionPreloadState = captionsState;
      _lastCaptionPreloadIndex = clampedIndex;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        _captionTrackPreloadService.preloadRequiredTracks(
          videos: videos,
          currentIndex: clampedIndex,
          captionsState: captionsState,
          appLocale: currentLocale,
        );
      });
    }

    // Guests never use the built-in authed interaction provider — every control
    // is gated to the login wall via [onGuestInteraction] at the chrome below.
    final useBuiltIn = !widget.isGuest && widget.onLike == null;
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

    final showRefreshOverlay =
        widget.isRefreshing ||
        _edgeRefreshInFlight ||
        _edgeRefreshPullExtent > 0;
    final showLoadMoreOverlay =
        widget.isLoadingMore &&
        videos.isNotEmpty &&
        _currentPageIndex >= videos.length - _loadMoreThreshold;

    final videoStack = NotificationListener<ScrollNotification>(
      onNotification: (notification) =>
          _handleVideoScrollNotification(notification, videos),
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
          Positioned(
            top: MediaQuery.viewPaddingOf(context).top + 96,
            left: 0,
            right: 0,
            child: IgnorePointer(
              child: _FeedEdgeRefreshOverlay(
                visible: showRefreshOverlay,
                pullExtent: _edgeRefreshPullExtent,
                isArmed: _edgeRefreshArmed,
                isRefreshing: widget.isRefreshing || _edgeRefreshInFlight,
                triggerExtent: _edgeRefreshTriggerExtent,
              ),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: MediaQuery.viewPaddingOf(context).bottom + 88,
            child: IgnorePointer(
              child: _FeedLoadMoreOverlay(visible: showLoadMoreOverlay),
            ),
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
            child: commentBarBuilder(currentVideo, () {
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
            }),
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
    final useCoachKeys = isCurrent;
    // Always show the overlay so caption & creator info is visible immediately
    // while scrolling — same behaviour as Instagram Reels. The scrubber is
    // still gated to the current page only.
    const showOverlay = true;

    final pageIdentity = _readinessIdentity(video);
    return Stack(
      key: ValueKey<String>(
        pageIdentity.isNotEmpty
            ? 'feed-page-$pageIdentity'
            : 'feed-page-i$pageIndex',
      ),
      fit: StackFit.expand,
      children: [
        VideoPlayerPage(
          video: video,
          pool: _pool,
          poolOwnerId: widget.poolOwnerId,
          pageIndex: pageIndex,
          uploadHlsUrl: widget.uploadHlsUrl,
          uploadLocalPath: widget.uploadLocalPath,
          onDoubleTap: widget.isGuest
              ? () => widget.onGuestInteraction?.call()
              : (effectiveOnLike != null
                    ? () {
                        if (video.isLiked != true) effectiveOnLike(video);
                      }
                    : null),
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
          onLike: widget.isGuest
              ? () => widget.onGuestInteraction?.call()
              : (effectiveOnLike != null
                    ? () => effectiveOnLike(video)
                    : null),
          onComment: widget.isGuest
              ? () => widget.onGuestInteraction?.call()
              : () {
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
          onShare: widget.isGuest
              ? () => widget.onGuestInteraction?.call()
              : (effectiveOnShare != null
                    ? () async {
                        await _handleShareIntent(video);
                        if (!context.mounted) {
                          return;
                        }
                        _showShareOptions(context, video);
                      }
                    : null),
          onSave: widget.isGuest
              ? () => widget.onGuestInteraction?.call()
              : (effectiveOnSave != null
                    ? () => effectiveOnSave(video)
                    : null),
          onMore: widget.isGuest
              ? () => widget.onGuestInteraction?.call()
              : () => _showMoreOptions(
                  context,
                  video,
                  widget.onMore,
                  onReport: effectiveOnReport,
                  onNotInterested: effectiveOnNotInterested,
                ),
          onProfileTap: widget.isGuest
              ? (_) => widget.onGuestInteraction?.call()
              : (_) {
                  unawaited(_handleProfileTap(context, video));
                },
          onHashtagTap: (hashtag) {
            unawaited(_handleHashtagTap(context, hashtag));
          },
          onSeekCommitted: (from, to) {
            unawaited(_handleSeekCommitted(from, to));
          },
          coachTranslationToggleKey: useCoachKeys
              ? widget.coachTranslationToggleKey
              : null,
          coachCcButtonKey: useCoachKeys ? widget.coachCcButtonKey : null,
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
    final showOwnerActions =
        isOwner && (widget.onEdit != null || widget.onDelete != null);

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
              if (showOwnerActions) ...[
                PlaybackOwnerActionsSection(
                  editLabel: context.l10n.editPostLabel,
                  deleteLabel: context.l10n.deletePostLabel,
                  onEdit: widget.onEdit == null
                      ? null
                      : () {
                          Navigator.of(ctx).pop();
                          widget.onEdit!(video);
                        },
                  onDelete: widget.onDelete == null
                      ? null
                      : () async {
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
                                  onPressed: () =>
                                      Navigator.of(dialogCtx).pop(false),
                                  child: Text(context.l10n.cancel),
                                ),
                                TextButton(
                                  onPressed: () =>
                                      Navigator.of(dialogCtx).pop(true),
                                  child: Text(
                                    context.l10n.deletePostLabel,
                                    style: TextStyle(color: Colors.red),
                                  ),
                                ),
                              ],
                            ),
                          );
                          if (confirm == true) {
                            widget.onDelete!(video);
                          }
                        },
                ),
              ] else if (!isOwner) ...[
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
                PlaybackBottomSheetActionTile(
                  icon: Icons.close,
                  label: context.l10n.notInterestedInPost,
                  color: Colors.white,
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
                PlaybackBottomSheetActionTile(
                  icon: Icons.info_outline,
                  label: context.l10n.reportLabel,
                  color: Colors.red,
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

                return PlaybackBottomSheetActionTile(
                  label: label,
                  color: Colors.white,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 20),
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

  void _showShareOptions(BuildContext context, FeedContent video) {
    UnifiedShareSheet.showForContent(context, video: video);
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
    return const VihiSkeletonFullscreenVideo();
  }

  Widget _defaultEmptyPlaceholder(BuildContext context) {
    return Container(
      color: Colors.black,
      child: Center(
        child: VihiEmptyState(
          title: context.l10n.videoPlayerNoVideosTitle,
          message: context.l10n.videoPlayerNoVideosMessage,
          icon: Iconsax.video_play,
          iconBackgroundColor: const Color(0x1AFFFFFF),
          iconColor: const Color(0x66FFFFFF),
          titleStyle: const TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
          messageStyle: const TextStyle(
            color: Colors.white70,
            fontSize: 14,
            fontWeight: FontWeight.w400,
            height: 1.4,
          ),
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
                context.l10n.videoPlayerFeedLoadErrorTitle,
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
                  label: Text(context.l10n.tryAgain),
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

class _FeedEdgeRefreshOverlay extends StatelessWidget {
  const _FeedEdgeRefreshOverlay({
    required this.visible,
    required this.pullExtent,
    required this.isArmed,
    required this.isRefreshing,
    required this.triggerExtent,
  });

  final bool visible;
  final double pullExtent;
  final bool isArmed;
  final bool isRefreshing;
  final double triggerExtent;

  @override
  Widget build(BuildContext context) {
    final progress = (pullExtent / triggerExtent).clamp(0.0, 1.0);
    final label = isRefreshing
        ? 'Refreshing feed...'
        : isArmed
        ? 'Release to refresh'
        : 'Pull down to refresh';

    return AnimatedOpacity(
      opacity: visible ? 1 : 0,
      duration: const Duration(milliseconds: 160),
      child: AnimatedSlide(
        offset: visible ? Offset.zero : const Offset(0, -0.22),
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOutCubic,
        child: Center(
          child: Transform.translate(
            offset: Offset(0, isRefreshing ? 0 : progress * 12),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.58),
                borderRadius: BorderRadius.circular(999),
                border: Border.all(color: Colors.white.withValues(alpha: 0.16)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.24),
                    blurRadius: 18,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 10,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 150),
                      child: isRefreshing
                          ? const SizedBox(
                              key: ValueKey('refreshing'),
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  Colors.white,
                                ),
                              ),
                            )
                          : Icon(
                              key: ValueKey(isArmed),
                              isArmed ? Iconsax.arrow_down_1 : Iconsax.refresh,
                              size: 17,
                              color: Colors.white,
                            ),
                    ),
                    const SizedBox(width: 8),
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 140),
                      child: Text(
                        label,
                        key: ValueKey(label),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _FeedLoadMoreOverlay extends StatelessWidget {
  const _FeedLoadMoreOverlay({required this.visible});

  final bool visible;

  @override
  Widget build(BuildContext context) {
    return AnimatedOpacity(
      opacity: visible ? 1 : 0,
      duration: const Duration(milliseconds: 160),
      child: AnimatedSlide(
        offset: visible ? Offset.zero : const Offset(0, 0.18),
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOutCubic,
        child: Center(
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.52),
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: Colors.white.withValues(alpha: 0.14)),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const SizedBox(
                    width: 15,
                    height: 15,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    context.l10n.findingMoreVideos,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
