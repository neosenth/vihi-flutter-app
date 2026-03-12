import 'package:image_picker/image_picker.dart';

/// Result when media picker completes successfully.
class MediaPickerResult {
  const MediaPickerResult({
    required this.files,
    this.caption = '',
    this.isHd = false,
    this.captions,
    this.videoThumbnails,
  });

  final List<XFile> files;
  final String caption;
  final bool isHd;
  final List<String>? captions;
  final Map<int, String>? videoThumbnails;
}

/// Result from preview callback when user edits in media preview.
class MediaPickerPreviewResult {
  const MediaPickerPreviewResult({
    required this.files,
    this.caption = '',
    this.captions,
    this.videoThumbnails,
  });

  final List<XFile> files;
  final String caption;
  final List<String>? captions;
  final Map<int, String>? videoThumbnails;
}
