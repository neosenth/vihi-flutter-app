import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:media_kit_video/media_kit_video.dart';

import '../../../../core/constants/app_colors.dart';
import '../../domain/feed_video.dart';
import '../controllers/feed_player_pool.dart';

/// Single full-screen feed video page: video layer, tap-to-pause, and brief center play/pause indicator.
class FeedVideoPage extends StatefulWidget {
  const FeedVideoPage({
    super.key,
    required this.video,
    required this.pool,
    required this.pageIndex,
    required this.uploadHlsUrl,
    required this.uploadLocalPath,
    required this.child,
  });

  final FeedVideo video;
  final FeedPlayerPool pool;
  final int pageIndex;
  final String? uploadHlsUrl;
  final String? uploadLocalPath;
  final Widget child;

  @override
  State<FeedVideoPage> createState() => _FeedVideoPageState();
}

class _FeedVideoPageState extends State<FeedVideoPage> {
  bool _showTapIndicator = false;
  bool _isPlaying = true;
  Timer? _indicatorTimer;

  @override
  void initState() {
    super.initState();
    widget.pool.addListener(_onPoolChanged);
  }

  @override
  void didUpdateWidget(FeedVideoPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.pool != widget.pool) {
      oldWidget.pool.removeListener(_onPoolChanged);
      widget.pool.addListener(_onPoolChanged);
    }
  }

  void _onPoolChanged() {
    if (!mounted) return;
    setState(() {});
  }

  @override
  void dispose() {
    _indicatorTimer?.cancel();
    widget.pool.removeListener(_onPoolChanged);
    super.dispose();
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
    final isCurrent = widget.pool.currentIndex == widget.pageIndex;
    final media = widget.video.hasPlayableUrl
        ? widget.video.hlsUrl
        : (widget.uploadHlsUrl ?? widget.uploadLocalPath);

    return GestureDetector(
      onTap: _onTap,
      behavior: HitTestBehavior.opaque,
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (media != null && controller != null && isCurrent)
            Video(
              controller: controller,
              fit: BoxFit.cover,
              fill: Colors.black,
            )
          else
            widget.child,
          if (_showTapIndicator)
            Center(
              child: AnimatedOpacity(
                opacity: _showTapIndicator ? 1.0 : 0.0,
                duration: const Duration(milliseconds: 150),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.black45,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white54, width: 2),
                  ),
                  child: Icon(
                    _isPlaying ? Iconsax.pause : Iconsax.play,
                    color: Colors.white,
                    size: 48,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
