import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';
import 'package:media_kit/media_kit.dart';
import 'package:media_kit_video/media_kit_video.dart';

import '../../../../core/cache/app_media_cache.dart';
import '../../../feed/domain/feed_video.dart';
import '../../core/video_source_resolver.dart';

/// HLS startup options: start with lowest quality, minimal stream analysis.
void _configureHlsStartup(Player p) {
  final platform = p.platform;
  if (platform is NativePlayer) {
    platform.setProperty('hls-bitrate', 'min');
    platform.setProperty('demuxer-lavf-analyzeduration', '0');
  }
}

/// Pool of 5 players (current ± 2) for smooth vertical video playback.
/// Uses video-id → player reuse so scrolling back to a video does not reopen it
/// (no loading spinner). Shared by feed, profile, and (future) chat.
/// Reduced window and staggered preload to avoid bandwidth contention on mobile.
class VideoPlayerPool extends ChangeNotifier {
  /// Demuxer buffer size (32MB) for smooth playback from cache or network.
  static const int _bufferSizeBytes = 32 * 1024 * 1024;

  VideoPlayerPool({Stream<void>? onConnectivityRestored}) {
    for (int i = 0; i < _windowSize; i++) {
      late final Player p;
      p = Player(
        configuration: PlayerConfiguration(
          bufferSize: _bufferSizeBytes,
          ready: () => _configureHlsStartup(p),
        ),
      );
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
      _playerToPlaybackKey.add(null);
      _playerToSource.add(null);
      _playerToCompletedKey.add(null);
      _positionToPlayerIndex.add(i);
    }
    _connectivityRestoredSub = onConnectivityRestored?.listen((_) {
      _retryFailedOpen();
    });
  }

  StreamSubscription<void>? _connectivityRestoredSub;
  int? _failedOpenSlot;
  String? _failedOpenSource;

  /// Incremented on each assign(); used to cancel stale delayed opens.
  int _assignGeneration = 0;
  final List<_PendingOpen> _pendingOpens = [];

  static const int _halfWindow = 2;
  static const int _windowSize = 5; // _halfWindow * 2 + 1

  final List<Player> _players = [];
  final List<VideoController> _controllers = [];

  /// For each player index, the video id that player has open (null if none).
  final List<String?> _playerToVideoId = [];
  final List<String?> _playerToPlaybackKey = [];
  final List<String?> _playerToSource = [];

  /// Playback keys for which open() has completed. Reuse only when set.
  final List<String?> _playerToCompletedKey = [];

  /// For each logical position (slot 0..4), the player index to show.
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

  /// Slot for the current page index within the window (0..4).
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
    _assignGeneration++;
    _pendingOpens.clear();

    _videos = videos;
    final n = videos.length;
    final previousIndex = _currentIndex;
    _currentIndex = currentIndex.clamp(0, n > 0 ? n - 1 : 0);

