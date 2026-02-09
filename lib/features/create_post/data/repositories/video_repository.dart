import 'dart:async';
import 'dart:io' as io;
import 'package:connectrpc/connect.dart' as connect;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fixnum/fixnum.dart';
import 'package:vihi_api/video/v1/video.pb.dart' as videov1;
import 'package:vihi_api/common/v1/pagination.pb.dart' as common;
import 'package:vihi_api/video/v1/video.connect.client.dart';

import '../../../../core/network/api_client.dart';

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
    io.File? thumbnailFile,
    required String description,
    String? locationName,
    double? latitude,
    double? longitude,
    String? placeId,
    List<String>? hashtags,
    List<String>? mentions,
    String? estimatedAmount,
    String? urgency,
    void Function(double progress, String stage)? onUploadProgress,
  }) async {
    try {
      _safeProgress(onUploadProgress, 0, 'Initiating upload...');
      final String filename = file.path.split('/').last;
      final length = await file.length();
      final mimeType = _getMimeType(filename);

      // Append task metadata to description if provided (temporary until backend supports it)
      String finalDescription = description;
      if (estimatedAmount != null && estimatedAmount.isNotEmpty) {
        finalDescription += '\n\n💰 Estimated Amount: $estimatedAmount';
      }
      if (urgency != null && urgency.isNotEmpty) {
        String urgencyLabel = urgency;
        if (urgency == 'urgent') {
          urgencyLabel = '🔴 Urgent';
        } else if (urgency == 'high_priority') {
          urgencyLabel = '⚡ High Priority';
        } else if (urgency == 'custom') {
          urgencyLabel = '✏️ Custom';
        }
        finalDescription += '\n🚨 Urgency: $urgencyLabel';
      }

      // 1. Initiate Upload
      final initReq = videov1.InitiateVideoUploadRequest(
        filename: filename,
        fileSize: Int64(length),
        contentType: mimeType,
        description: finalDescription,
        visibility: videov1.VideoVisibility.VIDEO_VISIBILITY_PUBLIC,
        hashtags: hashtags ?? [],
        mentions: mentions ?? [],
      );

      if (locationName != null || latitude != null) {
        initReq.location = videov1.Location(
          placeName: locationName ?? '',
          latitude: latitude ?? 0.0,
          longitude: longitude ?? 0.0,
          placeId: placeId ?? '',
        );
      }

      // Using the latest Client from v0.0.45. Timeout so we don't stay stuck at "Initiating upload...".
      const initiateTimeout = Duration(seconds: 45);
      final initResp = await _videoClient
          .initiateVideoUpload(initReq)
          .timeout(initiateTimeout, onTimeout: () {
        throw TimeoutException(
          'Upload could not start. Check your connection and try again.',
          initiateTimeout,
        );
      });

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

      // Verification: Check first 16 bytes for MP4 header (ftyp)
      try {
        final raf = await file.open();
        try {
          final headerBytes = await raf.read(16);
          if (headerBytes.isNotEmpty) {
            final header = headerBytes
                .map((b) => b.toRadixString(16).padLeft(2, '0'))
                .join(' ');
            if (!header.contains('66 74 79 70')) {
              // Non-fatal: allow upload; server-side validation will handle if needed.
            }
          }
        } finally {
          await raf.close();
        }
      } catch (e) {
        // Non-fatal
      }

      final List<videov1.UploadPartResult> uploadedParts = [];
      String overallEtag = '';

      if (initResp.isMultipart) {
        final client = io.HttpClient();
        var uploadedBytes = 0;
        try {
          for (final part in initResp.parts) {
            final start = part.startByte.toInt();
            final end = part.endByte.toInt();
            final partSize = (end - start) + 1;

            final request = await client.putUrl(Uri.parse(part.uploadUrl));

            // Add headers from initiation if any (Backend might require them for parts too)
            initResp.headers.forEach((key, value) {
              request.headers.set(key, value);
            });

            request.headers.set('Content-Length', partSize.toString());

            // Stream from disk to avoid large in-memory buffers.
            await request.addStream(file.openRead(start, end + 1));

            final response = await request.close();
            final etag =
                response.headers.value('etag')?.replaceAll('"', '') ?? '';

            if (response.statusCode < 200 || response.statusCode >= 300) {
              return VideoResult.failure(
                'Part ${part.partNumber} upload failed: ${response.statusCode}',
              );
            }

            uploadedParts.add(
              videov1.UploadPartResult(partNumber: part.partNumber, etag: etag),
            );

            uploadedBytes += partSize;
            final progress = length > 0
                ? (uploadedBytes / length).clamp(0.0, 1.0)
                : 0.0;
            _safeProgress(onUploadProgress, progress, 'Uploading video...');
          }
        } finally {
          client.close(force: true);
        }
      } else {
        final client = io.HttpClient();
        try {
          final request = await client.putUrl(Uri.parse(initResp.uploadUrl));

          // Add required headers (including Content-Type etc)
          initResp.headers.forEach((key, value) {
            request.headers.set(key, value);
          });

          // Ensure Content-Length is set to avoid 411 error
          request.headers.set('Content-Length', length.toString());

          var uploadedBytes = 0;
          final Stream<List<int>> progressStream = file.openRead().transform(
            StreamTransformer<List<int>, List<int>>.fromHandlers(
              handleData: (List<int> chunk, EventSink<List<int>> sink) {
                uploadedBytes += chunk.length;
                final progress = length > 0
                    ? (uploadedBytes / length).clamp(0.0, 1.0)
                    : 0.0;
                _safeProgress(onUploadProgress, progress, 'Uploading video...');
                sink.add(chunk);
              },
            ),
          );

          await request.addStream(progressStream);
          final response = await request.close();

          // Extract ETag
          final rawEtag = response.headers.value('etag') ?? '';

          overallEtag = rawEtag.replaceAll('"', '');

          if (response.statusCode < 200 || response.statusCode >= 300) {
            return VideoResult.failure('Upload failed: ${response.statusCode}');
          }
        } finally {
          client.close(force: true);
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

      final confirmResp = await _videoClient.confirmVideoUpload(confirmReq);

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

      final client = io.HttpClient();
      String etag = '';
      try {
        final request = await client.putUrl(Uri.parse(initThumbResp.uploadUrl));
        initThumbResp.headers.forEach((key, value) {
          request.headers.set(key, value);
        });
        request.headers.set('Content-Length', thumbSize.toString());
        await request.addStream(thumbnailFile.openRead());

        final response = await request.close();
        final rawEtag = response.headers.value('etag') ?? '';
        etag = rawEtag.replaceAll('"', '');

        if (response.statusCode < 200 || response.statusCode >= 300) {
          return VideoResult.failure(
            'Thumbnail upload failed: ${response.statusCode}',
          );
        }
        if (etag.isEmpty) {
          return VideoResult.failure('Thumbnail upload ETag missing');
        }
      } finally {
        client.close(force: true);
      }

      final confirmReq = videov1.ConfirmThumbnailUploadRequest(
        videoId: videoId,
        etag: etag,
      );
      final confirmResp = await _videoClient.confirmThumbnailUpload(confirmReq);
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

  String _getMimeType(String filename) {
    final ext = filename.split('.').last.toLowerCase();
    switch (ext) {
      case 'mp4':
        return 'video/mp4';
      case 'mov':
        return 'video/quicktime';
      case 'avi':
        return 'video/x-msvideo';
      case 'mkv':
        return 'video/x-matroska';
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

  /// Get videos for a specific user
  Future<VideoResult<videov1.GetUserVideosResponse>> getUserVideos({
    required String userId,
    int page = 1,
    int pageSize = 20,
    videov1.VideoVisibility visibility =
        videov1.VideoVisibility.VIDEO_VISIBILITY_PUBLIC,
  }) async {
    try {
      final request = videov1.GetUserVideosRequest(
        userId: userId,
        pagination: common.PaginationRequest(page: page, pageSize: pageSize),
        visibility: visibility,
      );

      final response = await _videoClient.getUserVideos(request);

      // Hydrate videos with predictable URLs if missing
      for (var v in response.videos) {
        _hydrateVideo(v);
      }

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

  void _hydrateVideo(videov1.Video v) {
    // Determine the base state
    final isReady = v.status == videov1.VideoStatus.VIDEO_STATUS_READY;
    final isFailed = v.status == videov1.VideoStatus.VIDEO_STATUS_FAILED;

    // IF the backend ALREADY gave us a URL, do NOT touch it.
    // This is crucial because your worker might use a different filename.
    if (v.videoUrl.isNotEmpty && v.thumbnailUrl.isNotEmpty) {
      return;
    }

    if (isReady || isFailed) {
      if (v.videoUrl.isEmpty) {
        if (isReady) {
          v.videoUrl =
              'https://media.vihi.neosenth.com/videos/${v.userId}/${v.id}/processed/hls/master.m3u8';
        } else {
          v.videoUrl =
              'https://media.vihi.neosenth.com/videos/${v.userId}/${v.id}/source/original.mp4';
        }
      }

      if (v.thumbnailUrl.isEmpty) {
        // Construct the expected default path if the server hasn't filled it yet
        v.thumbnailUrl =
            'https://media.vihi.neosenth.com/videos/${v.userId}/${v.id}/thumbnail/default.jpg';
      }
    }
  }

  /// Delete a video by ID
  Future<VideoResult<void>> deleteVideo(String videoId) async {
    try {
      final request = videov1.DeleteVideoRequest(id: videoId);
      await _videoClient.deleteVideo(request);
      return VideoResult.success(null);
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

/// Provider for VideoRepository
final videoRepositoryProvider = Provider<VideoRepository>((ref) {
  final transport = ref.watch(transportProvider);
  return VideoRepository(transport);
});
