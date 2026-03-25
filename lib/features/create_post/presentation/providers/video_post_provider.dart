import 'dart:io' as io;

import 'package:flutter/foundation.dart' show debugPrint;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vihi_api/video/v1/video.pbenum.dart';

import '../../../../core/services/server_processing_hold.dart';
import '../../../../shared/providers/auth_state_provider.dart';
import '../../../job/data/repositories/job_repository.dart';
import '../../../profile/presentation/providers/user_job_posted_videos_list_provider.dart';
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
  static const Duration _initialReadyPollDelay = Duration(seconds: 2);
  static const Duration _maxReadyPollDelay = Duration(seconds: 12);
  static const Duration _maxReadyWait = Duration(minutes: 4);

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
    String? currency,
    String? urgency,
    String? estimatedDuration,
    bool isJob = false,
  }) async {
    state = state.copyWith(
      isUploading: true,
      isProcessing: false,
      error: null,
      isSuccess: false,
      uploadProgress: 0,
      uploadStage: 'Initiating upload...',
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
        currency: currency,
        urgency: urgency,
        estimatedDuration: estimatedDuration,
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
    String? currency,
    String? urgency,
    String? estimatedDuration,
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

      final holdLease = await ref
          .read(serverProcessingHoldCoordinatorProvider)
          .acquire(phase: 'video_processing');
      if (holdLease == null) {
        debugPrint(
          'VideoPostNotifier: continuing without server processing hold',
        );
      }

      // Job flow: run as soon as we have videoId (not gated on VIDEO_STATUS_READY).
      // Ensures is_job is set and CreateJob is sent even if processing is slow.
      if (isJob) {
        final created = await _createJobWithReservation(
          videoId: videoId,
          reservationId: reservationId ?? '',
          description: description,
          hashtags: hashtags,
          estimatedAmount: estimatedAmount,
          currency: currency,
          urgency: urgency,
          estimatedDuration: estimatedDuration,
          locationName: locationName,
          latitude: latitude,
          longitude: longitude,
        );
        reservationConsumed = created;
      }

      try {
        final playbackResolution = await _waitForReadyPlayback(
          repository: repository,
          videoId: videoId,
        );
        if (!playbackResolution.isSuccess) {
          state = state.copyWith(
            isProcessing: false,
            error:
                playbackResolution.errorMessage ??
                'Video processing failed on server.',
          );
          return false;
        }
        if (playbackResolution.hlsUrl != null &&
            playbackResolution.hlsUrl!.isNotEmpty) {
          state = state.copyWith(
            hlsUrl: playbackResolution.hlsUrl,
            thumbnailUrl:
                (playbackResolution.thumbnailUrl != null &&
                    playbackResolution.thumbnailUrl!.isNotEmpty)
                ? playbackResolution.thumbnailUrl
                : state.thumbnailUrl,
          );
        }

        // Final state: preserve partial-failure message if job creation failed.
        final bool jobFailed = state.jobCreateFailed;
        state = state.copyWith(
          isProcessing: false,
          isSuccess: true,
          processingMessage: jobFailed
              ? state.jobFailureMessage
              : (playbackResolution.hlsUrl != null &&
                        playbackResolution.hlsUrl!.isNotEmpty
                    ? 'Video is live!'
                    : 'Video uploaded and processing...'),
        );
        return true;
      } finally {
        holdLease?.release();
      }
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
    String? currency,
    String? urgency,
    String? estimatedDuration,
    String? locationName,
    required double latitude,
    required double longitude,
  }) async {
    final jobRepo = ref.read(jobRepositoryProvider);

    // Create job entry (separate request per plan).
    final title = description.split('\n').first.trim();
    final estimatedPriceRupees = _parseEstimatedPriceRupees(estimatedAmount);
    final estimatedPricePaisa = estimatedPriceRupees * 100;
    if (estimatedPricePaisa <= 0) {
      await jobRepo.releaseJobPostSlot(reservationId);
      state = state.copyWith(
        jobCreateFailed: true,
        jobFailureMessage:
            'Estimated amount is required and must be greater than 0.',
      );
      return false;
    }
    final jobUrgency = _mapUrgencyForJob(urgency);

    for (var i = 0; i < _maxRetries; i++) {
      if (i > 0) await Future.delayed(_retryDelays[i]);
      final createResult = await jobRepo.createJob(
        videoId: videoId,
        reservationId: reservationId,
        title: title.isNotEmpty ? title : 'Job',
        description: description,
        tags: hashtags ?? [],
        estimatedPrice: estimatedPricePaisa,
        currency: _normalizeCurrency(currency),
        urgency: jobUrgency,
        locationLat: latitude,
        locationLng: longitude,
        locationName: locationName ?? '',
        estimatedDuration: estimatedDuration,
      );
      if (createResult.isSuccess) {
        final userId = ref.read(authStateProvider).value?.user?.id;
        if (userId != null && userId.isNotEmpty) {
          ref.invalidate(userJobPostedVideosListProvider(userId));
        }
        return true;
      }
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

  /// Parse a single estimated price (rupees). Returns 0 if invalid.
  static int _parseEstimatedPriceRupees(String? estimatedAmount) {
    if (estimatedAmount == null || estimatedAmount.trim().isEmpty) {
      return 0;
    }
    return int.tryParse(
          estimatedAmount.trim().replaceAll(RegExp(r'[^\d]'), ''),
        ) ??
        0;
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

  static String _normalizeCurrency(String? currency) {
    final normalized = (currency ?? '').trim().toUpperCase();
    switch (normalized) {
      case 'USD':
        return 'USD';
      case 'INR':
        return 'INR';
      default:
        return 'INR';
    }
  }

  Future<_PlaybackReadyResolution> _waitForReadyPlayback({
    required VideoRepository repository,
    required String videoId,
  }) async {
    var deadline = DateTime.now().add(_maxReadyWait);
    var delay = _initialReadyPollDelay;
    var lastActiveTime = DateTime.now();

    while (DateTime.now().isBefore(deadline)) {
      await Future.delayed(delay);

      // Extend deadline if app was backgrounded: don't count background time.
      final now = DateTime.now();
      final elapsed = now.difference(lastActiveTime);
      if (elapsed > delay + const Duration(seconds: 5)) {
        final backgroundDuration = elapsed - delay;
        deadline = deadline.add(backgroundDuration);
      }
      lastActiveTime = now;

      final statusResult = await repository.getVideo(videoId);
      if (!statusResult.isSuccess || statusResult.data == null) {
        delay = _nextDelay(delay);
        continue;
      }

      final status = statusResult.data!.video.status;
      if (status == VideoStatus.VIDEO_STATUS_FAILED) {
        return const _PlaybackReadyResolution(
          isSuccess: false,
          errorMessage: 'Video processing failed on server.',
        );
      }
      if (status != VideoStatus.VIDEO_STATUS_READY) {
        delay = _nextDelay(delay);
        continue;
      }

      state = state.copyWith(processingMessage: 'Finalizing playback URLs...');
      final playback = await repository.getPlaybackURLs(videoId);
      if (playback.isSuccess && playback.data != null) {
        final hls = playback.data!.hlsUrl.trim();
        if (hls.isNotEmpty) {
          return _PlaybackReadyResolution(
            isSuccess: true,
            hlsUrl: hls,
            thumbnailUrl: playback.data!.thumbnailUrl.trim(),
          );
        }
      }
      delay = _nextDelay(delay);
    }

    return const _PlaybackReadyResolution(isSuccess: true);
  }

  Duration _nextDelay(Duration current) {
    final next = current.inMilliseconds * 2;
    if (next >= _maxReadyPollDelay.inMilliseconds) {
      return _maxReadyPollDelay;
    }
    return Duration(milliseconds: next);
  }
}

class _PlaybackReadyResolution {
  final bool isSuccess;
  final String? hlsUrl;
  final String? thumbnailUrl;
  final String? errorMessage;

  const _PlaybackReadyResolution({
    required this.isSuccess,
    this.hlsUrl,
    this.thumbnailUrl,
    this.errorMessage,
  });
}

final videoPostProvider = NotifierProvider<VideoPostNotifier, VideoPostState>(
  VideoPostNotifier.new,
);
