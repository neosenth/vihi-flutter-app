import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:media_kit_video/media_kit_video.dart';

import '../../../feed/domain/feed_video.dart';
import '../../core/video_source_resolver.dart';
import '../controllers/video_player_pool.dart';

/// Single full-screen video page: video layer, tap-to-pause, and brief center play/pause indicator.
/// Optional [onDoubleTap] for like (e.g. from FullScreenVideoPlayer); optional heart animation overlay.
class VideoPlayerPage extends StatefulWidget {
  const VideoPlayerPage({
    super.key,
    required this.video,
    required this.pool,
    required this.pageIndex,
    this.videoResumeKey = 0,
    required this.uploadHlsUrl,
    required this.uploadLocalPath,
    required this.child,
    this.onDoubleTap,
  });

  final FeedVideo video;
  final VideoPlayerPool pool;
  final int pageIndex;
  /// Changes on app resume to force Video recreation (workaround media_kit_video #1124).
  final int videoResumeKey;
  final String? uploadHlsUrl;
  final String? uploadLocalPath;
  final Widget child;
  final VoidCallback? onDoubleTap;

  @override
  State<VideoPlayerPage> createState() => _VideoPlayerPageState();
}

class _VideoPlayerPageState extends State<VideoPlayerPage> {
  bool _showTapIndicator = false;
  bool _isPlaying = true;
  bool _showHeartOverlay = false;
  bool _isBuffering = false;
  Timer? _indicatorTimer;
  Timer? _heartTimer;
  StreamSubscription<bool>? _bufferingSub;
  VideoController? _lastController;

  @override
  void initState() {
    super.initState();
    widget.pool.addListener(_onPoolChanged);
    _subscribeBuffering();
  }

  @override
  void didUpdateWidget(VideoPlayerPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.pool != widget.pool) {
      oldWidget.pool.removeListener(_onPoolChanged);
      widget.pool.addListener(_onPoolChanged);
    }
    if (oldWidget.pool != widget.pool ||
        oldWidget.pageIndex != widget.pageIndex) {
      _subscribeBuffering();
    }
  }

  void _subscribeBuffering() {
    _bufferingSub?.cancel();
    final player = widget.pool.getPlayerForPageIndex(widget.pageIndex);
    if (player != null) {
      _bufferingSub = player.stream.buffering.listen((buffering) {
        if (mounted) setState(() => _isBuffering = buffering);
      });
      _isBuffering = player.state.buffering;
    } else {
      _isBuffering = false;
    }
  }

  void _onPoolChanged() {
    if (!mounted) return;
    final controller = widget.pool.getControllerForPageIndex(widget.pageIndex);
    final controllerChanged = controller != _lastController;
    _lastController = controller;
    _subscribeBuffering();
    // Only setState when controller for this page changed (reduces Video rebuilds and ValueNotifier crash in media_kit_video).
    if (controllerChanged) {
      setState(() {});
    }
  }

  @override
  void dispose() {
    _indicatorTimer?.cancel();
    _heartTimer?.cancel();
    _bufferingSub?.cancel();
    widget.pool.removeListener(_onPoolChanged);
    super.dispose();
  }

  void _onDoubleTap() {
    if (widget.onDoubleTap == null) return;
    HapticFeedback.lightImpact();
    widget.onDoubleTap!();
    setState(() => _showHeartOverlay = true);
    _heartTimer?.cancel();
    _heartTimer = Timer(const Duration(milliseconds: 800), () {
      if (mounted) setState(() => _showHeartOverlay = false);
    });
  }

  void _onTap() {
    final controller = widget.pool.getControllerForPageIndex(widget.pageIndex);
    final isCurrent = widget.pool.currentIndex == widget.pageIndex;
    if (!isCurrent || controller == null) return;

    HapticFeedback.lightImpact();
    widget.pool.togglePlayPauseCurrent();

    _indicatorTimer?.cancel();
    setState(() {
      _showTapIndicator = true;
      _isPlaying = !_isPlaying;
    });
    _indicatorTimer = Timer(const Duration(milliseconds: 400), () {
      if (mounted) {
        setState(() => _showTapIndicator = false);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final controller = widget.pool.getControllerForPageIndex(widget.pageIndex);
    final media = widget.video.hasPlayableUrl
        ? resolveVideoPlaybackSource(widget.video)
        : (widget.uploadHlsUrl ?? widget.uploadLocalPath);

    return GestureDetector(
      onTap: _onTap,
      onDoubleTap: widget.onDoubleTap != null ? _onDoubleTap : null,
      behavior: HitTestBehavior.opaque,
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (media != null && controller != null)
            Video(
              key: ValueKey(
                '${widget.pageIndex}_${widget.video.id}_${controller.hashCode}_${widget.videoResumeKey}',
              ),
              controller: controller,
              fit: BoxFit.cover,
              fill: Colors.black,
              controls: (state) => const SizedBox.shrink(),
            )
          else
            widget.child,
          if (_isBuffering && kDebugMode)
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
          if (_showTapIndicator)
            Center(
              child: AnimatedOpacity(
                opacity: _showTapIndicator ? 1.0 : 0.0,
                duration: const Duration(milliseconds: 150),
                child: Icon(
                  _isPlaying ? Iconsax.pause : Iconsax.play,
                  color: Colors.white,
                  size: 56,
                ),
              ),
            ),
          if (_showHeartOverlay) Center(child: _HeartOverlay()),
        ],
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
