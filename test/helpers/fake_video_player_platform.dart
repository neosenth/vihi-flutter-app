import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:video_player_platform_interface/video_player_platform_interface.dart';

class FakeVideoPlayerPlatform extends VideoPlayerPlatform {
  FakeVideoPlayerPlatform({
    this.failInitialization = false,
    this.initializationDelay = Duration.zero,
    this.initializedDuration = const Duration(seconds: 1),
  });

  final bool failInitialization;
  final Duration initializationDelay;
  final Duration initializedDuration;
  int nextPlayerId = 0;
  final List<String> calls = <String>[];
  final List<DataSource> dataSources = <DataSource>[];
  bool? lastMixWithOthers;
  bool? lastAllowBackgroundPlayback;
  final Map<int, StreamController<VideoEvent>> _eventControllers =
      <int, StreamController<VideoEvent>>{};

  @override
  Future<void> init() async {
    calls.add('init');
  }

  @override
  Future<int?> createWithOptions(VideoCreationOptions options) async {
    calls.add('createWithOptions');
    dataSources.add(options.dataSource);
    final playerId = nextPlayerId++;
    final controller = StreamController<VideoEvent>();
    _eventControllers[playerId] = controller;
    Future<void>.delayed(initializationDelay, () {
      if (controller.isClosed) return;
      if (failInitialization) {
        controller.addError(
          PlatformException(
            code: 'video_error',
            message: 'failed to initialize',
          ),
        );
        return;
      }
      controller.add(
        VideoEvent(
          eventType: VideoEventType.initialized,
          size: const Size(640, 360),
          duration: initializedDuration,
        ),
      );
    });
    return playerId;
  }

  @override
  Stream<VideoEvent> videoEventsFor(int playerId) {
    final controller = _eventControllers[playerId];
    if (controller == null) {
      throw StateError('No event stream for player $playerId');
    }
    return controller.stream;
  }

  @override
  Future<void> dispose(int playerId) async {
    calls.add('dispose');
    await _eventControllers.remove(playerId)?.close();
  }

  @override
  Future<void> setLooping(int playerId, bool looping) async {
    calls.add('setLooping');
  }

  @override
  Future<void> play(int playerId) async {
    calls.add('play');
    _eventControllers[playerId]?.add(
      VideoEvent(
        eventType: VideoEventType.isPlayingStateUpdate,
        isPlaying: true,
      ),
    );
  }

  @override
  Future<void> pause(int playerId) async {
    calls.add('pause');
    _eventControllers[playerId]?.add(
      VideoEvent(
        eventType: VideoEventType.isPlayingStateUpdate,
        isPlaying: false,
      ),
    );
  }

  @override
  Future<void> setVolume(int playerId, double volume) async {
    calls.add('setVolume');
  }

  @override
  Future<void> seekTo(int playerId, Duration position) async {
    calls.add('seekTo');
  }

  @override
  Future<void> setPlaybackSpeed(int playerId, double speed) async {
    calls.add('setPlaybackSpeed');
  }

  @override
  Future<Duration> getPosition(int playerId) async {
    calls.add('getPosition');
    return Duration.zero;
  }

  @override
  Future<void> setMixWithOthers(bool mixWithOthers) async {
    calls.add('setMixWithOthers');
    lastMixWithOthers = mixWithOthers;
  }

  @override
  Future<void> setAllowBackgroundPlayback(bool allowBackgroundPlayback) async {
    calls.add('setAllowBackgroundPlayback');
    lastAllowBackgroundPlayback = allowBackgroundPlayback;
  }

  @override
  Widget buildViewWithOptions(VideoViewOptions options) {
    calls.add('buildViewWithOptions');
    _assertActivePlayer(options.playerId);
    return const SizedBox.expand();
  }

  @override
  Widget buildView(int playerId) {
    calls.add('buildView');
    _assertActivePlayer(playerId);
    return const SizedBox.expand();
  }

  void _assertActivePlayer(int playerId) {
    if (!_eventControllers.containsKey(playerId)) {
      throw StateError('No active player with ID $playerId.');
    }
  }
}
