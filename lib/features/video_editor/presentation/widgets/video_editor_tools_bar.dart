import 'package:flutter/material.dart';

import '../../../../app.dart';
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

  static const List<({VideoEditorTool tool, IconData icon})> _tools = [
    (tool: VideoEditorTool.edit, icon: Icons.content_cut),
    (tool: VideoEditorTool.addClip, icon: Icons.add_box_outlined),
    (tool: VideoEditorTool.text, icon: Icons.text_fields),
    (tool: VideoEditorTool.sticker, icon: Icons.emoji_emotions_outlined),
    (tool: VideoEditorTool.voice, icon: Icons.mic),
    (tool: VideoEditorTool.reorder, icon: Icons.swap_vert),
    (tool: VideoEditorTool.filters, icon: Icons.filter),
    // (tool: VideoEditorTool.audio, icon: Icons.music_note, label: 'Audio'),
    /*
    (
      tool: VideoEditorTool.captions,
      icon: Icons.subtitles_outlined,
      label: 'Captions',
    ),
    */
    (tool: VideoEditorTool.drawing, icon: Icons.brush),
    (tool: VideoEditorTool.adj, icon: Icons.tune),
    // (tool: VideoEditorTool.links, icon: Icons.link, label: 'Links'),
  ];

  static const List<({VideoEditorEditAction action, IconData icon})>
  _editTools = [
    (action: VideoEditorEditAction.delete, icon: Icons.delete_outline),
    (action: VideoEditorEditAction.reorder, icon: Icons.swap_vert),
    (action: VideoEditorEditAction.crop, icon: Icons.crop),
    (action: VideoEditorEditAction.split, icon: Icons.call_split),
    (action: VideoEditorEditAction.replace, icon: Icons.video_file_outlined),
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
                  label: context.l10n.back,
                  onTap: onBack,
                ),
              ),
              ..._editTools.map((e) {
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: _ToolPill(
                    icon: e.icon,
                    label: _editActionLabel(context, e.action),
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
                label: _toolLabel(context, e.tool),
                onTap: allowed ? () => onToolTap(e.tool) : null,
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  String _toolLabel(BuildContext context, VideoEditorTool tool) {
    final l10n = context.l10n;
    return switch (tool) {
      VideoEditorTool.edit => l10n.editTool,
      VideoEditorTool.addClip => l10n.addTool,
      VideoEditorTool.text => l10n.textTool,
      VideoEditorTool.sticker => l10n.stickersTool,
      VideoEditorTool.voice => l10n.voiceoverTool,
      VideoEditorTool.reorder => l10n.reorderTool,
      VideoEditorTool.filters => l10n.filtersTool,
      VideoEditorTool.audio => l10n.audioTool,
      VideoEditorTool.captions => l10n.captionsTool,
      VideoEditorTool.drawing => l10n.drawTool,
      VideoEditorTool.adj => l10n.adjustTool,
      VideoEditorTool.links => l10n.linksTool,
    };
  }

  String _editActionLabel(BuildContext context, VideoEditorEditAction action) {
    final l10n = context.l10n;
    return switch (action) {
      VideoEditorEditAction.delete => l10n.delete,
      VideoEditorEditAction.reorder => l10n.reorderTool,
      VideoEditorEditAction.crop => l10n.cropTool,
      VideoEditorEditAction.split => l10n.splitTool,
      VideoEditorEditAction.replace => l10n.replaceTool,
    };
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
