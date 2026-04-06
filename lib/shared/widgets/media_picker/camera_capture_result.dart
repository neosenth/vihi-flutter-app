import 'package:image_picker/image_picker.dart';

class CameraCaptureResult {
  const CameraCaptureResult({
    required this.files,
    this.captions,
    this.videoThumbnails,
  });

  final List<XFile> files;
  final List<String>? captions;
  final Map<int, String>? videoThumbnails;

  bool get hasFiles => files.isNotEmpty;

  static CameraCaptureResult? tryParsePreviewResult(Object? result) {
    if (result == null) {
      return null;
    }
    if (result is CameraCaptureResult) {
      return result;
    }
    if (result is List<XFile>) {
      return CameraCaptureResult(files: result);
    }
    if (result is List) {
      return CameraCaptureResult(files: result.whereType<XFile>().toList());
    }
    if (result is! Map) {
      return null;
    }

    final rawFiles = result['files'];
    final files = rawFiles is List<XFile>
        ? rawFiles
        : (rawFiles is List ? rawFiles.whereType<XFile>().toList() : <XFile>[]);

    final rawCaptions = result['captions'];
    final captions = rawCaptions is List<String>
        ? rawCaptions
        : (rawCaptions is List
              ? rawCaptions.map((item) => item.toString()).toList()
              : null);

    final rawVideoThumbnails = result['videoThumbnails'];
    final Map<int, String>? videoThumbnails;
    if (rawVideoThumbnails is Map<int, String>) {
      videoThumbnails = rawVideoThumbnails;
    } else if (rawVideoThumbnails is Map) {
      final parsed = <int, String>{};
      for (final entry in rawVideoThumbnails.entries) {
        final key = entry.key;
        final value = entry.value;
        if (key is int && value is String) {
          parsed[key] = value;
        }
      }
      videoThumbnails = parsed.isEmpty ? null : parsed;
    } else {
      videoThumbnails = null;
    }

    return CameraCaptureResult(
      files: files,
      captions: captions,
      videoThumbnails: videoThumbnails,
    );
  }
}
