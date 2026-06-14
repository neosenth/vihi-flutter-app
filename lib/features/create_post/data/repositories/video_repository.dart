import 'dart:async';
import 'dart:io' as io;
import 'package:connectrpc/connect.dart' as connect;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fixnum/fixnum.dart';
import 'package:vihi_api/video/v1/video.pb.dart' as videov1;
import 'package:vihi_api/video/v1/video.connect.client.dart';

import '../../../../core/network/api_client.dart';
import '../../../../core/network/transient_retry.dart';
import '../../../../core/services/background_media_queue.dart';

/// Result wrapper for video operations
class VideoResult<T> {
  final T? data;
  final String? error;
  final bool isSuccess;

  VideoResult.success(this.data) : error = null, isSuccess = true;

  VideoResult.failure(this.error) : data = null, isSuccess = false;
}

/// Video repository for handling video uploads and post creation
class VideoRepository {
  final connect.Transport _transport;

  VideoRepository(this._transport);

  /// Create a new VideoServiceClient for API calls
  VideoServiceClient get _videoClient => VideoServiceClient(_transport);

  /// Invoke progress callback without letting it abort the upload (e.g. if state update throws after navigation).
  static void _safeProgress(
    void Function(double progress, String stage)? onUploadProgress,
    double progress,
    String stage,
  ) {
    try {
      onUploadProgress?.call(progress, stage);
    } catch (_) {
      // Ignore so upload continues; notifier may have been updated from a disposed context.
    }
  }

