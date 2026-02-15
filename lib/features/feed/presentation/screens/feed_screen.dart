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
import '../../domain/feed_video.dart';
import '../providers/feed_providers.dart';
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

    // When upload has an HLS URL, prepend it to the feed so the global pool plays it (no separate Player).
    final uploadUrl = uploadState.hlsUrl != null && uploadState.hlsUrl!.isNotEmpty
        ? resolveHlsPlaybackUrl(uploadState.hlsUrl!)
        : null;
    final hasUploadVideo = uploadUrl != null;
    final effectiveVideosAsync = (videosAsync.hasValue && hasUploadVideo)
        ? AsyncValue.data([
            FeedVideo(
              id: 'upload',
              hlsUrl: uploadUrl,
              isResolved: true,
              username: authState?.username ?? 'You',
            ),
            ...videosAsync.value!,
          ])
        : videosAsync;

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
      // Upload playback is handled by the global pool via effectiveVideos below.
      if (previous?.isUploading == true && next.isUploading == false) {
        if (next.isSuccess) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(context.l10n.postUploadedSuccess),
              backgroundColor: Colors.green,
            ),
          );
          ref.read(videoPostProvider.notifier).reset();
        } else if (next.error != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(next.error!), backgroundColor: Colors.red),
          );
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
              onRetry: () => feedNotifier.refresh(),
              reusePool: ref.watch(globalVideoPlayerPoolProvider),
              resumeOnAppLifecycleResumed: false,
              isPoolOwnerVisible: isFeedTabVisible,
              uploadHlsUrl: hasUploadVideo ? null : uploadState.hlsUrl,
              uploadLocalPath: hasUploadVideo ? null : uploadState.localVideoPath,
            ),
            SafeArea(
              child: Column(
                children: [
                  const SizedBox(height: 16),
                  Stack(
                    alignment: Alignment.center,
                    children: [
                      const Center(child: FeedTopToggle()),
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
