import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:video_player/video_player.dart';

import '../../../../core/services/app_shutdown_coordinator.dart';
import '../../../feed/domain/feed_content.dart';
import '../../core/video_source_resolver.dart';
import '../controllers/video_player_pool.dart';

bool shouldShowVideoSurface(VideoPlayerValue value) => value.isInitialized;

Size effectiveVideoRenderSize(VideoPlayerValue value) {
  final size = value.size;
  if (size.width > 0 && size.height > 0) {
    return size;
  }
  final aspectRatio = value.aspectRatio;
  if (aspectRatio.isFinite && aspectRatio > 0) {
    return Size(aspectRatio, 1);
  }
  return const Size(1, 1);
}

bool shouldShowBufferingSpinner(VideoPlayerValue value) {
  if (!value.isInitialized || !value.isBuffering) {
    return false;
  }
  return value.position > Duration.zero;
}

/// Single full-screen video page: video layer, tap-to-pause, and brief center
/// play/pause indicator.
class VideoPlayerPage extends StatefulWidget {
  const VideoPlayerPage({
    super.key,
    required this.video,
    required this.pool,
    required this.poolOwnerId,
    required this.pageIndex,
    required this.uploadHlsUrl,
    required this.uploadLocalPath,
    required this.child,
    this.onDoubleTap,
    this.onPlayPauseToggled,
  });

  final FeedContent video;
  final VideoPlayerPool pool;
  final String poolOwnerId;
  final int pageIndex;
  final String? uploadHlsUrl;
  final String? uploadLocalPath;
  final Widget child;
  final VoidCallback? onDoubleTap;
  final ValueChanged<bool>? onPlayPauseToggled;

  @override
  State<VideoPlayerPage> createState() => _VideoPlayerPageState();
}

class _VideoPlayerPageState extends State<VideoPlayerPage> {
  bool _showHeartOverlay = false;
  Timer? _heartTimer;

  @override
  void dispose() {
    _heartTimer?.cancel();
    super.dispose();
  }

  void _onDoubleTap() {
    if (widget.onDoubleTap == null) return;
    HapticFeedback.lightImpact();
    widget.onDoubleTap!();
    setState(() => _showHeartOverlay = true);
    _heartTimer?.cancel();
    _heartTimer = Timer(const Duration(milliseconds: 800), () {
      if (mounted) {
        setState(() => _showHeartOverlay = false);
      }
    });
  }

  void _onTap() {
    if (AppShutdownCoordinator.instance.isShuttingDown) {
      return;
    }
    final controller = widget.pool.getControllerForPageIndex(
      widget.pageIndex,
      expectedVideo: widget.video,
      ownerId: widget.poolOwnerId,
    );
    final isCurrent = widget.pool.currentIndex == widget.pageIndex;
    if (!isCurrent || controller == null || !controller.value.isInitialized) {
      return;
    }

    final wasPlaying = controller.value.isPlaying;
    HapticFeedback.lightImpact();
    widget.pool.togglePlayPauseCurrent(ownerId: widget.poolOwnerId);
    widget.onPlayPauseToggled?.call(wasPlaying);
    // The play indicator now tracks the controller's real play/pause state
    // (see the ValueListenableBuilder below), so no transient timer is needed.
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _onTap,
      onDoubleTap: widget.onDoubleTap != null ? _onDoubleTap : null,
      behavior: HitTestBehavior.opaque,
      child: AnimatedBuilder(
        animation: Listenable.merge(<Listenable>[
          widget.pool,
          AppShutdownCoordinator.instance,
        ]),
        builder: (context, _) {
          final isShuttingDown = AppShutdownCoordinator.instance.isShuttingDown;
          final controller = isShuttingDown
              ? null
              : widget.pool.getControllerForPageIndex(
                  widget.pageIndex,
                  expectedVideo: widget.video,
                  ownerId: widget.poolOwnerId,
                );
          final media = widget.video.hasPlayableUrl
              ? resolveVideoPlaybackSource(widget.video)
              : (widget.uploadHlsUrl ?? widget.uploadLocalPath);

          return Stack(
            fit: StackFit.expand,
            children: [
              if (media != null && controller != null)
                ValueListenableBuilder<VideoPlayerValue>(
                  valueListenable: controller,
                  builder: (context, value, _) {
                    final canRender = shouldShowVideoSurface(value);
                    // The play indicator persists whenever the current,
                    // initialized video is paused (from tap, scroll, or
                    // lifecycle) and hides while it is playing.
                    final isCurrent =
                        widget.pool.currentIndex == widget.pageIndex;
                    final showPlayIcon =
                        isCurrent && value.isInitialized && !value.isPlaying;
                    return Stack(
                      fit: StackFit.expand,
                      children: [
                        if (canRender)
                          _VideoCover(controller: controller, value: value)
                        else
                          widget.child,
                        if (kDebugMode && shouldShowBufferingSpinner(value))
                          Center(
                            child: Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: Colors.black54,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const SizedBox(
                                width: 40,
                                height: 40,
                                child: CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: 2,
                                ),
                              ),
                            ),
                          ),
                        Center(
                          child: IgnorePointer(
                            child: _PlayPauseIndicator(visible: showPlayIcon),
                          ),
                        ),
                      ],
                    );
                  },
                )
              else
                widget.child,
              if (_showHeartOverlay) Center(child: _HeartOverlay()),
            ],
          );
        },
      ),
    );
  }
}

