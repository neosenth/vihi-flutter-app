import 'dart:io';

import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';

import '../../data/video_export_native.dart';
import '../../domain/video_editor_composition.dart';
import '../widgets/overlay_rasterizer.dart';

const int _concurrentThumbnails = 4;

/// Generates thumbnails from [composition] (video + trim + overlay) that look like
/// frames from the final video. Usable at any time, independent of the export process.
///
/// Returns a list of temp JPEG files (caller should register for cleanup or pass to draft).
/// [isMounted] optional; when provided, generation stops if it returns false (avoids using
/// context after async gap).
Future<List<File>> getThumbnailsFromComposition(
  BuildContext context,
  VideoEditorComposition composition, {
  int count = 6,
  bool Function()? isMounted,
}) async {
  final segment = composition.primarySegment;
  if (segment == null) return [];
  final trimDuration = segment.duration;
  if (trimDuration.inMilliseconds <= 0) return [];
  final videoPath = segment.videoPath;
  if (videoPath.isEmpty || !File(videoPath).existsSync()) {
    return [];
  }

  final dir = await getTemporaryDirectory();
  final cacheDir = await getApplicationCacheDirectory();
  final sandboxRoots = [dir.path, cacheDir.path];

  // Phase 1: collect (timestamp, overlayPath) for each thumb
  final items = <({Duration timestamp, String? overlayPath})>[];
  for (var i = 0; i < count; i++) {
    if (isMounted != null && !isMounted()) break;

    final t =
        segment.trimStart.inMilliseconds +
        (trimDuration.inMilliseconds * (i + 0.5) / count).round();
    final timestamp = Duration(milliseconds: t);

    // ignore: use_build_context_synchronously - isMounted checked at loop start
    final overlayPath = composition.layers.isNotEmpty
        ? await rasterizeOverlayToPngAtTime(
            context,
            composition,
            timestamp,
            sandboxRoots: sandboxRoots,
          )
        : null;

    if (isMounted != null && !isMounted()) break;
    items.add((timestamp: timestamp, overlayPath: overlayPath));
  }

  if (items.isEmpty) return [];

  final outDir = '${dir.path}/composition_thumbs';
  await Directory(outDir).create(recursive: true);

  final brightness = composition.brightness;
  final contrast = composition.contrast == 0 ? 1.0 : composition.contrast;

  // Phase 2: run native extractFrameAtTime for each thumb in batches of _concurrentThumbnails
  final thumbnails = <File>[];
  for (var start = 0; start < items.length; start += _concurrentThumbnails) {
    if (isMounted != null && !isMounted()) break;

    final end = (start + _concurrentThumbnails).clamp(0, items.length);
    final batch = items.sublist(start, end);

    final futures = batch.asMap().entries.map((entry) {
      final i = entry.key;
      final item = entry.value;
      final timeMs = item.timestamp.inMilliseconds
          .clamp(
            segment.trimStart.inMilliseconds,
            segment.trimEnd.inMilliseconds,
          )
          .toInt();
      final outputPath =
          '$outDir/thumb_${timeMs}_${DateTime.now().millisecondsSinceEpoch}_$i.jpg';
      return VideoExportNative.extractFrameAtTime(
        videoPath: videoPath,
        timeMs: timeMs,
        overlayPath: item.overlayPath,
        outputPath: outputPath,
        filterId: composition.filterId,
        brightness: brightness,
        contrast: contrast,
      );
    });

    final results = await Future.wait(futures);
    for (final file in results) {
      if (file != null) thumbnails.add(file);
    }

    // Delete overlay temp files after use
    for (final item in batch) {
      if (item.overlayPath != null) {
        try {
          File(item.overlayPath!).deleteSync();
        } catch (_) {}
      }
    }
  }

  return thumbnails;
}
