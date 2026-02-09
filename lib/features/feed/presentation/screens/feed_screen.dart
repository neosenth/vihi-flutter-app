import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:media_kit/media_kit.dart';
import 'package:media_kit_video/media_kit_video.dart';

import '../../../../app.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/services/permission_service.dart';
import '../../../../shared/widgets/permission/permission_flow.dart';
import '../../../../shared/providers/auth_state_provider.dart';
import '../../../create_post/presentation/providers/video_post_provider.dart';
import '../../domain/feed_video.dart';
import '../controllers/feed_player_pool.dart';
import '../providers/feed_providers.dart';
import '../widgets/feed_top_toggle.dart';
import '../widgets/inbox_icon_badge.dart';
import '../widgets/feed_actions_column.dart';
import '../widgets/feed_video_page.dart';
import '../widgets/video_scrubber.dart';

class FeedScreen extends ConsumerStatefulWidget {
  const FeedScreen({super.key});

  @override
  ConsumerState<FeedScreen> createState() => _FeedScreenState();
}

class _FeedScreenState extends ConsumerState<FeedScreen>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  Timer? _notificationPromptTimer;
  bool _notificationPromptScheduled = false;

  late final Player _player;
  late final VideoController _videoController;
  final PageController _pageController = PageController();
  late final FeedPlayerPool _pool;
  int _currentPageIndex = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _player = Player();
    _videoController = VideoController(
      _player,
      configuration: const VideoControllerConfiguration(
        enableHardwareAcceleration: false,
      ),
    );
    _pool = FeedPlayerPool();
    _scheduleNotificationPermissionPrompt();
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
    WidgetsBinding.instance.removeObserver(this);
    _notificationPromptTimer?.cancel();
    _pageController.dispose();
    _pool.dispose();
    _player.dispose();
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

    ref.listen(videoPostProvider, (previous, next) {
      // Only auto-play when we have a streaming URL (hlsUrl). Do not play
      // localVideoPath while upload is in progress (avoids video playing in background on feed).
      final nextPlayableUrl = next.hlsUrl;
      final previousPlayableUrl = previous?.hlsUrl;
      if (nextPlayableUrl != null &&
          nextPlayableUrl.isNotEmpty &&
          nextPlayableUrl != previousPlayableUrl) {
        _player.open(Media(nextPlayableUrl));
        _player.play();
      }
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
            videosAsync.when(
              data: (videos) => _buildPageView(context, videos, uploadState),
              loading: () => _buildPlaceholderPage(context),
              error: (_, __) => _buildPlaceholderPage(context),
            ),
            SafeArea(
              child: Column(
                children: [
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Spacer(),
                      const FeedTopToggle(),
                      const Spacer(),
                      const InboxIconBadge(),
                      const SizedBox(width: 8),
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

  Widget _buildPageView(
    BuildContext context,
    List<FeedVideo> videos,
    VideoPostState uploadState,
  ) {
    final itemCount = videos.isEmpty ? 1 : videos.length;
    if (videos.isNotEmpty) {
      _pool.assign(videos, _currentPageIndex);
    }
    return PageView.builder(
      controller: _pageController,
      scrollDirection: Axis.vertical,
      itemCount: itemCount,
      onPageChanged: (index) {
        setState(() => _currentPageIndex = index);
        if (videos.isNotEmpty) {
          _pool.setCurrentIndex(index);
        }
      },
      itemBuilder: (context, index) {
        if (videos.isEmpty) {
          return _buildPlaceholderPage(context);
        }
        final video = videos[index];
        return _buildVideoPage(
          context,
          video,
          index,
          videos,
          uploadState,
          currentPageIndex: _currentPageIndex,
        );
      },
    );
  }

  Widget _buildVideoPage(
    BuildContext context,
    FeedVideo video,
    int pageIndex,
    List<FeedVideo> videos,
    VideoPostState uploadState, {
    required int currentPageIndex,
  }) {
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
          uploadHlsUrl: uploadState.hlsUrl,
          uploadLocalPath: uploadState.localVideoPath,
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
              Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: AppColors.backgroundSecondary,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 2),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    video.username.isEmpty ? '@username' : '@${video.username}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                video.caption.isEmpty
                    ? 'This is an ultra smooth UI in action! #uidesign #smooth #modern'
                    : video.caption,
                style: const TextStyle(color: Colors.white, fontSize: 14),
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
        if (pageIndex == currentPageIndex &&
            (video.hasPlayableUrl ||
                uploadState.hlsUrl != null ||
                uploadState.localVideoPath != null))
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: VideoScrubber(pool: _pool, video: video),
          ),
      ],
    );
  }

  Widget _buildPlaceholderPage(BuildContext context) {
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
              context.l10n.videoFeedComingSoon,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              context.l10n.connectBackendToLoadVideos,
              style: const TextStyle(color: Colors.white70, fontSize: 14),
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
