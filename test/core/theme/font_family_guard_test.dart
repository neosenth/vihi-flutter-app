import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('raw app font family strings stay inside approved files only', () {
    const allowedFiles = {
      'lib/core/constants/app_typography.dart',
      'lib/features/video_editor/presentation/utils/video_editor_text_style.dart',
    };
    const forbiddenFontStrings = [
      "'Cormorant Garamond'",
      "'Hanken Grotesk'",
      "'Poppins'",
      "'Nunito Sans'",
      "'Noto Sans Devanagari'",
      "'Noto Sans Tamil'",
      "'Noto Sans Telugu'",
      "'Noto Sans Bengali'",
      "'Noto Sans Gujarati'",
      "'Noto Sans Kannada'",
      "'Noto Sans Malayalam'",
    ];

    final violations = <String>[];
    final libDirectory = Directory('lib');

    for (final entity in libDirectory.listSync(recursive: true)) {
      if (entity is! File || !entity.path.endsWith('.dart')) {
        continue;
      }

      final normalizedPath = entity.path.replaceAll('\\', '/');
      if (allowedFiles.contains(normalizedPath)) {
        continue;
      }

      final contents = entity.readAsStringSync();
      if (forbiddenFontStrings.any(contents.contains)) {
        violations.add(normalizedPath);
      }
    }

    expect(
      violations,
      isEmpty,
      reason:
          'Use theme-resolved font tokens instead of raw font-family strings in app UI code.',
    );
  });
}
