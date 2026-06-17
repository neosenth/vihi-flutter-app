import 'dart:io' as io;

import 'package:flutter/foundation.dart' show debugPrint;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import 'package:vihi_api/feed/v1/feed.pb.dart' as feedv1;
import 'package:vihi_api/video/v1/video.pbenum.dart';

import '../../../../core/services/server_processing_hold.dart';
import '../../../../core/util/currency_format.dart';
import '../../../../core/util/server_convergence.dart';
import '../../../../shared/providers/auth_state_provider.dart';
import '../../../feed/data/repositories/feed_repository.dart';
import '../../../gig/data/repositories/gig_repository.dart';
import '../../../profile/presentation/providers/user_gig_posted_videos_list_provider.dart';
import '../../../profile/presentation/providers/user_videos_list_provider.dart';
import '../../data/repositories/content_repository.dart';
import '../../data/repositories/video_repository.dart';
import 'package:vihi_api/content/v1/content.pb.dart' as contentv1;

/// Sentinel stored in [gigFailureMessage] when posting is blocked by an
/// unresolved not-paid report; the UI maps it to localized copy.
const gigPostBlockedUnpaidSentinel = '__gig_post_blocked_unpaid__';

class PendingGigRetryRequest {
  const PendingGigRetryRequest({
    required this.contentId,
    required this.title,
    required this.description,
    required this.budgetMin,
    required this.budgetMax,
    required this.currency,
    required this.latitude,
    required this.longitude,
    this.categoryId,
    this.subcategoryId,
    this.eventType,
    this.eventStart,
    this.eventEnd,
    this.estimatedDuration,
    this.locationName,
  });

  final String contentId;
  final String title;
  final String description;

  /// Event-request budget range, in whole currency units.
  final int budgetMin;
  final int budgetMax;
  final String currency;

  /// Event-request intake fields (celebrations pivot).
  final String? categoryId;
  final String? subcategoryId;
  final String? eventType;

  /// Event start/end as epoch milliseconds.
  final int? eventStart;
  final int? eventEnd;

  final String? estimatedDuration;
  final String? locationName;
  final double latitude;
  final double longitude;
}

/// Captured when media upload + server processing succeeded but the final
/// [ContentRepository.publishContent] call failed (e.g. a connection drop). Lets
/// the user resume publishing without re-uploading the video.
class PendingPublishRetryRequest {
  const PendingPublishRetryRequest({
    required this.contentId,
    required this.isGig,
    this.hlsUrl,
    this.thumbnailUrl,
  });

  final String contentId;
  final bool isGig;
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

  /// When true, media upload succeeded but gig creation failed afterward.
  final bool gigCreateFailed;

