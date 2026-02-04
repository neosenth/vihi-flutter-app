import 'dart:io' as io;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vihi_api/video/v1/video.pbenum.dart';
import '../../data/repositories/video_repository.dart';

class VideoPostState {
  final bool isUploading;
  final bool isProcessing;
  final String? error;
  final bool isSuccess;
  final String? processingMessage;

  const VideoPostState({
    this.isUploading = false,
    this.isProcessing = false,
    this.error,
    this.isSuccess = false,
    this.processingMessage,
  });

  VideoPostState copyWith({
    bool? isUploading,
    bool? isProcessing,
    String? error,
    bool? isSuccess,
    String? processingMessage,
  }) {
    return VideoPostState(
      isUploading: isUploading ?? this.isUploading,
      isProcessing: isProcessing ?? this.isProcessing,
      error: error,
      isSuccess: isSuccess ?? this.isSuccess,
      processingMessage: processingMessage ?? this.processingMessage,
    );
  }
}

/// Video post notifier (Riverpod 3 Notifier)
class VideoPostNotifier extends Notifier<VideoPostState> {
  @override
  VideoPostState build() => const VideoPostState();

  Future<bool> createPost({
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
    state = state.copyWith(isUploading: true, isProcessing: false, error: null);

    final repository = ref.read(videoRepositoryProvider);
    final result = await repository.createVideoPost(
      file: file,
      description: description,
      locationName: locationName,
      latitude: latitude,
      longitude: longitude,
      hashtags: hashtags,
      mentions: mentions,
      estimatedAmount: estimatedAmount,
      urgency: urgency,
    );

    if (result.isSuccess) {
      final videoId = result.data!.video.id;
      state = state.copyWith(
        isUploading: false,
        isProcessing: true,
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

      state = state.copyWith(
        isProcessing: false,
        isSuccess: true,
        processingMessage:
            isReady ? 'Video is live!' : 'Video uploaded and processing...',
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

final videoPostProvider =
    NotifierProvider<VideoPostNotifier, VideoPostState>(VideoPostNotifier.new);
