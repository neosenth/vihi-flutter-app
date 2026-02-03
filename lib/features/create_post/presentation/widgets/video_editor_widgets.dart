import 'package:flutter/material.dart';
import 'package:pro_image_editor/pro_image_editor.dart';
import 'package:video_player/video_player.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';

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
                        controller!.pause();
                      } else {
                        controller!.play();
                      }
                    },
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: const BoxDecoration(
                        color: AppColors.primary,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        isPlaying
                            ? Icons.pause_rounded
                            : Icons.play_arrow_rounded,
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
                        color: editor.canUndo
                            ? AppColors.primary
                            : Colors.grey.shade800,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.undo_rounded,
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
                        color: editor.canRedo
                            ? AppColors.primary
                            : Colors.grey.shade800,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.redo_rounded,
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
            icon: Icons.text_fields_rounded,
            label: 'Text',
            onTap: () => editor.openTextEditor(),
          ),
          const SizedBox(width: AppSpacing.sm),
          _ToolPillButton(
            icon: Icons.cut_rounded,
            label: 'Edit',
            onTap: () => editor.openCropRotateEditor(),
          ),
          const SizedBox(width: AppSpacing.sm),
          _ToolPillButton(
            icon: Icons.music_note_rounded,
            label: 'Audio',
            onTap: onPickAudio,
          ),
          const SizedBox(width: AppSpacing.sm),
          _ToolPillButton(
            icon: Icons.auto_fix_high_rounded,
            label: 'Filter',
            onTap: () => editor.openFilterEditor(),
          ),
          const SizedBox(width: AppSpacing.sm),
          _ToolPillButton(
            icon: Icons.add_rounded,
            label: 'Add Clips',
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
              color: const Color(0xFFFFE0CA),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Icon(icon, color: Colors.black87, size: 24),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}