    if (n == 0) {
      for (var i = 0; i < _windowSize; i++) {
        _players[i].pause();
        _playerToVideoId[i] = null;
        _playerToPlaybackKey[i] = null;
        _playerToSource[i] = null;
        _playerToCompletedKey[i] = null;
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
    final oldPositionToPlayerIndex = List<int>.from(_positionToPlayerIndex);
    final oldWindowStart = _windowStart;
    _windowStart = newStart;

    // Playback keys in current window (for eviction: prefer evicting players outside window).
    final windowVideoKeys = <String>{};
    for (int slot = 0; slot < _windowSize; slot++) {
      final pageIndex = _windowStart + slot;
      if (pageIndex < n) {
        final v = videos[pageIndex];
        final source = _resolvePlaybackSource(v);
        if (source != null) {
          windowVideoKeys.add(_buildPlaybackKey(v, source));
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
      final source = _resolvePlaybackSource(video);
      if (source == null) {
        final pi = _positionToPlayerIndex[slot];
        _players[pi].pause();
        continue;
      }

      final videoId = video.id;
      final playbackKey = _buildPlaybackKey(video, source);
      bool didOpen = false;

      // Reuse only when player has actually opened this video (not just assigned).
      int? reusePlayerIndex;
      for (int p = 0; p < _windowSize; p++) {
        if (_playerToVideoId[p] == videoId &&
            _playerToPlaybackKey[p] == playbackKey &&
            _playerToCompletedKey[p] == playbackKey &&
            !assignedPlayers.contains(p)) {
          reusePlayerIndex = p;
          break;
        }
      }

      if (reusePlayerIndex != null) {
        if (kDebugMode) {
          debugPrint(
            '[VideoPool] reuse player=$reusePlayerIndex key=$playbackKey page=$pageIndex',
          );
        }
        _positionToPlayerIndex[slot] = reusePlayerIndex;
        assignedPlayers.add(reusePlayerIndex);
      } else {
        // Find a player to use: prefer unused, then evict one outside window.
        int? playerIndex;
        for (int p = 0; p < _windowSize; p++) {
          if (assignedPlayers.contains(p)) continue;
          final existingKey = _playerToPlaybackKey[p];
          if (existingKey == null) {
            playerIndex = p;
            break;
          }
          if (!windowVideoKeys.contains(existingKey)) {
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
        // Stop previous playback immediately so we don't hear old video after scroll.
        player.pause();
        player.setPlaylistMode(PlaylistMode.single);
        _playerToVideoId[playerIndex] = videoId;
        _playerToPlaybackKey[playerIndex] = playbackKey;
        _playerToSource[playerIndex] = source;
        _playerToCompletedKey[playerIndex] = null; // cleared until open completes
        _positionToPlayerIndex[slot] = playerIndex;
        assignedPlayers.add(playerIndex);
        didOpen = true;
        if (kDebugMode) {
          debugPrint(
            '[VideoPool] open player=$playerIndex key=$playbackKey page=$pageIndex source=$source',
          );
        }

        final media = mediaForHlsPlayback(source);
        _failedOpenSlot = null;
        _failedOpenSource = null;
        if (slot == _currentSlot) {
          final pi = playerIndex;
          player.open(media).then((_) {
            _failedOpenSlot = null;
            _failedOpenSource = null;
            _playerToCompletedKey[pi] = playbackKey;
            player.seek(Duration.zero).then((_) {
              player.play();
            });
          }).catchError((Object e) {
            if (kDebugMode) {
              debugPrint('[VideoPool] open failed slot=$slot: $e');
            }
            _failedOpenSlot = slot;
            _failedOpenSource = source;
          });
        } else {
          // Stagger: open adjacent videos after per-slot delay so current
          // gets bandwidth priority. Forward slots open sooner than backward.
          final pending = _PendingOpen(
            slot: slot,
            playerIndex: playerIndex,
            videoId: videoId,
            playbackKey: playbackKey,
            source: source,
            generation: _assignGeneration,
          );
          _pendingOpens.add(pending);
          _scheduleDelayedOpen(
            pending,
            Duration(milliseconds: _slotStaggerDelay(slot, _currentSlot)),
          );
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

    // Skip notifyListeners when assignment unchanged (reduces rebuild storm and ValueNotifier crash in media_kit_video).
    final assignmentUnchanged = previousIndex == _currentIndex &&
        oldWindowStart == _windowStart &&
        _listEquals(oldPositionToPlayerIndex, _positionToPlayerIndex);
    if (assignmentUnchanged) return;

    // Avoid notifyListeners() during build (e.g. after like/bookmark/share) to prevent setState-during-build.
    if (SchedulerBinding.instance.schedulerPhase ==
        SchedulerPhase.persistentCallbacks) {
      SchedulerBinding.instance.addPostFrameCallback((_) => notifyListeners());
    } else {
      notifyListeners();
    }
  }

  static bool _listEquals(List<int> a, List<int> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }

  void setCurrentIndex(int index) {
    if (index == _currentIndex) return;
    if (index < 0 || (_videos.isNotEmpty && index >= _videos.length)) return;
    assign(_videos, index);
  }

  /// Prefer validated HLS URL. Fallback to local file for local-first playback.
  String? _resolvePlaybackSource(FeedVideo video) {
    return resolveVideoPlaybackSource(video);
  }

  String _buildPlaybackKey(FeedVideo video, String source) {
    final isLocal = source.startsWith('file://');
    final kind = isLocal ? 'local' : 'remote';
    if (video.id.isNotEmpty) {
      return '$kind:${video.id}';
    }
    return '$kind:$source';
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

  void _retryFailedOpen() {
    if (_failedOpenSlot == null || _failedOpenSource == null) return;
    if (_failedOpenSlot != _currentSlot) return;
    final slot = _currentSlot;
    if (slot < 0 || slot >= _positionToPlayerIndex.length) return;
    final pi = _positionToPlayerIndex[slot];
    if (pi < 0 || pi >= _players.length) return;
    final source = _failedOpenSource!;
    final player = _players[pi];
    if (kDebugMode) {
      debugPrint('[VideoPool] retrying open slot=$slot player=$pi source=$source');
    }
    _failedOpenSlot = null;
    _failedOpenSource = null;
    final playbackKey = _playerToPlaybackKey[pi];
    final media = mediaForHlsPlayback(source);
    player.open(media).then((_) {
      if (playbackKey != null) _playerToCompletedKey[pi] = playbackKey;
      player.seek(Duration.zero).then((_) {
        player.play();
      });
    }).catchError((Object e) {
      if (kDebugMode) {
        debugPrint('[VideoPool] retry open failed: $e');
      }
      _failedOpenSlot = slot;
      _failedOpenSource = source;
    });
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

  /// Returns ms delay for a slot relative to current.
  /// Forward slots get priority over backward slots:
  /// +1: 200ms, -1: 300ms, +2: 400ms, -2: 500ms.
  static int _slotStaggerDelay(int slot, int currentSlot) {
    final delta = slot - currentSlot;
    if (delta == 0) return 0;
    if (delta == 1) return 200;
    if (delta == -1) return 300;
    if (delta == 2) return 400;
    if (delta == -2) return 500;
    return 600; // fallback for any future window size increase
  }

  void _scheduleDelayedOpen(_PendingOpen p, Duration delay) {
    final gen = _assignGeneration;
    Future<void>.delayed(delay, () {
      if (_assignGeneration != gen) return; // stale
      if (p.slot == _currentSlot) return; // became current
      if (p.playerIndex < 0 || p.playerIndex >= _players.length) return;
      if (_playerToVideoId[p.playerIndex] != p.videoId ||
          _playerToPlaybackKey[p.playerIndex] != p.playbackKey) {
        return;
      }
      final m = mediaForHlsPlayback(p.source);
      _players[p.playerIndex].open(m).then((_) {
        _failedOpenSlot = null;
        _playerToCompletedKey[p.playerIndex] = p.playbackKey;
      }).catchError((Object e) {
        if (kDebugMode) {
          debugPrint('[VideoPool] staggered open failed slot=${p.slot}: $e');
        }
        _failedOpenSlot = p.slot;
        _failedOpenSource = p.source;
      });
    });
  }

  @override
  void dispose() {
    _connectivityRestoredSub?.cancel();
    _connectivityRestoredSub = null;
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

class _PendingOpen {
  _PendingOpen({
    required this.slot,
    required this.playerIndex,
    required this.videoId,
    required this.playbackKey,
    required this.source,
    required this.generation,
  });
  final int slot;
  final int playerIndex;
  final String videoId;
  final String playbackKey;
  final String source;
  final int generation;
}
