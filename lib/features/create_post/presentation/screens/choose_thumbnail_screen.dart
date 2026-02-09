import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:photo_manager/photo_manager.dart';
import 'package:pro_video_editor/pro_video_editor.dart' as pve;

import '../../../../core/constants/app_colors.dart';
import '../../../../core/router/app_router.dart';
import '../../domain/entities/post_metadata.dart';
import '../providers/video_export_provider.dart';
import '../providers/create_post_draft_provider.dart';

class ChooseThumbnailScreen extends ConsumerStatefulWidget {
  final AssetEntity asset;
  final bool isTask;

  const ChooseThumbnailScreen({
    super.key,
    required this.asset,
    this.isTask = false,
  });

  @override
  ConsumerState<ChooseThumbnailScreen> createState() =>
      _ChooseThumbnailScreenState();
}

class _ChooseThumbnailScreenState extends ConsumerState<ChooseThumbnailScreen> {
  bool _isGenerating = false;
  List<Uint8List> _thumbs = [];
  List<Duration> _timestamps = [];
  int _selectedIndex = 0;
  File? _selectedThumbFile;
  String? _thumbSourcePath;

  @override
  void initState() {
    super.initState();
    // We generate thumbnails once export output exists (so covers match final edited video).
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ref
          .read(createPostDraftProvider.notifier)
          .ensureDraft(asset: widget.asset, isTask: widget.isTask);

      final draft = ref.read(createPostDraftProvider);
      final existing = draft.selectedThumbnailFile;
      if (existing != null && existing.existsSync()) {
        setState(() => _selectedThumbFile = existing);
      }

      _maybeGenerate();
    });
  }

  Future<void> _maybeGenerate() async {
    final export = ref.read(videoExportProvider);
    final processed = export.processedFile;
    if (processed == null) return;
    if (_thumbSourcePath == processed.path && _thumbs.isNotEmpty) return;
    await _generateFromFile(processed);
  }

  Future<void> _generateFromFile(File file) async {
    if (!mounted) return;
    setState(() => _isGenerating = true);
    try {
      final video = pve.EditorVideo.file(file);
      final meta = await pve.ProVideoEditor.instance.getMetadata(video);
      final totalMs = meta.duration.inMilliseconds;
      if (totalMs <= 0) return;

      final timestamps = List.generate(10, (i) {
        return Duration(milliseconds: (totalMs * (i + 0.1) / 10.5).toInt());
      });

      final thumbs = await pve.ProVideoEditor.instance.getThumbnails(
        pve.ThumbnailConfigs(
          video: video,
          // Generate "strip" thumbnails at a modest resolution for performance.
          // The final chosen cover is rendered separately at higher resolution.
          outputSize: const Size(180, 320), // ~9:16
          timestamps: timestamps,
        ),
      );

      if (!mounted) return;
      setState(() {
        _thumbs = thumbs;
        _timestamps = timestamps;
        _selectedIndex = 0;
        _thumbSourcePath = file.path;
      });

      if (_thumbs.isNotEmpty) {
        await _persistSelected(0);
      }
    } catch (e) {
      debugPrint('Failed to generate thumbnails: $e');
    } finally {
      if (mounted) setState(() => _isGenerating = false);
    }
  }

  Future<void> _persistSelected(int index) async {
    if (index < 0 || index >= _thumbs.length) return;
    if (_thumbSourcePath == null) return;
    if (index >= _timestamps.length) return;

    // Render a higher-resolution cover for upload + crisp preview.
    final export = ref.read(videoExportProvider);
    final processed = export.processedFile;
    if (processed == null) return;

    final hiResBytes = await _renderCoverBytes(
      processed,
      _timestamps[index],
    );
    if (hiResBytes == null || hiResBytes.isEmpty) return;

    final dir = await getTemporaryDirectory();
    final out = File(
      '${dir.path}/cover_${DateTime.now().millisecondsSinceEpoch}.png',
    );
    await out.writeAsBytes(hiResBytes, flush: true);
    if (!mounted) return;
    setState(() {
      _selectedIndex = index;
      _selectedThumbFile = out;
    });
    ref.read(createPostDraftProvider.notifier).setSelectedThumbnail(out);
  }

  Future<Uint8List?> _renderCoverBytes(File file, Duration timestamp) async {
    try {
      final video = pve.EditorVideo.file(file);
      final thumbs = await pve.ProVideoEditor.instance.getThumbnails(
        pve.ThumbnailConfigs(
          video: video,
          // Industry standard reel cover resolution: 9:16 at 1080x1920.
          // Note: this is used for the saved cover file (upload + crisp preview).
          outputSize: const Size(1080, 1920),
          timestamps: [timestamp],
        ),
      );
      if (thumbs.isEmpty) return null;
      return thumbs.first;
    } catch (_) {
      return null;
    }
  }

  Future<void> _editVideo() async {
    // Invalidate export + selected cover, but keep details (description/location).
    await ref
        .read(createPostDraftProvider.notifier)
        .cleanupMediaOutputsButKeepDetails();
    if (!mounted) return;
    context.go(
      AppRoutes.editPost,
      extra: {'asset': widget.asset, 'isTask': widget.isTask},
    );
  }

  Future<void> _backToEditorCleanup() async {
    // User is navigating backwards in the flow: stop/cleanup export outputs so
    // we don't keep rendering or keep temp artifacts around.
    await ref
        .read(createPostDraftProvider.notifier)
        .cleanupMediaOutputsButKeepDetails();
    if (!mounted) return;
    Navigator.of(context).pop();
  }

  void _next() {
    final export = ref.read(videoExportProvider);
    final processed = export.processedFile;
    if (processed == null) return;

    final metadata = VideoEditMetadata(
      asset: widget.asset,
      processedFile: processed,
      thumbnailFile: _selectedThumbFile,
    );

    context.push(
      AppRoutes.newJobPost,
      extra: {'extra': metadata, 'isTask': widget.isTask},
    );
  }

  @override
  Widget build(BuildContext context) {
    final export = ref.watch(videoExportProvider);
    ref.listen(videoExportProvider, (previous, next) {
      if (previous?.processedFile?.path != next.processedFile?.path) {
        _maybeGenerate();
      }
    });

    final canContinue =
        export.processedFile != null && _selectedThumbFile != null;

    const overlay = SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      statusBarBrightness: Brightness.dark, // iOS
      systemNavigationBarColor: Colors.black,
      systemNavigationBarIconBrightness: Brightness.light,
    );

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: overlay,
      child: PopScope(
        canPop: false,
        onPopInvokedWithResult: (didPop, result) {
          if (didPop) return;
          _backToEditorCleanup();
        },
        child: Scaffold(
        backgroundColor: Colors.black,
        appBar: AppBar(
          backgroundColor: Colors.black,
          foregroundColor: Colors.white,
          iconTheme: const IconThemeData(color: Colors.white),
          title: const Text('Choose cover'),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.white),
            onPressed: _backToEditorCleanup,
          ),
          actions: [
            TextButton(
              onPressed: _editVideo,
              child: const Text(
                'Edit video',
                style: TextStyle(color: Colors.white),
              ),
            ),
          ],
        ),
        body: SafeArea(
          child: Column(
            children: [
            if (export.isExporting) ...[
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Exporting your video…',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(999),
                      child: LinearProgressIndicator(
                        value: export.progress.clamp(0.0, 1.0),
                        minHeight: 6,
                        backgroundColor: Colors.white12,
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${(export.progress * 100).toStringAsFixed(0)}%',
                      style: const TextStyle(color: Colors.white70),
                    ),
                  ],
                ),
              ),
            ],
            if (export.error != null)
              Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  export.error!,
                  style: const TextStyle(color: Colors.redAccent),
                ),
              ),
            Expanded(
              child: Center(
                child: _isGenerating
                    ? const CircularProgressIndicator(color: AppColors.primary)
                    : (_thumbs.isEmpty
                          ? const Text(
                              'Waiting for export…',
                              style: TextStyle(color: Colors.white70),
                            )
                          : Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Container(
                                  width: 220,
                                  height: 320,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(24),
                                    border: Border.all(color: Colors.white12),
                                  ),
                                  clipBehavior: Clip.antiAlias,
                                  child: _selectedThumbFile != null
                                      ? Image.file(
                                          _selectedThumbFile!,
                                          fit: BoxFit.cover,
                                        )
                                      : Image.memory(
                                          _thumbs[_selectedIndex],
                                          fit: BoxFit.cover,
                                        ),
                                ),
                                const SizedBox(height: 18),
                                SizedBox(
                                  height: 80,
                                  child: ListView.separated(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 16,
                                    ),
                                    scrollDirection: Axis.horizontal,
                                    itemCount: _thumbs.length,
                                    separatorBuilder: (_, __) =>
                                        const SizedBox(width: 10),
                                    itemBuilder: (context, i) {
                                      final selected = i == _selectedIndex;
                                      return GestureDetector(
                                        onTap: () => _persistSelected(i),
                                        child: Container(
                                          width: 72,
                                          height: 72,
                                          decoration: BoxDecoration(
                                            borderRadius: BorderRadius.circular(
                                              12,
                                            ),
                                            border: Border.all(
                                              color: selected
                                                  ? AppColors.primary
                                                  : Colors.white12,
                                              width: selected ? 2 : 1,
                                            ),
                                          ),
                                          clipBehavior: Clip.antiAlias,
                                          child: Image.memory(
                                            _thumbs[i],
                                            fit: BoxFit.cover,
                                          ),
                                        ),
                                      );
                                    },
                                  ),
                                ),
                              ],
                            )),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: canContinue ? _next : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    disabledBackgroundColor: Colors.white12,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: const Text('Next'),
                ),
              ),
            ),
            ],
          ),
        ),
      ),
      ),
    );
  }
}
