import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:path_provider/path_provider.dart';

class ImageCompressionService {
  static const int _defaultMaxDimension = 1920;
  static const int _defaultQuality = 85;
  static const int _heicConversionQuality = 90;

  /// Compress image for chat upload.
  ///
  /// Standard mode: resize longest edge to [maxDimension], JPEG quality [quality].
  /// HD mode: pass-through original (still converts HEIC/WebP to JPEG).
  static Future<File> compressForChat(
    String inputPath, {
    bool isHd = false,
    int maxDimension = _defaultMaxDimension,
    int quality = _defaultQuality,
  }) async {
    final inputFile = File(inputPath);
    if (!inputFile.existsSync()) {
      throw FileSystemException('Input file not found', inputPath);
    }

    final isHeic = _isHeicFormat(inputPath);
    final isWebp = inputPath.toLowerCase().endsWith('.webp');

    if (isHd) {
      if (isHeic || isWebp) {
        return ensureJpeg(inputPath, quality: _heicConversionQuality);
      }
      return inputFile;
    }

    final tempDir = await getTemporaryDirectory();
    final outputPath =
        '${tempDir.path}/compressed_${DateTime.now().millisecondsSinceEpoch}.jpg';

    final result = await FlutterImageCompress.compressAndGetFile(
      inputPath,
      outputPath,
      quality: quality,
      minWidth: maxDimension,
      minHeight: maxDimension,
      keepExif: false,
      format: CompressFormat.jpeg,
    );

    if (result == null) {
      debugPrint(
        'ImageCompressionService: compression returned null, using original',
      );
      if (isHeic || isWebp) {
        return ensureJpeg(inputPath, quality: quality);
      }
      return inputFile;
    }

    return File(result.path);
  }

  /// Converts HEIC/HEIF/WebP to JPEG. Returns original file if already JPEG/PNG.
  static Future<File> ensureJpeg(
    String inputPath, {
    int quality = _heicConversionQuality,
  }) async {
    final ext = inputPath.split('.').last.toLowerCase();
    if (ext == 'jpg' || ext == 'jpeg' || ext == 'png') {
      return File(inputPath);
    }

    final tempDir = await getTemporaryDirectory();
    final outputPath =
        '${tempDir.path}/converted_${DateTime.now().millisecondsSinceEpoch}.jpg';

    final result = await FlutterImageCompress.compressAndGetFile(
      inputPath,
      outputPath,
      quality: quality,
      keepExif: false,
      format: CompressFormat.jpeg,
    );

    if (result == null) {
      return File(inputPath);
    }

    return File(result.path);
  }

  static bool _isHeicFormat(String path) {
    final ext = path.split('.').last.toLowerCase();
    if (ext == 'heic' || ext == 'heif') return true;

    try {
      final file = File(path);
      if (!file.existsSync()) return false;
      final bytes = file.openSync().readSync(12);
      if (bytes.length < 12) return false;
      return _hasHeicSignature(bytes);
    } catch (_) {
      return false;
    }
  }

  static bool _hasHeicSignature(Uint8List bytes) {
    if (bytes.length < 12) return false;
    // ftyp box: bytes 4-7 should be "ftyp", then brand at 8-11
    if (bytes[4] != 0x66 || // f
        bytes[5] != 0x74 || // t
        bytes[6] != 0x79 || // y
        bytes[7] != 0x70) {
      // p
      return false;
    }
    final brand = String.fromCharCodes(bytes.sublist(8, 12));
    return brand == 'heic' || brand == 'heix' || brand == 'mif1';
  }
}