class _VideoCover extends StatelessWidget {
  const _VideoCover({required this.controller, required this.value});

  final VideoPlayerController controller;
  final VideoPlayerValue value;

  @override
  Widget build(BuildContext context) {
    final renderSize = effectiveVideoRenderSize(value);
    return ColoredBox(
      color: Colors.black,
      child: ClipRect(
        child: FittedBox(
          fit: BoxFit.cover,
          clipBehavior: Clip.hardEdge,
          child: SizedBox(
            width: renderSize.width,
            height: renderSize.height,
            child: VideoPlayer(controller),
          ),
        ),
      ),
    );
  }
}

/// Center play glyph that persists while the current video is paused, with a
/// subtle scale + fade on entry and exit. Driven by [visible].
class _PlayPauseIndicator extends StatefulWidget {
  const _PlayPauseIndicator({required this.visible});

  final bool visible;

  @override
  State<_PlayPauseIndicator> createState() => _PlayPauseIndicatorState();
}

class _PlayPauseIndicatorState extends State<_PlayPauseIndicator>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _opacity;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 180),
      vsync: this,
      value: widget.visible ? 1.0 : 0.0,
    );
    _opacity = CurvedAnimation(parent: _controller, curve: Curves.easeOut);
    _scale = Tween<double>(begin: 0.7, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutBack),
    );
  }

  @override
  void didUpdateWidget(_PlayPauseIndicator oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.visible != oldWidget.visible) {
      if (widget.visible) {
        _controller.forward();
      } else {
        _controller.reverse();
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // While paused show the play glyph; the moment playback resumes (visible
    // turns false) swap to pause so the exit animation reads as "now playing".
    final icon = widget.visible
        ? Icons.play_arrow_rounded
        : Icons.pause_rounded;
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        if (_controller.isDismissed) {
          return const SizedBox.shrink();
        }
        return Opacity(
          opacity: _opacity.value,
          child: Transform.scale(scale: _scale.value, child: child),
        );
      },
      child: Container(
        decoration: const BoxDecoration(
          color: Colors.black26,
          shape: BoxShape.circle,
        ),
        padding: const EdgeInsets.all(8),
        child: Icon(icon, color: Colors.white, size: 52),
      ),
    );
  }
}

class _HeartOverlay extends StatefulWidget {
  @override
  State<_HeartOverlay> createState() => _HeartOverlayState();
}

class _HeartOverlayState extends State<_HeartOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _opacity;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );
    _opacity = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0, 0.3, curve: Curves.easeOut),
      ),
    );
    _scale = Tween<double>(
      begin: 0.3,
      end: 1.2,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Opacity(
          opacity:
              _opacity.value *
              (1 - (_controller.value - 0.5).clamp(0.0, 1.0) * 2),
          child: Transform.scale(
            scale: _scale.value,
            child: const Icon(
              Iconsax.heart_copy,
              color: Colors.white,
              size: 80,
            ),
          ),
        );
      },
    );
  }
}
