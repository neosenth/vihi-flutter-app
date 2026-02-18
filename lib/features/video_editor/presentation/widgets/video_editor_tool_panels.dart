import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/rendering.dart';
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';
import 'package:uuid/uuid.dart';

import '../utils/text_overlay_measure.dart';
import '../utils/video_editor_text_style.dart';
import '../../domain/editor_audio_provider.dart';
import '../../domain/overlay_layer.dart';
import 'overlay_rasterizer.dart';

/// Maximum characters for a single text overlay layer.
const int maxOverlayTextLength = 1000;

/// Text style presets for the text tool sheet.
const List<({String id, String label})> kTextStylePresets = [
  (id: 'none', label: 'None'),
  (id: 'hardShadow', label: 'Hard Shadow'),
  (id: 'neon', label: 'Neon'),
  (id: 'shimmer', label: 'Shimmer'),
  (id: 'halo', label: 'Halo'),
  (id: 'blockOffset', label: 'Block Offset'),
];

/// Text tool: bottom sheet with text field, font size, color, font. On confirm calls [onAddTextLayer].
Future<void> showTextToolSheet(
  BuildContext context, {
  required void Function(TextLayer layer) onAddTextLayer,
}) async {
  String text = '';
  double fontSize = 24;
  int color = 0xFFFFFFFF;
  String? fontFamily = kTextOverlayFonts.first.fontFamily;
  String? stylePresetId = kTextStylePresets.first.id;
  final colors = [
    0xFFFFFFFF,
    0xFFFF0000,
    0xFF00FF00,
    0xFF0000FF,
    0xFFFFFF00,
    0xFFFF00FF,
    0xFF000000,
  ];

  if (!context.mounted) return;
  await showModalBottomSheet<void>(
    context: context,
    backgroundColor: const Color(0xFF2a2a2a),
    isScrollControlled: true,
    builder: (ctx) {
      return StatefulBuilder(
        builder: (context, setModalState) {
          return Padding(
            padding: EdgeInsets.only(
              bottom: MediaQuery.of(context).viewInsets.bottom,
            ),
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextField(
                      autofocus: true,
                      style: const TextStyle(color: Colors.white, fontSize: 18),
                      decoration: const InputDecoration(
                        hintText: 'Enter text',
                        hintStyle: TextStyle(color: Colors.white54),
                        border: OutlineInputBorder(),
                        counterText: '',
                      ),
                      maxLength: maxOverlayTextLength,
                      onChanged: (v) => text = v,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Size',
                      style: TextStyle(color: Colors.white70, fontSize: 12),
                    ),
                    Slider(
                      value: fontSize,
                      min: 12,
                      max: 72,
                      onChanged: (v) => setModalState(() => fontSize = v),
                      activeColor: Colors.white70,
                    ),
                    Text(
                      'Color',
                      style: TextStyle(color: Colors.white70, fontSize: 12),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: colors.map((c) {
                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: GestureDetector(
                            onTap: () => setModalState(() => color = c),
                            child: Container(
                              width: 32,
                              height: 32,
                              decoration: BoxDecoration(
                                color: Color(c),
                                shape: BoxShape.circle,
                                border: color == c
                                    ? Border.all(color: Colors.white, width: 3)
                                    : null,
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Style',
                      style: TextStyle(color: Colors.white70, fontSize: 12),
                    ),
                    const SizedBox(height: 6),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: kTextStylePresets.map((p) {
                          final isSelected = stylePresetId == p.id;
                          return Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: GestureDetector(
                              onTap: () =>
                                  setModalState(() => stylePresetId = p.id),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 8,
                                ),
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? Colors.white24
                                      : Colors.white10,
                                  borderRadius: BorderRadius.circular(8),
                                  border: isSelected
                                      ? Border.all(
                                          color: Colors.white70,
                                          width: 1.5,
                                        )
                                      : null,
                                ),
                                child: Text(
                                  p.label,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 13,
                                  ),
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Font',
                      style: TextStyle(color: Colors.white70, fontSize: 12),
                    ),
                    const SizedBox(height: 6),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: kTextOverlayFonts.map((f) {
                          final isSelected = fontFamily == f.fontFamily;
                          return Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: GestureDetector(
                              onTap: () => setModalState(
                                () => fontFamily = f.fontFamily,
                              ),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 8,
                                ),
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? Colors.white24
                                      : Colors.white10,
                                  borderRadius: BorderRadius.circular(8),
                                  border: isSelected
                                      ? Border.all(
                                          color: Colors.white70,
                                          width: 1.5,
                                        )
                                      : null,
                                ),
                                child: Text(
                                  f.label,
                                  style: getOverlayTextStyle(
                                    f.fontFamily,
                                    14,
                                    Colors.white,
                                  ),
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Row(
                      children: [
                        TextButton(
                          onPressed: () => Navigator.pop(ctx),
                          child: const Text(
                            'Cancel',
                            style: TextStyle(color: Colors.white70),
                          ),
                        ),
                        const Spacer(),
                        FilledButton(
                          onPressed: () {
                            final t = text.trim();
                            if (t.isEmpty) return;
                            if (t.length > maxOverlayTextLength) return;
                            final id = const Uuid().v4();
                            const position = Offset(40, 200);
                            final size = measureTextOverlaySize(
                              t,
                              fontSize,
                              color,
                              fontFamily,
                              stylePresetId,
                            );
                            final width = size.width.clamp(
                              48.0,
                              logicalPreviewWidth - position.dx,
                            );
                            final height = size.height.clamp(
                              24.0,
                              logicalPreviewHeight - position.dy,
                            );
                            final rect = Rect.fromLTWH(
                              position.dx,
                              position.dy,
                              width,
                              height,
                            );
                            final layer = TextLayer(
                              id: id,
                              position: position,
                              rect: rect,
                              text: t,
                              fontSize: fontSize,
                              color: color,
                              fontFamily: fontFamily,
                              stylePresetId: stylePresetId,
                            );
                            Navigator.pop(ctx);
                            WidgetsBinding.instance.addPostFrameCallback((_) {
                              onAddTextLayer(layer);
                            });
                          },
                          child: const Text('Add'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      );
    },
  );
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
            const Text(
              'Edit',
              style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 16),
            ListTile(
              leading: const Icon(Icons.content_cut, color: Colors.white70),
              title: const Text('Trim', style: TextStyle(color: Colors.white)),
              subtitle: const Text(
                'Drag the handles on the timeline',
                style: TextStyle(color: Colors.white54, fontSize: 12),
              ),
              onTap: () => Navigator.pop(ctx),
            ),
            ListTile(
              leading: const Icon(Icons.video_file, color: Colors.white70),
              title: const Text(
                'Replace video',
                style: TextStyle(color: Colors.white),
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
  const FilterPreset({required this.id, required this.label});
  final String id;
  final String label;
}

/// Built-in filter presets (identity, vintage, B&W, etc.).
const List<FilterPreset> kFilterPresets = [
  FilterPreset(id: 'none', label: 'None'),
  FilterPreset(id: 'vintage', label: 'Vintage'),
  FilterPreset(id: 'bw', label: 'B&W'),
  FilterPreset(id: 'vivid', label: 'Vivid'),
  FilterPreset(id: 'warm', label: 'Warm'),
  FilterPreset(id: 'cool', label: 'Cool'),
];

/// Filters tool: bottom sheet with filter grid. Calls [onFilterSelected] with filter id or null for none.
Future<void> showFiltersSheet(
  BuildContext context, {
  required String? currentFilterId,
  required void Function(String? filterId) onFilterSelected,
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
            const Padding(
              padding: EdgeInsets.all(16),
              child: Text(
                'Filters',
                style: TextStyle(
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
                  return Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: () {
                        Navigator.pop(ctx);
                        onFilterSelected(
                          preset.id == 'none' ? null : preset.id,
                        );
                      },
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.white12,
                          borderRadius: BorderRadius.circular(12),
                          border: isSelected
                              ? Border.all(color: Colors.white, width: 2)
                              : null,
                        ),
                        child: Center(
                          child: Text(
                            preset.label,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 14,
                            ),
                          ),
                        ),
                      ),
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
  required void Function(String? path) onVoiceoverRecorded,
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
            const Text(
              'Explore audio',
              style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 16),
            if (audioProvider != null)
              ListTile(
                leading: const Icon(Icons.library_music, color: Colors.white70),
                title: const Text(
                  'Music library',
                  style: TextStyle(color: Colors.white),
                ),
                subtitle: const Text(
                  'Browse royalty-free tracks',
                  style: TextStyle(color: Colors.white54, fontSize: 12),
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
              title: const Text(
                'Your device',
                style: TextStyle(color: Colors.white),
              ),
              subtitle: const Text(
                'Pick from your device',
                style: TextStyle(color: Colors.white54, fontSize: 12),
              ),
              onTap: () async {
                Navigator.pop(ctx);
                await pickAudioFile(context, onMusicSelected: onMusicSelected);
              },
            ),
            ListTile(
              leading: const Icon(Icons.mic, color: Colors.white70),
              title: const Text(
                'Record voiceover',
                style: TextStyle(color: Colors.white),
              ),
              subtitle: const Text(
                'Record your own narration',
                style: TextStyle(color: Colors.white54, fontSize: 12),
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
            const Padding(
              padding: EdgeInsets.all(16),
              child: Text(
                'Music library',
                style: TextStyle(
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
                      style: const TextStyle(color: Colors.white),
                    ),
                    subtitle: track.artist != null || track.duration != null
                        ? Text(
                            [
                              track.artist,
                              track.duration,
                            ].whereType<String>().join(' • '),
                            style: const TextStyle(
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
            const SizedBox(height: 8),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.white24,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: TextField(
                decoration: InputDecoration(
                  hintText: 'Search',
                  hintStyle: const TextStyle(color: Colors.white54),
                  prefixIcon: const Icon(Icons.search, color: Colors.white54),
                  filled: true,
                  fillColor: Colors.white12,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                style: const TextStyle(color: Colors.white),
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: ListView(
                controller: scrollController,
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
                  Material(
                    color: Colors.white12,
                    borderRadius: BorderRadius.circular(12),
                    child: InkWell(
                      onTap: () async {
                        Navigator.pop(ctx);
                        await _pickStickerFromDevice(ctx, onAddStickerLayer);
                      },
                      borderRadius: BorderRadius.circular(12),
                      child: const Padding(
                        padding: EdgeInsets.all(24),
                        child: Row(
                          children: [
                            Icon(
                              Icons.photo_library,
                              color: Colors.white70,
                              size: 32,
                            ),
                            SizedBox(width: 16),
                            Text(
                              'Pick from device',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                              ),
                            ),
                          ],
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
    return Material(
      color: Colors.white12,
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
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
            return const Center(
              child: Icon(Icons.image, color: Colors.white38),
            );
          },
        ),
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
  await Navigator.of(context).push<void>(
    MaterialPageRoute(
      builder: (ctx) => _DrawingCanvasScreen(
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
    ),
  );
}

class _DrawingCanvasScreen extends StatefulWidget {
  final void Function(String imagePath, Rect rect) onDone;

  const _DrawingCanvasScreen({required this.onDone});

  @override
  State<_DrawingCanvasScreen> createState() => _DrawingCanvasScreenState();
}

class _DrawingCanvasScreenState extends State<_DrawingCanvasScreen> {
  final List<List<Offset>> _strokes = [];
  final GlobalKey _repaintKey = GlobalKey();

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
      final w = image.width.toDouble();
      final h = image.height.toDouble();
      if (mounted) {
        widget.onDone(path, Rect.fromLTWH(0, 0, w, h));
        Navigator.of(context).pop();
      }
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text('Draw', style: TextStyle(color: Colors.white)),
        backgroundColor: Colors.black,
        actions: [
          TextButton(
            onPressed: _strokes.isEmpty ? null : _captureAndDone,
            child: const Text('Done', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final w = constraints.maxWidth;
          final h = constraints.maxHeight;
          return RepaintBoundary(
            key: _repaintKey,
            child: SizedBox(
              width: w,
              height: h,
              child: GestureDetector(
                onPanStart: (d) {
                  setState(() {
                    _strokes.add([d.localPosition]);
                  });
                },
                onPanUpdate: (d) {
                  setState(() {
                    _strokes.last.add(d.localPosition);
                  });
                },
                child: CustomPaint(
                  size: Size(w, h),
                  painter: _DrawingPainter(strokes: _strokes),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _DrawingPainter extends CustomPainter {
  final List<List<Offset>> strokes;

  _DrawingPainter({required this.strokes});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    for (final stroke in strokes) {
      if (stroke.length < 2) continue;
      for (int i = 0; i < stroke.length - 1; i++) {
        canvas.drawLine(stroke[i], stroke[i + 1], paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DrawingPainter old) => old.strokes != strokes;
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
  required void Function(String? path) onVoiceoverRecorded,
}) async {
  final recorder = AudioRecorder();
  if (!context.mounted) return;
  final hasPermission = await recorder.hasPermission();
  if (!hasPermission && context.mounted) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Microphone permission required')),
    );
    recorder.dispose();
    return;
  }

  String? recordedPath;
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
        onUseRecording: (path) {
          recordedPath = path;
          Navigator.pop(ctx);
        },
      );
    },
  );
  recorder.dispose();
  if (recordedPath != null) onVoiceoverRecorded(recordedPath);
}

class _VoiceRecordSheetContent extends StatefulWidget {
  final AudioRecorder recorder;
  final void Function(String? path) onUseRecording;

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
  String? _path;

  Future<void> _toggleRecord() async {
    if (_isRecording) {
      _path = await widget.recorder.stop();
      setState(() => _isRecording = false);
    } else {
      final dir = await getTemporaryDirectory();
      final p =
          '${dir.path}/voiceover_${DateTime.now().millisecondsSinceEpoch}.m4a';
      await widget.recorder.start(const RecordConfig(), path: p);
      setState(() => _isRecording = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Record voiceover',
              style: TextStyle(color: Colors.white, fontSize: 18),
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _toggleRecord,
              child: Text(_isRecording ? 'Stop' : 'Record'),
            ),
            if (_path != null) ...[
              const SizedBox(height: 16),
              Text(
                'Recording saved',
                style: TextStyle(color: Colors.white70, fontSize: 14),
              ),
              const SizedBox(height: 8),
              FilledButton(
                onPressed: () => widget.onUseRecording(_path),
                child: const Text('Use recording'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Adj tool: brightness/contrast sliders. Calls [onAdjChanged].
Future<void> showAdjSheet(
  BuildContext context, {
  required double initialBrightness,
  required double initialContrast,
  required void Function(double brightness, double contrast) onAdjChanged,
}) async {
  double brightness = initialBrightness;
  double contrast = initialContrast;

  if (!context.mounted) return;
  await showModalBottomSheet<void>(
    context: context,
    backgroundColor: const Color(0xFF2a2a2a),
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
                  const Text(
                    'Adjust',
                    style: TextStyle(color: Colors.white, fontSize: 18),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Brightness',
                    style: TextStyle(color: Colors.white70, fontSize: 12),
                  ),
                  Slider(
                    value: brightness,
                    min: -1,
                    max: 1,
                    onChanged: (v) => setModalState(() => brightness = v),
                    activeColor: Colors.white70,
                  ),
                  Text(
                    'Contrast',
                    style: TextStyle(color: Colors.white70, fontSize: 12),
                  ),
                  Slider(
                    value: contrast,
                    min: 0.5,
                    max: 2,
                    onChanged: (v) => setModalState(() => contrast = v),
                    activeColor: Colors.white70,
                  ),
                  const SizedBox(height: 8),
                  FilledButton(
                    onPressed: () {
                      onAdjChanged(brightness, contrast);
                      Navigator.pop(ctx);
                    },
                    child: const Text('Apply'),
                  ),
                ],
              ),
            ),
          );
        },
      );
    },
  );
}
