import 'dart:io' as io;

import 'package:connectrpc/connect.dart' as connect;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vihi/core/services/server_processing_hold.dart';
import 'package:vihi/features/create_post/data/repositories/content_repository.dart';
import 'package:vihi/features/create_post/data/repositories/video_repository.dart';
import 'package:vihi/features/create_post/presentation/providers/video_post_provider.dart';
import 'package:vihi/features/gig/data/repositories/gig_repository.dart';
import 'package:vihi_api/common/v1/localization.pb.dart' as localizationv1;
import 'package:vihi_api/content/v1/content.pb.dart' as contentv1;
import 'package:vihi_api/gig/v1/gig.pb.dart' as gigv1;
import 'package:vihi_api/video/v1/video.pb.dart' as videov1;

const _analysisJobId = 'analysis-job-1';

class _NoopTransport implements connect.Transport {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeGigRepository extends GigRepository {
  _FakeGigRepository() : super(_NoopTransport());
}

class _TrackingGigRepository extends GigRepository {
  _TrackingGigRepository({this.createGigShouldSucceed = true})
    : super(_NoopTransport());

  bool createGigShouldSucceed;
  int reserveCount = 0;
  int releaseCount = 0;
  final List<String> releasedReservationIds = [];
  String? lastCreateGigTitle;
  String? lastCreateGigDescription;
  String? lastCreateGigUrgency;

  @override
  Future<GigResult<gigv1.ReserveGigPostSlotResponse>>
  reserveGigPostSlot() async {
    reserveCount += 1;
    return GigResult.success(
      gigv1.ReserveGigPostSlotResponse(
        allowed: true,
        reservationId: 'reservation-1',
      ),
    );
  }

  @override
  Future<GigResult<gigv1.ReleaseGigPostSlotResponse>> releaseGigPostSlot(
    String reservationId,
  ) async {
    releaseCount += 1;
    releasedReservationIds.add(reservationId);
    return GigResult.success(gigv1.ReleaseGigPostSlotResponse());
  }

  @override
  Future<GigResult<gigv1.CreateGigResponse>> createGig({
    required String contentId,
    required String title,
    String? description,
    String? gigType,
    String? urgency,
    int? estimatedPrice,
    String? currency,
    required double locationLat,
    required double locationLng,
    String? locationName,
    String? estimatedDuration,
    String? reservationId,
    String? categoryId,
    String? subcategoryId,
    String? eventType,
    int? eventStart,
    int? eventEnd,
    int? budgetMin,
    int? budgetMax,
  }) async {
    lastCreateGigTitle = title;
    lastCreateGigDescription = description;
    lastCreateGigUrgency = urgency;
    if (!createGigShouldSucceed) {
      return GigResult.failure('createGig failed');
    }
    return GigResult.success(gigv1.CreateGigResponse());
  }
}

class _FakeHoldCoordinator implements ServerProcessingHoldCoordinator {
  const _FakeHoldCoordinator({this.returnLease = true});

  final bool returnLease;

  @override
  Future<ServerProcessingHoldLease?> acquire({required String phase}) async {
    if (!returnLease) return null;
    return ServerProcessingHoldLease(() {});
  }
}

class _FakeContentRepository extends ContentRepository {
  _FakeContentRepository() : super(_NoopTransport());

  String? lastAiAnalysisJobId;
  String? lastAudioLocaleHint;
  double? lastAudioLocaleConfidence;
  bool? lastAudioSpeechPresent;
  bool? lastAudioIsMixedLanguage;
  List<String>? lastAudioLocaleAlternatives;

  @override
  Future<ContentResult<contentv1.CreateContentDraftResponse>> createDraft({
    required contentv1.ContentType contentType,
    required String caption,
    List<String>? hashtags,
    List<String>? mentions,
    String? locationName,
    double? latitude,
    double? longitude,
    String? placeId,
    String? aiAnalysisJobId,
    String? audioLocaleHint,
    double? audioLocaleConfidence,
    bool audioSpeechPresent = false,
    bool audioIsMixedLanguage = false,
    List<String>? audioLocaleAlternatives,
    String? clientRequestId,
  }) async {
    lastAiAnalysisJobId = aiAnalysisJobId;
    lastAudioLocaleHint = audioLocaleHint;
    lastAudioLocaleConfidence = audioLocaleConfidence;
    lastAudioSpeechPresent = audioSpeechPresent;
    lastAudioIsMixedLanguage = audioIsMixedLanguage;
    lastAudioLocaleAlternatives = audioLocaleAlternatives;
    return ContentResult.success(
      contentv1.CreateContentDraftResponse(
        content: contentv1.Content(
          contentId: 'content-1',
          contentType: contentType,
          body: localizationv1.LocalizedText(
            sourceLocale: 'en-IN',
            displayLocale: 'en-IN',
            sourceText: caption,
            displayText: caption,
          ),
        ),
      ),
    );
  }

