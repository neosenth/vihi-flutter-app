import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:image/image.dart' as image_lib;
import 'package:path_provider/path_provider.dart';

class ImageCompressionService {
  static const MethodChannel _channel = MethodChannel(
    'com.neosenth.vihi/image_compression',
  );

  static const int _defaultMaxDimension = 1920;
  static const int _defaultQuality = 85;
  static const int _heicConversionQuality = 90;

  /// Compress image for chat upload.
  ///
  /// Standard mode: resize longest edge to [maxDimension], JPEG quality [quality].
  /// HD mode: pass-through original unless HEIC/WebP must be converted to JPEG.
  /// Converted files are metadata-free and may be capped by native decoders to
  /// avoid excessive memory use.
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
    final outputPath = _temporaryJpegPath(tempDir, 'compressed');

    final result = await compressToJpegFile(
      inputPath,
      outputPath,
      quality: quality,
      maxWidth: maxDimension,
      maxHeight: maxDimension,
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
    final outputPath = _temporaryJpegPath(tempDir, 'converted');

    final result = await compressToJpegFile(
      inputPath,
      outputPath,
      quality: quality,
    );

    if (result == null) {
      return File(inputPath);
    }

    return File(result.path);
  }

  /// Compresses [inputPath] into a JPEG at [outputPath].
  ///
  /// Native implementations are used on Android/iOS. A Dart fallback exists for
  /// tests and desktop tooling, but HEIC/HEIF decoding requires the native path.
  static Future<File?> compressToJpegFile(
    String inputPath,
    String outputPath, {
    int quality = _defaultQuality,
    int? maxWidth,
    int? maxHeight,
  }) async {
    final inputFile = File(inputPath);
    if (!inputFile.existsSync()) {
      throw FileSystemException('Input file not found', inputPath);
    }

    final normalizedQuality = quality.clamp(1, 100).toInt();
    final normalizedMaxWidth = (maxWidth ?? 0) > 0 ? maxWidth : null;
    final normalizedMaxHeight = (maxHeight ?? 0) > 0 ? maxHeight : null;

    try {
      final resultPath = await _channel
          .invokeMethod<String>('compressToJpeg', <String, Object?>{
            'inputPath': inputPath,
            'outputPath': outputPath,
            'quality': normalizedQuality,
            'maxWidth': normalizedMaxWidth,
            'maxHeight': normalizedMaxHeight,
          });
      if (resultPath == null || resultPath.isEmpty) {
        return null;
      }
      final resultFile = File(resultPath);
      return resultFile.existsSync() ? resultFile : null;
    } on MissingPluginException {
      return _compressToJpegWithDartFallback(
        inputFile,
        outputPath,
        quality: normalizedQuality,
        maxWidth: normalizedMaxWidth,
        maxHeight: normalizedMaxHeight,
      );
    } on PlatformException catch (error) {
      debugPrint(
        'ImageCompressionService: native compression failed: ${error.code}',
      );
      return _compressToJpegWithDartFallback(
        inputFile,
        outputPath,
        quality: normalizedQuality,
        maxWidth: normalizedMaxWidth,
        maxHeight: normalizedMaxHeight,
      );
    }
  }

  static Future<File?> _compressToJpegWithDartFallback(
    File inputFile,
    String outputPath, {
    required int quality,
    required int? maxWidth,
    required int? maxHeight,
  }) async {
    final decoded = image_lib.decodeImage(await inputFile.readAsBytes());
    if (decoded == null) {
      return null;
    }

    final resized = _resizeImageIfNeeded(
      decoded,
      maxWidth: maxWidth,
      maxHeight: maxHeight,
    );
    final outputFile = File(outputPath);
    await outputFile.parent.create(recursive: true);
    await outputFile.writeAsBytes(
      image_lib.encodeJpg(resized, quality: quality),
      flush: true,
    );
    return outputFile;
  }

  static image_lib.Image _resizeImageIfNeeded(
    image_lib.Image image, {
    required int? maxWidth,
    required int? maxHeight,
  }) {
    final widthLimit = maxWidth ?? image.width;
    final heightLimit = maxHeight ?? image.height;
    if (widthLimit <= 0 ||
        heightLimit <= 0 ||
        (image.width <= widthLimit && image.height <= heightLimit)) {
      return image;
    }

    final widthScale = widthLimit / image.width;
    final heightScale = heightLimit / image.height;
    final scale = widthScale < heightScale ? widthScale : heightScale;
    final targetWidth = (image.width * scale).round().clamp(1, widthLimit);
    final targetHeight = (image.height * scale).round().clamp(1, heightLimit);
    return image_lib.copyResize(
      image,
      width: targetWidth,
      height: targetHeight,
      interpolation: image_lib.Interpolation.average,
    );
  }

  static bool _isHeicFormat(String path) {
    final ext = path.split('.').last.toLowerCase();
    if (ext == 'heic' || ext == 'heif') return true;

    try {
      final file = File(path);
      if (!file.existsSync()) return false;
      final handle = file.openSync();
      try {
        final bytes = handle.readSync(12);
        if (bytes.length < 12) return false;
        return _hasHeicSignature(bytes);
      } finally {
        handle.closeSync();
      }
    } catch (_) {
      return false;
    }
  }

  static String _temporaryJpegPath(Directory tempDir, String prefix) {
    final stamp = DateTime.now().microsecondsSinceEpoch;
    return '${tempDir.path}/${prefix}_$stamp.jpg';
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
    return brand == 'heic' ||
        brand == 'heix' ||
        brand == 'hevc' ||
        brand == 'hevx' ||
        brand == 'mif1' ||
        brand == 'msf1';
  }
}
