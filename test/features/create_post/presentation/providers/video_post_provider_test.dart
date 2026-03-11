import 'dart:io' as io;

import 'package:connectrpc/connect.dart' as connect;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vihi/features/create_post/data/repositories/video_repository.dart';
import 'package:vihi/features/create_post/presentation/providers/video_post_provider.dart';
import 'package:vihi/features/job/data/repositories/job_repository.dart';
import 'package:vihi_api/video/v1/video.pb.dart' as videov1;

class _NoopTransport implements connect.Transport {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeJobRepository extends JobRepository {
  _FakeJobRepository() : super(_NoopTransport());
}

class _ReadyPlaybackVideoRepository extends VideoRepository {
  _ReadyPlaybackVideoRepository() : super(_NoopTransport());

  @override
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
    bool isJob = false,
    String? jobPostReservationId,
    void Function(double progress, String stage)? onUploadProgress,
  }) async {
    onUploadProgress?.call(1.0, 'Upload complete');
    return VideoResult.success(
      videov1.ConfirmVideoUploadResponse(
        video: videov1.Video(
          id: 'video-ready-1',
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
        vttUrl: 'https://media.vihi.neosenth.com/hls/$videoId/preview.vtt',
      ),
    );
  }
}

class _FailedVideoRepository extends VideoRepository {
  _FailedVideoRepository() : super(_NoopTransport());

  @override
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
    bool isJob = false,
    String? jobPostReservationId,
    void Function(double progress, String stage)? onUploadProgress,
  }) async {
    return VideoResult.success(
      videov1.ConfirmVideoUploadResponse(
        video: videov1.Video(id: 'video-failed-1'),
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
    final container = ProviderContainer(
      overrides: [
        videoRepositoryProvider.overrideWith((ref) {
          return _ReadyPlaybackVideoRepository();
        }),
        jobRepositoryProvider.overrideWith((ref) {
          return _FakeJobRepository();
        }),
      ],
    );
    addTearDown(container.dispose);

    final ok = await container.read(videoPostProvider.notifier).createPost(
      file: io.File('/tmp/fake.mp4'),
      description: 'Test post',
      latitude: 12.9,
      longitude: 77.6,
    );

    expect(ok, isTrue);
    final state = container.read(videoPostProvider);
    expect(state.isSuccess, isTrue);
    expect(state.hlsUrl, contains('/master.m3u8'));
    expect(state.thumbnailUrl, contains('/thumb.jpg'));
    expect(state.processingMessage, 'Video is live!');
  });

  test('createPost fails when backend reports VIDEO_STATUS_FAILED', () async {
    final container = ProviderContainer(
      overrides: [
        videoRepositoryProvider.overrideWith((ref) {
          return _FailedVideoRepository();
        }),
        jobRepositoryProvider.overrideWith((ref) {
          return _FakeJobRepository();
        }),
      ],
    );
    addTearDown(container.dispose);

    final ok = await container.read(videoPostProvider.notifier).createPost(
      file: io.File('/tmp/fake.mp4'),
      description: 'Failure post',
      latitude: 12.9,
      longitude: 77.6,
    );

    expect(ok, isFalse);
    final state = container.read(videoPostProvider);
    expect(state.isSuccess, isFalse);
    expect(state.error, contains('failed'));
  });
}
