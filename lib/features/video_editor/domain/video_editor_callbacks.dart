import 'dart:io';
import 'dart:ui';

import 'video_editor_composition.dart';

/// Callbacks for the video editor screen; caller provides these so the editor stays decoupled.
abstract class VideoEditorCallbacks {
  /// Called when export completes successfully with the output file.
  void onExport(File outputFile);

  /// Called when the user cancels or closes the editor without exporting.
  void onCancel();

  /// Optional: called when the user requested export. Host may prepare (e.g. generate
  /// thumbnails from composition, navigate to description). Editor then starts export in background.
  /// [overlayPngPath] is the rasterised overlay PNG (text/sticker layers); null if no overlays.
  Future<void> onExportRequested(
    VideoEditorComposition composition, {
    String? overlayPngPath,
  }) async {}

  /// Optional: called immediately after the user taps export/continue, before
  /// the editor starts any export preparation. Return false to keep the user in
  /// the editor and cancel the export request.
  Future<bool> onBeforeExportRequested(
    VideoEditorComposition composition,
  ) async {
    return true;
  }

  /// Optional: called when editor is about to start background export (caller can set isExporting).
  void onExportStarted() {}

  /// Optional: called when export session has started, with [sessionToken] for cancellation.
  void onExportSessionStarted(Object sessionToken) {}

  /// Optional: called during export with progress in 0..1.
  void onExportProgress(double progress) {}

  /// Optional: called when background export fails so caller can update UI (e.g. export error state).
  void onExportFailed(String error) {}

  /// Optional: override to persist draft (e.g. composition snapshot) for later resume.
  void onDraftSave(VideoEditorCompositionSnapshot? snapshot) {}

  /// Optional: called when user taps "Next" on the swipe-up preview without editing.
  /// Host should navigate to next step (e.g. description/export) using [composition] as-is.
  void onSkipToNext(VideoEditorComposition composition) {}
}

/// Minimal snapshot for draft save; expand as needed.
class VideoEditorCompositionSnapshot {
  final List<Map<String, dynamic>> segmentsJson;
  final List<Map<String, dynamic>> layersJson;

  const VideoEditorCompositionSnapshot({
    this.segmentsJson = const [],
    this.layersJson = const [],
  });
}

/// Concrete implementation of [VideoEditorCallbacks] with closures.
class VideoEditorCallbacksImpl extends VideoEditorCallbacks {
  final void Function(File outputFile) _onExport;
  final VoidCallback _onCancel;
  final Future<void> Function(
    VideoEditorComposition composition, {
    String? overlayPngPath,
  })?
  _onExportRequested;
  final Future<bool> Function(VideoEditorComposition composition)?
  _onBeforeExportRequested;
  final VoidCallback? _onExportStarted;
  final void Function(Object sessionToken)? _onExportSessionStarted;
  final void Function(double progress)? _onExportProgress;
  final void Function(String error)? _onExportFailed;
  final void Function(VideoEditorCompositionSnapshot? snapshot)? _onDraftSave;
  final void Function(VideoEditorComposition composition)? _onSkipToNext;

  VideoEditorCallbacksImpl({
    required void Function(File outputFile) onExport,
    required VoidCallback onCancel,
    Future<void> Function(
      VideoEditorComposition composition, {
      String? overlayPngPath,
    })?
    onExportRequested,
    Future<bool> Function(VideoEditorComposition composition)?
    onBeforeExportRequested,
    VoidCallback? onExportStarted,
    void Function(Object sessionToken)? onExportSessionStarted,
    void Function(double progress)? onExportProgress,
    void Function(String error)? onExportFailed,
    void Function(VideoEditorCompositionSnapshot? snapshot)? onDraftSave,
    void Function(VideoEditorComposition composition)? onSkipToNext,
  }) : _onExport = onExport,
       _onCancel = onCancel,
       _onExportRequested = onExportRequested,
       _onBeforeExportRequested = onBeforeExportRequested,
       _onExportStarted = onExportStarted,
       _onExportSessionStarted = onExportSessionStarted,
       _onExportProgress = onExportProgress,
       _onExportFailed = onExportFailed,
       _onDraftSave = onDraftSave,
       _onSkipToNext = onSkipToNext;

  @override
  void onExport(File outputFile) => _onExport(outputFile);

  @override
  void onCancel() => _onCancel();

  @override
  Future<void> onExportRequested(
    VideoEditorComposition composition, {
    String? overlayPngPath,
  }) async {
    await _onExportRequested?.call(composition, overlayPngPath: overlayPngPath);
  }

  @override
  Future<bool> onBeforeExportRequested(
    VideoEditorComposition composition,
  ) async {
    return _onBeforeExportRequested?.call(composition) ?? true;
  }

  @override
  void onExportStarted() {
    _onExportStarted?.call();
  }

  @override
  void onExportSessionStarted(Object sessionToken) {
    _onExportSessionStarted?.call(sessionToken);
  }

  @override
  void onExportProgress(double progress) {
    _onExportProgress?.call(progress);
  }

  @override
  void onExportFailed(String error) {
    _onExportFailed?.call(error);
  }

  @override
  void onDraftSave(VideoEditorCompositionSnapshot? snapshot) {
    _onDraftSave?.call(snapshot);
  }

  @override
  void onSkipToNext(VideoEditorComposition composition) {
    _onSkipToNext?.call(composition);
  }
}