  @override
  Future<ContentResult<contentv1.PublishContentResponse>> publishContent(
    String contentId,
  ) async {
    return ContentResult.success(contentv1.PublishContentResponse());
  }

  @override
  Future<ContentResult<contentv1.ArchiveContentResponse>> archiveContent(
    String contentId,
  ) async {
    return ContentResult.success(contentv1.ArchiveContentResponse());
  }
}

class _AlreadyLiveContentRepository extends _FakeContentRepository {
  @override
  Future<ContentResult<contentv1.PublishContentResponse>> publishContent(
    String contentId,
  ) async {
    return ContentResult.success(
      contentv1.PublishContentResponse(
        content: contentv1.Content(
          contentId: contentId,
          state: contentv1.ContentState.CONTENT_STATE_LIVE,
        ),
      ),
    );
  }
}

class _ReadyPlaybackVideoRepository extends VideoRepository {
  _ReadyPlaybackVideoRepository() : super(_NoopTransport());

  @override
  Future<VideoResult<videov1.ConfirmVideoUploadResponse>> createVideoPost({
    required io.File file,
    required String contentId,
    io.File? thumbnailFile,
    void Function(double progress, String stage)? onUploadProgress,
  }) async {
    onUploadProgress?.call(1.0, 'Upload complete');
    return VideoResult.success(
      videov1.ConfirmVideoUploadResponse(
        video: videov1.Video(
          id: 'video-ready-1',
          contentId: contentId,
          thumbnailUrl: 'https://media.vihi.neosenth.com/thumb-init.jpg',
        ),
      ),
    );
  }

  @override
  Future<VideoResult<videov1.GetVideoResponse>> getVideo(String videoId) async {
    return VideoResult.success(
      videov1.GetVideoResponse(
        video: videov1.Video(
          id: videoId,
          status: videov1.VideoStatus.VIDEO_STATUS_READY,
        ),
      ),
    );
  }

  @override
  Future<VideoResult<videov1.GetPlaybackURLsResponse>> getPlaybackURLs(
    String videoId,
  ) async {
    return VideoResult.success(
      videov1.GetPlaybackURLsResponse(
        hlsUrl: 'https://media.vihi.neosenth.com/hls/$videoId/master.m3u8',
        thumbnailUrl: 'https://media.vihi.neosenth.com/hls/$videoId/thumb.jpg',
      ),
    );
  }
}

class _FailedVideoRepository extends VideoRepository {
  _FailedVideoRepository() : super(_NoopTransport());

  @override
  Future<VideoResult<videov1.ConfirmVideoUploadResponse>> createVideoPost({
    required io.File file,
    required String contentId,
    io.File? thumbnailFile,
    void Function(double progress, String stage)? onUploadProgress,
  }) async {
    return VideoResult.success(
      videov1.ConfirmVideoUploadResponse(
        video: videov1.Video(id: 'video-failed-1', contentId: contentId),
      ),
    );
  }

