import 'package:flutter/material.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:pro_image_editor/pro_image_editor.dart';
import 'package:video_player/video_player.dart';
import '../../../../app.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/theme/vihi_colors.dart';
import '../../../../core/services/video_controller.dart';

class VideoControlBar extends StatelessWidget {
  final VideoPlayerController? controller;
  final double totalDuration;
  final ProImageEditorState editor;

  const VideoControlBar({
    super.key,
    required this.controller,
    required this.totalDuration,
    required this.editor,
  });

  @override
  Widget build(BuildContext context) {
    if (controller == null) return const SizedBox();

    return ValueListenableBuilder(
      valueListenable: controller!,
      builder: (context, value, child) {
        final colors = context.colors;
        final isPlaying = value.isPlaying;
        final positionSec = value.position.inMilliseconds / 1000.0;

        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () {
                      if (isPlaying) {
                        pauseVideoController(controller);
                      } else {
                        playVideoController(controller);
                      }
                    },
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.white12,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white12),
                      ),
                      child: Icon(
                        isPlaying ? Iconsax.pause_copy : Iconsax.play_copy,
                        color: Colors.white,
                        size: 28,
                      ),
                    ),
                  ),
                  const Spacer(),
                  Text(
                    "${positionSec.toStringAsFixed(2)}/${totalDuration.toStringAsFixed(1)}s",
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  const Spacer(),
                  GestureDetector(
                    onTap: editor.canUndo ? editor.undoAction : null,
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: editor.canUndo ? Colors.white12 : Colors.black26,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: editor.canUndo
                              ? colors.primary.withValues(alpha: 0.6)
                              : Colors.white10,
                        ),
                      ),
                      child: const Icon(
                        Iconsax.undo_copy,
                        color: Colors.white,
                        size: 24,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  GestureDetector(
                    onTap: editor.canRedo ? editor.redoAction : null,
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: editor.canRedo ? Colors.white12 : Colors.black26,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: editor.canRedo
                              ? colors.primary.withValues(alpha: 0.6)
                              : Colors.white10,
                        ),
                      ),
                      child: const Icon(
                        Iconsax.redo_copy,
                        color: Colors.white,
                        size: 24,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
          ],
        );
      },
    );
  }
}

class EditorToolsBar extends StatelessWidget {
  final ProImageEditorState editor;
  final VoidCallback onPickAudio;
  final VoidCallback onAddClip;

  const EditorToolsBar({
    super.key,
    required this.editor,
    required this.onPickAudio,
    required this.onAddClip,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          _ToolPillButton(
            icon: Iconsax.text_copy,
            label: context.l10n.textTool,
            onTap: () => editor.openTextEditor(),
          ),
          const SizedBox(width: AppSpacing.sm),
          _ToolPillButton(
            icon: Iconsax.scissor_copy,
            label: context.l10n.editTool,
            onTap: () => editor.openCropRotateEditor(),
          ),
          const SizedBox(width: AppSpacing.sm),
          _ToolPillButton(
            icon: Iconsax.musicnote_copy,
            label: context.l10n.audioTool,
            onTap: onPickAudio,
          ),
          const SizedBox(width: AppSpacing.sm),
          _ToolPillButton(
            icon: Iconsax.magicpen_copy,
            label: context.l10n.filterTool,
            onTap: () => editor.openFilterEditor(),
          ),
          const SizedBox(width: AppSpacing.sm),
          _ToolPillButton(
            icon: Iconsax.add_copy,
            label: context.l10n.addClipsTool,
            onTap: onAddClip,
          ),
        ],
      ),
    );
  }
}

class _ToolPillButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  const _ToolPillButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            width: 60,
            height: 40,
            decoration: BoxDecoration(
              color: Colors.white12,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.white12),
            ),
            child: Icon(icon, color: Colors.white, size: 22),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: Colors.white70,
            ),
          ),
        ],
      ),
    );
  }
}
