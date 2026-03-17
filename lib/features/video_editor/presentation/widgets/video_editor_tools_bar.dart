import 'package:flutter/material.dart';

import '../../domain/video_editor_config.dart';

/// Edit bar actions shown when Edit is expanded in the tools bar.
enum VideoEditorEditAction { delete, reorder, crop, split, replace }

/// Bottom tool bar: horizontal scrollable pills (Audio, Text, Voice, etc.). Dark theme.
/// When [isEditMode] is true, shows edit row: Back, Delete, Reorder, Crop, Split, Replace.
class VideoEditorToolsBar extends StatelessWidget {
  final VideoEditorConfig config;
  final void Function(VideoEditorTool tool) onToolTap;

  /// When true, show edit row instead of main tools. [onBack] required when true.
  final bool isEditMode;
  final VoidCallback? onBack;
  final void Function(VideoEditorEditAction action)? onEditAction;

  const VideoEditorToolsBar({
    super.key,
    required this.config,
    required this.onToolTap,
    this.isEditMode = false,
    this.onBack,
    this.onEditAction,
  });

  static const List<({VideoEditorTool tool, IconData icon, String label})>
  _tools = [
    (tool: VideoEditorTool.edit, icon: Icons.content_cut, label: 'Edit'),
    (tool: VideoEditorTool.addClip, icon: Icons.add_box_outlined, label: 'Add'),
    (tool: VideoEditorTool.text, icon: Icons.text_fields, label: 'Text'),
    (
      tool: VideoEditorTool.sticker,
      icon: Icons.emoji_emotions_outlined,
      label: 'Stickers',
    ),
    (tool: VideoEditorTool.voice, icon: Icons.mic, label: 'Voiceover'),
    (tool: VideoEditorTool.reorder, icon: Icons.swap_vert, label: 'Reorder'),
    (tool: VideoEditorTool.filters, icon: Icons.filter, label: 'Filters'),
    // (tool: VideoEditorTool.audio, icon: Icons.music_note, label: 'Audio'),
    /*
    (
      tool: VideoEditorTool.captions,
      icon: Icons.subtitles_outlined,
      label: 'Captions',
    ),
    */
    (tool: VideoEditorTool.drawing, icon: Icons.brush, label: 'Draw'),
    (tool: VideoEditorTool.adj, icon: Icons.tune, label: 'Adj'),
    // (tool: VideoEditorTool.links, icon: Icons.link, label: 'Links'),
  ];

  static const List<
    ({VideoEditorEditAction action, IconData icon, String label})
  >
  _editTools = [
    (
      action: VideoEditorEditAction.delete,
      icon: Icons.delete_outline,
      label: 'Delete',
    ),
    (
      action: VideoEditorEditAction.reorder,
      icon: Icons.swap_vert,
      label: 'Reorder',
    ),
    (action: VideoEditorEditAction.crop, icon: Icons.crop, label: 'Crop'),
    (
      action: VideoEditorEditAction.split,
      icon: Icons.call_split,
      label: 'Split',
    ),
    (
      action: VideoEditorEditAction.replace,
      icon: Icons.video_file_outlined,
      label: 'Replace',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    if (isEditMode) {
      return Container(
        color: Colors.black,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: _ToolPill(
                  icon: Icons.chevron_left,
                  label: 'Back',
                  onTap: onBack,
                ),
              ),
              ..._editTools.map((e) {
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: _ToolPill(
                    icon: e.icon,
                    label: e.label,
                    onTap: onEditAction != null
                        ? () => onEditAction!(e.action)
                        : null,
                  ),
                );
              }),
            ],
          ),
        ),
      );
    }
    return Container(
      color: Colors.black,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: _tools.map((e) {
            final allowed = config.isToolAllowed(e.tool);
            return Padding(
              padding: const EdgeInsets.only(right: 8),
              child: _ToolPill(
                icon: e.icon,
                label: e.label,
                onTap: allowed ? () => onToolTap(e.tool) : null,
              ),
            );
          }).toList(),
        ),
      ),
    );
  }
}

class _ToolPill extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback? onTap;

  const _ToolPill({required this.icon, required this.label, this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: const Color(0xFF222222),
              borderRadius: BorderRadius.circular(10),
            ),
            alignment: Alignment.center,
            child: Icon(
              icon,
              color: onTap != null ? Colors.white : Colors.white38,
              size: 22,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            label,
            style: TextStyle(
              color: onTap != null ? Colors.white : Colors.white38,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
