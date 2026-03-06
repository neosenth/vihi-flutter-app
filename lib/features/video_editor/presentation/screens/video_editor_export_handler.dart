import 'dart:io';

import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';

import '../../../../core/util/user_facing_error.dart';
import '../../data/video_export_native.dart';
import '../../data/video_export_service.dart';
import '../../domain/video_editor_callbacks.dart';
import '../../domain/video_editor_composition.dart';
import '../widgets/overlay_rasterizer.dart';

/// Handles the full export flow: overlay rasterization, progress dialog,
/// native export, and callback invocation.
Future<void> handleVideoExport({
  required BuildContext context,
  required VideoEditorComposition composition,
  required VideoEditorCallbacks callbacks,
  required Duration currentPosition,
}) async {
  if (composition.segments.isEmpty) {
    if (context.mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Add a video first')));
    }
    return;
  }

  if (!context.mounted) return;
  showDialog(
    context: context,
    barrierDismissible: false,
    builder: (ctx) => const AlertDialog(
      content: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: 24,
            height: 24,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
          SizedBox(width: 20),
          Text('Preparing…'),
        ],
      ),
    ),
  );

  String? overlayPath;
  try {
    final tempDir = await getTemporaryDirectory();
    final cacheDir = await getApplicationCacheDirectory();
    final sandboxRoots = [tempDir.path, cacheDir.path];
    if (composition.layers.isNotEmpty) {
      if (!context.mounted) return;
      final total = composition.totalDuration;
      Duration atTime = Duration.zero;
      if (total > Duration.zero) {
        final pos = currentPosition;
        if (pos < Duration.zero) {
          atTime = Duration.zero;
        } else if (pos > total) {
          atTime = total;
        } else {
          atTime = pos;
        }
      }
      overlayPath = await rasterizeOverlayToPngAtTime(
        context,
        composition,
        atTime,
        sandboxRoots: sandboxRoots,
      );
    }
    if (!context.mounted) return;
    Navigator.of(context).pop(context);
    await callbacks.onExportRequested(composition);
    if (!context.mounted) return;

    callbacks.onExportStarted();
    final (file, nativeError) = await VideoExportService().export(
      composition,
      overlayPngPath: overlayPath,
      onSessionStarted: (sessionToken) =>
          callbacks.onExportSessionStarted(sessionToken),
      onProgress: callbacks.onExportProgress,
    );
    if (file != null) {
      callbacks.onExport(file);
    } else {
      assert(() {
        debugPrint(
          'VideoEditor: export returned null (VideoExportService.export)',
        );
        return true;
      }());
      final msg = VideoExportNative.mapExportError(nativeError);
      callbacks.onExportFailed(msg);
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(msg)));
      }
    }
  } catch (e, st) {
    assert(() {
      debugPrint('VideoEditor: export error: $e');
      debugPrint('VideoEditor: $st');
      return true;
    }());
    if (context.mounted) {
      Navigator.of(context).pop(context);
      final msg = userFacingErrorMessage(
        e,
        genericMessage: 'Export failed. Please try again.',
      );
      callbacks.onExportFailed(msg);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
    }
  } finally {
    if (overlayPath != null) {
      try {
        File(overlayPath).deleteSync();
      } catch (_) {}
    }
  }
}
