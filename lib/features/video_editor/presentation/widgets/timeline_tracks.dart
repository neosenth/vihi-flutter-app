import 'dart:io';

import 'package:flutter/material.dart';

import '../../../../app.dart';
import '../../domain/audio_track.dart';
import '../../domain/overlay_layer.dart';
import 'timeline_geometry.dart';

class TimelineTimeRuler extends StatelessWidget {
  const TimelineTimeRuler({
    super.key,
    required this.totalStripWidth,
    required this.totalMs,
  });

  final double totalStripWidth;
  final int totalMs;

  @override
  Widget build(BuildContext context) {
    if (totalMs <= 0 || totalStripWidth <= 0) {
      return const SizedBox(height: 16);
    }
    double intervalSec = 1;
    for (final candidate in [1, 2, 5, 10, 15, 30, 60]) {
      final pixelSpan = candidate * timelinePixelsPerSecond;
      if (pixelSpan >= 40) {
        intervalSec = candidate.toDouble();
        break;
      }
    }
    final count = (totalMs / 1000 / intervalSec).floor();
    return SizedBox(
      height: 16,
      width: totalStripWidth,
      child: Stack(
        children: List.generate(count + 1, (i) {
          final sec = i * intervalSec;
          final px = sec * timelinePixelsPerSecond;
          if (px > totalStripWidth) return const SizedBox.shrink();
          final label = sec < 60
              ? '${sec.toInt()}s'
              : '${(sec ~/ 60)}:${(sec.toInt() % 60).toString().padLeft(2, '0')}';
          return Positioned(
            left: px,
            top: 0,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(width: 1, height: 4, color: Colors.white38),
                const SizedBox(height: 1),
                Text(
                  label,
                  style: const TextStyle(color: Colors.white54, fontSize: 9),
                ),
              ],
            ),
          );
        }),
      ),
    );
  }
}

class TimelineMuteIcon extends StatelessWidget {
  const TimelineMuteIcon({
    super.key,
    required this.muted,
    required this.onTap,
    this.size = 22,
  });

  final bool muted;
  final VoidCallback onTap;
  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: timelineMuteIconWidth,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Icon(
          muted ? Icons.volume_off_rounded : Icons.volume_up_rounded,
          size: size,
          color: muted ? Colors.white38 : Colors.white70,
        ),
      ),
    );
  }
}

