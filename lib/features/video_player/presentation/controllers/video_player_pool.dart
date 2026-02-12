import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:media_kit/media_kit.dart';
import 'package:media_kit_video/media_kit_video.dart';

import '../../../../core/cache/app_media_cache.dart';
import '../../../feed/domain/feed_video.dart';

/// Pool of 11 players (current ± 5) for smooth vertical video playback.
/// Sliding window: only open media for slots that changed; when scrolling within
/// the window, only the "current" player changes (play/pause), so playback starts instantly.
class VideoPlayerPool extends ChangeNotifier {
  VideoPlayerPool() {
    for (int i = 0; i < _windowSize; i++) {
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
      _slotToPageIndex.add(null);
    }
  }

  static const int _halfWindow = 5;
  static const int _windowSize = 11; // _halfWindow * 2 + 1

  final List<Player> _players = [];
  final List<VideoController> _controllers = [];
  /// For each slot, the page index that slot last had (null if not yet set).
  final List<int?> _slotToPageIndex = [];

  List<FeedVideo> _videos = [];
  int _currentIndex = 0;
  int _windowStart = 0;

  StreamSubscription<Duration>? _positionSub;
  StreamSubscription<Duration>? _durationSub;

  final ValueNotifier<Duration> currentPosition = ValueNotifier(Duration.zero);
  final ValueNotifier<Duration> currentDuration = ValueNotifier(Duration.zero);

  List<FeedVideo> get videos => List.unmodifiable(_videos);
  int get currentIndex => _currentIndex;

  /// Slot for the current page index within the window (0..10).
  int get _currentSlot => (_currentIndex - _windowStart).clamp(0, _windowSize - 1);

  VideoController? getControllerForPageIndex(int pageIndex) {
    final slot = pageIndex - _windowStart;
    if (slot >= 0 && slot < _windowSize) return _controllers[slot];
    return null;
  }

  bool get isCurrentPage => true;

  /// Seek the current player to [position].
  Future<void> seekTo(Duration position) async {
    final slot = _currentSlot;
    if (slot >= 0 && slot < _players.length) {
      await _players[slot].seek(position);
    }
  }

  void _subscribeToCurrentPlayer() {
    _positionSub?.cancel();
    _durationSub?.cancel();
    final slot = _currentSlot;
    if (slot < 0 || slot >= _players.length) return;
    final player = _players[slot];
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
    final n = videos.length;
    _currentIndex = currentIndex.clamp(0, n > 0 ? n - 1 : 0);

    if (n == 0) {
      for (var i = 0; i < _windowSize; i++) {
        _players[i].pause();
        _slotToPageIndex[i] = null;
      }
      currentPosition.value = Duration.zero;
      currentDuration.value = Duration.zero;
      notifyListeners();
      return;
    }

    // Desired window: centered on currentIndex when possible, clamped at list edges.
    final newStart = (_currentIndex - _halfWindow).clamp(0, (n - _windowSize).clamp(0, n));
    _windowStart = newStart;

    for (int slot = 0; slot < _windowSize; slot++) {
      final pageIndex = _windowStart + slot;
      final player = _players[slot];
      final prevPageIndex = _slotToPageIndex[slot];

      if (pageIndex >= n) {
        player.pause();
        _slotToPageIndex[slot] = null;
        continue;
      }

      final video = videos[pageIndex];
      final hasUrl = video.hasPlayableUrl && video.hlsUrl != null;

      if (!hasUrl) {
        player.pause();
        _slotToPageIndex[slot] = null;
        continue;
      }

      // Only open if this slot now shows a different video (or never had one).
      final bool didOpen = prevPageIndex != pageIndex;
      if (didOpen) {
        final playbackUrl = resolveHlsPlaybackUrl(video.hlsUrl!);
        player.setPlaylistMode(PlaylistMode.single);
        _slotToPageIndex[slot] = pageIndex;
        if (slot == _currentSlot) {
          // Wait for open to complete before seek/play so playback starts without lag.
          player.open(Media(playbackUrl)).then((_) {
            player.seek(Duration.zero).then((_) {
              player.play();
            });
          });
        } else {
          player.open(Media(playbackUrl));
          player.pause();
        }
      }

      if (slot == _currentSlot) {
        if (!didOpen) {
          player.seek(Duration.zero).then((_) {
            player.play();
          });
        }
        _subscribeToCurrentPlayer();
      } else {
        if (!didOpen) player.pause();
      }
    }

    if (_currentIndex < 0 || _currentIndex >= n) {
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
    final slot = _currentSlot;
    if (slot >= 0 && slot < _players.length) {
      _players[slot].play();
    }
    notifyListeners();
  }

  void pauseCurrent() {
    final slot = _currentSlot;
    if (slot >= 0 && slot < _players.length) {
      _players[slot].pause();
    }
    notifyListeners();
  }

  void togglePlayPauseCurrent() {
    final slot = _currentSlot;
    if (slot < 0 || slot >= _players.length) return;
    final p = _players[slot];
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
