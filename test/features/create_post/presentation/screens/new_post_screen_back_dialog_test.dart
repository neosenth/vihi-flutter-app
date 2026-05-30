import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:vihi/features/create_post/presentation/providers/video_export_provider.dart';
import 'package:vihi/features/create_post/presentation/screens/new_post_screen.dart';

void main() {
  test('back dialog copy reflects an active export', () {
    final copy = backToEditorConfirmationCopyFor(
      const VideoExportState(isExporting: true, progress: 0.42),
    );

    expect(copy.title, 'Go back to editor?');
    expect(copy.message, contains('still being prepared'));
    expect(copy.message, contains('stop this step'));
    expect(copy.confirmLabel, 'Stop and go back');
    expect(_allText(copy), isNot(contains('current export')));
  });

  test('back dialog copy reflects a ready export', () {
    final copy = backToEditorConfirmationCopyFor(
      VideoExportState(processedFile: File('/tmp/ready.mp4')),
    );

    expect(copy.message, contains('ready for posting'));
    expect(copy.message, contains('prepared version'));
    expect(copy.cancelLabel, 'Keep editing post');
    expect(copy.confirmLabel, 'Go back');
  });

  test('back dialog copy reflects failed export state', () {
    final copy = backToEditorConfirmationCopyFor(
      const VideoExportState(error: 'codec failed'),
    );

    expect(copy.message, contains('did not finish preparing'));
    expect(copy.message, contains('try again'));
    expect(copy.confirmLabel, 'Go back');
  });

  test('back dialog copy has a waiting fallback', () {
    final copy = backToEditorConfirmationCopyFor(const VideoExportState());

    expect(copy.message, contains('not ready yet'));
    expect(copy.cancelLabel, 'Stay here');
    expect(copy.confirmLabel, 'Go back');
  });
}

String _allText(BackToEditorConfirmationCopy copy) {
  return [
    copy.title,
    copy.message,
    copy.cancelLabel,
    copy.confirmLabel,
  ].join('\n');
}
