import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../domain/video_editor_composition.dart';
import '../../../../app.dart';
import 'editor_long_press_tooltip.dart';

/// Reusable playback bar: play/pause, current time / duration, undo/redo.
class VideoEditorPlaybackBar extends StatelessWidget {
  final bool isInitialized;
  final bool isPlaying;
  final ValueListenable<Duration> currentPositionNotifier;
  final VideoEditorComposition composition;
  final VoidCallback? onTogglePlayPause;
  final bool canUndo;
  final bool canRedo;
  final VoidCallback? onUndo;
  final VoidCallback? onRedo;

  const VideoEditorPlaybackBar({
    super.key,
    required this.isInitialized,
    required this.isPlaying,
    required this.currentPositionNotifier,
    required this.composition,
    this.onTogglePlayPause,
    this.canUndo = false,
    this.canRedo = false,
    this.onUndo,
    this.onRedo,
  });

  static String formatDuration(Duration d) {
    final m = d.inMinutes;
    final s = d.inSeconds % 60;
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final duration = composition.totalDuration;
    return Container(
      color: Colors.black,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      child: Row(
        children: [
          EditorLongPressTooltip(
            message: isPlaying
                ? context.l10n.editorTooltipPause
                : context.l10n.editorTooltipPlay,
            child: IconButton(
              icon: Icon(
                isInitialized && isPlaying ? Icons.pause : Icons.play_arrow,
                color: Colors.white,
              ),
              onPressed: isInitialized ? onTogglePlayPause : null,
            ),
          ),
          ValueListenableBuilder<Duration>(
            valueListenable: currentPositionNotifier,
            builder: (context, pos, _) {
              final clampedPos = pos < Duration.zero
                  ? Duration.zero
                  : (pos > duration ? duration : pos);
              return Text(
                '${formatDuration(clampedPos)} / ${formatDuration(duration)}',
                style: TextStyle(
                  color: Theme.of(context).primaryColor,
                  fontSize: 14,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              );
            },
          ),
          const Spacer(),
          EditorLongPressTooltip(
            message: context.l10n.editorTooltipUndo,
            child: IconButton(
              icon: const Icon(Icons.undo),
              color: Colors.white70,
              disabledColor: Colors.white24,
              onPressed: canUndo ? onUndo : null,
            ),
          ),
          EditorLongPressTooltip(
            message: context.l10n.editorTooltipRedo,
            child: IconButton(
              icon: const Icon(Icons.redo),
              color: Colors.white70,
              disabledColor: Colors.white24,
              onPressed: canRedo ? onRedo : null,
            ),
          ),
        ],
      ),
    );
  }
}
