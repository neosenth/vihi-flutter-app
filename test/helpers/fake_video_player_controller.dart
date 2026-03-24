import 'dart:async';
import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:video_player/video_player.dart';

class FakeVideoPlayerController extends ValueNotifier<VideoPlayerValue>
    implements VideoPlayerController {
  FakeVideoPlayerController({
    required this.dataSource,
    this.options,
  }) : super(const VideoPlayerValue(duration: Duration.zero));

  int initializeCalls = 0;
  int playCalls = 0;
  int pauseCalls = 0;
  int disposeCalls = 0;

  @override
  final String dataSource;

  final VideoPlayerOptions? options;

  @override
  Future<void> initialize() async {
    initializeCalls++;
    value = value.copyWith(
      isInitialized: true,
      duration: const Duration(seconds: 1),
      size: const Size(640, 360),
      isBuffering: false,
    );
  }

  @override
  Future<void> play() async {
    playCalls++;
    value = value.copyWith(isPlaying: true, isBuffering: false);
  }

  @override
  Future<void> pause() async {
    pauseCalls++;
    value = value.copyWith(isPlaying: false);
  }

  @override
  Future<void> dispose() async {
    disposeCalls++;
    super.dispose();
  }

  @override
  int playerId = 1;

  @override
  Map<String, String> get httpHeaders => <String, String>{};

  @override
  DataSourceType get dataSourceType => DataSourceType.file;

  @override
  String get package => '';

  @override
  Future<Duration> get position async => value.position;

  @override
  VideoViewType get viewType => VideoViewType.textureView;

  @override
  Future<void> seekTo(Duration moment) async {
    value = value.copyWith(position: moment);
  }

  @override
  Future<void> setVolume(double volume) async {}

  @override
  Future<void> setPlaybackSpeed(double speed) async {}

  @override
  Future<void> setLooping(bool looping) async {
    value = value.copyWith(isLooping: looping);
  }

  @override
  VideoFormat? get formatHint => null;

  @override
  Future<ClosedCaptionFile> get closedCaptionFile async =>
      _FakeClosedCaptionFile();

  @override
  VideoPlayerOptions? get videoPlayerOptions => options;

  @override
  void setCaptionOffset(Duration offset) {
    value = value.copyWith(captionOffset: offset);
  }

  @override
  Future<void> setClosedCaptionFile(
    Future<ClosedCaptionFile>? closedCaptionFile,
  ) async {}

  @override
  Future<List<VideoAudioTrack>> getAudioTracks() async {
    return const <VideoAudioTrack>[];
  }

  @override
  Future<void> selectAudioTrack(String trackId) async {}

  @override
  bool isAudioTrackSupportAvailable() => false;
}

class _FakeClosedCaptionFile extends ClosedCaptionFile {
  @override
  List<Caption> get captions => const <Caption>[];
}
