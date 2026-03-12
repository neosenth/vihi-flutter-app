import 'package:image_picker/image_picker.dart';
import 'package:photo_manager/photo_manager.dart';

import 'media_picker_result.dart';

/// Mode for the media picker.
enum MediaPickerMode {
  chat,
  avatar,
  attachments,
}

/// Configuration for [MediaPickerBottomSheet].
class MediaPickerConfig {
  const MediaPickerConfig({
    this.mode = MediaPickerMode.chat,
    this.maxSelection,
    this.requestType,
    this.showCameraTile = true,
    this.showCaption = true,
    this.showHdToggle = true,
    this.showPreviewButton = true,
    this.skipPreview = false,
    this.initialSelectedPaths = const [],
    this.enableDrag = false,
    this.onNavigateToCamera,
    this.onNavigateToPreview,
  });

  final MediaPickerMode mode;
  final int? maxSelection;
  final RequestType? requestType;
  final bool showCameraTile;
  final bool showCaption;
  final bool showHdToggle;
  final bool showPreviewButton;
  final bool skipPreview;
  final List<String> initialSelectedPaths;
  final bool enableDrag;
  final Future<List<XFile>?> Function()? onNavigateToCamera;
  final Future<MediaPickerPreviewResult?> Function(List<XFile>)? onNavigateToPreview;

  int get effectiveMaxSelection =>
      maxSelection ?? (mode == MediaPickerMode.avatar ? 1 : 30);

  RequestType get effectiveRequestType =>
      requestType ??
      (mode == MediaPickerMode.avatar ? RequestType.image : RequestType.common);

  /// Chat mode: multi-select, caption, HD, preview.
  factory MediaPickerConfig.chat({
    bool skipPreview = false,
    List<String> initialSelectedPaths = const [],
    Future<MediaPickerPreviewResult?> Function(List<XFile>)? onNavigateToPreview,
  }) =>
      MediaPickerConfig(
        mode: MediaPickerMode.chat,
        maxSelection: 30,
        requestType: RequestType.common,
        showCameraTile: true,
        showCaption: true,
        showHdToggle: true,
        showPreviewButton: true,
        skipPreview: skipPreview,
        initialSelectedPaths: initialSelectedPaths,
        onNavigateToPreview: onNavigateToPreview,
      );

  /// Avatar mode: single image, no caption/HD/preview.
  factory MediaPickerConfig.avatar() => const MediaPickerConfig(
        mode: MediaPickerMode.avatar,
        maxSelection: 1,
        requestType: RequestType.image,
        showCameraTile: true,
        showCaption: false,
        showHdToggle: false,
        showPreviewButton: false,
        skipPreview: true,
      );

  /// Attachments mode: multi-select, limit, no caption/HD/preview.
  factory MediaPickerConfig.attachments({int maxSelection = 8}) =>
      MediaPickerConfig(
        mode: MediaPickerMode.attachments,
        maxSelection: maxSelection,
        requestType: RequestType.common,
        showCameraTile: true,
        showCaption: false,
        showHdToggle: false,
        showPreviewButton: false,
        skipPreview: true,
      );
}
