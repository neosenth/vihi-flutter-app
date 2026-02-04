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

  Future<VideoResult<videov1.ConfirmVideoUploadResponse>> createVideoPost({
    required io.File file,
    required String description,
    String? locationName,
    double? latitude,
    double? longitude,
    List<String>? hashtags,
    List<String>? mentions,
    String? estimatedAmount,
    String? urgency,
  }) async {
    try {
      final String filename = file.path.split('/').last;
      final bytes = await file.readAsBytes();
      final length = bytes.length;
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
        );
      }

      // Using the latest Client from v0.0.45
      final initResp = await _videoClient.initiateVideoUpload(initReq);

      print('DEBUG: InitiateUpload success. VideoId: ${initResp.videoId}');

      // Verification: Check first 16 bytes for MP4 header (ftyp)
      if (bytes.length > 16) {
        final header = bytes
            .sublist(0, 16)
            .map((b) => b.toRadixString(16).padLeft(2, '0'))
            .join(' ');
        print('DEBUG: Video File Header: $header');
        if (!header.contains('66 74 79 70')) {
          // "ftyp" in hex
          print(
            'DEBUG: ⚠️ WARNING: Video file does not have a standard MP4 header!',
          );
        }
      }

      print('DEBUG: IsMultipart: ${initResp.isMultipart}');
      if (initResp.headers.isNotEmpty) {
        print('DEBUG: Init Headers: ${initResp.headers}');
      }

      final List<videov1.UploadPartResult> uploadedParts = [];
      String overallEtag = '';

      if (initResp.isMultipart) {
        print(
          'DEBUG: Starting Multipart Upload with ${initResp.parts.length} parts',
        );
        final client = io.HttpClient();

        for (final part in initResp.parts) {
          final start = part.startByte.toInt();
          final end = part.endByte.toInt();
          final partBytes = bytes.sublist(start, end + 1);

          print(
            'DEBUG: Uploading Part ${part.partNumber} (${partBytes.length} bytes)',
          );
          final request = await client.putUrl(Uri.parse(part.uploadUrl));

          // Add headers from initiation if any (Backend might require them for parts too)
          initResp.headers.forEach((key, value) {
            request.headers.set(key, value);
          });

          request.headers.set('Content-Length', partBytes.length.toString());
          request.add(partBytes);

          final response = await request.close();
          final etag =
              response.headers.value('etag')?.replaceAll('"', '') ?? '';
          print(
            'DEBUG: Part ${part.partNumber} Response: ${response.statusCode}, ETag: $etag',
          );

          if (response.statusCode < 200 || response.statusCode >= 300) {
            return VideoResult.failure(
              'Part ${part.partNumber} upload failed: ${response.statusCode}',
            );
          }

          uploadedParts.add(
            videov1.UploadPartResult(partNumber: part.partNumber, etag: etag),
          );
        }
      } else {
        print('DEBUG: Starting Single File Upload to: ${initResp.uploadUrl}');
        final client = io.HttpClient();
        final request = await client.putUrl(Uri.parse(initResp.uploadUrl));

        // Add required headers (including Content-Type etc)
        initResp.headers.forEach((key, value) {
          request.headers.set(key, value);
          print('DEBUG: Setting Header: $key = $value');
        });

        // Ensure Content-Length is set to avoid 411 error
        request.headers.set('Content-Length', bytes.length.toString());

        request.add(bytes);
        final response = await request.close();

        // Log raw etag to see if quotes are the issue
        final rawEtag = response.headers.value('etag') ?? '';
        print(
          'DEBUG: Single Upload Response: ${response.statusCode}, Raw ETag: $rawEtag',
        );

        overallEtag = rawEtag.replaceAll('"', '');

        if (response.statusCode < 200 || response.statusCode >= 300) {
          return VideoResult.failure('Upload failed: ${response.statusCode}');
        }
      }

      // 4. Confirm Video Upload (Triggers the processing worker)
      print(
        'DEBUG: Confirming upload for videoId: ${initResp.videoId} with ETag: $overallEtag',
      );
      final confirmReq = videov1.ConfirmVideoUploadRequest(
        videoId: initResp.videoId,
      );

      if (initResp.isMultipart) {
        confirmReq.parts.addAll(uploadedParts);
      } else {
        confirmReq.etag = overallEtag;
      }

      final confirmResp = await _videoClient.confirmVideoUpload(confirmReq);
      print(
        'DEBUG: Confirm success. VideoId: ${confirmResp.video.id}, JobId: ${confirmResp.processingJobId}',
      );

      return VideoResult.success(confirmResp);
    } on connect.ConnectException catch (e) {
      return VideoResult.failure(e.message);
    } catch (e) {
      return VideoResult.failure(e.toString());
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
      print('DEBUG: Video ${v.id} already has URLs from backend. Using them.');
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
            'https://media.vihi.neosenth.com/thumbnails/${v.userId}/${v.id}/default.jpg';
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
