import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

class VideoSourceMaterializer {
  const VideoSourceMaterializer._();

  static const Set<String> _videoExtensions = {
    '.mp4',
    '.mov',
    '.m4v',
    '.webm',
    '.mkv',
    '.3gp',
  };

  static Future<String?> materializeForEditing(
    String sourcePath, {
    String? assetId,
    void Function(File file)? registerTempFile,
    TargetPlatform? platformOverride,
    Directory? cacheDirectoryOverride,
  }) async {
    if (kIsWeb) return sourcePath;
    final platform = platformOverride ?? defaultTargetPlatform;
    if (platform != TargetPlatform.iOS) return sourcePath;

    final source = File(sourcePath);
    if (!await source.exists()) return null;
    final stat = await source.stat();
    if (stat.type != FileSystemEntityType.file || stat.size <= 0) return null;

    final cacheRoot = cacheDirectoryOverride ?? await getTemporaryDirectory();
    final targetDir = Directory(p.join(cacheRoot.path, 'video_editor_sources'));
    await targetDir.create(recursive: true);

    final normalizedSource = p.normalize(source.absolute.path);
    final normalizedTargetDir = p.normalize(targetDir.absolute.path);
    if (p.isWithin(normalizedTargetDir, normalizedSource)) {
      registerTempFile?.call(source);
      return normalizedSource;
    }

    final ext = _safeVideoExtension(source.path);
    final seed =
        _safeFileStem(assetId) ??
        _safeFileStem(p.basenameWithoutExtension(source.path)) ??
        'video';
    final signature = '${stat.size}_${stat.modified.millisecondsSinceEpoch}';
    final outputPath = p.join(targetDir.path, '${seed}_$signature$ext');
    final output = File(outputPath);

    if (await output.exists() && await output.length() == stat.size) {
      registerTempFile?.call(output);
      return output.path;
    }

    final tmp = File('$outputPath.tmp');
    if (await tmp.exists()) {
      try {
        await tmp.delete();
      } catch (_) {}
    }

    try {
      await source.copy(tmp.path);
      if (await tmp.length() <= 0) {
        await tmp.delete();
        return null;
      }
      if (await output.exists()) {
        await output.delete();
      }
      await tmp.rename(output.path);
      registerTempFile?.call(output);
      return output.path;
    } catch (_) {
      try {
        if (await tmp.exists()) await tmp.delete();
      } catch (_) {}
      return null;
    }
  }

  static String _safeVideoExtension(String path) {
    final ext = p.extension(path).toLowerCase();
    if (_videoExtensions.contains(ext)) return ext;
    return '.mov';
  }

  static String? _safeFileStem(String? raw) {
    final trimmed = raw?.trim();
    if (trimmed == null || trimmed.isEmpty) return null;
    final safe = trimmed.replaceAll(RegExp(r'[^A-Za-z0-9._-]+'), '_');
    final collapsed = safe.replaceAll(RegExp(r'_+'), '_');
    final withoutEdges = collapsed.replaceAll(RegExp(r'^[_\\.]+|[_\\.]+$'), '');
    if (withoutEdges.isEmpty) return null;
    return withoutEdges.length <= 48
        ? withoutEdges
        : withoutEdges.substring(0, 48);
  }
}
