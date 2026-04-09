import 'dart:io';
import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:photo_manager/photo_manager.dart';
import 'package:video_thumbnail/video_thumbnail.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/services/shutdown_aware_video_controller.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/post_metadata.dart';
import '../../domain/entities/create_post_flow.dart';
import '../providers/video_export_provider.dart';
import '../providers/create_post_draft_provider.dart';

class ChooseThumbnailScreen extends ConsumerStatefulWidget {
  const ChooseThumbnailScreen({super.key, required this.args});

  final PostThumbnailRouteArgs args;

  AssetEntity get asset => args.asset;
  PostFlowKind get flowKind => args.flowKind;
  bool get isTask => flowKind.isGig;

  /// When true, opened from description page "Change cover"; primary action is Done (pop) not Next (go to submit).
  bool get fromDescription => args.fromDescription;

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

  static const int _coverTargetW = 1080;
  static const int _coverTargetH = 1920;
  int _coverGeneration = 0;
  List<File?> _preGeneratedCovers = const [];

  @override
  void dispose() {
    _invalidatePreGeneratedCovers();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    // We generate thumbnails once export output exists (so covers match final edited video).
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ref
          .read(createPostDraftProvider.notifier)
          .ensureDraft(asset: widget.asset, flowKind: widget.flowKind);

      final draft = ref.read(createPostDraftProvider);
      final existing = draft.selectedThumbnailFile;
      if (existing != null && existing.existsSync()) {
        setState(() => _selectedThumbFile = existing);
      }

      _maybeGenerate();
    });
  }

  Future<void> _maybeGenerate() async {
    final draft = ref.read(createPostDraftProvider);
    final compositionThumbs = draft.compositionThumbnails;
    if (compositionThumbs != null && compositionThumbs.isNotEmpty) {
      if (_thumbSourcePath == 'composition' && _thumbs.isNotEmpty) return;
      await _applyCompositionThumbnails(compositionThumbs);
      return;
    }
    final export = ref.read(videoExportProvider);
    final processed = export.processedFile;
    if (processed == null) return;
    if (_thumbSourcePath == processed.path && _thumbs.isNotEmpty) return;
    await _generateFromFile(processed);
  }

  Future<void> _applyCompositionThumbnails(List<File> files) async {
    if (!mounted) return;
    setState(() => _isGenerating = true);
    try {
      final thumbs = <Uint8List>[];
      for (final f in files) {
        if (!f.existsSync()) continue;
        thumbs.add(await f.readAsBytes());
      }
      if (!mounted || thumbs.isEmpty) return;
      final draft = ref.read(createPostDraftProvider);
      final existing = draft.selectedThumbnailFile;
      int selectedIndex = 0;
      if (existing != null && existing.existsSync()) {
        final idx = files.indexWhere((f) => f.path == existing.path);
        if (idx >= 0) selectedIndex = idx;
      }
      _invalidatePreGeneratedCovers();
      setState(() {
        _thumbs = thumbs;
        _timestamps = List.generate(thumbs.length, (_) => Duration.zero);
        _selectedIndex = selectedIndex;
        _thumbSourcePath = 'composition';
        _preGeneratedCovers = List<File?>.from(files);
        _selectedThumbFile = files[selectedIndex];
      });
      await _persistSelected(selectedIndex);
    } finally {
      if (mounted) setState(() => _isGenerating = false);
    }
  }

  void _clearCoverSelectionUIState() {
    _invalidatePreGeneratedCovers();
    if (!mounted) return;
    setState(() {
      _isGenerating = false;
      _thumbs = [];
      _timestamps = [];
      _selectedIndex = 0;
      _selectedThumbFile = null;
      _thumbSourcePath = null;
      _preGeneratedCovers = const [];
    });
    // Keep draft consistent: while export is running, there is no valid cover yet.
    ref.read(createPostDraftProvider.notifier).clearSelectedThumbnail();
  }

  void _invalidatePreGeneratedCovers() {
    // Bump generation so any in-flight background work becomes stale.
    _coverGeneration++;
    // Composition thumbnails are owned by draft; do not delete.
    if (_thumbSourcePath == 'composition') {
      _preGeneratedCovers = const [];
      return;
    }
    // Do NOT delete selected thumb here; it may be needed by the next screen.
    // We only delete unused pre-generated covers.
    for (final f in _preGeneratedCovers) {
      if (f == null) continue;
      if (_selectedThumbFile != null && f.path == _selectedThumbFile!.path) {
        continue;
      }
      try {
        if (f.existsSync()) {
          f.deleteSync();
        }
      } catch (_) {
        // Best-effort cleanup.
      }
    }
    _preGeneratedCovers = const [];
  }

  void _prunePreGeneratedCoversKeepSelected() {
    // Keep the selected cover file (it will be uploaded + shown on next screen),
    // but delete the rest to avoid accumulating large temp images.
    for (final f in _preGeneratedCovers) {
      if (f == null) continue;
      if (_selectedThumbFile != null && f.path == _selectedThumbFile!.path) {
        continue;
      }
      try {
        if (f.existsSync()) {
          f.deleteSync();
        }
      } catch (_) {}
    }
    _preGeneratedCovers = const [];
  }

  Future<void> _generateFromFile(File file) async {
    if (!mounted) return;
    setState(() => _isGenerating = true);
    try {
      final controller = createShutdownAwareFileVideoController(file);
      final initialized = await initializeShutdownAwareVideoController(
        controller,
      );
      if (!initialized) {
        await disposeShutdownAwareVideoController(
          controller,
          pauseFirst: false,
        );
        return;
      }
      final totalMs = controller.value.duration.inMilliseconds;
      await disposeShutdownAwareVideoController(controller, pauseFirst: false);
      if (totalMs <= 0) return;

      final timestamps = List.generate(10, (i) {
        return Duration(milliseconds: (totalMs * (i + 0.1) / 10.5).toInt());
      });

      final thumbs = <Uint8List>[];
      for (final ts in timestamps) {
        if (!mounted) return;
        final data = await VideoThumbnail.thumbnailData(
          video: file.path,
          imageFormat: ImageFormat.JPEG,
          maxWidth: 180,
          quality: 75,
          timeMs: ts.inMilliseconds,
        );
        if (data != null) thumbs.add(data);
      }

      if (!mounted || thumbs.isEmpty) return;
      _invalidatePreGeneratedCovers();
      final actualTimestamps = timestamps.take(thumbs.length).toList();
      setState(() {
        _thumbs = thumbs;
        _timestamps = actualTimestamps;
        _selectedIndex = 0;
        _thumbSourcePath = file.path;
        _preGeneratedCovers = List<File?>.filled(thumbs.length, null);
      });

      if (_thumbs.isNotEmpty) {
        await _persistSelected(0);
      }

      final gen = ++_coverGeneration;
      unawaited(_preGenerateCovers(file, actualTimestamps, gen));
    } catch (e) {
      debugPrint('Failed to generate thumbnails: $e');
    } finally {
      if (mounted) setState(() => _isGenerating = false);
    }
  }

  Future<void> _preGenerateCovers(
    File processedFile,
    List<Duration> timestamps,
    int generation,
  ) async {
    try {
      final dir = await getTemporaryDirectory();
      final outFiles = List<File?>.filled(_thumbs.length, null);

      for (var i = 0; i < timestamps.length; i++) {
        if (!mounted) return;
        if (generation != _coverGeneration) break;

        final data = await VideoThumbnail.thumbnailData(
          video: processedFile.path,
          imageFormat: ImageFormat.JPEG,
          maxWidth: _coverTargetW,
          quality: 90,
          timeMs: timestamps[i].inMilliseconds,
        );
        if (data == null) continue;

        final coverBytes = await _letterboxToReelCoverBytes(data) ?? data;
        final out = File(
          '${dir.path}/cover_pregen_${DateTime.now().microsecondsSinceEpoch}_$i.png',
        );
        await out.writeAsBytes(coverBytes, flush: true);
        if (i < outFiles.length) outFiles[i] = out;
      }

      if (!mounted) return;
      if (generation != _coverGeneration) {
        for (final f in outFiles) {
          if (f == null) continue;
          try {
            if (f.existsSync()) f.deleteSync();
          } catch (_) {}
        }
        return;
      }

      setState(() {
        final merged = List<File?>.from(_preGeneratedCovers);
        final limit = merged.length < outFiles.length
            ? merged.length
            : outFiles.length;
        for (var i = 0; i < limit; i++) {
          if (outFiles[i] != null) merged[i] = outFiles[i];
        }
        _preGeneratedCovers = merged;
      });
    } catch (_) {
      // Best-effort; user can still switch with on-demand generation fallback.
    }
  }

  Future<Uint8List?> _letterboxToReelCoverBytes(
    Uint8List inputBytes, {
    int targetW = _coverTargetW,
    int targetH = _coverTargetH,
  }) async {
    try {
      final codec = await ui.instantiateImageCodec(inputBytes);
      final frame = await codec.getNextFrame();
      final image = frame.image;

      final inputSize = Size(image.width.toDouble(), image.height.toDouble());
      final outputSize = Size(targetW.toDouble(), targetH.toDouble());
      final fitted = applyBoxFit(BoxFit.contain, inputSize, outputSize);

      final srcRect = Rect.fromLTWH(
        0,
        0,
        fitted.source.width,
        fitted.source.height,
      );
      final dstRect = Alignment.center.inscribe(
        fitted.destination,
        Offset.zero & outputSize,
      );

      final recorder = ui.PictureRecorder();
      final canvas = Canvas(recorder, Offset.zero & outputSize);

      // Explicit background to avoid transparent letterbox bands.
      canvas.drawRect(Offset.zero & outputSize, Paint()..color = Colors.black);

      canvas.drawImageRect(
        image,
        srcRect,
        dstRect,
        Paint()
          ..isAntiAlias = true
          ..filterQuality = FilterQuality.high,
      );

      final picture = recorder.endRecording();
      final outImage = await picture.toImage(targetW, targetH);
      final byteData = await outImage.toByteData(
        format: ui.ImageByteFormat.png,
      );
      return byteData?.buffer.asUint8List();
    } catch (_) {
      return null;
    }
  }

  Future<void> _persistSelected(int index) async {
    if (index < 0 || index >= _thumbs.length) return;
    if (_thumbSourcePath == null) return;
    if (index >= _timestamps.length) return;
    final export = ref.read(videoExportProvider);
    final exportReady =
        !export.isExporting &&
        export.processedFile != null &&
        export.error == null;
    if (!exportReady) return;

    // If we already pre-generated the final reel cover, switching is instant.
    final pregen = index < _preGeneratedCovers.length
        ? _preGeneratedCovers[index]
        : null;
    if (pregen != null && pregen.existsSync()) {
      if (!mounted) return;
      setState(() {
        _selectedIndex = index;
        _selectedThumbFile = pregen;
      });
      ref.read(createPostDraftProvider.notifier).setSelectedThumbnail(pregen);
      return;
    }

    // Render a higher-resolution cover for upload + crisp preview.
    final processed = export.processedFile;
    if (processed == null) return;

    final hiResBytes = await _renderCoverBytes(processed, _timestamps[index]);
    if (hiResBytes == null || hiResBytes.isEmpty) return;

    // Ensure the final cover file is a true 9:16 (1080x1920) image without cropping.
    // We "contain" the source frame into a 1080x1920 canvas (letterbox if needed).
    final coverBytes =
        await _letterboxToReelCoverBytes(hiResBytes) ?? hiResBytes;

    final dir = await getTemporaryDirectory();
    final out = File(
      '${dir.path}/cover_${DateTime.now().millisecondsSinceEpoch}.png',
    );
    await out.writeAsBytes(coverBytes, flush: true);
    if (!mounted) return;
    setState(() {
      _selectedIndex = index;
      _selectedThumbFile = out;
    });
    ref.read(createPostDraftProvider.notifier).setSelectedThumbnail(out);
  }

  Future<Uint8List?> _renderCoverBytes(File file, Duration timestamp) async {
    try {
      final data = await VideoThumbnail.thumbnailData(
        video: file.path,
        imageFormat: ImageFormat.JPEG,
        maxWidth: _coverTargetW,
        quality: 90,
        timeMs: timestamp.inMilliseconds,
      );
      return data;
    } catch (_) {
      return null;
    }
  }

  Future<void> _editVideoWithConfirmation() async {
    final export = ref.read(videoExportProvider);
    if (export.isExporting) {
      final goBack = await _showBackConfirmation();
      if (!goBack || !mounted) return;
      ref.read(videoExportProvider.notifier).reset();
    }
    _invalidatePreGeneratedCovers();
    await ref
        .read(createPostDraftProvider.notifier)
        .cleanupMediaOutputsButKeepDetails();
    if (!mounted) return;
    context.pushReplacement(
      AppRoutes.editPost,
      extra: PostEditorRouteArgs(
        asset: widget.asset,
        flowKind: widget.flowKind,
      ),
    );
  }

  Future<bool> _showBackConfirmation() async {
    final l10n = AppLocalizations.of(context);
    final result = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.grey[900],
        title: Text(
          l10n?.stopExportTitle ?? 'Stop export?',
          style: const TextStyle(color: Colors.white),
        ),
        content: Text(
          l10n?.backExportGoBackMessage ??
              'If you go back, export will be stopped and you\'ll need to export '
                  'again. Continue?',
          style: const TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n?.stay ?? 'Stay'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: TextButton.styleFrom(foregroundColor: Colors.redAccent),
            child: Text(l10n?.goBack ?? 'Go back'),
          ),
        ],
      ),
    );
    return result == true;
  }

  Future<void> _handleBack() async {
    final export = ref.read(videoExportProvider);
    if (export.isExporting) {
      final goBack = await _showBackConfirmation();
      if (!goBack || !mounted) return;
      ref.read(videoExportProvider.notifier).reset();
    }
    _invalidatePreGeneratedCovers();
    await ref
        .read(createPostDraftProvider.notifier)
        .cleanupMediaOutputsButKeepDetails();
    if (!mounted) return;
    context.pop();
  }

  void _doneFromDescription() {
    _prunePreGeneratedCoversKeepSelected();
    context.pop();
  }

  void _next() {
    final export = ref.read(videoExportProvider);
    final processed = export.processedFile;
    if (processed == null) return;

    _prunePreGeneratedCoversKeepSelected();

    final metadata = VideoEditMetadata(
      asset: widget.asset,
      processedFile: processed,
      thumbnailFile: _selectedThumbFile,
    );

    context.push(
      AppRoutes.newGigPost,
      extra: PostDescriptionRouteArgs.submit(
        metadata: metadata,
        flowKind: widget.flowKind,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final export = ref.watch(videoExportProvider);
    ref.listen(videoExportProvider, (previous, next) {
      // If a new export starts, immediately clear any stale cover choices.
      if ((previous?.isExporting ?? false) == false && next.isExporting) {
        _clearCoverSelectionUIState();
        return;
      }
      if (previous?.processedFile?.path != next.processedFile?.path) {
        _invalidatePreGeneratedCovers();
        _maybeGenerate();
      }
    });

    final exportReady =
        !export.isExporting &&
        export.processedFile != null &&
        export.error == null;

    final canContinue = exportReady && _selectedThumbFile != null;
    final canDoneFromDescription = widget.fromDescription && exportReady;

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
          _handleBack();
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
              onPressed: _handleBack,
            ),
            actions: [
              TextButton(
                onPressed: _editVideoWithConfirmation,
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
                        ? const CircularProgressIndicator(
                            color: AppColors.primary,
                          )
                        : (!exportReady
                              ? const Text(
                                  'Waiting for export…',
                                  style: TextStyle(color: Colors.white70),
                                )
                              : (_thumbs.isEmpty
                                    ? const Text(
                                        'Waiting for export…',
                                        style: TextStyle(color: Colors.white70),
                                      )
                                    : Column(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          SizedBox(
                                            width: 220,
                                            child: AspectRatio(
                                              aspectRatio: 9 / 16,
                                              child: Container(
                                                decoration: BoxDecoration(
                                                  borderRadius:
                                                      BorderRadius.circular(24),
                                                  border: Border.all(
                                                    color: Colors.white12,
                                                  ),
                                                  color: Colors.black,
                                                ),
                                                clipBehavior: Clip.antiAlias,
                                                child:
                                                    _selectedThumbFile != null
                                                    ? Image.file(
                                                        _selectedThumbFile!,
                                                        fit: BoxFit.contain,
                                                      )
                                                    : Image.memory(
                                                        _thumbs[_selectedIndex],
                                                        fit: BoxFit.contain,
                                                      ),
                                              ),
                                            ),
                                          ),
                                          const SizedBox(height: 18),
                                          SizedBox(
                                            height:
                                                94, // Increased height to allow the selection border to "pop" outside
                                            child: ListView.separated(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: 16,
                                                  ),
                                              scrollDirection: Axis.horizontal,
                                              itemCount: _thumbs.length,
                                              separatorBuilder: (_, _) =>
                                                  const SizedBox(width: 12),
                                              itemBuilder: (context, i) {
                                                final selected =
                                                    i == _selectedIndex;
                                                return Center(
                                                  child: GestureDetector(
                                                    onTap: exportReady
                                                        ? () =>
                                                              _persistSelected(
                                                                i,
                                                              )
                                                        : null,
                                                    child: AnimatedContainer(
                                                      duration: const Duration(
                                                        milliseconds: 200,
                                                      ),
                                                      curve: Curves.easeOut,
                                                      width: selected ? 52 : 46,
                                                      height: selected
                                                          ? 88
                                                          : 82,
                                                      decoration: BoxDecoration(
                                                        borderRadius:
                                                            BorderRadius.circular(
                                                              14,
                                                            ),
                                                        border: Border.all(
                                                          color: selected
                                                              ? AppColors
                                                                    .primary
                                                              : Colors.white12,
                                                          width: selected
                                                              ? 2.5
                                                              : 1,
                                                        ),
                                                      ),
                                                      padding: selected
                                                          ? const EdgeInsets.all(
                                                              2.5,
                                                            )
                                                          : EdgeInsets.zero,
                                                      child: ClipRRect(
                                                        borderRadius:
                                                            BorderRadius.circular(
                                                              10,
                                                            ),
                                                        child: Container(
                                                          color: Colors.black,
                                                          child: Image.memory(
                                                            _thumbs[i],
                                                            fit: BoxFit.cover,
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
                                      ))),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                  child: SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton(
                      onPressed: widget.fromDescription
                          ? (canDoneFromDescription
                                ? _doneFromDescription
                                : null)
                          : (canContinue ? _next : null),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        disabledBackgroundColor: Colors.white12,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: Text(widget.fromDescription ? 'Done' : 'Next'),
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
