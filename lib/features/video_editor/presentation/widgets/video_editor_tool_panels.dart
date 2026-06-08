import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/rendering.dart';
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';
import 'package:uuid/uuid.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:just_audio/just_audio.dart';
import 'dart:async';

import '../../../../app.dart';
import '../../../../core/services/permission_service.dart';
import '../../../../shared/widgets/vihi_pressable.dart';
import '../../../../shared/widgets/vihi_text_field.dart';
import '../utils/text_overlay_measure.dart';
import '../utils/video_editor_text_style.dart';
import '../../domain/editor_audio_provider.dart';
import '../../domain/overlay_layer.dart';
import 'editor_long_press_tooltip.dart';
import 'overlay_rasterizer.dart';

/// Maximum characters for a single text overlay layer.
const int maxOverlayTextLength = 1000;

/// Text style presets for the text tool sheet.
const List<String> kTextStylePresetIds = [
  'none',
  'hardShadow',
  'neon',
  'shimmer',
  'halo',
  'blockOffset',
];

enum TextToolTab {
  keyboard,
  fonts,
  color,
  style,
  effects,
  background,
  alignment,
}

/// Text tool: full-screen transparent overlay with centered text and toolbar above keyboard.
Future<void> showTextToolSheet(
  BuildContext context, {
  TextLayer? initialLayer,
  required void Function(TextLayer layer) onAddTextLayer,
}) async {
  if (!context.mounted) return;

  await showGeneralDialog(
    context: context,
    barrierDismissible: false,
    barrierColor: Colors.black.withValues(alpha: 0.2),
    transitionDuration: const Duration(milliseconds: 200),
    pageBuilder: (ctx, anim1, anim2) {
      return _TextEditorSheet(
        initialLayer: initialLayer,
        onConfirm: onAddTextLayer,
      );
    },
  );
}

class _TextEditorSheet extends StatefulWidget {
  final TextLayer? initialLayer;
  final void Function(TextLayer layer) onConfirm;

  const _TextEditorSheet({this.initialLayer, required this.onConfirm});

  @override
  State<_TextEditorSheet> createState() => _TextEditorSheetState();
}

class _TextEditorSheetState extends State<_TextEditorSheet> {
  late TextEditingController _textController;
  late double _fontSize;
  late int _textColor;
  late String? _fontFamily;
  late String? _stylePresetId;
  late int _textAlign;
  late int _backgroundColor;
  late bool _isBold;
  late bool _isItalic;
  TextToolTab _activeTab = TextToolTab.keyboard;

  final List<int> _colors = [
    0xFFFFFFFF,
    0xFFFF0000,
    0xFF00FF00,
    0xFF0000FF,
    0xFFFFFF00,
    0xFFFF00FF,
    0xFF000000,
    0xFF8E8E93,
    0xFFFF9500,
    0xFF4CD964,
  ];

