import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:media_kit/media_kit.dart';
import 'package:media_kit_video/media_kit_video.dart';

import '../../domain/feed_video.dart';

/// Pool of 3 players (prev / current / next) for smooth vertical feed playback.
/// Only the current slot is playing; adjacent slots are preloaded and paused.
class FeedPlayerPool extends ChangeNotifier {
  FeedPlayerPool() {
    for (int i = 0; i < _size; i++) {
      final p = Player();
      _players.add(p);
      _controllers.add(
        VideoController(
          p,
          configuration: const VideoControllerConfiguration(
            enableHardwareAcceleration: false,
          ),
        ),
      );
    }
  }

  static const int _size = 3;
  final List<Player> _players = [];
  final List<VideoController> _controllers = [];

  List<FeedVideo> _videos = [];
  int _currentIndex = 0;

  StreamSubscription<Duration>? _positionSub;
  StreamSubscription<Duration>? _durationSub;

  final ValueNotifier<Duration> currentPosition = ValueNotifier(Duration.zero);
  final ValueNotifier<Duration> currentDuration = ValueNotifier(Duration.zero);

  List<FeedVideo> get videos => List.unmodifiable(_videos);
  int get currentIndex => _currentIndex;

  VideoController? getControllerForPageIndex(int pageIndex) {
    final slot = pageIndex - _currentIndex + 1;
    if (slot >= 0 && slot < _size) return _controllers[slot];
    return null;
  }

  bool get isCurrentPage => true; // used by page to know if it's active

  /// Seek the current (center) player to [position].
  Future<void> seekTo(Duration position) async {
    if (_players.length > 1) {
      await _players[1].seek(position);
    }
  }

  void _subscribeToCurrentPlayer() {
    _positionSub?.cancel();
    _durationSub?.cancel();
    if (_players.length <= 1) return;
    final player = _players[1];
    _positionSub = player.stream.position.listen((d) {
      currentPosition.value = d;
    });
    _durationSub = player.stream.duration.listen((d) {
      currentDuration.value = d;
    });
  }

  /// Call when the list of videos or the current page index changes.
  void assign(List<FeedVideo> videos, int currentIndex) {
    _videos = videos;
    _currentIndex = currentIndex.clamp(0, videos.isEmpty ? 0 : videos.length - 1);

    for (int slot = 0; slot < _size; slot++) {
      final pageIndex = _currentIndex - 1 + slot;
      final player = _players[slot];
      if (pageIndex >= 0 && pageIndex < videos.length) {
        final video = videos[pageIndex];
        if (video.hasPlayableUrl && video.hlsUrl != null) {
          player.open(Media(video.hlsUrl!));
          if (slot == 1) {
            player.play();
            _subscribeToCurrentPlayer();
          } else {
            player.pause();
          }
        } else {
          player.pause();
        }
      } else {
        player.pause();
      }
    }
    if (videos.isEmpty || _currentIndex < 0 || _currentIndex >= videos.length) {
      currentPosition.value = Duration.zero;
      currentDuration.value = Duration.zero;
    }
    notifyListeners();
  }

  void setCurrentIndex(int index) {
    if (index == _currentIndex) return;
    if (index < 0 || (_videos.isNotEmpty && index >= _videos.length)) return;
    assign(_videos, index);
  }

  void pauseAll() {
    for (final p in _players) {
      p.pause();
    }
    notifyListeners();
  }

  void playCurrent() {
    if (_players.length > 1) _players[1].play();
    notifyListeners();
  }

  void pauseCurrent() {
    if (_players.length > 1) _players[1].pause();
    notifyListeners();
  }

  /// Toggle play/pause for the current slot only.
  void togglePlayPauseCurrent() {
    if (_players.length <= 1) return;
    final p = _players[1];
    if (p.state.playing) {
      p.pause();
    } else {
      p.play();
    }
    notifyListeners();
  }

  @override
  void dispose() {
    _positionSub?.cancel();
    _durationSub?.cancel();
    for (final p in _players) {
      p.dispose();
    }
    super.dispose();
  }
}