  Future<VideoResult<videov1.ConfirmVideoUploadResponse>> createVideoPost({
    required io.File file,
    required String contentId,
    io.File? thumbnailFile,
    void Function(double progress, String stage)? onUploadProgress,
  }) async {
    try {
      _safeProgress(onUploadProgress, 0, 'Initiating upload...');
      final String filename = file.path.split('/').last;
      final length = await file.length();
      final mimeType = videoUploadContentTypeForFilename(filename);

      // 1. Initiate media upload for an existing content draft.
      final initReq = videov1.InitiateVideoUploadRequest(
        filename: filename,
        fileSize: Int64(length),
        contentType: mimeType,
        contentId: contentId,
      );

      // Using the latest Client from v0.0.45. Timeout so we don't stay stuck at "Initiating upload...".
      const initiateTimeout = Duration(seconds: 45);
      final initResp = await _videoClient
          .initiateVideoUpload(initReq)
          .timeout(
            initiateTimeout,
            onTimeout: () {
              throw TimeoutException(
                'Upload could not start. Check your connection and try again.',
                initiateTimeout,
              );
            },
          );

      // Upload thumbnail first (small) so it's already in metadata before video upload.
      if (thumbnailFile != null) {
        _safeProgress(onUploadProgress, 0, 'Uploading cover...');
        final thumbResult = await _uploadCustomThumbnail(
          videoId: initResp.videoId,
          thumbnailFile: thumbnailFile,
        );
        if (!thumbResult.isSuccess) {
          return VideoResult.failure(
            thumbResult.error ?? 'Thumbnail upload failed',
          );
        }
        _safeProgress(onUploadProgress, 0, 'Cover uploaded');
      }

      // Lightweight container sanity check. Non-fatal: server-side validation
      // and MediaConvert remain the source of truth.
      try {
        final raf = await file.open();
        try {
          final headerBytes = await raf.read(16);
          if (headerBytes.isNotEmpty) {
            looksLikeDeclaredVideoContainer(headerBytes, mimeType);
          }
        } finally {
          await raf.close();
        }
      } catch (e) {
        // Non-fatal
      }

      final List<videov1.UploadPartResult> uploadedParts = [];
      String overallEtag = '';
      final queue = BackgroundMediaQueue.instance;

      if (initResp.isMultipart) {
        var uploadedBytes = 0;
        for (final part in initResp.parts) {
          final start = part.startByte.toInt();
          final end = part.endByte.toInt();
          final partSize = (end - start) + 1;

          final task = await queue.enqueueUpload(
            filePath: file.path,
            uploadUrl: part.uploadUrl,
            headers: Map<String, String>.from(initResp.headers),
            fileSize: partSize,
            tag: 'post_video',
            rangeStart: start,
            rangeEnd: end,
          );

          final completed = await queue.awaitTask(task.id);
          if (completed.status != MediaTaskStatus.completed) {
            return VideoResult.failure(
              'Part ${part.partNumber} upload failed: ${completed.error}',
            );
          }

          final etag =
              (completed as UploadTask).etag?.replaceAll('"', '') ?? '';
          uploadedParts.add(
            videov1.UploadPartResult(partNumber: part.partNumber, etag: etag),
          );

          uploadedBytes += partSize;
          final progress = length > 0
              ? (uploadedBytes / length).clamp(0.0, 1.0)
              : 0.0;
          _safeProgress(onUploadProgress, progress, 'Uploading video...');
        }
      } else {
        final task = await queue.enqueueUpload(
          filePath: file.path,
          uploadUrl: initResp.uploadUrl,
          headers: Map<String, String>.from(initResp.headers),
          fileSize: length,
          tag: 'post_video',
        );

        final sub = queue.watchTask(task.id).listen((update) {
          _safeProgress(
            onUploadProgress,
            update.progress,
            'Uploading video...',
          );
        });

        try {
          final completed = await queue.awaitTask(task.id);
          if (completed.status != MediaTaskStatus.completed) {
            return VideoResult.failure('Upload failed: ${completed.error}');
          }
          overallEtag =
              (completed as UploadTask).etag?.replaceAll('"', '') ?? '';
        } finally {
          await sub.cancel();
        }
      }

      // 4. Confirm Video Upload (Triggers the processing worker)
      _safeProgress(onUploadProgress, 1, 'Finalizing upload...');
      final confirmReq = videov1.ConfirmVideoUploadRequest(
        videoId: initResp.videoId,
      );

      if (initResp.isMultipart) {
        confirmReq.parts.addAll(uploadedParts);
      } else {
        confirmReq.etag = overallEtag;
      }

      // confirmVideoUpload is idempotent (same videoId + ETags), so retry it on
      // a transient connection drop instead of discarding the uploaded video.
      final confirmResp = await retryTransient(
        () => _videoClient.confirmVideoUpload(confirmReq),
      );

      return VideoResult.success(confirmResp);
    } on TimeoutException catch (e) {
      return VideoResult.failure(
        e.message ?? 'Upload timed out. Check your connection and try again.',
      );
    } on connect.ConnectException catch (e) {
      return VideoResult.failure(e.message);
    } catch (e) {
      return VideoResult.failure(e.toString());
    }
  }

  Future<VideoResult<videov1.ConfirmThumbnailUploadResponse>>
  _uploadCustomThumbnail({
    required String videoId,
    required io.File thumbnailFile,
  }) async {
    try {
      final thumbFilename = thumbnailFile.path.split('/').last;
      final thumbSize = await thumbnailFile.length();
      final thumbContentType = _getImageMimeType(thumbFilename);

      final initThumbReq = videov1.InitiateThumbnailUploadRequest(
        videoId: videoId,
        filename: thumbFilename,
        fileSize: Int64(thumbSize),
        contentType: thumbContentType,
      );

      final initThumbResp = await _videoClient.initiateThumbnailUpload(
        initThumbReq,
      );

      final queue = BackgroundMediaQueue.instance;
      final task = await queue.enqueueUpload(
        filePath: thumbnailFile.path,
        uploadUrl: initThumbResp.uploadUrl,
        headers: Map<String, String>.from(initThumbResp.headers),
        fileSize: thumbSize,
        tag: 'post_thumbnail',
      );

      final completed = await queue.awaitTask(task.id);
      if (completed.status != MediaTaskStatus.completed) {
        return VideoResult.failure(
          'Thumbnail upload failed: ${completed.error}',
        );
      }
      final etag = (completed as UploadTask).etag?.replaceAll('"', '') ?? '';

      if (etag.isEmpty) {
        return VideoResult.failure('Thumbnail upload ETag missing');
      }

      final confirmReq = videov1.ConfirmThumbnailUploadRequest(
        videoId: videoId,
        etag: etag,
      );
      // Idempotent (same videoId + ETag) -- safe to retry on a transient drop.
      final confirmResp = await retryTransient(
        () => _videoClient.confirmThumbnailUpload(confirmReq),
      );
      return VideoResult.success(confirmResp);
    } on connect.ConnectException catch (e) {
      return VideoResult.failure(e.message);
    } catch (e) {
      return VideoResult.failure(e.toString());
    }
  }

