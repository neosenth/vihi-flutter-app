import 'dart:io';

import '../domain/video_editor_composition.dart';

/// Stub for Web: native video export is not available on web.
/// Export is handled by [VideoExportNative] which returns null on web.
Future<File?> runExport(
  VideoEditorComposition composition, {
  String? overlayPngPath,
}) async {
  return null;
}
