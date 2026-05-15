import 'dart:io';

import '../domain/video_editor_composition.dart';
import '../domain/video_segment.dart';
import 'native_export_config.dart';
import 'video_export_native.dart';
import 'video_export_service.dart';

class VideoCompressionService {
  const VideoCompressionService._();

  static Future<(File?, String?)> compressForChat(
    String inputPath, {
    bool isHd = false,
    void Function(double progress)? onProgress,
  }) async {
    final inputFile = File(inputPath);
    if (!inputFile.existsSync()) {
      return (null, 'E_NOT_FOUND|Video file not found.');
    }

    final durationMs = await VideoExportNative.getVideoDurationMs(inputPath);
    if (durationMs == null || durationMs <= 0) {
      return (null, 'E_INVALID_TRIM|Video duration unavailable.');
    }

    final duration = Duration(milliseconds: durationMs);
    final composition = VideoEditorComposition(
      segments: [
        VideoSegment(
          id: 'chat_compress_${DateTime.now().microsecondsSinceEpoch}',
          videoPath: inputPath,
          trimStart: Duration.zero,
          trimEnd: duration,
          originalDuration: duration,
        ),
      ],
    );

    return VideoExportService().exportWithConfig(
      composition,
      config: isHd
          ? const NativeExportConfig.ultra()
          : const NativeExportConfig.balanced(),
      foregroundPhase: 'chat_compress',
      onProgress: onProgress,
    );
  }
}