  @override
  void initState() {
    super.initState();
    final l = widget.initialLayer;
    _textController = TextEditingController(text: l?.text ?? '');
    _fontSize = l?.fontSize ?? 32;
    _textColor = l?.color ?? 0xFFFFFFFF;
    _fontFamily = l?.fontFamily ?? kTextOverlayFonts.first.fontFamily;
    _stylePresetId = l?.stylePresetId ?? kTextStylePresetIds.first;
    _textAlign = 1; // Default to center
    _backgroundColor = 0; // Default to transparent
    _isBold = (l?.fontWeight ?? 400) >= 700;
    _isItalic = l?.italic ?? false;
  }

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  void _onAlignmentTap() {
    setState(() {
      _textAlign = (_textAlign + 1) % 3;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Stack(
        children: [
          SafeArea(
            child: Column(
              children: [
                // Top Bar
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 24, 16, 0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      TextButton(
                        onPressed: _onDone,
                        child: Text(
                          context.l10n.done,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                // Centered Editor
                Expanded(
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      // Vertical Size Slider (Left)
                      Positioned(
                        left: 0,
                        top: 100,
                        bottom: 100,
                        child: RotatedBox(
                          quarterTurns: 3,
                          child: SizedBox(
                            width: 300,
                            child: SliderTheme(
                              data: SliderTheme.of(context).copyWith(
                                trackHeight: 2,
                                thumbShape: const RoundSliderThumbShape(
                                  enabledThumbRadius: 6,
                                ),
                                overlayShape: const RoundSliderOverlayShape(
                                  overlayRadius: 12,
                                ),
                              ),
                              child: Slider(
                                value: _fontSize,
                                min: 12,
                                max: 120,
                                onChanged: (v) => setState(() => _fontSize = v),
                                activeColor: Colors.white,
                                inactiveColor: Colors.white24,
                              ),
                            ),
                          ),
                        ),
                      ),
                      // Text Field
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 48),
                        child: IntrinsicWidth(
                          stepWidth: 1.0,
                          child: Container(
                            decoration: BoxDecoration(
                              color: _backgroundColor != 0
                                  ? Color(_backgroundColor)
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(24),
                            ),
                            padding: _backgroundColor != 0
                                ? const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 8,
                                  )
                                : const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 1,
                                  ),
                            child: TextField(
                              controller: _textController,
                              autofocus: true,
                              maxLines: null,
                              textAlign: _textAlign == 0
                                  ? TextAlign.left
                                  : (_textAlign == 2
                                        ? TextAlign.right
                                        : TextAlign.center),
                              style: getOverlayTextStyle(
                                _fontFamily,
                                _fontSize,
                                Color(_textColor),
                                stylePresetId: _stylePresetId,
                                fontWeight: _isBold
                                    ? FontWeight.bold
                                    : FontWeight.normal,
                                fontStyle: _isItalic
                                    ? FontStyle.italic
                                    : FontStyle.normal,
                              ).copyWith(backgroundColor: Colors.transparent),
                              decoration: InputDecoration(
                                hintText:
                                    context.l10n.videoEditorTypeSomethingHint,
                                hintStyle: const TextStyle(
                                  color: Colors.white54,
                                ),
                                border: InputBorder.none,
                                enabledBorder: InputBorder.none,
                                focusedBorder: InputBorder.none,
                                errorBorder: InputBorder.none,
                                disabledBorder: InputBorder.none,
                                isDense: true,
                                contentPadding: EdgeInsets.zero,
                                counterText: '',
                              ),
                              cursorColor: const Color(0xFFD4814A),
                              maxLength: maxOverlayTextLength,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                // Bottom Tools
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (_activeTab != TextToolTab.keyboard)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: _buildActivePanel(),
                      ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
                      child: VideoEditorTextToolbar(
                        activeTab: _activeTab,
                        onTabChanged: (tab) {
                          if (tab == TextToolTab.alignment) {
                            _onAlignmentTap();
                          } else {
                            setState(() => _activeTab = tab);
                          }
                        },
                        textAlign: _textAlign,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActivePanel() {
    switch (_activeTab) {
      case TextToolTab.fonts:
        return _buildFontPanel();
      case TextToolTab.color:
        return _buildColorPanel(isBackground: false);
      case TextToolTab.style:
        return _buildStylePanel();
      case TextToolTab.effects:
        return _buildEffectsPanel();
      case TextToolTab.background:
        return _buildColorPanel(isBackground: true);
      default:
        return const SizedBox.shrink();
    }
  }

  Widget _buildFontPanel() {
    return SizedBox(
      height: 44,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: kTextOverlayFonts.length,
        separatorBuilder: (_, _) => const SizedBox(width: 12),
        itemBuilder: (context, index) {
          final font = kTextOverlayFonts[index];
          final isSelected = _fontFamily == font.fontFamily;
          return GestureDetector(
            onTap: () => setState(() => _fontFamily = font.fontFamily),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: isSelected ? Colors.white : Colors.white10,
                borderRadius: BorderRadius.circular(22),
              ),
              child: Text(
                font.label,
                style: getOverlayTextStyle(
                  font.fontFamily,
                  14,
                  isSelected ? Colors.black : Colors.white,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildColorPanel({required bool isBackground}) {
    return SizedBox(
      height: 40,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: _colors.length + (isBackground ? 1 : 0),
        separatorBuilder: (_, _) => const SizedBox(width: 12),
        itemBuilder: (context, index) {
          if (isBackground && index == 0) {
            final isNone = _backgroundColor == 0;
            return GestureDetector(
              onTap: () => setState(() => _backgroundColor = 0),
              child: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white30),
                  color: isNone ? Colors.white10 : Colors.transparent,
                ),
                child: const Icon(
                  Icons.format_color_reset,
                  color: Colors.white70,
                  size: 20,
                ),
              ),
            );
          }
          final colorVal = _colors[isBackground ? index - 1 : index];
          final isSelected = isBackground
              ? _backgroundColor == colorVal
              : _textColor == colorVal;
          return GestureDetector(
            onTap: () => setState(() {
              if (isBackground) {
                _backgroundColor = colorVal;
              } else {
                _textColor = colorVal;
              }
            }),
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: Color(colorVal),
                shape: BoxShape.circle,
                border: isSelected
                    ? Border.all(color: Colors.white, width: 3)
                    : null,
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildStylePanel() {
    return SizedBox(
      height: 44,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        itemCount: 2,
        separatorBuilder: (_, _) => const SizedBox(width: 12),
        itemBuilder: (context, index) {
          final isBoldItem = index == 0;
          final isSelected = isBoldItem ? _isBold : _isItalic;
          return GestureDetector(
            onTap: () {
              setState(() {
                if (isBoldItem) {
                  _isBold = !_isBold;
                } else {
                  _isItalic = !_isItalic;
                }
              });
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: isSelected ? Colors.white : Colors.white10,
                borderRadius: BorderRadius.circular(22),
              ),
              child: Text(
                isBoldItem ? 'Bold' : 'Italic',
                style: TextStyle(
                  color: isSelected ? Colors.black : Colors.white,
                  fontSize: 16,
                  fontWeight: isBoldItem ? FontWeight.bold : FontWeight.normal,
                  fontStyle: isBoldItem ? FontStyle.normal : FontStyle.italic,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildEffectsPanel() {
    return SizedBox(
      height: 44,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: kTextStylePresetIds.length,
        separatorBuilder: (_, _) => const SizedBox(width: 12),
        itemBuilder: (context, index) {
          final presetId = kTextStylePresetIds[index];
          final isSelected = _stylePresetId == presetId;
          return GestureDetector(
            onTap: () => setState(() => _stylePresetId = presetId),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: isSelected ? Colors.white : Colors.white10,
                borderRadius: BorderRadius.circular(22),
              ),
              child: Text(
                _textStylePresetLabel(context, presetId),
                style: TextStyle(
                  color: isSelected ? Colors.black : Colors.white,
                  fontSize: 14,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  void _onDone() {
    final t = _textController.text.trim();
    if (t.isEmpty) {
      Navigator.pop(context);
      return;
    }
    final id = widget.initialLayer?.id ?? const Uuid().v4();
    final pos = widget.initialLayer?.position ?? const Offset(40, 200);

    final size = measureTextOverlaySize(
      t,
      _fontSize,
      _textColor,
      fontFamily: _fontFamily,
      stylePresetId: _stylePresetId,
      fontWeight: _isBold ? FontWeight.bold : FontWeight.normal,
      fontStyle: _isItalic ? FontStyle.italic : FontStyle.normal,
      hasBackground: _backgroundColor != 0,
    );

    final rect = Rect.fromLTWH(
      pos.dx,
      pos.dy,
      size.width.clamp(48.0, logicalPreviewWidth - pos.dx),
      size.height.clamp(24.0, logicalPreviewHeight - pos.dy),
    );

    final layer = TextLayer(
      id: id,
      position: pos,
      rect: rect,
      text: t,
      fontSize: _fontSize,
      color: _textColor,
      fontFamily: _fontFamily,
      stylePresetId: _stylePresetId,
      fontWeight: _isBold ? 700 : 400,
      italic: _isItalic,
      backgroundColor: _backgroundColor,
      startTime: widget.initialLayer?.startTime,
      endTime: widget.initialLayer?.endTime,
    );

    Navigator.pop(context);
    widget.onConfirm(layer);
  }
}

String _textStylePresetLabel(BuildContext context, String presetId) {
  switch (presetId) {
    case 'none':
      return context.l10n.textStylePresetNone;
    case 'hardShadow':
      return context.l10n.textStylePresetHardShadow;
    case 'neon':
      return context.l10n.textStylePresetNeon;
    case 'shimmer':
      return context.l10n.textStylePresetShimmer;
    case 'halo':
      return context.l10n.textStylePresetHalo;
    case 'blockOffset':
      return context.l10n.textStylePresetBlockOffset;
    default:
      return presetId;
  }
}

class VideoEditorTextToolbar extends StatelessWidget {
  final TextToolTab activeTab;
  final ValueChanged<TextToolTab> onTabChanged;
  final int textAlign;

  const VideoEditorTextToolbar({
    super.key,
    required this.activeTab,
    required this.onTabChanged,
    required this.textAlign,
  });

  @override
  Widget build(BuildContext context) {
    const itemCount = 7;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFF1C1C1E),
        borderRadius: BorderRadius.circular(16),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final itemSize = constraints.maxWidth.isFinite
              ? math.min(44.0, constraints.maxWidth / itemCount)
              : 44.0;
          final safeItemSize = itemSize.clamp(36.0, 44.0).toDouble();
          return Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _ToolbarItem(
                size: safeItemSize,
                icon: Icons.keyboard_alt_outlined,
                isSelected: activeTab == TextToolTab.keyboard,
                onTap: () => onTabChanged(TextToolTab.keyboard),
              ),
              _ToolbarItem(
                size: safeItemSize,
                label: 'Aa',
                isSelected: activeTab == TextToolTab.fonts,
                onTap: () => onTabChanged(TextToolTab.fonts),
              ),
              _ToolbarItem(
                size: safeItemSize,
                widget: const _ColorWheelIcon(),
                isSelected: activeTab == TextToolTab.color,
                onTap: () => onTabChanged(TextToolTab.color),
              ),
              _ToolbarItem(
                size: safeItemSize,
                widget: _CustomAIcon(type: 'style'),
                isSelected: activeTab == TextToolTab.style,
                onTap: () => onTabChanged(TextToolTab.style),
              ),
              _ToolbarItem(
                size: safeItemSize,
                widget: _CustomAIcon(type: 'effects'),
                isSelected: activeTab == TextToolTab.effects,
                onTap: () => onTabChanged(TextToolTab.effects),
              ),
              _ToolbarItem(
                size: safeItemSize,
                widget: _CustomAIcon(type: 'background'),
                isSelected: activeTab == TextToolTab.background,
                onTap: () => onTabChanged(TextToolTab.background),
              ),
              _ToolbarItem(
                size: safeItemSize,
                icon: textAlign == 0
                    ? Icons.format_align_left
                    : (textAlign == 2
                          ? Icons.format_align_right
                          : Icons.format_align_center),
                isSelected: false,
                onTap: () => onTabChanged(TextToolTab.alignment),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _ToolbarItem extends StatelessWidget {
  final IconData? icon;
  final String? label;
  final Widget? widget;
  final bool isSelected;
  final VoidCallback onTap;
  final double size;

  const _ToolbarItem({
    this.icon,
    this.label,
    this.widget,
    required this.isSelected,
    required this.onTap,
    this.size = 44,
  });

  @override
  Widget build(BuildContext context) {
    final iconSize = math.min(24.0, size * 0.56);
    final labelSize = math.min(18.0, size * 0.42);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: isSelected ? Colors.white12 : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Center(
          child:
              widget ??
              (icon != null
                  ? Icon(icon, color: Colors.white, size: iconSize)
                  : Text(
                      label!,
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: labelSize,
                      ),
                    )),
        ),
      ),
    );
  }
}

class _ColorWheelIcon extends StatelessWidget {
  const _ColorWheelIcon();
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 22,
      height: 22,
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        gradient: SweepGradient(
          colors: [
            Colors.red,
            Colors.yellow,
            Colors.green,
            Colors.cyan,
            Colors.blue,
            Colors.purple,
            Colors.red,
          ],
        ),
      ),
    );
  }
}

class _CustomAIcon extends StatelessWidget {
  final String type;
  const _CustomAIcon({required this.type});

  @override
  Widget build(BuildContext context) {
    if (type == 'background') {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.white, width: 1.5),
          borderRadius: BorderRadius.circular(4),
        ),
        child: Text(
          'A',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 14,
          ),
        ),
      );
    }
    if (type == 'effects') {
      return Stack(
        alignment: Alignment.center,
        children: [
          Text(
            'A',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 18,
            ),
          ),
          CustomPaint(
            size: const Size(20, 20),
            painter: _DottedCirclePainter(),
          ),
        ],
      );
    }
    // Style (Slanted A)
    return const SizedBox(
      width: 20,
      height: 20,
      child: Center(
        child: Text(
          'AA',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 16,
            fontStyle: FontStyle.italic,
            letterSpacing: -4,
          ),
        ),
      ),
    );
  }
}

class _DottedCirclePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white70
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;

    final radius = size.width / 2;
    final center = Offset(size.width / 2, size.height / 2);

    double currentAngle = 0;
    while (currentAngle < 360) {
      final rad = currentAngle * math.pi / 180;
      final start = Offset(
        center.dx + radius * math.cos(rad),
        center.dy + radius * math.sin(rad),
      );
      canvas.drawCircle(start, 0.8, paint..style = PaintingStyle.fill);
      currentAngle += 15;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Edit tool: bottom sheet with Trim, Replace video, Delete (replace).
Future<void> showEditToolSheet(
  BuildContext context, {
  required VoidCallback onReplaceVideo,
}) async {
  if (!context.mounted) return;
  await showModalBottomSheet<void>(
    context: context,
    backgroundColor: const Color(0xFF2C2C2E),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
    ),
    builder: (ctx) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              context.l10n.editTool,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 16),
            ListTile(
              leading: const Icon(Icons.content_cut, color: Colors.white70),
              title: Text(
                context.l10n.videoEditorTrimTitle,
                style: const TextStyle(color: Colors.white),
              ),
              subtitle: Text(
                context.l10n.videoEditorDragHandlesSubtitle,
                style: const TextStyle(color: Colors.white54, fontSize: 12),
              ),
              onTap: () => Navigator.pop(ctx),
            ),
            ListTile(
              leading: const Icon(Icons.video_file, color: Colors.white70),
              title: Text(
                context.l10n.replaceVideo,
                style: const TextStyle(color: Colors.white),
              ),
              onTap: () {
                Navigator.pop(ctx);
                onReplaceVideo();
              },
            ),
          ],
        ),
      ),
    ),
  );
}

/// Filter preset: id and display name.
class FilterPreset {
  const FilterPreset({required this.id});
  final String id;
}

/// Built-in filter presets (identity, vintage, B&W, etc.).
const List<FilterPreset> kFilterPresets = [
  FilterPreset(id: 'none'),
  FilterPreset(id: 'vintage'),
  FilterPreset(id: 'bw'),
  FilterPreset(id: 'vivid'),
  FilterPreset(id: 'warm'),
  FilterPreset(id: 'cool'),
];

String _filterPresetLabel(BuildContext context, String presetId) {
  switch (presetId) {
    case 'none':
      return context.l10n.filterPresetNone;
    case 'vintage':
      return context.l10n.filterPresetVintage;
    case 'bw':
      return context.l10n.filterPresetBlackAndWhite;
    case 'vivid':
      return context.l10n.filterPresetVivid;
    case 'warm':
      return context.l10n.filterPresetWarm;
    case 'cool':
      return context.l10n.filterPresetCool;
    default:
      return presetId;
  }
}

/// Filters tool: bottom sheet with filter grid. Calls [onFilterSelected] with filter id or null for none.
Future<void> showFiltersSheet(
  BuildContext context, {
  required String? currentFilterId,
  required void Function(String? filterId) onFilterSelected,
  String? thumbnailPath,
}) async {
  if (!context.mounted) return;
  await showModalBottomSheet<void>(
    context: context,
    backgroundColor: const Color(0xFF2C2C2E),
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
    ),
    builder: (ctx) => DraggableScrollableSheet(
      initialChildSize: 0.5,
      minChildSize: 0.3,
      maxChildSize: 0.9,
      expand: false,
      builder: (_, scrollController) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 8),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.white24,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                context.l10n.filtersTool,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            Flexible(
              child: GridView.builder(
                controller: scrollController,
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 0.9,
                ),
                itemCount: kFilterPresets.length,
                itemBuilder: (context, index) {
                  final preset = kFilterPresets[index];
                  final isSelected =
                      currentFilterId == preset.id ||
                      (currentFilterId == null && preset.id == 'none');
                  return VihiPressable(
                    decoration: BoxDecoration(
                      color: Colors.white12,
                      borderRadius: BorderRadius.circular(12),
                      border: isSelected
                          ? Border.all(color: Colors.white, width: 2)
                          : null,
                    ),
                    borderRadius: BorderRadius.circular(12),
                    onTap: () {
                      Navigator.pop(ctx);
                      onFilterSelected(preset.id == 'none' ? null : preset.id);
                    },
                    contentClipBehavior: Clip.antiAlias,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        if (thumbnailPath != null)
                          _FilterPreviewThumbnail(
                            thumbnailPath: thumbnailPath,
                            filterId: preset.id,
                          ),
                        Center(
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.black.withValues(alpha: 0.4),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              _filterPresetLabel(context, preset.id),
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

/// Explore audio sheet: Music library (from provider), Your device (file picker), Record voiceover.
Future<void> showExploreAudioSheet(
  BuildContext context, {
  EditorAudioProvider? audioProvider,
  required void Function(String? path) onMusicSelected,
  required void Function(String? path, Duration? duration) onVoiceoverRecorded,
}) async {
  if (!context.mounted) return;
  await showModalBottomSheet<void>(
    context: context,
    backgroundColor: const Color(0xFF2C2C2E),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
    ),
    builder: (ctx) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              context.l10n.exploreAudio,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 16),
            if (audioProvider != null)
              ListTile(
                leading: const Icon(Icons.library_music, color: Colors.white70),
                title: Text(
                  context.l10n.musicLibraryTitle,
                  style: const TextStyle(color: Colors.white),
                ),
                subtitle: Text(
                  context.l10n.browseRoyaltyFreeTracks,
                  style: const TextStyle(color: Colors.white54, fontSize: 12),
                ),
                onTap: () async {
                  Navigator.pop(ctx);
                  final tracks = await audioProvider.getTracks();
                  if (!context.mounted) return;
                  await _showMusicLibraryList(
                    context,
                    tracks: tracks,
                    audioProvider: audioProvider,
                    onTrackSelected: onMusicSelected,
                  );
                },
              ),
            ListTile(
              leading: const Icon(Icons.phone_android, color: Colors.white70),
              title: Text(
                context.l10n.videoEditorYourDeviceTitle,
                style: const TextStyle(color: Colors.white),
              ),
              subtitle: Text(
                context.l10n.pickFromDevice,
                style: const TextStyle(color: Colors.white54, fontSize: 12),
              ),
              onTap: () async {
                Navigator.pop(ctx);
                await pickAudioFile(context, onMusicSelected: onMusicSelected);
              },
            ),
            ListTile(
              leading: const Icon(Icons.mic, color: Colors.white70),
              title: Text(
                context.l10n.recordVoiceover,
                style: const TextStyle(color: Colors.white),
              ),
              subtitle: Text(
                context.l10n.recordOwnNarration,
                style: const TextStyle(color: Colors.white54, fontSize: 12),
              ),
              onTap: () async {
                Navigator.pop(ctx);
                await showVoiceRecordSheet(
                  context,
                  onVoiceoverRecorded: onVoiceoverRecorded,
                );
              },
            ),
          ],
        ),
      ),
    ),
  );
}

Future<void> _showMusicLibraryList(
  BuildContext context, {
  required List<EditorAudioTrack> tracks,
  required EditorAudioProvider audioProvider,
  required void Function(String? path) onTrackSelected,
}) async {
  if (!context.mounted) return;
  await showModalBottomSheet<void>(
    context: context,
    backgroundColor: const Color(0xFF2C2C2E),
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
    ),
    builder: (ctx) => DraggableScrollableSheet(
      initialChildSize: 0.6,
      minChildSize: 0.3,
      maxChildSize: 0.9,
      expand: false,
      builder: (_, scrollController) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                context.l10n.musicLibraryTitle,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            Expanded(
              child: ListView.builder(
                controller: scrollController,
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                itemCount: tracks.length,
                itemBuilder: (context, index) {
                  final track = tracks[index];
                  return ListTile(
                    leading: const Icon(
                      Icons.music_note,
                      color: Colors.white54,
                    ),
                    title: Text(
                      track.title,
                      style: TextStyle(color: Colors.white),
                    ),
                    subtitle: track.artist != null || track.duration != null
                        ? Text(
                            [
                              track.artist,
                              track.duration,
                            ].whereType<String>().join(' • '),
                            style: TextStyle(
                              color: Colors.white54,
                              fontSize: 12,
                            ),
                          )
                        : null,
                    onTap: () async {
                      Navigator.pop(ctx);
                      final path = await audioProvider.resolveTrackPath(track);
                      if (context.mounted) onTrackSelected(path);
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

/// Sticker asset entry from manifest (path relative to app assets).
class StickerAssetEntry {
  const StickerAssetEntry({required this.id, required this.path, this.tags});
  final String id;
  final String path;
  final List<String>? tags;
}

/// Load sticker manifest from assets/stickers/stickers.json. Returns empty list on error.
Future<List<StickerAssetEntry>> loadStickerManifest() async {
  try {
    final json = await rootBundle.loadString('assets/stickers/stickers.json');
    final list = jsonDecode(json) as List<dynamic>?;
    if (list == null) return [];
    return list
        .map((e) {
          final map = e as Map<String, dynamic>;
          final tags = map['tags'] as List<dynamic>?;
          return StickerAssetEntry(
            id: map['id'] as String? ?? '',
            path: map['path'] as String? ?? '',
            tags: tags?.cast<String>(),
          );
        })
        .where((e) => e.path.isNotEmpty)
        .toList();
  } catch (_) {
    return [];
  }
}

/// Sticker tool: bottom sheet with drag handle, search, and grid. "From device" runs file picker.
Future<void> showStickerPickerSheet(
  BuildContext context, {
  required void Function(StickerLayer layer) onAddStickerLayer,
}) async {
  if (!context.mounted) return;
  final manifest = await loadStickerManifest();
  if (!context.mounted) return;
  await showModalBottomSheet<void>(
    context: context,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black.withValues(alpha: 0.2),
    isScrollControlled: true,
    builder: (ctx) => ClipRRect(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      child: BackdropFilter(
        filter: ui.ImageFilter.blur(sigmaX: 25, sigmaY: 25),
        child: Container(
          color: Colors.black.withValues(alpha: 0.55),
          child: DraggableScrollableSheet(
            initialChildSize: 0.6,
            minChildSize: 0.3,
            maxChildSize: 0.9,
            expand: false,
            builder: (_, scrollController) => SafeArea(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const SizedBox(height: 12),
                  Container(
                    width: 44,
                    height: 5,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.3),
                      borderRadius: BorderRadius.circular(2.5),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: TextField(
                      decoration:
                          VihiInputDecorations.search(
                            context,
                            hintText: context.l10n.search,
                            prefixIcon: Icon(
                              Icons.search,
                              color: Colors.white.withValues(alpha: 0.7),
                            ),
                            suffixIcon: const SizedBox.shrink(),
                          ).copyWith(
                            fillColor: Colors.white.withValues(alpha: 0.15),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide.none,
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide.none,
                            ),
                          ),
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Expanded(
                    child: ListView(
                      controller: scrollController,
                      physics: const BouncingScrollPhysics(),
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                      children: [
                        if (manifest.isNotEmpty)
                          GridView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            gridDelegate:
                                const SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: 4,
                                  mainAxisSpacing: 8,
                                  crossAxisSpacing: 8,
                                  childAspectRatio: 1,
                                ),
                            itemCount: manifest.length,
                            itemBuilder: (context, index) {
                              final entry = manifest[index];
                              return _StickerAssetTile(
                                entry: entry,
                                onTap: () async {
                                  Navigator.pop(ctx);
                                  await _addStickerFromAsset(
                                    ctx,
                                    entry,
                                    onAddStickerLayer,
                                  );
                                },
                              );
                            },
                          ),
                        if (manifest.isNotEmpty) const SizedBox(height: 16),
                        VihiPressable(
                          color: Colors.white.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(16),
                          onTap: () async {
                            Navigator.pop(ctx);
                            await _pickStickerFromDevice(
                              ctx,
                              onAddStickerLayer,
                            );
                          },
                          padding: const EdgeInsets.symmetric(
                            vertical: 16,
                            horizontal: 20,
                          ),
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.1),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.add_photo_alternate_rounded,
                                  color: Colors.white,
                                  size: 28,
                                ),
                              ),
                              const SizedBox(width: 16),
                              Text(
                                context.l10n.pickFromDeviceGallery,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  letterSpacing: 0.2,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

Future<void> _addStickerFromAsset(
  BuildContext context,
  StickerAssetEntry entry,
  void Function(StickerLayer layer) onAddStickerLayer,
) async {
  try {
    final data = await rootBundle.load(entry.path);
    final bytes = data.buffer.asUint8List(
      data.offsetInBytes,
      data.lengthInBytes,
    );
    final id = const Uuid().v4();
    const position = Offset(80, 220);
    const size = 120.0;
    final rect = Rect.fromLTWH(position.dx, position.dy, size, size);
    onAddStickerLayer(
      StickerLayer(id: id, position: position, rect: rect, imageBytes: bytes),
    );
  } catch (_) {}
}

class _StickerAssetTile extends StatelessWidget {
  final StickerAssetEntry entry;
  final VoidCallback onTap;

  const _StickerAssetTile({required this.entry, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return VihiPressable(
      color: Colors.white12,
      borderRadius: BorderRadius.circular(8),
      onTap: onTap,
      child: FutureBuilder<ByteData>(
        future: rootBundle.load(entry.path),
        builder: (context, snapshot) {
          if (snapshot.hasData && snapshot.data != null) {
            final bytes = snapshot.data!.buffer.asUint8List(
              snapshot.data!.offsetInBytes,
              snapshot.data!.lengthInBytes,
            );
            return ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.memory(
                bytes,
                fit: BoxFit.cover,
                width: double.infinity,
                height: double.infinity,
              ),
            );
          }
          return const Center(child: Icon(Icons.image, color: Colors.white38));
        },
      ),
    );
  }
}

Future<void> _pickStickerFromDevice(
  BuildContext context,
  void Function(StickerLayer layer) onAddStickerLayer,
) async {
  final result = await FilePicker.platform.pickFiles(
    type: FileType.image,
    allowMultiple: false,
  );
  if (context.mounted == false || result == null || result.files.isEmpty) {
    return;
  }
  final path = result.files.single.path;
  if (path == null || path.isEmpty) return;
  final file = File(path);
  if (!file.existsSync()) return;
  final id = const Uuid().v4();
  const position = Offset(80, 220);
  const size = 120.0;
  final rect = Rect.fromLTWH(position.dx, position.dy, size, size);
  onAddStickerLayer(
    StickerLayer(id: id, position: position, rect: rect, imagePath: path),
  );
}

/// Sticker tool: pick image file, then calls [onAddStickerLayer].
Future<void> showStickerPicker(
  BuildContext context, {
  required void Function(StickerLayer layer) onAddStickerLayer,
}) async {
  await _pickStickerFromDevice(context, onAddStickerLayer);
}

/// Freehand drawing: full-screen canvas. On Done rasterizes and calls [onAddDrawingLayer].
Future<void> showDrawingCanvas(
  BuildContext context, {
  required void Function(DrawingLayer layer) onAddDrawingLayer,
}) async {
  if (!context.mounted) return;
  await showGeneralDialog<void>(
    context: context,
    pageBuilder: (ctx, a1, a2) => _DrawingCanvasScreen(
      onDone: (imagePath, rect) {
        final id = const Uuid().v4();
        onAddDrawingLayer(
          DrawingLayer(
            id: id,
            position: rect.topLeft,
            rect: rect,
            imagePath: imagePath,
          ),
        );
      },
    ),
    barrierDismissible: false,
    barrierColor: Colors.black.withValues(alpha: 0.2),
    transitionDuration: const Duration(milliseconds: 250),
    transitionBuilder: (ctx, anim1, anim2, child) {
      return FadeTransition(opacity: anim1, child: child);
    },
  );
}

class _Stroke {
  final List<Offset> points;
  final Color color;

  _Stroke(this.points, this.color);
}

class _DrawingCanvasScreen extends StatefulWidget {
  final void Function(String imagePath, Rect rect) onDone;

  const _DrawingCanvasScreen({required this.onDone});

  @override
  State<_DrawingCanvasScreen> createState() => _DrawingCanvasScreenState();
}

class _DrawingCanvasScreenState extends State<_DrawingCanvasScreen> {
  final List<_Stroke> _strokes = [];
  final GlobalKey _repaintKey = GlobalKey();
  Color _activeColor = Colors.white;

  static const List<Color> _drawingColors = [
    Colors.white,
    Colors.black,
    Colors.red,
    Colors.blue,
    Colors.green,
    Colors.yellow,
    Colors.orange,
    Colors.purple,
    Colors.pink,
  ];

  void _captureAndDone() async {
    final boundary =
        _repaintKey.currentContext?.findRenderObject()
            as RenderRepaintBoundary?;
    if (boundary == null) return;
    try {
      final image = await boundary.toImage(pixelRatio: 2);
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      if (byteData == null) return;
      final dir = await getTemporaryDirectory();
      final path =
          '${dir.path}/video_editor_drawing_${DateTime.now().millisecondsSinceEpoch}.png';
      final file = File(path);
      await file.writeAsBytes(byteData.buffer.asUint8List());
      if (mounted) {
        widget.onDone(
          path,
          const Rect.fromLTWH(0, 0, logicalPreviewWidth, logicalPreviewHeight),
        );
        Navigator.of(context).pop();
      }
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.sizeOf(context);
    final padding = MediaQuery.paddingOf(context);
    final safeHeight = media.height - padding.top - padding.bottom;
    final screenWidth = media.width;
    final minBottom = 140.0;
    final preview916Height = (screenWidth * 16 / 9).clamp(
      0.0,
      safeHeight - minBottom,
    );

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        child: Stack(
          children: [
            // ── Video-Aligned Drawing Area ────────────────
            Positioned(
              top: 0,
              left: 0,
              width: screenWidth,
              height: preview916Height,
              child: FittedBox(
                fit: BoxFit.contain,
                child: SizedBox(
                  width: logicalPreviewWidth,
                  height: logicalPreviewHeight,
                  child: RepaintBoundary(
                    key: _repaintKey,
                    child: Container(
                      color: Colors.transparent,
                      child: GestureDetector(
                        onPanStart: (d) {
                          setState(() {
                            _strokes.add(
                              _Stroke([d.localPosition], _activeColor),
                            );
                          });
                        },
                        onPanUpdate: (d) {
                          setState(() {
                            _strokes.last.points.add(d.localPosition);
                          });
                        },
                        child: CustomPaint(
                          size: const Size(
                            logicalPreviewWidth,
                            logicalPreviewHeight,
                          ),
                          painter: _DrawingPainter(strokes: _strokes),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),

            // ── Top Action Bar ─────────────────────
            Positioned(
              top: 16,
              left: 16,
              right: 16,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.3),
                          shape: BoxShape.circle,
                        ),
                        child: EditorLongPressTooltip(
                          message: context.l10n.editorTooltipClose,
                          placement: EditorTooltipPlacement.below,
                          child: IconButton(
                            onPressed: () => Navigator.pop(context),
                            icon: const Icon(Icons.close, color: Colors.white),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      if (_strokes.isNotEmpty)
                        Container(
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.3),
                            shape: BoxShape.circle,
                          ),
                          child: EditorLongPressTooltip(
                            message: context.l10n.editorTooltipUndo,
                            placement: EditorTooltipPlacement.below,
                            child: IconButton(
                              onPressed: () {
                                setState(() {
                                  _strokes.removeLast();
                                });
                              },
                              icon: const Icon(Icons.undo, color: Colors.white),
                            ),
                          ),
                        ),
                    ],
                  ),
                  TextButton(
                    onPressed: _strokes.isEmpty
                        ? () => Navigator.pop(context)
                        : _captureAndDone,
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 12,
                      ),
                      backgroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(24),
                      ),
                    ),
                    child: Text(
                      context.l10n.done,
                      style: const TextStyle(
                        color: Colors.black,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // ── Bottom Color Selector ─────────────────────
            Positioned(
              bottom: 24,
              left: 0,
              right: 0,
              child: SizedBox(
                height: 44,
                child: ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  scrollDirection: Axis.horizontal,
                  itemCount: _drawingColors.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 12),
                  itemBuilder: (context, index) {
                    final color = _drawingColors[index];
                    final isSelected = color == _activeColor;
                    return GestureDetector(
                      onTap: () => setState(() => _activeColor = color),
                      child: Container(
                        width: 44,
                        decoration: BoxDecoration(
                          color: color,
                          shape: BoxShape.circle,
                          border: isSelected
                              ? Border.all(color: Colors.white, width: 3)
                              : Border.all(
                                  color: Colors.white.withValues(alpha: 0.15),
                                  width: 1,
                                ),
                          boxShadow: [
                            if (isSelected)
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.3),
                                blurRadius: 4,
                                spreadRadius: 1,
                              ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DrawingPainter extends CustomPainter {
  final List<_Stroke> strokes;

  _DrawingPainter({required this.strokes});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    for (final stroke in strokes) {
      if (stroke.points.length < 2) continue;
      paint.color = stroke.color;
      for (int i = 0; i < stroke.points.length - 1; i++) {
        canvas.drawLine(stroke.points[i], stroke.points[i + 1], paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DrawingPainter old) => true;
}

/// Audio tool: pick audio file, calls [onMusicSelected].
Future<void> pickAudioFile(
  BuildContext context, {
  required void Function(String? path) onMusicSelected,
}) async {
  final result = await FilePicker.platform.pickFiles(
    type: FileType.audio,
    allowMultiple: false,
  );
  if (!context.mounted) return;
  if (result == null || result.files.isEmpty) {
    onMusicSelected(null);
    return;
  }
  final path = result.files.single.path;
  onMusicSelected(path);
}

/// Voice tool: record then calls [onVoiceoverRecorded].
Future<void> showVoiceRecordSheet(
  BuildContext context, {
  required void Function(String? path, Duration? duration) onVoiceoverRecorded,
}) async {
  final permissionOutcome = await PermissionService.requestPermission(
    context,
    kind: AppPermissionKind.microphone,
    deniedRationale: PermissionService.defaultDeniedRationale(
      context,
      AppPermissionKind.microphone,
    ),
  );
  if (!context.mounted ||
      permissionOutcome != PermissionRequestOutcome.granted) {
    return;
  }

  final recorder = AudioRecorder();
  if (!context.mounted) return;
  final hasPermission = await recorder.hasPermission();
  if (!hasPermission && context.mounted) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(context.l10n.permissionMicrophoneRequired)),
    );
    recorder.dispose();
    return;
  }

  String? recordedPath;
  Duration? recordedDuration;
  if (!context.mounted) {
    recorder.dispose();
    return;
  }
  await showModalBottomSheet<void>(
    context: context,
    backgroundColor: const Color(0xFF2a2a2a),
    builder: (ctx) {
      return _VoiceRecordSheetContent(
        recorder: recorder,
        onUseRecording: (path, duration) {
          recordedPath = path;
          recordedDuration = duration;
          Navigator.pop(ctx);
        },
      );
    },
  );
  recorder.dispose();
  if (recordedPath != null) onVoiceoverRecorded(recordedPath, recordedDuration);
}

class _VoiceRecordSheetContent extends StatefulWidget {
  final AudioRecorder recorder;
  final void Function(String? path, Duration? duration) onUseRecording;

  const _VoiceRecordSheetContent({
    required this.recorder,
    required this.onUseRecording,
  });

  @override
  State<_VoiceRecordSheetContent> createState() =>
      _VoiceRecordSheetContentState();
}

class _VoiceRecordSheetContentState extends State<_VoiceRecordSheetContent> {
  bool _isRecording = false;
  String? _recordedPath;
  Duration _duration = Duration.zero;
  Timer? _timer;
  final List<double> _amplitudes = List.generate(35, (index) => 4.0);
  AudioPlayer? _previewPlayer;
  bool _isPlaying = false;

  @override
  void dispose() {
    _timer?.cancel();
    _previewPlayer?.dispose();
    super.dispose();
  }

  void _onTimer(Timer timer) {
    if (!mounted) return;
    setState(() {
      _duration += const Duration(milliseconds: 100);
    });

    // Update amplitudes for waveform animation
    _updateAmplitudes();
  }

  void _updateAmplitudes() {
    if (_isRecording) {
      widget.recorder.getAmplitude().then((amp) {
        if (!mounted) return;
        setState(() {
          _amplitudes.removeAt(0);
          double normalized = (amp.current + 40).clamp(0, 40) / 40.0;
          _amplitudes.add(4.0 + normalized * 36.0);
        });
      });
    } else if (_isPlaying) {
      setState(() {
        _amplitudes.removeAt(0);
        _amplitudes.add(4.0 + math.Random().nextDouble() * 20.0);
      });
    }
  }

  Future<void> _toggleRecording() async {
    if (_isRecording) {
      final path = await widget.recorder.stop();
      _timer?.cancel();
      setState(() {
        _isRecording = false;
        _recordedPath = path;
      });
    } else {
      // Clear previous recording
      if (_recordedPath != null) {
        try {
          File(_recordedPath!).deleteSync();
        } catch (_) {}
      }

      final dir = await getTemporaryDirectory();
      final path =
          '${dir.path}/vo_rec_${DateTime.now().millisecondsSinceEpoch}.m4a';

      await widget.recorder.start(
        const RecordConfig(
          encoder: AudioEncoder.aacLc,
          sampleRate: 44100,
          numChannels: 1,
          bitRate: 128000,
        ),
        path: path,
      );

      _timer = Timer.periodic(const Duration(milliseconds: 100), _onTimer);
      setState(() {
        _isRecording = true;
        _recordedPath = null;
        _duration = Duration.zero;
        _amplitudes.fillRange(0, _amplitudes.length, 4.0);
      });
    }
  }

  void _resetRecording() {
    if (_isRecording) return;
    setState(() {
      _recordedPath = null;
      _duration = Duration.zero;
      _amplitudes.fillRange(0, _amplitudes.length, 4.0);
    });
  }

  Future<void> _togglePreview() async {
    if (_recordedPath == null) return;

    if (_isPlaying) {
      await _previewPlayer?.stop();
      setState(() => _isPlaying = false);
    } else {
      _previewPlayer ??= AudioPlayer();
      await _previewPlayer!.setFilePath(_recordedPath!);
      setState(() => _isPlaying = true);
      _timer?.cancel();
      _timer = Timer.periodic(const Duration(milliseconds: 100), (t) {
        _updateAmplitudes();
      });
      _previewPlayer!.play().then((_) {
        if (mounted) {
          setState(() {
            _isPlaying = false;
            _timer?.cancel();
          });
        }
      });
    }
  }

  String _formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, "0");
    String twoDigitMinutes = twoDigits(duration.inMinutes.remainder(60));
    String twoDigitSeconds = twoDigits(duration.inSeconds.remainder(60));
    return "$twoDigitMinutes:$twoDigitSeconds";
  }

  @override
  Widget build(BuildContext context) {
    bool hasRecording = _recordedPath != null;

    return SafeArea(
      child: Container(
        constraints: const BoxConstraints(minHeight: 375, maxHeight: 375),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
        decoration: const BoxDecoration(
          color: Color(0xFF1E2122),
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(28),
            topRight: Radius.circular(28),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Handle
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 32),

            // Waveform and Controls
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                GestureDetector(
                  onTap: hasRecording ? _togglePreview : null,
                  child: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(
                        alpha: hasRecording ? 0.1 : 0.05,
                      ),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      _isPlaying ? Iconsax.pause : Iconsax.play,
                      color: hasRecording ? Colors.white : Colors.white38,
                      size: 20,
                    ),
                  ),
                ),

                Expanded(
                  child: SizedBox(
                    width: 148,
                    height: 96,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: _amplitudes.map((h) {
                        // Rescale h to the new 96px height area
                        // If h was max 40 in previous code, now it should be roughly max 80
                        double scaledH = h * 2.0;
                        return AnimatedContainer(
                          duration: const Duration(milliseconds: 100),
                          margin: const EdgeInsets.symmetric(horizontal: 1.5),
                          width: 2.5,
                          height: scaledH,
                          decoration: BoxDecoration(
                            color: (hasRecording || _isRecording)
                                ? const Color(0xFFFF6A2B)
                                : Colors.white10,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ),

                Text(
                  _formatDuration(_duration),
                  style: TextStyle(
                    color: (hasRecording || _isRecording)
                        ? Colors.white
                        : Colors.white38,
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    fontFamily: Theme.of(
                      context,
                    ).textTheme.titleLarge?.fontFamily,
                    height: 1.5,
                    letterSpacing: 20 * 0.01,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 27),

            // Microphone Button
            GestureDetector(
              onTap: _toggleRecording,
              child: Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  color: const Color(0xFFFF6A2B), // Using the specific orange
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: Colors.black.withValues(alpha: 0.2),
                    width: 6,
                  ),
                  boxShadow: _isRecording
                      ? [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.2),
                            spreadRadius: 2,
                            blurRadius: 4,
                          ),
                        ]
                      : null,
                ),
                child: Center(
                  child: Icon(
                    _isRecording ? Iconsax.pause : Iconsax.microphone_2,
                    color: Colors.white,
                    size: 28,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 27),

            // Bottom Buttons
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 350),
              transitionBuilder: (Widget child, Animation<double> animation) {
                return FadeTransition(
                  opacity: animation,
                  child: SlideTransition(
                    position:
                        Tween<Offset>(
                          begin: const Offset(0, 0.2),
                          end: Offset.zero,
                        ).animate(
                          CurvedAnimation(
                            parent: animation,
                            curve: Curves.easeOutCubic,
                          ),
                        ),
                    child: child,
                  ),
                );
              },
              child: Row(
                key: const ValueKey('bottom_buttons_always_on'),
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Expanded(
                    child: SizedBox(
                      height: 54,
                      child: TextButton(
                        onPressed: hasRecording ? _resetRecording : null,
                        style: TextButton.styleFrom(
                          backgroundColor: const Color(
                            0xFFD1D1D1,
                          ).withValues(alpha: hasRecording ? 1.0 : 0.5),
                          foregroundColor: const Color(
                            0xFF212529,
                          ).withValues(alpha: hasRecording ? 1.0 : 0.4),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(28),
                          ),
                        ),
                        child: Text(
                          context.l10n.redo,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: SizedBox(
                      height: 54,
                      child: TextButton(
                        onPressed: hasRecording
                            ? () => widget.onUseRecording(
                                _recordedPath!,
                                _duration,
                              )
                            : null,
                        style: TextButton.styleFrom(
                          backgroundColor: hasRecording
                              ? const Color(0xFFFF6A2B)
                              : const Color(0xFFD1D1D1).withValues(alpha: 0.5),
                          foregroundColor: hasRecording
                              ? Colors.white
                              : const Color(0xFF212529).withValues(alpha: 0.4),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(28),
                          ),
                        ),
                        child: Text(
                          context.l10n.useRecording,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Adj tool: brightness/contrast sliders with live preview and apply/cancel.
Future<void> showAdjSheet(
  BuildContext context, {
  required double initialBrightness,
  required double initialContrast,
  required void Function(double brightness, double contrast)
  onAdjPreviewChanged,
  required void Function(double brightness, double contrast) onAdjCommitted,
  required void Function(double brightness, double contrast) onAdjCancelled,
}) async {
  double brightness = initialBrightness;
  double contrast = initialContrast;
  var didApply = false;

  if (!context.mounted) return;
  await showModalBottomSheet<void>(
    context: context,
    backgroundColor: const Color(0xFF2a2a2a),
    isDismissible: true,
    enableDrag: true,
    builder: (ctx) {
      return StatefulBuilder(
        builder: (context, setModalState) {
          return SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    context.l10n.adjust,
                    style: const TextStyle(color: Colors.white, fontSize: 18),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    context.l10n.brightness,
                    style: const TextStyle(color: Colors.white70, fontSize: 12),
                  ),
                  Slider(
                    value: brightness,
                    min: -1,
                    max: 1,
                    onChanged: (v) {
                      setModalState(() => brightness = v);
                      onAdjPreviewChanged(brightness, contrast);
                    },
                    activeColor: Colors.white70,
                  ),
                  Text(
                    context.l10n.contrast,
                    style: const TextStyle(color: Colors.white70, fontSize: 12),
                  ),
                  Slider(
                    value: contrast,
                    min: 0.5,
                    max: 2,
                    onChanged: (v) {
                      setModalState(() => contrast = v);
                      onAdjPreviewChanged(brightness, contrast);
                    },
                    activeColor: Colors.white70,
                  ),
                  const SizedBox(height: 8),
                  FilledButton(
                    onPressed: () {
                      didApply = true;
                      onAdjCommitted(brightness, contrast);
                      Navigator.pop(ctx);
                    },
                    child: Text(context.l10n.apply),
                  ),
                ],
              ),
            ),
          );
        },
      );
    },
  );
  if (!didApply) {
    onAdjCancelled(initialBrightness, initialContrast);
  }
}

class _FilterPreviewThumbnail extends StatelessWidget {
  final String thumbnailPath;
  final String filterId;

  const _FilterPreviewThumbnail({
    required this.thumbnailPath,
    required this.filterId,
  });

  @override
  Widget build(BuildContext context) {
    return ColorFiltered(
      colorFilter: _getColorFilter(filterId),
      child: Image.file(
        File(thumbnailPath),
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => const SizedBox.shrink(),
      ),
    );
  }

  ColorFilter _getColorFilter(String id) {
    switch (id) {
      case 'vintage':
        return const ColorFilter.matrix([
          0.9,
          0.05,
          0.05,
          0,
          20,
          0.05,
          0.9,
          0.05,
          0,
          20,
          0.05,
          0.05,
          0.9,
          0,
          20,
          0,
          0,
          0,
          1,
          0,
        ]);
      case 'bw':
        return const ColorFilter.matrix([
          0.2126,
          0.7152,
          0.0722,
          0,
          0,
          0.2126,
          0.7152,
          0.0722,
          0,
          0,
          0.2126,
          0.7152,
          0.0722,
          0,
          0,
          0,
          0,
          0,
          1,
          0,
        ]);
      case 'vivid':
        return const ColorFilter.matrix([
          1.2,
          0,
          0,
          0,
          0,
          0,
          1.2,
          0,
          0,
          0,
          0,
          0,
          1.2,
          0,
          0,
          0,
          0,
          0,
          1,
          0,
        ]);
      case 'warm':
        return const ColorFilter.matrix([
          1.1,
          0.05,
          0,
          0,
          0,
          0.05,
          1.0,
          0,
          0,
          0,
          0,
          0,
          0.9,
          0,
          0,
          0,
          0,
          0,
          1,
          0,
        ]);
      case 'cool':
        return const ColorFilter.matrix([
          0.9,
          0,
          0.05,
          0,
          0,
          0,
          1.0,
          0.05,
          0,
          0,
          0.05,
          0.05,
          1.1,
          0,
          0,
          0,
          0,
          0,
          1,
          0,
        ]);
      default:
        return const ColorFilter.mode(Colors.transparent, BlendMode.multiply);
    }
  }
}
