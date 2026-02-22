import 'dart:io' as io;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vihi_api/video/v1/video.pbenum.dart';
import 'package:vihi_api/video/v1/video.pb.dart' as videov1;
import '../../../job/data/repositories/job_repository.dart';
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

  /// When true, video uploaded but job creation or is_job update failed (partial failure).
  final bool jobCreateFailed;

  /// User-safe message when jobCreateFailed is true (e.g. for snackbar).
  final String? jobFailureMessage;

  bool get isPostInProgress => isUploading || isProcessing;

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
    this.jobCreateFailed = false,
    this.jobFailureMessage,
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
    bool? jobCreateFailed,
    Object? jobFailureMessage = _unset,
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
      jobCreateFailed: jobCreateFailed ?? this.jobCreateFailed,
      jobFailureMessage: jobFailureMessage == _unset
          ? this.jobFailureMessage
          : jobFailureMessage as String?,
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
    String? placeId,
    List<String>? hashtags,
    List<String>? mentions,
    String? estimatedAmount,
    String? urgency,
    bool isJob = false,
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
      jobCreateFailed: false,
      jobFailureMessage: null,
    );

    try {
      return await _createPostImpl(
        file: file,
        thumbnailFile: thumbnailFile,
        description: description,
        locationName: locationName,
        latitude: latitude,
        longitude: longitude,
        placeId: placeId,
        hashtags: hashtags,
        mentions: mentions,
        estimatedAmount: estimatedAmount,
        urgency: urgency,
        isJob: isJob,
      );
    } catch (e) {
      state = state.copyWith(
        isUploading: false,
        isProcessing: false,
        error: e is Exception ? e.toString() : 'Upload failed',
      );
      return false;
    }
  }

  Future<bool> _createPostImpl({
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
    bool isJob = false,
  }) async {
    if (latitude == null || longitude == null) {
      state = state.copyWith(
        isUploading: false,
        isProcessing: false,
        error: 'Location is required to create a post.',
      );
      return false;
    }
    if (latitude < -90 ||
        latitude > 90 ||
        longitude < -180 ||
        longitude > 180) {
      state = state.copyWith(
        isUploading: false,
        isProcessing: false,
        error: 'Invalid location coordinates. Please pick your location again.',
      );
      return false;
    }

    final repository = ref.read(videoRepositoryProvider);
    final jobRepo = ref.read(jobRepositoryProvider);
    String? reservationId;
    bool reservationConsumed = false;

    Future<void> releaseReservationIfNeeded() async {
      if (!isJob ||
          reservationConsumed ||
          reservationId == null ||
          reservationId.isEmpty) {
        return;
      }
      await jobRepo.releaseJobPostSlot(reservationId);
    }

    if (isJob) {
      final reserveResult = await jobRepo.reserveJobPostSlot();
      if (!reserveResult.isSuccess || reserveResult.data == null) {
        state = state.copyWith(
          isUploading: false,
          isProcessing: false,
          error:
              reserveResult.error ??
              'Unable to reserve job posting slot right now.',
        );
        return false;
      }
      final reserveResp = reserveResult.data!;
      if (!reserveResp.allowed || reserveResp.reservationId.isEmpty) {
        state = state.copyWith(
          isUploading: false,
          isProcessing: false,
          error: 'Daily job posting limit reached. Try again tomorrow.',
        );
        return false;
      }
      reservationId = reserveResp.reservationId;
    }

    final result = await repository.createVideoPost(
      file: file,
      thumbnailFile: thumbnailFile,
      description: description,
      locationName: locationName,
      latitude: latitude,
      longitude: longitude,
      placeId: placeId,
      hashtags: hashtags,
      mentions: mentions,
      estimatedAmount: estimatedAmount,
      urgency: urgency,
      isJob: isJob,
      jobPostReservationId: reservationId,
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

      // Job flow: run as soon as we have videoId (not gated on VIDEO_STATUS_READY).
      // Ensures is_job is set and CreateJob is sent even if processing is slow.
      if (isJob) {
        final created = await _createJobWithReservation(
          videoId: videoId,
          reservationId: reservationId ?? '',
          description: description,
          hashtags: hashtags,
          estimatedAmount: estimatedAmount,
          urgency: urgency,
          locationName: locationName,
          latitude: latitude,
          longitude: longitude,
        );
        reservationConsumed = created;
      }

      // Poll for READY only for playback (hlsUrl); no longer blocks job creation.
      bool isReady = false;
      int attempts = 0;
      const maxAttempts = 15;
      videov1.Video? readyVideo;

      while (!isReady && attempts < maxAttempts) {
        attempts++;
        await Future.delayed(const Duration(seconds: 2));

        final statusResult = await repository.getVideo(videoId);
        if (statusResult.isSuccess) {
          final video = statusResult.data!.video;
          final status = video.status;

          if (status == VideoStatus.VIDEO_STATUS_READY) {
            isReady = true;
            readyVideo = video;
          } else if (status == VideoStatus.VIDEO_STATUS_FAILED) {
            state = state.copyWith(
              isProcessing: false,
              error: 'Video processing failed on server.',
            );
            return false;
          }
        }
      }

      // When ready, switch local -> HLS.
      if (isReady && readyVideo != null) {
        final candidate = readyVideo.videoUrl;
        if (candidate.isNotEmpty) {
          state = state.copyWith(
            hlsUrl: candidate,
            thumbnailUrl: readyVideo.thumbnailUrl.isNotEmpty
                ? readyVideo.thumbnailUrl
                : state.thumbnailUrl,
          );
        }
      }

      if (isReady) {
        final playback = await repository.getPlaybackURLs(videoId);
        if (playback.isSuccess) {
          final hls = playback.data!.hlsUrl;
          state = state.copyWith(
            hlsUrl: hls.isNotEmpty ? hls : state.hlsUrl,
            thumbnailUrl: playback.data!.thumbnailUrl.isNotEmpty
                ? playback.data!.thumbnailUrl
                : state.thumbnailUrl,
          );
        }
      }

      // Final state: preserve partial-failure message if job creation failed.
      final bool jobFailed = state.jobCreateFailed;
      state = state.copyWith(
        isProcessing: false,
        isSuccess: true,
        processingMessage: jobFailed
            ? state.jobFailureMessage
            : (isReady ? 'Video is live!' : 'Video uploaded and processing...'),
      );
      return true;
    } else {
      await releaseReservationIfNeeded();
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

  static const _maxRetries = 3;
  static const _retryDelays = [
    Duration(seconds: 1),
    Duration(seconds: 2),
    Duration(seconds: 3),
  ];

  /// Create job entry tied to a reserved slot. Uses bounded retry and releases reservation on terminal failure.
  Future<bool> _createJobWithReservation({
    required String videoId,
    required String reservationId,
    required String description,
    List<String>? hashtags,
    String? estimatedAmount,
    String? urgency,
    String? locationName,
    required double latitude,
    required double longitude,
  }) async {
    final jobRepo = ref.read(jobRepositoryProvider);

    // Create job entry (separate request per plan).
    final title = description.split('\n').first.trim();
    final (budgetMinRupees, budgetMaxRupees) = _parseBudgetRupees(
      estimatedAmount,
    );
    final budgetMinPaisa = budgetMinRupees * 100;
    final budgetMaxPaisa = budgetMaxRupees * 100;
    final jobUrgency = _mapUrgencyForJob(urgency);

    for (var i = 0; i < _maxRetries; i++) {
      if (i > 0) await Future.delayed(_retryDelays[i]);
      final createResult = await jobRepo.createJob(
        videoId: videoId,
        reservationId: reservationId,
        title: title.isNotEmpty ? title : 'Job',
        description: description,
        tags: hashtags ?? [],
        budgetMin: budgetMinPaisa,
        budgetMax: budgetMaxPaisa,
        currency: 'INR',
        urgency: jobUrgency,
        locationLat: latitude,
        locationLng: longitude,
        locationName: locationName ?? '',
      );
      if (createResult.isSuccess) return true;
      if (i == _maxRetries - 1) {
        await jobRepo.releaseJobPostSlot(reservationId);
        state = state.copyWith(
          jobCreateFailed: true,
          jobFailureMessage:
              'Video is live but job creation failed. You can retry from your post.',
        );
      }
    }
    return false;
  }

  /// Parse "500" or "500-1000" to (min, max) in rupees. Returns (0, 0) if invalid.
  static (int, int) _parseBudgetRupees(String? estimatedAmount) {
    if (estimatedAmount == null || estimatedAmount.trim().isEmpty) {
      return (0, 0);
    }
    final parts = estimatedAmount.trim().split(RegExp(r'[\s\-–—]+'));
    if (parts.isEmpty) return (0, 0);
    final first = int.tryParse(parts[0].replaceAll(RegExp(r'[^\d]'), ''));
    if (first == null) return (0, 0);
    if (parts.length >= 2) {
      final second = int.tryParse(parts[1].replaceAll(RegExp(r'[^\d]'), ''));
      if (second != null && second >= first) return (first, second);
    }
    return (first, first);
  }

  /// Map UI urgency to job service enum string.
  static String? _mapUrgencyForJob(String? urgency) {
    if (urgency == null || urgency.isEmpty) return null;
    switch (urgency.toLowerCase()) {
      case 'urgent':
        return 'urgent';
      case 'high_priority':
        return 'urgent';
      case 'custom':
        return 'flexible';
      default:
        return 'normal';
    }
  }
}

final videoPostProvider = NotifierProvider<VideoPostNotifier, VideoPostState>(
  VideoPostNotifier.new,
);
