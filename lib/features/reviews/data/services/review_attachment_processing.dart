import 'dart:io';

import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:mime/mime.dart';
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';
import 'package:video_thumbnail/video_thumbnail.dart';

import '../../domain/entities/review_models.dart';

class ReviewAttachmentProcessingService {
  ReviewAttachmentProcessingService._();

  static const _uuid = Uuid();
  static const Set<String> _supportedImageContentTypes = {
    'image/jpeg',
    'image/png',
    'image/webp',
    'image/heic',
    'image/heif',
  };
  static const Set<String> _supportedVideoContentTypes = {
    'video/mp4',
    'video/quicktime',
    'video/webm',
  };
  static const Set<String> _supportedThumbnailContentTypes = {
    'image/jpeg',
    'image/png',
    'image/webp',
  };

  static Future<ReviewDraftAttachment?> buildDraftAttachment(XFile file) async {
    final source = File(file.path);
    if (!await source.exists()) {
      return null;
    }

    final sourceContentType = _supportedContentTypeForPath(
      file.path,
      isVideo: _looksLikeVideoPath(file.path),
    );
    if (sourceContentType == null) {
      return null;
    }
    final isVideo = sourceContentType.startsWith('video/');
    final thumbnailPath = isVideo
        ? await _generateVideoThumbnail(file.path)
        : await _generateImageThumbnail(file.path);
    if (thumbnailPath == null || thumbnailPath.isEmpty) {
      return null;
    }

    return ReviewDraftAttachment(
      id: _uuid.v4(),
      type: isVideo ? ReviewMediaType.video : ReviewMediaType.image,
      sourceFile: source,
      thumbnailFile: File(thumbnailPath),
    );
  }

  static String contentTypeForSource(ReviewDraftAttachment attachment) {
    return _supportedContentTypeForPath(
          attachment.sourceFile?.path ?? attachment.remoteSourceUrl ?? '',
          isVideo: attachment.isVideo,
        ) ??
        (attachment.isVideo ? 'video/mp4' : 'image/jpeg');
  }

  static String contentTypeForThumbnail(ReviewDraftAttachment attachment) {
    return _supportedThumbnailContentTypeForPath(
          attachment.thumbnailFile?.path ?? attachment.remoteThumbnailUrl ?? '',
        ) ??
        'image/jpeg';
  }

  static String preferredFilename(
    ReviewDraftAttachment attachment, {
    required bool isThumbnail,
    int index = 0,
  }) {
    final now = DateTime.now().millisecondsSinceEpoch;
    final baseName = isThumbnail
        ? 'review_thumb_${now}_$index'
        : 'review_media_${now}_$index';
    final ext = _preferredExtensionForContentType(
      isThumbnail
          ? contentTypeForThumbnail(attachment)
          : contentTypeForSource(attachment),
    );
    return '$baseName$ext';
  }

  static bool _looksLikeVideoPath(String pathOrName) {
    final p = pathOrName.toLowerCase();
    return p.endsWith('.mp4') ||
        p.endsWith('.mov') ||
        p.endsWith('.m4v') ||
        p.endsWith('.webm') ||
        p.endsWith('.mkv') ||
        p.endsWith('.avi');
  }

  static String? _supportedContentTypeForPath(
    String pathOrName, {
    required bool isVideo,
  }) {
    final mimeType = _canonicalizeContentType(lookupMimeType(pathOrName));
    if (mimeType != null) {
      if (_supportedImageContentTypes.contains(mimeType) ||
          _supportedVideoContentTypes.contains(mimeType)) {
        return mimeType;
      }
      return null;
    }
    final p = pathOrName.toLowerCase();
    if (!isVideo) {
      if (p.endsWith('.heic') || p.endsWith('.heif')) {
        return 'image/heic';
      }
      return 'image/jpeg';
    }
    if (p.endsWith('.mov')) return 'video/quicktime';
    if (p.endsWith('.webm')) return 'video/webm';
    if (p.endsWith('.mp4') || p.endsWith('.m4v')) return 'video/mp4';
    return null;
  }

  static String? _supportedThumbnailContentTypeForPath(String pathOrName) {
    final mimeType = _canonicalizeContentType(lookupMimeType(pathOrName));
    if (mimeType != null &&
        _supportedThumbnailContentTypes.contains(mimeType)) {
      return mimeType;
    }
    return null;
  }

  static String? _canonicalizeContentType(String? raw) {
    if (raw == null || raw.trim().isEmpty) {
      return null;
    }
    final mimeType = raw.split(';').first.trim().toLowerCase();
    switch (mimeType) {
      case 'image/jpg':
        return 'image/jpeg';
      case 'image/heic-sequence':
      case 'image/heif-sequence':
        return 'image/heic';
      case 'video/x-m4v':
        return 'video/mp4';
      default:
        return mimeType;
    }
  }

  static String _preferredExtensionForContentType(String contentType) {
    switch (contentType) {
      case 'image/jpeg':
        return '.jpg';
      case 'image/png':
        return '.png';
      case 'image/webp':
        return '.webp';
      case 'video/quicktime':
        return '.mov';
      case 'video/webm':
        return '.webm';
      case 'video/mp4':
        return '.mp4';
      default:
        return path.extension(contentType).isNotEmpty
            ? path.extension(contentType)
            : '';
    }
  }

  static Future<String?> _generateVideoThumbnail(String videoPath) async {
    final tempDir = await getTemporaryDirectory();
    return VideoThumbnail.thumbnailFile(
      video: videoPath,
      thumbnailPath: tempDir.path,
      imageFormat: ImageFormat.JPEG,
      maxWidth: 480,
      quality: 75,
    );
  }

  static Future<String?> _generateImageThumbnail(String imagePath) async {
    final tempDir = await getTemporaryDirectory();
    final target =
        '${tempDir.path}/review_thumb_${DateTime.now().microsecondsSinceEpoch}.jpg';
    final out = await FlutterImageCompress.compressAndGetFile(
      imagePath,
      target,
      format: CompressFormat.jpeg,
      quality: 75,
      minWidth: 480,
      minHeight: 480,
      keepExif: false,
    );
    return out?.path;
  }
}