  String _getImageMimeType(String filename) {
    final ext = filename.split('.').last.toLowerCase();
    switch (ext) {
      case 'jpg':
      case 'jpeg':
        return 'image/jpeg';
      case 'png':
        return 'image/png';
      case 'webp':
        return 'image/webp';
      default:
        return 'application/octet-stream';
    }
  }

  /// Get a single video by ID
  Future<VideoResult<videov1.GetVideoResponse>> getVideo(String videoId) async {
    try {
      final request = videov1.GetVideoRequest(id: videoId);
      final response = await _videoClient.getVideo(request);
      return VideoResult.success(response);
    } on connect.ConnectException catch (e) {
      return VideoResult.failure(e.message);
    } catch (e) {
      return VideoResult.failure(e.toString());
    }
  }

  /// Re-trigger confirmation for a stuck video
  Future<VideoResult<videov1.ConfirmVideoUploadResponse>> reConfirmVideo(
    String videoId,
  ) async {
    try {
      final request = videov1.ConfirmVideoUploadRequest(videoId: videoId);
      final response = await _videoClient.confirmVideoUpload(request);
      return VideoResult.success(response);
    } on connect.ConnectException catch (e) {
      return VideoResult.failure(e.message);
    } catch (e) {
      return VideoResult.failure(e.toString());
    }
  }

  /// Get playback URLs for a video (including security tokens/cookies)
  Future<VideoResult<videov1.GetPlaybackURLsResponse>> getPlaybackURLs(
    String videoId,
  ) async {
    try {
      final request = videov1.GetPlaybackURLsRequest(videoId: videoId);
      final response = await _videoClient.getPlaybackURLs(request);
      return VideoResult.success(response);
    } on connect.ConnectException catch (e) {
      return VideoResult.failure(e.message);
    } catch (e) {
      return VideoResult.failure(e.toString());
    }
  }
}

String videoUploadContentTypeForFilename(String filename) {
  final ext = filename.split('.').last.toLowerCase();
  switch (ext) {
    case 'mp4':
      return 'video/mp4';
    case 'm4v':
      return 'video/x-m4v';
    case 'mov':
      return 'video/quicktime';
    case 'webm':
      return 'video/webm';
    case 'avi':
      return 'video/x-msvideo';
    case 'mkv':
      return 'video/x-matroska';
    default:
      return 'application/octet-stream';
  }
}

bool looksLikeDeclaredVideoContainer(List<int> header, String mimeType) {
  if (mimeType == 'video/webm') {
    return header.length >= 4 &&
        header[0] == 0x1a &&
        header[1] == 0x45 &&
        header[2] == 0xdf &&
        header[3] == 0xa3;
  }
  if (mimeType == 'video/mp4' ||
      mimeType == 'video/x-m4v' ||
      mimeType == 'video/quicktime') {
    for (var i = 0; i <= header.length - 4; i++) {
      if (header[i] == 0x66 &&
          header[i + 1] == 0x74 &&
          header[i + 2] == 0x79 &&
          header[i + 3] == 0x70) {
        return true;
      }
    }
    return false;
  }
  return true;
}

/// Provider for VideoRepository
final videoRepositoryProvider = Provider<VideoRepository>((ref) {
  final transport = ref.watch(transportProvider);
  return VideoRepository(transport);
});