class TimelineAddTrackButton extends StatelessWidget {
  const TimelineAddTrackButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.fullWidth = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool fullWidth;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        height: timelineTrackHeight,
        alignment: Alignment.centerLeft,
        padding: EdgeInsets.symmetric(horizontal: fullWidth ? 16 : 10),
        child: Row(
          children: [
            Icon(icon, color: Colors.white60, size: fullWidth ? 24 : 22),
            SizedBox(width: fullWidth ? 12 : 8),
            Flexible(
              child: Text(
                label,
                style: TextStyle(
                  color: Colors.white60,
                  fontSize: fullWidth ? 14 : 13,
                  fontWeight: FontWeight.w500,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class TimelineAudioTrackBar extends StatelessWidget {
  const TimelineAudioTrackBar({
    super.key,
    required this.track,
    required this.totalStripWidth,
    required this.totalMs,
    this.onMuteToggle,
  });

  final AudioTrack track;
  final double totalStripWidth;
  final int totalMs;
  final void Function(String trackId, bool muted)? onMuteToggle;

  @override
  Widget build(BuildContext context) {
    final startFrac = totalMs > 0
        ? track.startTime.inMilliseconds / totalMs
        : 0.0;
    final endFrac = totalMs > 0 ? track.endTime.inMilliseconds / totalMs : 1.0;
    final leftPx = (startFrac * totalStripWidth).clamp(0.0, totalStripWidth);
    final rightPx = (endFrac * totalStripWidth).clamp(0.0, totalStripWidth);
    final width = (rightPx - leftPx).clamp(4.0, totalStripWidth);
    final barColor = track.type == AudioTrackType.voiceover
        ? const Color(0xFF2196F3)
        : const Color(0xFFE91E63);

    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: SizedBox(
        height: timelineSecondaryTrackHeight,
        child: Stack(
          children: [
            _TrackBackground(),
            Positioned(
              left: leftPx,
              child: Container(
                width: width,
                height: timelineSecondaryTrackHeight,
                decoration: BoxDecoration(
                  color: track.muted
                      ? barColor.withValues(alpha: 0.3)
                      : barColor.withValues(alpha: 0.7),
                  borderRadius: BorderRadius.circular(4),
                ),
                alignment: Alignment.centerLeft,
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: Text(
                  track.label.isNotEmpty ? track.label : track.type.name,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                  ),
                  overflow: TextOverflow.ellipsis,
                  maxLines: 1,
                ),
              ),
            ),
            Positioned(
              right: 0,
              top: 0,
              bottom: 0,
              child: TimelineMuteIcon(
                muted: track.muted,
                size: 16,
                onTap: () => onMuteToggle?.call(track.id, !track.muted),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class TimelineOverlayTrackBar extends StatelessWidget {
  const TimelineOverlayTrackBar({
    super.key,
    required this.layer,
    required this.totalDuration,
    required this.totalStripWidth,
    this.onTap,
  });

  final OverlayLayer layer;
  final Duration totalDuration;
  final double totalStripWidth;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final totalMs = totalDuration.inMilliseconds;
    final start = layer.startTime ?? Duration.zero;
    final end = layer.endTime ?? totalDuration;
    final startFrac = totalMs > 0 ? start.inMilliseconds / totalMs : 0.0;
    final endFrac = totalMs > 0 ? end.inMilliseconds / totalMs : 1.0;
    final leftPx = (startFrac * totalStripWidth).clamp(0.0, totalStripWidth);
    final rightPx = (endFrac * totalStripWidth).clamp(0.0, totalStripWidth);
    final width = (rightPx - leftPx).clamp(4.0, totalStripWidth);
    final barColor = Color(layer.timelineColor);

    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: SizedBox(
        height: timelineSecondaryTrackHeight,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: Stack(
            children: [
              _TrackBackground(),
              Positioned(
                left: leftPx,
                child: Container(
                  width: width,
                  height: timelineSecondaryTrackHeight,
                  decoration: BoxDecoration(
                    color: barColor.withValues(alpha: 0.7),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  alignment: Alignment.centerLeft,
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Text(
                    layer.timelineLabel,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                    ),
                    overflow: TextOverflow.ellipsis,
                    maxLines: 1,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class TimelineThumbStrip extends StatelessWidget {
  const TimelineThumbStrip({
    super.key,
    required this.thumbPaths,
    required this.thumbLoading,
    required this.thumbWidth,
    required this.cacheWidth,
    required this.cacheHeight,
    required this.totalStripWidth,
    required this.thumbCount,
  });

  final List<String?> thumbPaths;
  final bool thumbLoading;
  final double thumbWidth;
  final int cacheWidth;
  final int cacheHeight;
  final double totalStripWidth;
  final int thumbCount;

  @override
  Widget build(BuildContext context) {
    if (totalStripWidth <= 0) {
      return const SizedBox.shrink();
    }
    return ClipRRect(
      borderRadius: BorderRadius.circular(6),
      child: SizedBox(
        width: totalStripWidth,
        height: timelineTrackHeight,
        child: Row(
          children: List.generate(thumbCount, (i) {
            final p = i < thumbPaths.length ? thumbPaths[i] : null;
            return SizedBox(
              key: ValueKey('timeline_thumb_slot_$i'),
              width: thumbWidth,
              height: timelineTrackHeight,
              child: _TimelineThumbCell(
                path: p,
                thumbLoading: thumbLoading,
                width: thumbWidth,
                cacheWidth: cacheWidth,
                cacheHeight: cacheHeight,
              ),
            );
          }),
        ),
      ),
    );
  }
}

class TimelineSourceThumbnailSlot {
  const TimelineSourceThumbnailSlot({
    required this.left,
    required this.width,
    required this.path,
  });

  final double left;
  final double width;
  final String? path;
}

class TimelineSourceThumbPreviewStrip extends StatelessWidget {
  const TimelineSourceThumbPreviewStrip({
    super.key,
    required this.left,
    required this.right,
    required this.slots,
    required this.thumbLoading,
    required this.cacheWidth,
    required this.cacheHeight,
  });

  final double left;
  final double right;
  final List<TimelineSourceThumbnailSlot> slots;
  final bool thumbLoading;
  final int cacheWidth;
  final int cacheHeight;

  @override
  Widget build(BuildContext context) {
    final width = right - left;
    if (width <= 0 || slots.isEmpty) return const SizedBox.shrink();

    return IgnorePointer(
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            left: left,
            top: 0,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: Container(
                width: width,
                height: timelineTrackHeight,
                color: const Color(0xFF111111),
              ),
            ),
          ),
          for (var i = 0; i < slots.length; i++)
            Positioned(
              left: slots[i].left,
              top: 0,
              child: ClipRect(
                child: SizedBox(
                  key: ValueKey('timeline_source_thumb_preview_slot_$i'),
                  width: slots[i].width,
                  height: timelineTrackHeight,
                  child: _TimelineThumbCell(
                    path: slots[i].path,
                    thumbLoading: thumbLoading,
                    width: slots[i].width,
                    cacheWidth: cacheWidth,
                    cacheHeight: cacheHeight,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _TimelineThumbCell extends StatelessWidget {
  const _TimelineThumbCell({
    required this.path,
    required this.thumbLoading,
    required this.width,
    required this.cacheWidth,
    required this.cacheHeight,
  });

  final String? path;
  final bool thumbLoading;
  final double width;
  final int cacheWidth;
  final int cacheHeight;

  @override
  Widget build(BuildContext context) {
    final usablePath = path != null && File(path!).existsSync() ? path : null;
    if (usablePath != null) {
      return Image.file(
        File(usablePath),
        fit: BoxFit.cover,
        width: width,
        height: timelineTrackHeight,
        cacheWidth: cacheWidth,
        cacheHeight: cacheHeight,
        filterQuality: FilterQuality.medium,
        gaplessPlayback: true,
      );
    }

    return Container(
      color: const Color(0xFF1A1A1A),
      child: thumbLoading
          ? Center(
              child: Container(
                width: width,
                height: timelineTrackHeight,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Colors.grey.shade900,
                      Colors.grey.shade800,
                      Colors.grey.shade900,
                    ],
                  ),
                ),
              ),
            )
          : null,
    );
  }
}

class TimelineNoVideoTrack extends StatelessWidget {
  const TimelineNoVideoTrack({super.key, required this.totalStripWidth});

  final double totalStripWidth;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: totalStripWidth,
      height: timelineTrackHeight,
      decoration: BoxDecoration(
        color: Colors.black26,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Center(
        child: Text(
          context.l10n.noVideo,
          style: const TextStyle(color: Colors.white54, fontSize: 12),
        ),
      ),
    );
  }
}

class _TrackBackground extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      height: timelineSecondaryTrackHeight,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(4),
      ),
    );
  }
}
