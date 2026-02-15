import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';
import 'package:media_kit/media_kit.dart';
import 'package:media_kit_video/media_kit_video.dart';

import '../../../../core/cache/app_media_cache.dart';
import '../../../feed/domain/feed_video.dart';

/// Pool of 11 players (current ± 5) for smooth vertical video playback.
/// Uses video-id → player reuse so scrolling back to a video does not reopen it
/// (no loading spinner). Shared by feed, profile, and (future) chat.
class VideoPlayerPool extends ChangeNotifier {
  VideoPlayerPool() {
    for (int i = 0; i < _windowSize; i++) {
      final p = Player();
      _players.add(p);
      _controllers.add(
        VideoController(
          p,
          configuration: const VideoControllerConfiguration(
            enableHardwareAcceleration: true,
          ),
        ),
      );
      _playerToVideoId.add(null);
      _positionToPlayerIndex.add(i);
    }
  }

  static const int _halfWindow = 5;
  static const int _windowSize = 11; // _halfWindow * 2 + 1

  final List<Player> _players = [];
  final List<VideoController> _controllers = [];

  /// For each player index, the video id that player has open (null if none).
  final List<String?> _playerToVideoId = [];

  /// For each logical position (slot 0..10), the player index to show.
  final List<int> _positionToPlayerIndex = [];

  List<FeedVideo> _videos = [];
  int _currentIndex = 0;
  int _windowStart = 0;

  static const Duration _positionPollInterval = Duration(milliseconds: 100);

  StreamSubscription<Duration>? _positionSub;
  StreamSubscription<Duration>? _durationSub;
  StreamSubscription<bool>? _completedSub;
  StreamSubscription<bool>? _playingSub;
  Timer? _positionPollTimer;
  int? _pollPlayerIndex;

  final ValueNotifier<Duration> currentPosition = ValueNotifier(Duration.zero);
  final ValueNotifier<Duration> currentDuration = ValueNotifier(Duration.zero);

  List<FeedVideo> get videos => List.unmodifiable(_videos);
  int get currentIndex => _currentIndex;

  /// Slot for the current page index within the window (0..10).
  int get _currentSlot =>
      (_currentIndex - _windowStart).clamp(0, _windowSize - 1);

  VideoController? getControllerForPageIndex(int pageIndex) {
    final slot = pageIndex - _windowStart;
    if (slot < 0 || slot >= _windowSize) return null;
    final playerIndex = _positionToPlayerIndex[slot];
    return _controllers[playerIndex];
  }

  /// Returns the [Player] for the given page index, for listening to buffering etc. May be null if out of window.
  Player? getPlayerForPageIndex(int pageIndex) {
    final slot = pageIndex - _windowStart;
    if (slot < 0 || slot >= _windowSize) return null;
    final playerIndex = _positionToPlayerIndex[slot];
    return _players[playerIndex];
  }

  int get _currentPlayerIndex {
    final slot = _currentSlot;
    if (slot < 0 || slot >= _positionToPlayerIndex.length) return 0;
    return _positionToPlayerIndex[slot];
  }

  bool get isCurrentPage => true;

  /// Seek the current player to [position].
  Future<void> seekTo(Duration position) async {
    final pi = _currentPlayerIndex;
    if (pi >= 0 && pi < _players.length) {
      await _players[pi].seek(position);
    }
  }

  void _subscribeToCurrentPlayer() {
    _positionSub?.cancel();
    _durationSub?.cancel();
    _completedSub?.cancel();
    _playingSub?.cancel();
    _positionPollTimer?.cancel();
    _positionPollTimer = null;
    _pollPlayerIndex = null;

    final pi = _currentPlayerIndex;
    if (pi < 0 || pi >= _players.length) return;
    final player = _players[pi];
    _positionSub = player.stream.position.listen((d) {
      final dur = currentDuration.value;
      if (dur.inMilliseconds > 0 && d.inMilliseconds >= dur.inMilliseconds) {
        currentPosition.value = dur;
      } else {
        currentPosition.value = d;
      }
    });
    _durationSub = player.stream.duration.listen((d) {
      currentDuration.value = d;
    });
    _completedSub = player.stream.completed.listen((_) {
      currentPosition.value = currentDuration.value;
    });
    void startPositionPoll() {
      _positionPollTimer?.cancel();
      _positionPollTimer = null;
      _pollPlayerIndex = pi;
      _positionPollTimer = Timer.periodic(_positionPollInterval, (_) {
        if (_pollPlayerIndex == null) return;
        if (_currentPlayerIndex != _pollPlayerIndex) return;
        final i = _pollPlayerIndex!;
        if (i < 0 || i >= _players.length) return;
        final p = _players[i];
        final pos = p.state.position;
        final dur = p.state.duration;
        if (dur.inMilliseconds > 0 &&
            pos.inMilliseconds >= dur.inMilliseconds) {
          currentPosition.value = dur;
        } else {
          currentPosition.value = pos;
        }
        currentDuration.value = dur;
      });
    }

    _playingSub = player.stream.playing.listen((playing) {
      _positionPollTimer?.cancel();
      _positionPollTimer = null;
      _pollPlayerIndex = null;
      if (playing) startPositionPoll();
    });
    if (player.state.playing) startPositionPoll();
  }

