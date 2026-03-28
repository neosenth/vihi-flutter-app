import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/foundation.dart';

import '../../../../app.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/router/app_router.dart' show currentRoutePathProvider;
import '../../../../core/router/shell_path_holder.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/services/permission_service.dart';
import '../../../../shared/providers/auth_state_provider.dart';
import '../../../video_player/presentation/providers/global_video_player_pool_provider.dart';
import '../../../video_player/presentation/widgets/full_screen_video_player.dart';
import '../../../create_post/presentation/providers/video_post_provider.dart';
import '../../../create_post/presentation/providers/create_post_draft_provider.dart';
import '../../../create_post/domain/entities/create_post_flow.dart';
import '../../../create_post/data/repositories/content_repository.dart';
import '../../../interaction/presentation/video_interaction_callbacks.dart';
import 'package:go_router/go_router.dart';
import 'package:vihi_api/feed/v1/feed.pb.dart' as feedv1;
import '../../domain/feed_content.dart';
import '../../data/repositories/feed_repository.dart';
import '../providers/feed_providers.dart';
import '../providers/feed_resolution_utils.dart';
import 'post_ready_video_overlay_screen.dart';
import '../../../create_post/data/repositories/video_repository.dart';
import '../../../video_player/domain/feed_content_mappers.dart';
import '../widgets/quotes_icon_badge.dart';
import '../widgets/feed_top_toggle.dart';
import '../widgets/inbox_icon_badge.dart';

class FeedScreen extends ConsumerStatefulWidget {
  const FeedScreen({super.key});

  @override
  ConsumerState<FeedScreen> createState() => _FeedScreenState();
}

class _FeedScreenState extends ConsumerState<FeedScreen> {
  static bool _notificationPrimerHandledThisSession = false;

  Timer? _notificationPromptTimer;
  bool _notificationPromptScheduled = false;
  bool _stuckLoadRetryScheduled = false;
  bool _openingReadyOverlay = false;
  static const int _readyVideoFetchAttempts = 5;

  @override
  void initState() {
    super.initState();
  }

  void _scheduleNotificationPermissionPrompt() {
    if (_notificationPromptScheduled) return;
    _notificationPromptScheduled = true;
    _notificationPromptTimer = Timer(const Duration(seconds: 2), () async {
      _notificationPromptTimer?.cancel();
      _notificationPromptTimer = null;
      if (!mounted) return;
      _notificationPrimerHandledThisSession = true;
      final ctx = context;
      await PermissionService.requestPermission(
        ctx,
        kind: AppPermissionKind.notification,
        trigger: PermissionRequestTrigger.proactive,
      );
    });
  }

  @override
  void dispose() {
    _notificationPromptTimer?.cancel();
    super.dispose();
  }

