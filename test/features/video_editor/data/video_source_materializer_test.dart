import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:vihi/features/video_editor/data/video_source_materializer.dart';

void main() {
  group('VideoSourceMaterializer', () {
    late Directory tempDir;

    setUp(() async {
      tempDir = await Directory.systemTemp.createTemp(
        'video_source_materializer_test_',
      );
    });

    tearDown(() async {
      if (await tempDir.exists()) {
        await tempDir.delete(recursive: true);
      }
    });

    test('returns original path on non-iOS platforms', () async {
      final source = File(p.join(tempDir.path, 'source.mp4'));
      await source.writeAsBytes([1, 2, 3, 4]);

      final path = await VideoSourceMaterializer.materializeForEditing(
        source.path,
        platformOverride: TargetPlatform.android,
        cacheDirectoryOverride: tempDir,
      );

      expect(path, source.path);
      expect(
        Directory(p.join(tempDir.path, 'video_editor_sources')).existsSync(),
        isFalse,
      );
    });

    test('copies iOS sources into a stable editor cache file', () async {
      final source = File(p.join(tempDir.path, 'photo-library-source.MOV'));
      await source.writeAsBytes(List<int>.generate(32, (index) => index));
      File? registered;

      final path = await VideoSourceMaterializer.materializeForEditing(
        source.path,
        assetId: 'asset:with spaces',
        platformOverride: TargetPlatform.iOS,
        cacheDirectoryOverride: tempDir,
        registerTempFile: (file) => registered = file,
      );

      expect(path, isNotNull);
      expect(path, isNot(source.path));
      expect(path, contains('video_editor_sources'));
      expect(path, endsWith('.mov'));
      expect(await File(path!).length(), await source.length());
      expect(registered?.path, path);
    });

    test('reuses an existing iOS materialized file', () async {
      final source = File(p.join(tempDir.path, 'clip.mp4'));
      await source.writeAsBytes([9, 8, 7, 6]);

      final first = await VideoSourceMaterializer.materializeForEditing(
        source.path,
        assetId: 'clip',
        platformOverride: TargetPlatform.iOS,
        cacheDirectoryOverride: tempDir,
      );
      final second = await VideoSourceMaterializer.materializeForEditing(
        source.path,
        assetId: 'clip',
        platformOverride: TargetPlatform.iOS,
        cacheDirectoryOverride: tempDir,
      );

      expect(second, first);
    });
  });
}
