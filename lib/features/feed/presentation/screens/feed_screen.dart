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
import '../../../interaction/presentation/video_interaction_callbacks.dart';
import 'package:go_router/go_router.dart';
import 'package:vihi_api/feed/v1/feed.pb.dart' as feedv1;
import '../../domain/feed_video.dart';
import '../providers/feed_providers.dart';
import '../../../create_post/data/repositories/video_repository.dart';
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
  Timer? _uploadHandoffTimer;
  String? _pendingUploadVideoId;
  String? _preservedUploadLocalPath;
  final Set<String> _feedPreloadSeen = <String>{};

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
    _uploadHandoffTimer?.cancel();
    super.dispose();
  }

  void _completeUploadHandoff(WidgetRef ref) {
    final localPath = _preservedUploadLocalPath;
    _uploadHandoffTimer?.cancel();
    _uploadHandoffTimer = null;
    _pendingUploadVideoId = null;
    _preservedUploadLocalPath = null;
    ref.read(videoPostProvider.notifier).reset();
    if (localPath != null && localPath.isNotEmpty) {
      unawaited(
        ref
            .read(createPostDraftProvider.notifier)
            .cleanupPreservedUploadFile(localPath),
      );
    }
  }

  static const SystemUiOverlayStyle _feedOverlayStyle = SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
    statusBarBrightness: Brightness.dark,
    systemNavigationBarColor: Colors.black,
    systemNavigationBarIconBrightness: Brightness.light,
  );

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

    // Local-first upload playback: synthetic upload item uses local path first, then HLS when ready.
    final uploadUrl =
        uploadState.hlsUrl != null && uploadState.hlsUrl!.isNotEmpty
        ? resolveHlsPlaybackUrl(uploadState.hlsUrl!)
        : null;
    final uploadLocalPath =
        uploadState.localVideoPath != null &&
            uploadState.localVideoPath!.isNotEmpty
        ? uploadState.localVideoPath
        : null;
    final uploadVideoId =
        uploadState.videoId != null && uploadState.videoId!.isNotEmpty
        ? uploadState.videoId!
        : 'upload';
    final hasUploadCandidate = uploadUrl != null || uploadLocalPath != null;

    final effectiveVideosAsync = hasUploadCandidate
        ? AsyncValue.data([
            FeedVideo(
              id: uploadVideoId,
              hlsUrl: uploadUrl,
              localFilePath: uploadLocalPath,
              isResolved: true,
              username: authState?.username ?? 'You',
            ),
            ...(videosAsync.hasValue
                ? videosAsync.value!.where((v) => v.id != uploadVideoId)
                : const <FeedVideo>[]),
          ])
        : videosAsync;
    final effectiveVideos =
        effectiveVideosAsync.asData?.value ?? const <FeedVideo>[];
    if (effectiveVideos.isNotEmpty) {
      _preloadFeedWindow(effectiveVideos);
    }

    if (_pendingUploadVideoId != null &&
        videosAsync.hasValue &&
        videosAsync.value!.isNotEmpty &&
        videosAsync.value!.first.id == _pendingUploadVideoId) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || _pendingUploadVideoId == null) return;
        _completeUploadHandoff(ref);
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
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(context.l10n.postUploadedSuccess),
              backgroundColor: Colors.green,
            ),
          );
          if (next.jobCreateFailed && next.jobFailureMessage != null) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(next.jobFailureMessage!),
                backgroundColor: Colors.orange,
              ),
            );
          }
          // Soft-clear draft immediately after upload finishes, but preserve local file
          // so feed can play local-first before HLS handoff.
          unawaited(
            ref
                .read(createPostDraftProvider.notifier)
                .softClearAfterUploadSuccess(
                  preserveLocalVideoPath: next.localVideoPath,
                ),
          );

          final uploadedVideoId = (next.videoId ?? '').trim();
          if (uploadedVideoId.isNotEmpty) {
            _pendingUploadVideoId = uploadedVideoId;
            _preservedUploadLocalPath = next.localVideoPath;
            feedNotifier.refresh();
            _uploadHandoffTimer?.cancel();
            _uploadHandoffTimer = Timer(const Duration(seconds: 45), () {
              if (!mounted || _pendingUploadVideoId == null) return;
              _completeUploadHandoff(ref);
            });
          } else {
            _completeUploadHandoff(ref);
          }
        } else if (next.error != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(next.error!), backgroundColor: Colors.red),
          );
          _uploadHandoffTimer?.cancel();
          _uploadHandoffTimer = null;
          _pendingUploadVideoId = null;
          _preservedUploadLocalPath = null;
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
              videos: effectiveVideosAsync,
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
              onReport: (context, video, reason) => ref
                  .read(videoInteractionCallbacksProvider)
                  .onReportVideo(context, video.id, reason: reason),
              onReportComment: (context, commentId, reason) => ref
                  .read(videoInteractionCallbacksProvider)
                  .onReportComment(context, commentId, reason: reason),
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
                if (result.isSuccess && result.data != null && context.mounted) {
                  context.push(
                    AppRoutes.newJobPost,
                    extra: {'extra': result.data!.video, 'isTask': video.isJob},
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
              uploadHlsUrl: hasUploadCandidate ? null : uploadState.hlsUrl,
              uploadLocalPath: hasUploadCandidate
                  ? null
                  : uploadState.localVideoPath,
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

  void _preloadFeedWindow(List<FeedVideo> videos) {
    final urls = <String>[];
    for (final video in videos.take(6)) {
      final hls = (video.hlsUrl ?? '').trim();
      if (hls.isEmpty || !_feedPreloadSeen.add(hls)) continue;
      urls.add(hls);
    }
    if (urls.isEmpty) return;
    unawaited(
      ref
          .read(videoHlsPreloadServiceProvider)
          .preloadResolvedUrls(urls, max: 4),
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