  static const SystemUiOverlayStyle _feedOverlayStyle = SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
    statusBarBrightness: Brightness.dark,
    systemNavigationBarColor: Colors.black,
    systemNavigationBarIconBrightness: Brightness.light,
  );

  bool _isFeedForegroundVisible(bool isFeedTabVisible) {
    final lifecycle = WidgetsBinding.instance.lifecycleState;
    final appVisible =
        lifecycle == null || lifecycle == AppLifecycleState.resumed;
    return isFeedTabVisible && appVisible;
  }

  Future<FeedContent?> _fetchReadyVideoFromNetwork(String contentId) async {
    final feedRepository = ref.read(feedRepositoryProvider);
    final creatorResolver = ref.read(feedCreatorResolverProvider);
    final videoRepository = ref.read(videoRepositoryProvider);

    for (var attempt = 0; attempt < _readyVideoFetchAttempts; attempt++) {
      final result = await feedRepository.getFeedItem(contentId);
      if (result.isSuccess && result.data != null) {
        final hydrated = await hydrateReadyFeedContent(
          feedProtoToDomain(result.data!.item),
          resolveCreators: creatorResolver.resolve,
          resolvePlayback: (mediaAssetId) async {
            final playbackResult = await videoRepository.getPlaybackURLs(
              mediaAssetId,
            );
            if (!playbackResult.isSuccess || playbackResult.data == null) {
              return FeedContent(
                id: '',
                contentId: '',
                heroMediaAssetId: mediaAssetId,
                isResolved: true,
                error: playbackResult.error ?? 'Failed to load video',
              );
            }
            final playback = playbackResult.data!;
            return FeedContent(
              id: '',
              contentId: '',
              heroMediaAssetId: mediaAssetId,
              hlsUrl: playback.hlsUrl.isNotEmpty ? playback.hlsUrl : null,
              playbackUrlSource: playback.hlsUrl.isNotEmpty
                  ? 'resolver_fallback'
                  : null,
              thumbnailUrl: playback.thumbnailUrl.isNotEmpty
                  ? playback.thumbnailUrl
                  : null,
              isResolved: true,
            );
          },
        );
        if (isNetworkReadyFeedContent(hydrated)) {
          return hydrated;
        }
        if (kDebugMode) {
          debugPrint(
            '[Feed] post-ready video not fully hydrated yet '
            'contentId=$contentId attempt=${attempt + 1}/$_readyVideoFetchAttempts',
          );
        }
      } else if (kDebugMode) {
        debugPrint(
          '[Feed] getFeedItem failed for post-ready video '
          'contentId=$contentId attempt=${attempt + 1}/$_readyVideoFetchAttempts '
          'error=${result.error ?? "unknown"}',
        );
      }

      if (attempt < _readyVideoFetchAttempts - 1) {
        await Future.delayed(Duration(milliseconds: 250 * (attempt + 1)));
      }
    }

    return null;
  }

  Future<void> _openReadyOverlayIfPossible({
    required FeedMode mode,
    required VideoPostState postState,
  }) async {
    if (_openingReadyOverlay) return;
    final contentId = (postState.contentId ?? '').trim();
    if (contentId.isEmpty) {
      ref.read(videoPostProvider.notifier).reset();
      return;
    }

    _openingReadyOverlay = true;
    try {
      final readyVideo = await _fetchReadyVideoFromNetwork(contentId);
      if (readyVideo == null) {
        unawaited(ref.read(feedFeedNotifierProvider(mode).notifier).refresh());
        return;
      }

      await ref
          .read(feedFeedNotifierProvider(mode).notifier)
          .upsertVideo(readyVideo);

      if (!mounted) return;
      await context.push(
        AppRoutes.postReadyOverlay,
        extra: PostReadyVideoOverlayArgs(video: readyVideo),
      );
    } finally {
      _openingReadyOverlay = false;
      if (mounted) {
        ref.read(videoPostProvider.notifier).reset();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final uploadState = ref.watch(videoPostProvider);
    final authState = ref.watch(authStateProvider).value;
    final mode = ref.watch(feedModeProvider);
    final videosAsync = ref.watch(feedVideosProvider(mode));
    final feedNotifier = ref.read(feedFeedNotifierProvider(mode).notifier);
    final path = ref.watch(currentRoutePathProvider);
    final branchIndex = ShellPathHolder.currentBranchIndex.value;
    final isFeedTabVisible = branchIndex == 0 && path == AppRoutes.feed;
    final canPromptNotifications =
        !_notificationPrimerHandledThisSession &&
        !_notificationPromptScheduled &&
        isFeedTabVisible &&
        authState != null &&
        videosAsync.hasValue &&
        (videosAsync.asData?.value.isNotEmpty ?? false);

    if (canPromptNotifications) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted ||
            _notificationPrimerHandledThisSession ||
            _notificationPromptScheduled) {
          return;
        }
        _scheduleNotificationPermissionPrompt();
      });
    }

    // If we're stuck on loading (e.g. after hot reload or first load hung), retry once after 2s
    if (videosAsync.isLoading && !_stuckLoadRetryScheduled) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_stuckLoadRetryScheduled || !mounted) return;
        _stuckLoadRetryScheduled = true;
        final notifier = ref.read(feedFeedNotifierProvider(mode).notifier);
        Future.delayed(const Duration(seconds: 2), () {
          if (mounted) notifier.refresh();
        });
      });
    }

    ref.listen(videoPostProvider, (previous, next) {
      // Trigger when the entire post pipeline (upload + server processing) finishes.
      final wasInProgress = previous?.isPostInProgress ?? false;
      final isNowDone = !next.isPostInProgress;
      if (wasInProgress && isNowDone) {
        if (next.isSuccess) {
          if (isFeedTabVisible) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(context.l10n.postUploadedSuccess),
                backgroundColor: Colors.green,
              ),
            );
          }
          if (isFeedTabVisible &&
              next.gigCreateFailed &&
              next.gigFailureMessage != null) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(next.gigFailureMessage!),
                backgroundColor: Colors.orange,
              ),
            );
          }
          unawaited(
            ref
                .read(createPostDraftProvider.notifier)
                .softClearAfterUploadSuccess(),
          );
          if (_isFeedForegroundVisible(isFeedTabVisible)) {
            unawaited(_openReadyOverlayIfPossible(mode: mode, postState: next));
          } else {
            ref.read(videoPostProvider.notifier).reset();
          }
        } else if (next.error != null) {
          if (isFeedTabVisible) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(next.error!), backgroundColor: Colors.red),
            );
          }
          ref.read(videoPostProvider.notifier).reset();
        }
      }
    });

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: _feedOverlayStyle,
      child: Scaffold(
        backgroundColor: Colors.black,
        body: Stack(
          children: [
            FullScreenVideoPlayer(
              videos: videosAsync,
              poolOwnerId: 'feed',
              initialIndex: 0,
              onLoadMore: feedNotifier.loadMore,
              onNotInterested: (video, {contentId, contentType, reason}) =>
                  feedNotifier.markNotInterested(
                    contentId: contentId ?? video.contentId,
                    contentType:
                        contentType ?? feedv1.ContentType.CONTENT_TYPE_VIDEO,
                    reason: reason,
                  ),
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
              onRetry: () => feedNotifier.refresh(),
              onDelete: (video) async {
                final result = await ref
                    .read(contentRepositoryProvider)
                    .archiveContent(video.contentId);
                if (result.isSuccess) {
                  feedNotifier.refresh();
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Post deleted')),
                    );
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
                    .read(contentRepositoryProvider)
                    .getContent(video.contentId);
                if (result.isSuccess &&
                    result.data != null &&
                    context.mounted) {
                  context.push(
                    AppRoutes.newGigPost,
                    extra: PostDescriptionRouteArgs.editExisting(
                      content: result.data!.content,
                      flowKind: PostFlowKind.fromIsGig(video.isGigPost),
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
              reusePool: ref.watch(globalVideoPlayerPoolProvider),
              resumeOnAppLifecycleResumed: true,
              isPoolOwnerVisible: isFeedTabVisible,
            ),
            // Top Protection Gradient (Dynamic UI protection)
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: 180,
              child: IgnorePointer(
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.black.withValues(alpha: 0.45),
                        Colors.black.withValues(alpha: 0.1),
                        Colors.transparent,
                      ],
                      stops: const [0.0, 0.6, 1.0],
                    ),
                  ),
                ),
              ),
            ),
            SafeArea(
              child: Column(
                children: [
                  const SizedBox(height: 34),
                  Stack(
                    alignment: Alignment.center,
                    clipBehavior: Clip.none,
                    children: [
                      const Center(child: FeedTopToggle()),
                      Positioned(left: 8, child: const QuotesIconBadge()),
                      Positioned(right: 8, child: const InboxIconBadge()),
                    ],
                  ),
                ],
              ),
            ),
            if (uploadState.isUploading || uploadState.isProcessing)
              Positioned(
                top: MediaQuery.of(context).padding.top + 52,
                left: 12,
                right: 12,
                child: _UploadBanner(
                  username: authState?.username ?? 'user',
                  isUploading: uploadState.isUploading,
                  isProcessing: uploadState.isProcessing,
                  stage:
                      uploadState.uploadStage ?? uploadState.processingMessage,
                  progress: uploadState.isUploading
                      ? (uploadState.uploadProgress ?? 0)
                      : null,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _UploadBanner extends StatelessWidget {
  final String username;
  final bool isUploading;
  final bool isProcessing;
  final String? stage;
  final double? progress;

  const _UploadBanner({
    required this.username,
    required this.isUploading,
    required this.isProcessing,
    required this.stage,
    required this.progress,
  });

  @override
  Widget build(BuildContext context) {
    final title = isUploading
        ? 'Uploading…'
        : (isProcessing ? 'Processing…' : 'Posting…');
    final subtitle =
        stage ??
        (isUploading ? 'Uploading your video' : 'Processing your video');

    return Material(
      color: Colors.transparent,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.black.withValues(alpha: 0.75),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.white12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '$title @$username',
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: const TextStyle(color: Colors.white70, fontSize: 12),
            ),
            if (isUploading) ...[
              const SizedBox(height: 10),
              ClipRRect(
                borderRadius: BorderRadius.circular(999),
                child: LinearProgressIndicator(
                  value: progress?.clamp(0.0, 1.0) ?? 0,
                  minHeight: 6,
                  backgroundColor: Colors.white12,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                '${(((progress ?? 0).clamp(0.0, 1.0)) * 100).toStringAsFixed(0)}%',
                style: const TextStyle(color: Colors.white70, fontSize: 12),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
