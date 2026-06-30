import 'dart:io' as io;

import 'package:flutter/foundation.dart' show debugPrint;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import 'package:vihi_api/video/v1/video.pbenum.dart';

import '../../../../core/services/server_processing_hold.dart';
import '../../../../shared/providers/auth_state_provider.dart';
import '../../../profile/presentation/providers/user_videos_list_provider.dart';
import '../../data/repositories/content_repository.dart';
import '../../data/repositories/video_repository.dart';
import 'package:vihi_api/content/v1/content.pb.dart' as contentv1;

/// Captured when media upload + server processing succeeded but the final
/// [ContentRepository.publishContent] call failed (e.g. a connection drop). Lets
/// the user resume publishing without re-uploading the video.
class PendingPublishRetryRequest {
  const PendingPublishRetryRequest({
    required this.contentId,
    this.hlsUrl,
    this.thumbnailUrl,
  });

  final String contentId;
  final String? hlsUrl;
  final String? thumbnailUrl;
}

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
  final String? contentId;
  final String? hlsUrl;
  final String? thumbnailUrl;

  /// When true, upload + processing succeeded but the final publish failed and
  /// can be resumed via [pendingPublishRetry] (no re-upload needed).
  final bool publishFailed;
  final String? publishFailureMessage;
  final PendingPublishRetryRequest? pendingPublishRetry;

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
    this.contentId,
    this.hlsUrl,
    this.thumbnailUrl,
    this.publishFailed = false,
    this.publishFailureMessage,
    this.pendingPublishRetry,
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
    String? contentId,
    String? hlsUrl,
    String? thumbnailUrl,
    bool? publishFailed,
    Object? publishFailureMessage = _unset,
    Object? pendingPublishRetry = _unset,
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
      contentId: contentId ?? this.contentId,
      hlsUrl: hlsUrl ?? this.hlsUrl,
      thumbnailUrl: thumbnailUrl ?? this.thumbnailUrl,
      publishFailed: publishFailed ?? this.publishFailed,
      publishFailureMessage: publishFailureMessage == _unset
          ? this.publishFailureMessage
          : publishFailureMessage as String?,
      pendingPublishRetry: pendingPublishRetry == _unset
          ? this.pendingPublishRetry
          : pendingPublishRetry as PendingPublishRetryRequest?,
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
    String? title,
    required String description,
    String? locationName,
    double? latitude,
    double? longitude,
    String? placeId,
    List<String>? hashtags,
    List<String>? mentions,
    int? budgetMin,
    int? budgetMax,
    String? currency,
    String? categoryId,
    String? subcategoryId,
    String? eventType,
    int? eventStart,
    int? eventEnd,
    String? estimatedDuration,
    String? aiAnalysisJobId,
    String? audioLocaleHint,
    double? audioLocaleConfidence,
    bool audioSpeechPresent = false,
    bool audioIsMixedLanguage = false,
    List<String>? audioLocaleAlternatives,
    String? linkedPackageId,
  }) async {
    state = state.copyWith(
      isUploading: true,
      isProcessing: false,
      error: null,
      isSuccess: false,
      uploadProgress: 0,
      uploadStage: 'Initiating upload...',
      videoId: null,
      contentId: null,
      hlsUrl: null,
      thumbnailUrl: null,
      publishFailed: false,
      publishFailureMessage: null,
      pendingPublishRetry: null,
    );

    try {
      return await _createPostImpl(
        file: file,
        thumbnailFile: thumbnailFile,
        title: title,
        description: description,
        locationName: locationName,
        latitude: latitude,
        longitude: longitude,
        placeId: placeId,
        hashtags: hashtags,
        mentions: mentions,
        budgetMin: budgetMin,
        budgetMax: budgetMax,
        currency: currency,
        categoryId: categoryId,
        subcategoryId: subcategoryId,
        eventType: eventType,
        eventStart: eventStart,
        eventEnd: eventEnd,
        estimatedDuration: estimatedDuration,
        aiAnalysisJobId: aiAnalysisJobId,
        audioLocaleHint: audioLocaleHint,
        audioLocaleConfidence: audioLocaleConfidence,
        audioSpeechPresent: audioSpeechPresent,
        audioIsMixedLanguage: audioIsMixedLanguage,
        audioLocaleAlternatives: audioLocaleAlternatives,
        linkedPackageId: linkedPackageId,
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
    String? title,
    required String description,
    String? locationName,
    double? latitude,
    double? longitude,
    String? placeId,
    List<String>? hashtags,
    List<String>? mentions,
    int? budgetMin,
    int? budgetMax,
    String? currency,
    String? categoryId,
    String? subcategoryId,
    String? eventType,
    int? eventStart,
    int? eventEnd,
    String? estimatedDuration,
    String? aiAnalysisJobId,
    String? audioLocaleHint,
    double? audioLocaleConfidence,
    bool audioSpeechPresent = false,
    bool audioIsMixedLanguage = false,
    List<String>? audioLocaleAlternatives,
    String? linkedPackageId,
  }) async {
    final normalizedAiAnalysisJobId = (aiAnalysisJobId ?? '').trim();

    if (normalizedAiAnalysisJobId.isEmpty) {
      state = state.copyWith(
        isUploading: false,
        isProcessing: false,
        error: 'AI analysis is required before posting this video.',
      );
      return false;
    }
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
    final contentRepository = ref.read(contentRepositoryProvider);

    final contentCaption = description;
    // Stable idempotency key for this post attempt so the createDraft retry (and
    // any client-side retry of the same attempt) dedups server-side instead of
    // creating a duplicate draft.
    final clientRequestId = const Uuid().v4();
    final draftResult = await contentRepository.createDraft(
      contentType: contentv1.ContentType.CONTENT_TYPE_VIDEO_POST,
      caption: contentCaption,
      clientRequestId: clientRequestId,
      linkedPackageId: linkedPackageId,
      hashtags: hashtags,
      mentions: mentions,
      locationName: locationName,
      latitude: latitude,
      longitude: longitude,
      placeId: placeId,
      aiAnalysisJobId: normalizedAiAnalysisJobId,
      audioLocaleHint: audioLocaleHint,
      audioLocaleConfidence: audioLocaleConfidence,
      audioSpeechPresent: audioSpeechPresent,
      audioIsMixedLanguage: audioIsMixedLanguage,
      audioLocaleAlternatives: audioLocaleAlternatives,
    );
    if (!draftResult.isSuccess || draftResult.data == null) {
      state = state.copyWith(
        isUploading: false,
        isProcessing: false,
        error: draftResult.error ?? 'Failed to create content draft',
      );
      return false;
    }

    final contentId = draftResult.data!.content.contentId.trim();
    final result = await repository.createVideoPost(
      file: file,
      contentId: contentId,
      thumbnailFile: thumbnailFile,
      onUploadProgress: (progress, stage) {
        state = state.copyWith(uploadProgress: progress, uploadStage: stage);
      },
    );

    if (result.isSuccess) {
      final video = result.data!.video;
      final videoId = video.id;
      state = state.copyWith(
        isUploading: false,
        isProcessing: true,
        uploadProgress: 1,
        uploadStage: 'Upload complete',
        videoId: videoId,
        contentId: contentId,
        thumbnailUrl: video.thumbnailUrl.isNotEmpty ? video.thumbnailUrl : null,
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
        final hls = playbackResolution.hlsUrl;
        if (hls != null && hls.isNotEmpty) {
          final publishResult = await contentRepository.publishContent(
            contentId,
          );
          if (!publishResult.isSuccess) {
            // Media uploaded and processed; only the final publish failed (e.g.
            // a connection drop). Preserve everything and offer a resume so the
            // user never has to re-upload. See [retryPendingPublish].
            state = state.copyWith(
              isProcessing: false,
              publishFailed: true,
              publishFailureMessage: _safePublishFailureMessage(
                publishResult.error,
              ),
              pendingPublishRetry: PendingPublishRetryRequest(
                contentId: contentId,
                hlsUrl: hls,
                thumbnailUrl: playbackResolution.thumbnailUrl,
              ),
            );
            return false;
          }
        }

        return await _finalizePublishedPost(
          contentId: contentId,
          hlsUrl: hls,
          thumbnailUrl: playbackResolution.thumbnailUrl,
        );
      } finally {
        holdLease?.release();
      }
    } else {
      await contentRepository.archiveContent(contentId);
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

  /// Resume a post whose media uploaded and processed but whose final publish
  /// failed. Re-runs the idempotent publish (no re-upload) and finalizes.
  Future<bool> retryPendingPublish() async {
    final pending = state.pendingPublishRetry;
    if (pending == null) {
      state = state.copyWith(error: 'No post is waiting to be published.');
      return false;
    }

    final contentRepository = ref.read(contentRepositoryProvider);
    state = state.copyWith(
      error: null,
      publishFailed: false,
      publishFailureMessage: null,
      processingMessage: 'Publishing your post...',
    );

    final publishResult = await contentRepository.publishContent(
      pending.contentId,
    );
    if (!publishResult.isSuccess) {
      state = state.copyWith(
        publishFailed: true,
        publishFailureMessage: _safePublishFailureMessage(publishResult.error),
      );
      return false;
    }

    final ok = await _finalizePublishedPost(
      contentId: pending.contentId,
      hlsUrl: pending.hlsUrl,
      thumbnailUrl: pending.thumbnailUrl,
    );
    if (ok) {
      state = state.copyWith(
        publishFailed: false,
        pendingPublishRetry: null,
      );
    }
    return ok;
  }

  /// Shared post-publish finalize: persist playback URLs, refresh the user's
  /// lists and mark the post successful. Used by both the initial flow and
  /// [retryPendingPublish] so they cannot diverge.
  Future<bool> _finalizePublishedPost({
    required String contentId,
    String? hlsUrl,
    String? thumbnailUrl,
  }) async {
    if (hlsUrl != null && hlsUrl.isNotEmpty) {
      state = state.copyWith(
        hlsUrl: hlsUrl,
        thumbnailUrl: (thumbnailUrl != null && thumbnailUrl.isNotEmpty)
            ? thumbnailUrl
            : state.thumbnailUrl,
      );
    }

    final currentUserId =
        (ref.read(authStateProvider).value?.user?.id ?? '').trim();
    if (currentUserId.isNotEmpty) {
      ref.invalidate(userVideosListProvider(currentUserId));
    }

    state = state.copyWith(
      isProcessing: false,
      isSuccess: true,
      processingMessage: hlsUrl != null && hlsUrl.isNotEmpty
          ? 'Video is live!'
          : 'Video uploaded and processing...',
    );
    return true;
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

  String _safePublishFailureMessage(String? rawError) {
    final message = (rawError ?? '').trim();
    if (message.isEmpty) {
      return 'We could not finish publishing your post. Please try again.';
    }

    final normalized = message.toLowerCase();
    if (normalized.contains('sql:') ||
        normalized.contains('no row in result set') ||
        normalized.contains('internal')) {
      return 'We could not finish publishing your post. Please try again.';
    }

    return message;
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
