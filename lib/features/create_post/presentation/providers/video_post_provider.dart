import 'dart:io' as io;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vihi_api/video/v1/video.pbenum.dart';
import '../../data/repositories/video_repository.dart';

class VideoPostState {
  static const _unset = Object();

  final bool isUploading;
  final bool isProcessing;
  final String? error;
  final bool isSuccess;
  final String? processingMessage;
  final double? uploadProgress; // 0..1 (upload only)
  final String? uploadStage; // e.g. "Uploading cover", "Uploading video"

  // Local-first playback + later switch to HLS
  final String? localVideoPath;
  final String? videoId;
  final String? hlsUrl;
  final String? thumbnailUrl;

  const VideoPostState({
    this.isUploading = false,
    this.isProcessing = false,
    this.error,
    this.isSuccess = false,
    this.processingMessage,
    this.uploadProgress,
    this.uploadStage,
    this.localVideoPath,
    this.videoId,
    this.hlsUrl,
    this.thumbnailUrl,
  });

  VideoPostState copyWith({
    bool? isUploading,
    bool? isProcessing,
    Object? error = _unset,
    bool? isSuccess,
    String? processingMessage,
    double? uploadProgress,
    String? uploadStage,
    String? localVideoPath,
    String? videoId,
    String? hlsUrl,
    String? thumbnailUrl,
  }) {
    return VideoPostState(
      isUploading: isUploading ?? this.isUploading,
      isProcessing: isProcessing ?? this.isProcessing,
      error: error == _unset ? this.error : error as String?,
      isSuccess: isSuccess ?? this.isSuccess,
      processingMessage: processingMessage ?? this.processingMessage,
      uploadProgress: uploadProgress ?? this.uploadProgress,
      uploadStage: uploadStage ?? this.uploadStage,
      localVideoPath: localVideoPath ?? this.localVideoPath,
      videoId: videoId ?? this.videoId,
      hlsUrl: hlsUrl ?? this.hlsUrl,
      thumbnailUrl: thumbnailUrl ?? this.thumbnailUrl,
    );
  }
}

/// Video post notifier (Riverpod 3 Notifier)
class VideoPostNotifier extends Notifier<VideoPostState> {
  @override
  VideoPostState build() => const VideoPostState();

  Future<bool> createPost({
    required io.File file,
    io.File? thumbnailFile,
    required String description,
    String? locationName,
    double? latitude,
    double? longitude,
    List<String>? hashtags,
    List<String>? mentions,
    String? estimatedAmount,
    String? urgency,
  }) async {
    state = state.copyWith(
      isUploading: true,
      isProcessing: false,
      error: null,
      isSuccess: false,
      uploadProgress: 0,
      uploadStage: 'Initiating upload...',
      localVideoPath: file.path,
      videoId: null,
      hlsUrl: null,
      thumbnailUrl: null,
    );

    final repository = ref.read(videoRepositoryProvider);
    final result = await repository.createVideoPost(
      file: file,
      thumbnailFile: thumbnailFile,
      description: description,
      locationName: locationName,
      latitude: latitude,
      longitude: longitude,
      hashtags: hashtags,
      mentions: mentions,
      estimatedAmount: estimatedAmount,
      urgency: urgency,
      onUploadProgress: (progress, stage) {
        state = state.copyWith(uploadProgress: progress, uploadStage: stage);
      },
    );

    if (result.isSuccess) {
      final videoId = result.data!.video.id;
      state = state.copyWith(
        isUploading: false,
        isProcessing: true,
        uploadProgress: 1,
        uploadStage: 'Upload complete',
        videoId: videoId,
        thumbnailUrl: result.data!.video.thumbnailUrl.isNotEmpty
            ? result.data!.video.thumbnailUrl
            : null,
        processingMessage: 'Files uploaded! Processing your video...',
      );

      bool isReady = false;
      int attempts = 0;
      const maxAttempts = 15;

      while (!isReady && attempts < maxAttempts) {
        attempts++;
        await Future.delayed(const Duration(seconds: 2));

        final statusResult = await repository.getVideo(videoId);
        if (statusResult.isSuccess) {
          final video = statusResult.data!.video;
          final status = video.status;

          if (status == VideoStatus.VIDEO_STATUS_READY) {
            isReady = true;
          } else if (status == VideoStatus.VIDEO_STATUS_FAILED) {
            state = state.copyWith(
              isProcessing: false,
              error: 'Video processing failed on server.',
            );
            return false;
          }
        }
      }

      // When ready, fetch HLS playback URLs (so feed can switch local -> HLS).
      if (isReady) {
        final playback = await repository.getPlaybackURLs(videoId);
        if (playback.isSuccess) {
          state = state.copyWith(
            hlsUrl: playback.data!.hlsUrl.isNotEmpty
                ? playback.data!.hlsUrl
                : null,
            thumbnailUrl: playback.data!.thumbnailUrl.isNotEmpty
                ? playback.data!.thumbnailUrl
                : state.thumbnailUrl,
          );
        }
      }

      state = state.copyWith(
        isProcessing: false,
        isSuccess: true,
        processingMessage: isReady
            ? 'Video is live!'
            : 'Video uploaded and processing...',
      );
      return true;
    } else {
      state = state.copyWith(
        isUploading: false,
        isProcessing: false,
        error: result.error ?? 'Failed to create post',
      );
      return false;
    }
  }

  void reset() {
    state = const VideoPostState();
  }
}

final videoPostProvider = NotifierProvider<VideoPostNotifier, VideoPostState>(
  VideoPostNotifier.new,
);