  /// Call when the list of videos or the current page index changes.
  void assign(List<FeedVideo> videos, int currentIndex) {
    _videos = videos;
    final n = videos.length;
    final previousIndex = _currentIndex;
    _currentIndex = currentIndex.clamp(0, n > 0 ? n - 1 : 0);

    if (n == 0) {
      for (var i = 0; i < _windowSize; i++) {
        _players[i].pause();
        _playerToVideoId[i] = null;
        _positionToPlayerIndex[i] = i;
      }
      currentPosition.value = Duration.zero;
      currentDuration.value = Duration.zero;
      notifyListeners();
      return;
    }

    final newStart = (_currentIndex - _halfWindow).clamp(
      0,
      (n - _windowSize).clamp(0, n),
    );
    _windowStart = newStart;

    // Video ids in current window (for eviction: prefer evicting players outside window).
    final windowVideoIds = <String>{};
    for (int slot = 0; slot < _windowSize; slot++) {
      final pageIndex = _windowStart + slot;
      if (pageIndex < n) {
        final v = videos[pageIndex];
        if (v.hasPlayableUrl && v.hlsUrl != null) {
          windowVideoIds.add(v.id);
        }
      }
    }

    final assignedPlayers = <int>{};

    for (int slot = 0; slot < _windowSize; slot++) {
      final pageIndex = _windowStart + slot;

      if (pageIndex >= n) {
        final pi = _positionToPlayerIndex[slot];
        _players[pi].pause();
        continue;
      }

      final video = videos[pageIndex];
      final hasUrl = video.hasPlayableUrl && video.hlsUrl != null;
      if (!hasUrl) {
        final pi = _positionToPlayerIndex[slot];
        _players[pi].pause();
        continue;
      }

      final videoId = video.id;
      bool didOpen = false;

      // Reuse a player that already has this video open.
      int? reusePlayerIndex;
      for (int p = 0; p < _windowSize; p++) {
        if (_playerToVideoId[p] == videoId && !assignedPlayers.contains(p)) {
          reusePlayerIndex = p;
          break;
        }
      }

      if (reusePlayerIndex != null) {
        _positionToPlayerIndex[slot] = reusePlayerIndex;
        assignedPlayers.add(reusePlayerIndex);
      } else {
        // Find a player to use: prefer unused, then evict one outside window.
        int? playerIndex;
        for (int p = 0; p < _windowSize; p++) {
          if (assignedPlayers.contains(p)) continue;
          final existingId = _playerToVideoId[p];
          if (existingId == null) {
            playerIndex = p;
            break;
          }
          if (!windowVideoIds.contains(existingId)) {
            playerIndex = p;
            break;
          }
        }
        if (playerIndex == null) {
          for (int p = 0; p < _windowSize; p++) {
            if (!assignedPlayers.contains(p)) {
              playerIndex = p;
              break;
            }
          }
        }

        final player = _players[playerIndex!];
        final playbackUrl = resolveHlsPlaybackUrl(video.hlsUrl!);
        if (playbackUrl == null || playbackUrl.isEmpty) {
          player.pause();
          continue;
        }
        // Stop previous playback immediately so we don't hear old video after scroll.
        player.pause();
        player.setPlaylistMode(PlaylistMode.single);
        _playerToVideoId[playerIndex] = videoId;
        _positionToPlayerIndex[slot] = playerIndex;
        assignedPlayers.add(playerIndex);
        didOpen = true;

        if (slot == _currentSlot) {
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
        _subscribeToCurrentPlayer();
        if (!didOpen) {
          // Defer play so we don't call notifyListeners() during build (avoids
          // setState-during-build and keeps playback from pausing on like/bookmark/share).
          final seekFromStart = previousIndex != _currentIndex;
          SchedulerBinding.instance.addPostFrameCallback((_) {
            if (seekFromStart) {
              final pi = _currentPlayerIndex;
              if (pi >= 0 && pi < _players.length) {
                _players[pi].seek(Duration.zero).then((_) => playCurrent());
              } else {
                playCurrent();
              }
            } else {
              playCurrent();
            }
          });
        }
      } else if (didOpen) {
        // already paused in open() branch
      } else {
        final pi = _positionToPlayerIndex[slot];
        _players[pi].pause();
      }
    }

    if (_currentIndex < 0 || _currentIndex >= n) {
      currentPosition.value = Duration.zero;
      currentDuration.value = Duration.zero;
    }
    // Avoid notifyListeners() during build (e.g. after like/bookmark/share) to prevent setState-during-build.
    if (SchedulerBinding.instance.schedulerPhase ==
        SchedulerPhase.persistentCallbacks) {
      SchedulerBinding.instance.addPostFrameCallback((_) => notifyListeners());
    } else {
      notifyListeners();
    }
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
    final pi = _currentPlayerIndex;
    if (pi >= 0 && pi < _players.length) {
      _players[pi].play();
    }
    notifyListeners();
  }

  void pauseCurrent() {
    final pi = _currentPlayerIndex;
    if (pi >= 0 && pi < _players.length) {
      _players[pi].pause();
    }
    notifyListeners();
  }

  void togglePlayPauseCurrent() {
    final pi = _currentPlayerIndex;
    if (pi < 0 || pi >= _players.length) return;
    final p = _players[pi];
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
    _completedSub?.cancel();
    _playingSub?.cancel();
    _positionPollTimer?.cancel();
    for (final p in _players) {
      p.dispose();
    }
    super.dispose();
  }
}
