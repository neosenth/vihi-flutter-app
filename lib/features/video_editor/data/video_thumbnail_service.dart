import 'dart:io';
import 'dart:typed_data';

import 'package:path_provider/path_provider.dart';

import 'video_export_native.dart';

class VideoThumbnailService {
  const VideoThumbnailService._();

  static Future<String?> thumbnailFile({
    required String videoPath,
    String? thumbnailDirectory,
    String? outputPath,
    int timeMs = 0,
    int maxWidth = 0,
    int maxHeight = 0,
    int quality = 75,
  }) async {
    if (!File(videoPath).existsSync()) return null;
    final resolvedOutputPath =
        outputPath ?? await _temporaryThumbnailPath(thumbnailDirectory);
    final path = await VideoExportNative.extractThumbnail(
      videoPath: videoPath,
      outputPath: resolvedOutputPath,
      timeMs: timeMs,
      quality: quality.clamp(1, 100).toInt(),
      maxWidth: maxWidth > 0 ? maxWidth : 0,
      maxHeight: maxHeight > 0 ? maxHeight : 0,
    );
    if (path == null || path.isEmpty) return null;
    final file = File(path);
    if (!file.existsSync() || file.lengthSync() <= 0) return null;
    return file.path;
  }

  static Future<Uint8List?> thumbnailData({
    required String videoPath,
    int timeMs = 0,
    int maxWidth = 0,
    int maxHeight = 0,
    int quality = 75,
  }) async {
    final path = await thumbnailFile(
      videoPath: videoPath,
      timeMs: timeMs,
      maxWidth: maxWidth,
      maxHeight: maxHeight,
      quality: quality,
    );
    if (path == null) return null;
    final file = File(path);
    try {
      return await file.readAsBytes();
    } catch (_) {
      return null;
    } finally {
      try {
        if (file.existsSync()) file.deleteSync();
      } catch (_) {}
    }
  }

  static Future<List<Uint8List?>> thumbnailDataBatch({
    required String videoPath,
    required List<int> timeMsList,
    int maxWidth = 0,
    int maxHeight = 0,
    int quality = 75,
  }) async {
    if (timeMsList.isEmpty || !File(videoPath).existsSync()) return const [];
    final dir = await getTemporaryDirectory();
    final stamp = DateTime.now().microsecondsSinceEpoch;
    final outputPaths = <String>[
      for (int i = 0; i < timeMsList.length; i++)
        '${dir.path}/video_thumb_${stamp}_$i.jpg',
    ];
    final requests = <Map<String, dynamic>>[
      for (int i = 0; i < timeMsList.length; i++)
        <String, dynamic>{
          'outputPath': outputPaths[i],
          'timeMs': timeMsList[i],
          'quality': quality.clamp(1, 100).toInt(),
          'maxWidth': maxWidth > 0 ? maxWidth : 0,
          'maxHeight': maxHeight > 0 ? maxHeight : 0,
        },
    ];

    await VideoExportNative.batchExtractThumbnails(
      videoPath: videoPath,
      requests: requests,
    );

    return Future.wait(
      outputPaths.map((path) async {
        final file = File(path);
        try {
          if (!file.existsSync() || file.lengthSync() <= 0) return null;
          return await file.readAsBytes();
        } catch (_) {
          return null;
        } finally {
          try {
            if (file.existsSync()) file.deleteSync();
          } catch (_) {}
        }
      }),
    );
  }

  static Future<String> _temporaryThumbnailPath(String? directoryPath) async {
    final dir = directoryPath != null && directoryPath.isNotEmpty
        ? Directory(directoryPath)
        : await getTemporaryDirectory();
    await dir.create(recursive: true);
    return '${dir.path}/video_thumb_${DateTime.now().microsecondsSinceEpoch}.jpg';
  }
}