  @override
  Future<VideoResult<videov1.GetVideoResponse>> getVideo(String videoId) async {
    return VideoResult.success(
      videov1.GetVideoResponse(
        video: videov1.Video(
          id: videoId,
          status: videov1.VideoStatus.VIDEO_STATUS_FAILED,
        ),
      ),
    );
  }
}

void main() {
  test('createPost resolves HLS from GetPlaybackURLs when ready', () async {
    final contentRepository = _FakeContentRepository();
    final container = ProviderContainer(
      overrides: [
        videoRepositoryProvider.overrideWith((ref) {
          return _ReadyPlaybackVideoRepository();
        }),
        contentRepositoryProvider.overrideWith((ref) {
          return contentRepository;
        }),
        gigRepositoryProvider.overrideWith((ref) {
          return _FakeGigRepository();
        }),
        serverProcessingHoldCoordinatorProvider.overrideWith((ref) {
          return const _FakeHoldCoordinator();
        }),
      ],
    );
    addTearDown(container.dispose);

    final ok = await container
        .read(videoPostProvider.notifier)
        .createPost(
          file: io.File('/tmp/fake.mp4'),
          description: 'Test post',
          latitude: 12.9,
          longitude: 77.6,
          aiAnalysisJobId: _analysisJobId,
          audioLocaleHint: 'hi-IN',
          audioLocaleConfidence: 0.84,
          audioSpeechPresent: true,
          audioIsMixedLanguage: true,
          audioLocaleAlternatives: const ['hi-IN', 'en-IN'],
        );

    expect(ok, isTrue);
    expect(contentRepository.lastAiAnalysisJobId, _analysisJobId);
    expect(contentRepository.lastAudioLocaleHint, 'hi-IN');
    expect(contentRepository.lastAudioLocaleConfidence, 0.84);
    expect(contentRepository.lastAudioSpeechPresent, isTrue);
    expect(contentRepository.lastAudioIsMixedLanguage, isTrue);
    expect(contentRepository.lastAudioLocaleAlternatives, ['hi-IN', 'en-IN']);
    final state = container.read(videoPostProvider);
    expect(state.isSuccess, isTrue);
    expect(state.contentId, 'content-1');
    expect(state.hlsUrl, contains('/master.m3u8'));
    expect(state.thumbnailUrl, contains('/thumb.jpg'));
    expect(state.processingMessage, 'Video is live!');
  });

  test('createPost rejects missing mandatory AI analysis job', () async {
    final container = ProviderContainer(
      overrides: [
        videoRepositoryProvider.overrideWith((ref) {
          return _ReadyPlaybackVideoRepository();
        }),
        contentRepositoryProvider.overrideWith((ref) {
          return _FakeContentRepository();
        }),
        gigRepositoryProvider.overrideWith((ref) {
          return _FakeGigRepository();
        }),
        serverProcessingHoldCoordinatorProvider.overrideWith((ref) {
          return const _FakeHoldCoordinator();
        }),
      ],
    );
    addTearDown(container.dispose);

    final ok = await container
        .read(videoPostProvider.notifier)
        .createPost(
          file: io.File('/tmp/fake.mp4'),
          description: 'Test post',
          latitude: 12.9,
          longitude: 77.6,
        );

    expect(ok, isFalse);
    final state = container.read(videoPostProvider);
    expect(state.isSuccess, isFalse);
    expect(state.error, contains('AI analysis is required'));
  });

  test(
    'createPost succeeds when publishContent returns already-live content',
    () async {
      final container = ProviderContainer(
        overrides: [
          videoRepositoryProvider.overrideWith((ref) {
            return _ReadyPlaybackVideoRepository();
          }),
          contentRepositoryProvider.overrideWith((ref) {
            return _AlreadyLiveContentRepository();
          }),
          gigRepositoryProvider.overrideWith((ref) {
            return _FakeGigRepository();
          }),
          serverProcessingHoldCoordinatorProvider.overrideWith((ref) {
            return const _FakeHoldCoordinator();
          }),
        ],
      );
      addTearDown(container.dispose);

      final ok = await container
          .read(videoPostProvider.notifier)
          .createPost(
            file: io.File('/tmp/fake.mp4'),
            description: 'Test post',
            latitude: 12.9,
            longitude: 77.6,
            aiAnalysisJobId: _analysisJobId,
          );

      expect(ok, isTrue);
      final state = container.read(videoPostProvider);
      expect(state.isSuccess, isTrue);
      expect(state.error, isNull);
      expect(state.hlsUrl, contains('/master.m3u8'));
    },
  );

  test('createPost fails when backend reports VIDEO_STATUS_FAILED', () async {
    final container = ProviderContainer(
      overrides: [
        videoRepositoryProvider.overrideWith((ref) {
          return _FailedVideoRepository();
        }),
        contentRepositoryProvider.overrideWith((ref) {
          return _FakeContentRepository();
        }),
        gigRepositoryProvider.overrideWith((ref) {
          return _FakeGigRepository();
        }),
        serverProcessingHoldCoordinatorProvider.overrideWith((ref) {
          return const _FakeHoldCoordinator();
        }),
      ],
    );
    addTearDown(container.dispose);

    final ok = await container
        .read(videoPostProvider.notifier)
        .createPost(
          file: io.File('/tmp/fake.mp4'),
          description: 'Failure post',
          latitude: 12.9,
          longitude: 77.6,
          aiAnalysisJobId: _analysisJobId,
        );

    expect(ok, isFalse);
    final state = container.read(videoPostProvider);
    expect(state.isSuccess, isFalse);
    expect(state.error, contains('failed'));
  });

  test(
    'createPost succeeds even when processing hold is unavailable',
    () async {
      final container = ProviderContainer(
        overrides: [
          videoRepositoryProvider.overrideWith((ref) {
            return _ReadyPlaybackVideoRepository();
          }),
          contentRepositoryProvider.overrideWith((ref) {
            return _FakeContentRepository();
          }),
          gigRepositoryProvider.overrideWith((ref) {
            return _FakeGigRepository();
          }),
          serverProcessingHoldCoordinatorProvider.overrideWith((ref) {
            return const _FakeHoldCoordinator(returnLease: false);
          }),
        ],
      );
      addTearDown(container.dispose);

      final ok = await container
          .read(videoPostProvider.notifier)
          .createPost(
            file: io.File('/tmp/fake.mp4'),
            description: 'Test post',
            latitude: 12.9,
            longitude: 77.6,
            aiAnalysisJobId: _analysisJobId,
          );

      expect(ok, isTrue);
      final state = container.read(videoPostProvider);
      expect(state.isSuccess, isTrue);
      expect(state.error, isNull);
      expect(state.hlsUrl, contains('/master.m3u8'));
    },
  );

  test(
    'gig post releases reservation when estimated amount is invalid',
    () async {
      final gigRepository = _TrackingGigRepository();
      final container = ProviderContainer(
        overrides: [
          videoRepositoryProvider.overrideWith((ref) {
            return _ReadyPlaybackVideoRepository();
          }),
          contentRepositoryProvider.overrideWith((ref) {
            return _FakeContentRepository();
          }),
          gigRepositoryProvider.overrideWith((ref) {
            return gigRepository;
          }),
          serverProcessingHoldCoordinatorProvider.overrideWith((ref) {
            return const _FakeHoldCoordinator();
          }),
        ],
      );
      addTearDown(container.dispose);

      final ok = await container
          .read(videoPostProvider.notifier)
          .createPost(
            file: io.File('/tmp/fake.mp4'),
            title: 'Need help with sink repair',
            description: 'Need help with sink repair',
            latitude: 12.9,
            longitude: 77.6,
            budgetMin: 0,
            budgetMax: 0,
            currency: 'USD',
            categoryId: 'makeup',
            aiAnalysisJobId: _analysisJobId,
            isGig: true,
          );

      expect(ok, isTrue);
      expect(gigRepository.releaseCount, 1);
      expect(gigRepository.releasedReservationIds, ['reservation-1']);
      final state = container.read(videoPostProvider);
      expect(state.isSuccess, isTrue);
      expect(state.gigCreateFailed, isTrue);
      expect(
        state.gigFailureMessage,
        contains('A minimum budget is required and must be greater than 0'),
      );
    },
  );

  test(
    'gig post releases reservation when createGig fails after upload',
    () async {
      final gigRepository = _TrackingGigRepository(
        createGigShouldSucceed: false,
      );
      final container = ProviderContainer(
        overrides: [
          videoRepositoryProvider.overrideWith((ref) {
            return _ReadyPlaybackVideoRepository();
          }),
          contentRepositoryProvider.overrideWith((ref) {
            return _FakeContentRepository();
          }),
          gigRepositoryProvider.overrideWith((ref) {
            return gigRepository;
          }),
          serverProcessingHoldCoordinatorProvider.overrideWith((ref) {
            return const _FakeHoldCoordinator();
          }),
        ],
      );
      addTearDown(container.dispose);

      final ok = await container
          .read(videoPostProvider.notifier)
          .createPost(
            file: io.File('/tmp/fake.mp4'),
            title: 'Need help with sink repair',
            description: 'Need help with sink repair',
            latitude: 12.9,
            longitude: 77.6,
            budgetMin: 1200,
            budgetMax: 1500,
            currency: 'USD',
            categoryId: 'makeup',
            aiAnalysisJobId: _analysisJobId,
            isGig: true,
          );

      expect(ok, isTrue);
      expect(gigRepository.releaseCount, 1);
      expect(gigRepository.releasedReservationIds, ['reservation-1']);
      final state = container.read(videoPostProvider);
      expect(state.gigCreateFailed, isTrue);
      expect(
        state.gigFailureMessage,
        'Video is live but gig creation failed. Retry now.',
      );
      expect(state.isSuccess, isTrue);
    },
  );

  test('gig post retry recreates gig without re-uploading media', () async {
    final gigRepository = _TrackingGigRepository(createGigShouldSucceed: false);
    final container = ProviderContainer(
      overrides: [
        videoRepositoryProvider.overrideWith((ref) {
          return _ReadyPlaybackVideoRepository();
        }),
        contentRepositoryProvider.overrideWith((ref) {
          return _FakeContentRepository();
        }),
        gigRepositoryProvider.overrideWith((ref) {
          return gigRepository;
        }),
        serverProcessingHoldCoordinatorProvider.overrideWith((ref) {
          return const _FakeHoldCoordinator();
        }),
      ],
    );
    addTearDown(container.dispose);

    final initialOk = await container
        .read(videoPostProvider.notifier)
        .createPost(
          file: io.File('/tmp/fake.mp4'),
          title: 'Need help with sink repair',
          description: 'Need help with sink repair',
          latitude: 12.9,
          longitude: 77.6,
          budgetMin: 1200,
          budgetMax: 1500,
          currency: 'USD',
          categoryId: 'makeup',
          aiAnalysisJobId: _analysisJobId,
          isGig: true,
        );

    expect(initialOk, isTrue);
    expect(container.read(videoPostProvider).pendingGigRetry, isNotNull);
    expect(gigRepository.reserveCount, 1);

    gigRepository.createGigShouldSucceed = true;
    final retryOk = await container
        .read(videoPostProvider.notifier)
        .retryPendingGigCreation();

    expect(retryOk, isTrue);
    final state = container.read(videoPostProvider);
    expect(state.gigCreateFailed, isFalse);
    expect(state.pendingGigRetry, isNull);
    expect(state.processingMessage, 'Request posted successfully.');
    expect(gigRepository.reserveCount, 2);
    expect(gigRepository.lastCreateGigTitle, 'Need help with sink repair');
  });

  test('request post requires a title before reserving or uploading', () async {
    final gigRepository = _TrackingGigRepository();
    final container = ProviderContainer(
      overrides: [
        videoRepositoryProvider.overrideWith((ref) {
          return _ReadyPlaybackVideoRepository();
        }),
        contentRepositoryProvider.overrideWith((ref) {
          return _FakeContentRepository();
        }),
        gigRepositoryProvider.overrideWith((ref) {
          return gigRepository;
        }),
        serverProcessingHoldCoordinatorProvider.overrideWith((ref) {
          return const _FakeHoldCoordinator();
        }),
      ],
    );
    addTearDown(container.dispose);

    final ok = await container
        .read(videoPostProvider.notifier)
        .createPost(
          file: io.File('/tmp/fake.mp4'),
          title: '   ',
          description: 'Need help with sink repair',
          latitude: 12.9,
          longitude: 77.6,
          budgetMin: 1200,
          budgetMax: 1500,
          currency: 'USD',
          categoryId: 'makeup',
          isGig: true,
        );

    expect(ok, isFalse);
    expect(gigRepository.reserveCount, 0);
    expect(gigRepository.lastCreateGigTitle, isNull);
    expect(
      container.read(videoPostProvider).error,
      contains('request title is required'),
    );
  });

  test('event request rejects a budget max below the minimum', () async {
    final gigRepository = _TrackingGigRepository();
    final container = ProviderContainer(
      overrides: [
        videoRepositoryProvider.overrideWith((ref) {
          return _ReadyPlaybackVideoRepository();
        }),
        contentRepositoryProvider.overrideWith((ref) {
          return _FakeContentRepository();
        }),
        gigRepositoryProvider.overrideWith((ref) {
          return gigRepository;
        }),
        serverProcessingHoldCoordinatorProvider.overrideWith((ref) {
          return const _FakeHoldCoordinator();
        }),
      ],
    );
    addTearDown(container.dispose);

    final ok = await container
        .read(videoPostProvider.notifier)
        .createPost(
          file: io.File('/tmp/fake.mp4'),
          title: 'Bridal makeup',
          description: 'Body only description',
          latitude: 12.9,
          longitude: 77.6,
          budgetMin: 1500,
          budgetMax: 1200,
          currency: 'USD',
          categoryId: 'makeup',
          aiAnalysisJobId: _analysisJobId,
          isGig: true,
        );

    // Budget validation happens after upload, so the create call is reached
    // but the gig is never persisted and the reservation is released.
    expect(ok, isTrue);
    expect(gigRepository.lastCreateGigTitle, isNull);
    final state = container.read(videoPostProvider);
    expect(state.gigCreateFailed, isTrue);
    expect(
      state.gigFailureMessage,
      contains(
        'Maximum budget must be greater than or equal to the minimum',
      ),
    );
  });
}
