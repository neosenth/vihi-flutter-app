import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app.dart';
import '../../../../core/cache/app_media_cache.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/router/app_router.dart' show currentRoutePathProvider;
import '../../../../core/router/shell_path_holder.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/services/permission_service.dart';
import '../../../../shared/widgets/permission/permission_flow.dart';
import '../../../../shared/providers/auth_state_provider.dart';
import '../../../video_player/presentation/providers/global_video_player_pool_provider.dart';
import '../../../video_player/presentation/widgets/full_screen_video_player.dart';
import '../../../create_post/presentation/providers/video_post_provider.dart';
import '../../../create_post/presentation/providers/create_post_draft_provider.dart';
import '../../../create_post/domain/entities/create_post_flow.dart';
import '../../../interaction/presentation/video_interaction_callbacks.dart';
import 'package:go_router/go_router.dart';
import 'package:vihi_api/feed/v1/feed.pb.dart' as feedv1;
import '../../domain/feed_video.dart';
import '../../data/repositories/feed_repository.dart';
import '../providers/feed_providers.dart';
import 'post_ready_video_overlay_screen.dart';
import '../../../create_post/data/repositories/video_repository.dart';
import '../../../video_player/domain/feed_video_mappers.dart';
import '../widgets/bids_icon_badge.dart';
import '../widgets/feed_top_toggle.dart';
import '../widgets/inbox_icon_badge.dart';

class FeedScreen extends ConsumerStatefulWidget {
  const FeedScreen({super.key});

  @override
  ConsumerState<FeedScreen> createState() => _FeedScreenState();
}

class _FeedScreenState extends ConsumerState<FeedScreen> {
  Timer? _notificationPromptTimer;
  bool _notificationPromptScheduled = false;
  bool _stuckLoadRetryScheduled = false;
  bool _openingReadyOverlay = false;

  @override
  void initState() {
    super.initState();
    _scheduleNotificationPermissionPrompt();
  }

  void _scheduleNotificationPermissionPrompt() {
    if (_notificationPromptScheduled) return;
    _notificationPromptScheduled = true;
    _notificationPromptTimer = Timer(const Duration(seconds: 4), () {
      _notificationPromptTimer?.cancel();
      _notificationPromptTimer = null;
      if (!mounted) return;
      final ctx = context;
      PermissionService.requestPermission(
        ctx,
        kind: PermissionKind.notification,
        onGranted: () {},
        onDenied: () {},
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

  FeedVideo? _buildFallbackReadyVideo(
    VideoPostState postState, {
    required String username,
  }) {
    final videoId = (postState.videoId ?? '').trim();
    final hlsUrl = (postState.hlsUrl ?? '').trim();
    if (videoId.isEmpty || hlsUrl.isEmpty) return null;
    if (resolveHlsPlaybackUrl(hlsUrl) == null) return null;
    return FeedVideo(
      id: videoId,
      hlsUrl: hlsUrl,
      thumbnailUrl: postState.thumbnailUrl,
      username: username,
      isResolved: true,
    );
  }

  Future<void> _openReadyOverlayIfPossible({
    required FeedMode mode,
    required VideoPostState postState,
    required String username,
  }) async {
    if (_openingReadyOverlay) return;
    final videoId = (postState.videoId ?? '').trim();
    if (videoId.isEmpty) {
      ref.read(videoPostProvider.notifier).reset();
      return;
    }

    _openingReadyOverlay = true;
    try {
      FeedVideo? readyVideo;
      final result = await ref
          .read(feedRepositoryProvider)
          .getFeedVideo(videoId);
      if (result.isSuccess && result.data != null) {
        readyVideo = feedProtoToDomain(result.data!.video);
        await ref
            .read(feedFeedNotifierProvider(mode).notifier)
            .upsertVideo(readyVideo);
      } else {
        readyVideo = _buildFallbackReadyVideo(postState, username: username);
        if (readyVideo == null) {
          unawaited(
            ref.read(feedFeedNotifierProvider(mode).notifier).refresh(),
          );
        }
      }

      if (!mounted || readyVideo == null) return;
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
              next.jobCreateFailed &&
              next.jobFailureMessage != null) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(next.jobFailureMessage!),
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
            unawaited(
              _openReadyOverlayIfPossible(
                mode: mode,
                postState: next,
                username: authState?.username ?? 'You',
              ),
            );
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
                    videoId: video.id,
                    contentType:
                        contentType ?? feedv1.ContentType.CONTENT_TYPE_VIDEO,
                    contentId: contentId,
                    reason: reason,
                  ),
              onReport: (context, video, reason, {details}) => ref
                  .read(videoInteractionCallbacksProvider)
                  .onReportVideo(
                    context,
                    video.id,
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
                    .read(videoRepositoryProvider)
                    .deleteVideo(video.id);
                if (result.isSuccess) {
                  feedNotifier.refresh();
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Video deleted')),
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
                // Fetch full video details to edit
                final result = await ref
                    .read(videoRepositoryProvider)
                    .getVideo(video.id);
                if (result.isSuccess &&
                    result.data != null &&
                    context.mounted) {
                  context.push(
                    AppRoutes.newJobPost,
                    extra: PostDescriptionRouteArgs.editExisting(
                      video: result.data!.video,
                      flowKind: PostFlowKind.fromIsJob(video.isJob),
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
                      Positioned(left: 8, child: const BidsIconBadge()),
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