  /// User-safe message when gigCreateFailed is true (e.g. for snackbar).
  final String? gigFailureMessage;
  final PendingGigRetryRequest? pendingGigRetry;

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
    this.gigCreateFailed = false,
    this.gigFailureMessage,
    this.pendingGigRetry,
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
    bool? gigCreateFailed,
    Object? gigFailureMessage = _unset,
    Object? pendingGigRetry = _unset,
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
      gigCreateFailed: gigCreateFailed ?? this.gigCreateFailed,
      gigFailureMessage: gigFailureMessage == _unset
          ? this.gigFailureMessage
          : gigFailureMessage as String?,
      pendingGigRetry: pendingGigRetry == _unset
          ? this.pendingGigRetry
          : pendingGigRetry as PendingGigRetryRequest?,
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
    bool isGig = false,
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
      gigCreateFailed: false,
      gigFailureMessage: null,
      pendingGigRetry: null,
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
        isGig: isGig,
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
    bool isGig = false,
  }) async {
    final normalizedAiAnalysisJobId = (aiAnalysisJobId ?? '').trim();
    final normalizedGigTitle = (title ?? '').trim();

    if (isGig && normalizedGigTitle.isEmpty) {
      state = state.copyWith(
        isUploading: false,
        isProcessing: false,
        error: 'A request title is required before posting.',
      );
      return false;
    }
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
    final gigRepo = ref.read(gigRepositoryProvider);
    String? reservationId;
    bool reservationConsumed = false;

    Future<void> releaseReservationIfNeeded() async {
      if (!isGig ||
          reservationConsumed ||
          reservationId == null ||
          reservationId.isEmpty) {
        return;
      }
      await gigRepo.releaseGigPostSlot(reservationId);
    }

    if (isGig) {
      final reserveResult = await gigRepo.reserveGigPostSlot();
      if (!reserveResult.isSuccess || reserveResult.data == null) {
        state = state.copyWith(
          isUploading: false,
          isProcessing: false,
          error:
              reserveResult.error ??
              'Unable to reserve a request slot right now.',
        );
        return false;
      }
      final reserveResp = reserveResult.data!;
      if (!reserveResp.allowed || reserveResp.reservationId.isEmpty) {
        state = state.copyWith(
          isUploading: false,
          isProcessing: false,
          error: 'Daily request limit reached. Try again tomorrow.',
        );
        return false;
      }
      reservationId = reserveResp.reservationId;
    }

    final contentCaption = description;
    // Stable idempotency key for this post attempt so the createDraft retry (and
    // any client-side retry of the same attempt) dedups server-side instead of
    // creating a duplicate draft.
    final clientRequestId = const Uuid().v4();
    final draftResult = await contentRepository.createDraft(
      contentType: isGig
          ? contentv1.ContentType.CONTENT_TYPE_GIG_POST
          : contentv1.ContentType.CONTENT_TYPE_VIDEO_POST,
      caption: contentCaption,
      clientRequestId: clientRequestId,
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
      await releaseReservationIfNeeded();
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

      // Gig flow: run as soon as we have canonical content identity.
      // This keeps content/gig creation decoupled from media processing speed.
      if (isGig) {
        final created = await _createGigWithReservation(
          contentId: contentId,
          reservationId: reservationId ?? '',
          title: normalizedGigTitle,
          description: description,
          hashtags: hashtags,
          budgetMin: budgetMin,
          budgetMax: budgetMax,
          currency: currency,
          categoryId: categoryId,
          subcategoryId: subcategoryId,
          eventType: eventType,
          eventStart: eventStart,
          eventEnd: eventEnd,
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
                isGig: isGig,
                hlsUrl: hls,
                thumbnailUrl: playbackResolution.thumbnailUrl,
              ),
            );
            return false;
          }
        }

        return await _finalizePublishedPost(
          contentId: contentId,
          isGig: isGig,
          hlsUrl: hls,
          thumbnailUrl: playbackResolution.thumbnailUrl,
        );
      } finally {
        holdLease?.release();
      }
    } else {
      await contentRepository.archiveContent(contentId);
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

  Future<bool> retryPendingGigCreation() async {
    final pending = state.pendingGigRetry;
    if (pending == null) {
      state = state.copyWith(
        error: 'No pending gig creation is available to retry.',
      );
      return false;
    }

    final gigRepo = ref.read(gigRepositoryProvider);
    final reserveResult = await gigRepo.reserveGigPostSlot();
    if (!reserveResult.isSuccess || reserveResult.data == null) {
      state = state.copyWith(
        error:
            reserveResult.error ??
            'Unable to reserve a request slot right now.',
      );
      return false;
    }
    final reserveResp = reserveResult.data!;
    if (!reserveResp.allowed || reserveResp.reservationId.isEmpty) {
      state = state.copyWith(
        error: 'Daily request limit reached. Try again tomorrow.',
      );
      return false;
    }

    state = state.copyWith(
      error: null,
      gigCreateFailed: false,
      gigFailureMessage: null,
      processingMessage: 'Retrying request posting...',
    );

    final ok = await _createGigWithReservation(
      contentId: pending.contentId,
      reservationId: reserveResp.reservationId,
      title: pending.title,
      description: pending.description,
      budgetMin: pending.budgetMin,
      budgetMax: pending.budgetMax,
      currency: pending.currency,
      categoryId: pending.categoryId,
      subcategoryId: pending.subcategoryId,
      eventType: pending.eventType,
      eventStart: pending.eventStart,
      eventEnd: pending.eventEnd,
      estimatedDuration: pending.estimatedDuration,
      locationName: pending.locationName,
      latitude: pending.latitude,
      longitude: pending.longitude,
    );
    if (ok) {
      state = state.copyWith(
        pendingGigRetry: null,
        gigCreateFailed: false,
        gigFailureMessage: null,
        processingMessage: 'Request posted successfully.',
      );
      return true;
    }
    return false;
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
      isGig: pending.isGig,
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

  /// Shared post-publish finalize: persist playback URLs, sync gig projection,
  /// refresh the user's lists and mark the post successful. Used by both the
  /// initial flow and [retryPendingPublish] so they cannot diverge.
  Future<bool> _finalizePublishedPost({
    required String contentId,
    required bool isGig,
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
    if (isGig && currentUserId.isNotEmpty) {
      state = state.copyWith(processingMessage: 'Syncing your gig...');
      await _awaitGigProjectionVisibility(
        creatorId: currentUserId,
        contentId: contentId,
      );
    }
    if (currentUserId.isNotEmpty) {
      ref.invalidate(userVideosListProvider(currentUserId));
    }

    // Final state: preserve partial-failure message if gig creation failed.
    final bool gigFailed = state.gigCreateFailed;
    state = state.copyWith(
      isProcessing: false,
      isSuccess: true,
      processingMessage: gigFailed
          ? state.gigFailureMessage
          : (hlsUrl != null && hlsUrl.isNotEmpty
                ? 'Video is live!'
                : 'Video uploaded and processing...'),
    );
    return true;
  }

  static const _maxRetries = 3;
  static const _retryDelays = [
    Duration(seconds: 1),
    Duration(seconds: 2),
    Duration(seconds: 3),
  ];

  /// Create gig entry tied to a reserved slot. Uses bounded retry and releases reservation on terminal failure.
  Future<bool> _createGigWithReservation({
    required String contentId,
    required String reservationId,
    required String title,
    required String description,
    List<String>? hashtags,
    int? budgetMin,
    int? budgetMax,
    String? currency,
    String? categoryId,
    String? subcategoryId,
    String? eventType,
    int? eventStart,
    int? eventEnd,
    String? estimatedDuration,
    String? locationName,
    required double latitude,
    required double longitude,
  }) async {
    final gigRepo = ref.read(gigRepositoryProvider);

    final budgetMinWholeUnits = budgetMin ?? 0;
    final budgetMaxWholeUnits = budgetMax ?? 0;
    final normalizedCurrency = canonicalCurrencyCode(currency);
    if (budgetMinWholeUnits <= 0) {
      await gigRepo.releaseGigPostSlot(reservationId);
      state = state.copyWith(
        gigCreateFailed: true,
        gigFailureMessage:
            'A minimum budget is required and must be greater than 0.',
      );
      return false;
    }
    if (budgetMaxWholeUnits < budgetMinWholeUnits) {
      await gigRepo.releaseGigPostSlot(reservationId);
      state = state.copyWith(
        gigCreateFailed: true,
        gigFailureMessage:
            'Maximum budget must be greater than or equal to the minimum.',
      );
      return false;
    }
    if (normalizedCurrency.isEmpty) {
      await gigRepo.releaseGigPostSlot(reservationId);
      state = state.copyWith(
        gigCreateFailed: true,
        gigFailureMessage: 'A valid ISO currency is required.',
      );
      return false;
    }
    final budgetMinMinorUnits = wholeUnitsToMinorUnits(
      budgetMinWholeUnits,
      currency: normalizedCurrency,
    );
    final budgetMaxMinorUnits = wholeUnitsToMinorUnits(
      budgetMaxWholeUnits,
      currency: normalizedCurrency,
    );
    if (budgetMinMinorUnits <= 0) {
      await gigRepo.releaseGigPostSlot(reservationId);
      state = state.copyWith(
        gigCreateFailed: true,
        gigFailureMessage:
            'A minimum budget is required and must be greater than 0.',
      );
      return false;
    }

    const unpaidBlockSentinel = 'resolve gigs with reported missing payment';
    for (var i = 0; i < _maxRetries; i++) {
      if (i > 0) await Future.delayed(_retryDelays[i]);
      final createResult = await gigRepo.createGig(
        contentId: contentId,
        reservationId: reservationId,
        title: title.trim(),
        description: description,
        // Keep Gig.estimated_price populated (= budget min) so existing
        // single-price math holds for back-compat during the pivot.
        estimatedPrice: budgetMinMinorUnits,
        currency: normalizedCurrency,
        categoryId: categoryId,
        subcategoryId: subcategoryId,
        eventType: eventType,
        eventStart: eventStart,
        eventEnd: eventEnd,
        budgetMin: budgetMinMinorUnits,
        budgetMax: budgetMaxMinorUnits,
        locationLat: latitude,
        locationLng: longitude,
        locationName: locationName ?? '',
        estimatedDuration: estimatedDuration,
      );
      if (createResult.isSuccess) {
        final userId = ref.read(authStateProvider).value?.user?.id;
        if (userId != null && userId.isNotEmpty) {
          ref.invalidate(userGigPostedVideosListProvider(userId));
        }
        state = state.copyWith(
          pendingGigRetry: null,
          gigCreateFailed: false,
          gigFailureMessage: null,
        );
        return true;
      }
      final rawError = (createResult.error ?? '').toLowerCase();
      if (rawError.contains(unpaidBlockSentinel)) {
        // Posting is gated until the reported-not-paid gig is resolved;
        // retries cannot succeed. Sentinel matches pkg/errutil in gig-service.
        await gigRepo.releaseGigPostSlot(reservationId);
        state = state.copyWith(
          gigCreateFailed: true,
          pendingGigRetry: null,
          gigFailureMessage: gigPostBlockedUnpaidSentinel,
        );
        return false;
      }
      if (i == _maxRetries - 1) {
        await gigRepo.releaseGigPostSlot(reservationId);
        state = state.copyWith(
          gigCreateFailed: true,
          pendingGigRetry: PendingGigRetryRequest(
            contentId: contentId,
            title: title.trim(),
            description: description,
            budgetMin: budgetMinWholeUnits,
            budgetMax: budgetMaxWholeUnits,
            currency: normalizedCurrency,
            categoryId: categoryId,
            subcategoryId: subcategoryId,
            eventType: eventType,
            eventStart: eventStart,
            eventEnd: eventEnd,
            estimatedDuration: estimatedDuration,
            locationName: locationName,
            latitude: latitude,
            longitude: longitude,
          ),
          gigFailureMessage:
              'Video is live but gig creation failed. Retry now.',
        );
      }
    }
    return false;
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

  Future<void> _awaitGigProjectionVisibility({
    required String creatorId,
    required String contentId,
  }) async {
    final feedRepository = ref.read(feedRepositoryProvider);
    final convergence = await waitForServerConvergence<feedv1.FeedItem>(
      timeout: const Duration(seconds: 6),
      pollInterval: const Duration(milliseconds: 700),
      fetch: () async {
        final result = await feedRepository.getGigPostedFeed(
          creatorId: creatorId,
          page: 1,
          pageSize: kGigPostedFeedPageSize,
        );
        if (!result.isSuccess || result.data == null) {
          return null;
        }
        for (final item in result.data!.items) {
          if (item.contentId == contentId) return item;
        }
        return null;
      },
      isConverged: (item) => item.contentId == contentId,
    );
    ref.invalidate(userGigPostedVideosListProvider(creatorId));
    if (!convergence.converged) {
      debugPrint(
        'VideoPostNotifier: gig projection still catching up for contentId=$contentId',
      );
    }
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
