import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';
import 'package:video_player/video_player.dart';

import '../../../../core/cache/hls_proxy_cache.dart';
import '../../../../core/services/app_shutdown_coordinator.dart';
import '../../../../core/services/video_controller.dart';
import '../../../../core/services/telemetry_service.dart';
import '../../../feed/domain/feed_content.dart';
import '../../core/video_source_resolver.dart';
import 'video_player_pool_support.dart';

/// Pool of 5 native-backed players (current +/- 2) for smooth vertical video
/// playback.
class VideoPlayerPool extends ChangeNotifier {
  static const int _halfWindow = 2;
  static const int _windowSize = 5; // _halfWindow * 2 + 1
  static const Duration _warmupStepDelay = Duration(milliseconds: 120);
  // A warmed/freshly-initialized controller already sits at ~0; only rewind one
  // that genuinely advanced past this. Seeking an at-zero controller to zero
  // forces ExoPlayer to flush the decoder and re-decode from the keyframe — the
  // visible stutter when switching videos.
  static const Duration _restartSeekThreshold = Duration(milliseconds: 250);
  static const Duration _platformDisposeDetachDelay = Duration(
    milliseconds: 50,
  );
  static final VideoPlayerOptions _playerOptions = VideoPlayerOptions(
    mixWithOthers: true,
    allowBackgroundPlayback: false,
  );

  VideoPlayerPool({Stream<void>? onConnectivityRestored}) {
    _entries = List<_PoolEntry>.generate(
      _windowSize,
      (_) => const _PoolEntry.empty(),
    );
    for (var i = 0; i < _windowSize; i++) {
      _positionToEntryIndex.add(i);
    }
    _connectivityRestoredSub = onConnectivityRestored?.listen((_) {
      _retryFailedOpen();
    });
  }

  late final List<_PoolEntry> _entries;
  final List<int> _positionToEntryIndex = <int>[];
  final VideoPlayerPoolOwnerRegistry _ownerRegistry =
      VideoPlayerPoolOwnerRegistry();
  final List<_PendingWarmup> _pendingWarmups = <_PendingWarmup>[];

  StreamSubscription<void>? _connectivityRestoredSub;
  VoidCallback? _currentControllerListener;
  VideoPlayerController? _boundCurrentController;
  bool _shutdownPrepared = false;
  bool _disposed = false;
  bool _notificationScheduled = false;
  Future<void>? _shutdownFuture;

  int _assignGeneration = 0;
  int? _failedOpenEntryIndex;
  _SlotAssignment? _failedOpenTarget;
  String? _failedOpenOwnerId;
  int? _failedOpenOwnerEpoch;

  // Self-heal state. Recovery restarts the local HLS proxy on a fresh port and
  // rebuilds the controller window — used both on iOS resume and whenever the
  // current controller is observed wedged (dead proxy port) during foreground.
  Future<void>? _recoveryInFlight;
  final Stopwatch _sinceLastAutoHeal = Stopwatch();
  bool _proxyMayBeStale = false;
  int _consecutiveAutoHeals = 0;
  String? _autoHealVideoId;
  static const Duration _autoHealMinInterval = Duration(seconds: 8);
  static const int _maxConsecutiveAutoHeals = 3;

  List<FeedContent> _videos = const <FeedContent>[];
  int _currentIndex = 0;
  int _windowStart = 0;

  final ValueNotifier<Duration> currentPosition = ValueNotifier(Duration.zero);
  final ValueNotifier<Duration> currentDuration = ValueNotifier(Duration.zero);

  Stopwatch? _startupStopwatch;
  String? _startupOwnerId;
  String? _startupVideoId;
  String? _startupSourceKind;
  String? _startupProxyCacheState;
  bool _didLogFirstFrame = false;

  List<FeedContent> get videos => List.unmodifiable(_videos);
  int get currentIndex => _currentIndex;
  String? get activeOwnerId => _ownerRegistry.activeOwnerId;

  int get _currentSlot =>
      (_currentIndex - _windowStart).clamp(0, _windowSize - 1);

  int get _currentEntryIndex {
    final slot = _currentSlot;
    if (slot < 0 || slot >= _positionToEntryIndex.length) return 0;
    return _positionToEntryIndex[slot];
  }

  bool isOwnerActive(String ownerId) => _ownerRegistry.isActiveOwner(ownerId);

  VideoPlayerController? getControllerForPageIndex(
    int pageIndex, {
    FeedContent? expectedVideo,
    String? ownerId,
  }) {
    if (_shutdownPrepared || _disposed) {
      return null;
    }
    if (ownerId != null && !_ownerRegistry.isActiveOwner(ownerId)) {
      return null;
    }
    final entryIndex = _entryIndexForPageIndex(pageIndex);
    if (entryIndex == null) return null;
    if (expectedVideo != null) {
      final expectedSource = _resolvePlaybackSource(expectedVideo);
      final entry = _entries[entryIndex];
      if (entry.videoId != expectedVideo.id) return null;
      if (expectedSource == null) return null;
      if (entry.playbackKey !=
          _buildPlaybackKey(expectedVideo, expectedSource)) {
        return null;
      }
    }
    return _entries[entryIndex].controller;
  }

  VideoPlayerValue? getControllerValueForPageIndex(
    int pageIndex, {
    FeedContent? expectedVideo,
    String? ownerId,
  }) {
    final controller = getControllerForPageIndex(
      pageIndex,
      expectedVideo: expectedVideo,
      ownerId: ownerId,
    );
    return controller?.value;
  }

  bool acquireOwner(String ownerId) {
    if (_shutdownPrepared || _disposed) {
      return false;
    }
    final changed = _ownerRegistry.acquire(ownerId);
    if (!changed) return false;
    _cancelPendingWarmups();
    _resetFailedOpen();
    _resetStartupMeasurement();
    _forcePauseAll(notify: false);
    _logOwnerChange('acquire', ownerId);
    _notifyListeners();
    return true;
  }

  void suspendOwner(String ownerId) {
    if (_shutdownPrepared || _disposed) {
      return;
    }
    if (!_ownerRegistry.suspend(ownerId)) return;
    _cancelPendingWarmups();
    _resetFailedOpen();
    _resetStartupMeasurement();
    _forcePauseAll(notify: false);
    _logOwnerChange('suspend', ownerId);
    _notifyListeners();
  }

  void releaseOwner(String ownerId) {
    if (_shutdownPrepared || _disposed) {
      return;
    }
    if (!_ownerRegistry.release(ownerId)) return;
    _cancelPendingWarmups();
    _resetFailedOpen();
    _resetStartupMeasurement();
    _forcePauseAll(notify: false);
    _logOwnerChange('release', ownerId);
    _notifyListeners();
  }

  Future<void> reset() async {
    if (_shutdownPrepared || _disposed) {
      return;
    }
    _assignGeneration++;
    _cancelPendingWarmups();
    _resetFailedOpen();
    _resetStartupMeasurement();
    _ownerRegistry.reset();

    final controllerEntries = <VideoPlayerController>[];
    for (var i = 0; i < _entries.length; i++) {
      final controller = _entries[i].controller;
      if (controller != null) {
        controllerEntries.add(controller);
      }
      _entries[i] = const _PoolEntry.empty();
      _positionToEntryIndex[i] = i;
    }

    _unbindCurrentController();
    _videos = const <FeedContent>[];
    _currentIndex = 0;
    _windowStart = 0;
    currentPosition.value = Duration.zero;
    currentDuration.value = Duration.zero;

    _notifyListeners();
    await _disposeControllers(controllerEntries);
  }

  /// iOS foreground recovery. After the local HLS proxy is restarted on a new
  /// port (the OS kills its socket while the app is suspended), every existing
  /// controller points at the dead old port and cannot self-recover — and the
  /// reuse path keys on video id, so a plain re-assign would keep the stale
  /// controllers. Dispose the window's controllers and re-open them against
  /// freshly-resolved (new-port) URLs, retaining the video list, current index,
  /// and owner registry.
  Future<void> rebuildForResume({String? ownerId}) async {
    if (_shutdownPrepared || _disposed) {
      return;
    }
    if (_videos.isEmpty) {
      return;
    }
    if (!_ownerRegistry.canMutate(ownerId) || _ownerRegistry.isSuspended) {
      return;
    }

    _assignGeneration++;
    _cancelPendingWarmups();
    _resetFailedOpen();
    _resetStartupMeasurement();

    final controllerEntries = <VideoPlayerController>[];
    for (var i = 0; i < _entries.length; i++) {
      final controller = _entries[i].controller;
      if (controller != null) {
        controllerEntries.add(controller);
      }
      _entries[i] = const _PoolEntry.empty();
      _positionToEntryIndex[i] = i;
    }
    _unbindCurrentController();
    _windowStart = 0;
    currentPosition.value = Duration.zero;
    currentDuration.value = Duration.zero;
    _notifyListeners();

    await _disposeControllers(controllerEntries);
    if (_shutdownPrepared || _disposed) {
      return;
    }

    // Re-open the current window; sources now resolve to the new proxy port.
    assign(_videos, _currentIndex, ownerId: ownerId);
  }

  bool get proxyMaybeStale => _proxyMayBeStale;

  /// Marks the local HLS proxy as possibly dead — e.g. after an iOS background
  /// cycle, where the OS kills the loopback socket. The next time the owning
  /// surface becomes active, callers should [recoverPlayback] before playing so
  /// controllers don't resume against a now-dead port.
  void markProxyMaybeStale() {
    _proxyMayBeStale = true;
  }

  /// Lifecycle-independent self-heal for wedged playback. Restarts the local
  /// HLS proxy on a fresh port, then rebuilds the controller window against
  /// freshly-resolved URLs. Unlike the old resume-only path, this can run any
  /// time the current controller is observed unusable (dead port) during normal
  /// foreground use. Concurrent calls are coalesced into one restart.
  Future<void> recoverPlayback({String? ownerId}) {
    final existing = _recoveryInFlight;
    if (existing != null) return existing;
    if (_shutdownPrepared || _disposed || isAppShuttingDown) {
      return Future<void>.value();
    }
    if (!_ownerRegistry.canMutate(ownerId) || _ownerRegistry.isSuspended) {
      return Future<void>.value();
    }
    final future = _runRecoverPlayback(ownerId);
    _recoveryInFlight = future;
    return future.whenComplete(() {
      if (identical(_recoveryInFlight, future)) {
        _recoveryInFlight = null;
      }
    });
  }

  Future<void> _runRecoverPlayback(String? ownerId) async {
    _sinceLastAutoHeal
      ..reset()
      ..start();
    if (kDebugMode) {
      debugPrint(
        '[VideoPlayerPool] recoverPlayback: restarting HLS proxy + '
        'rebuilding window',
      );
    }
    await HlsProxyCache.instance.restart();
    if (_shutdownPrepared || _disposed) return;
    await rebuildForResume(ownerId: ownerId);
    _proxyMayBeStale = false;
  }

  /// Auto-heal when the bound current controller reports an error (the dominant
  /// symptom of a dead proxy port: the AVPlayer item fails to load). Debounced
  /// via [_recoveryInFlight] and rate-limited via [_autoHealMinInterval] so a
  /// genuinely-unreachable origin can't spin the proxy in a restart loop.
  void _maybeAutoHealCurrent(VideoPlayerController controller) {
    if (_shutdownPrepared || _disposed || isAppShuttingDown) return;
    if (!controller.value.hasError) return;
    // Reset the per-video heal budget when the current video changes (the user
    // scrolled to a different one), so a fresh video always gets healed.
    final currentVideoId = _currentVideo?.id;
    if (currentVideoId != _autoHealVideoId) {
      _autoHealVideoId = currentVideoId;
      _consecutiveAutoHeals = 0;
    }
    // A genuinely-broken single video (deleted/403) re-errors after every
    // rebuild. Cap heals per video so it can't spin the proxy in a loop; the
    // budget resets on navigation or a successful first frame.
    if (_consecutiveAutoHeals >= _maxConsecutiveAutoHeals) return;
    if (_recoveryInFlight != null) return;
    if (_sinceLastAutoHeal.isRunning &&
        _sinceLastAutoHeal.elapsed < _autoHealMinInterval) {
      return;
    }
    _consecutiveAutoHeals++;
    if (kDebugMode) {
      debugPrint(
        '[VideoPlayerPool] current controller error '
        '(${controller.value.errorDescription}) — self-healing',
      );
    }
    unawaited(recoverPlayback(ownerId: _ownerRegistry.activeOwnerId));
  }

  Future<void> seekTo(Duration position, {String? ownerId}) async {
    if (_shutdownPrepared || _disposed) {
      return;
    }
    if (!_ownerRegistry.canMutate(ownerId) || _ownerRegistry.isSuspended) {
      return;
    }
    final controller = _currentController;
    if (controller == null || !controller.value.isInitialized) return;
    await controller.seekTo(position);
    _updateCurrentValues(controller);
  }

  void assign(List<FeedContent> videos, int currentIndex, {String? ownerId}) {
    if (_shutdownPrepared || _disposed) {
      return;
    }
    if (!_ownerRegistry.canMutate(ownerId) || _ownerRegistry.isSuspended) {
      return;
    }

    _assignGeneration++;
    _cancelPendingWarmups();
    _videos = videos;

    final previousIndex = _currentIndex;
    final total = videos.length;
    _currentIndex = currentIndex.clamp(0, total > 0 ? total - 1 : 0);

    if (total == 0) {
      _windowStart = 0;
      for (var i = 0; i < _windowSize; i++) {
        _positionToEntryIndex[i] = i;
      }
      _unbindCurrentController();
      _resetStartupMeasurement();
      currentPosition.value = Duration.zero;
      currentDuration.value = Duration.zero;
      _forcePauseAll(notify: false);
      _notifyListeners();
      return;
    }

    final newWindowStart = (_currentIndex - _halfWindow).clamp(
      0,
      (total - _windowSize).clamp(0, total),
    );
    final previousMapping = List<int>.from(_positionToEntryIndex);
    final previousWindowStart = _windowStart;
    _windowStart = newWindowStart;

    final targetsBySlot = <int, _SlotAssignment>{};
    final windowPlaybackKeys = <String>{};
    for (var slot = 0; slot < _windowSize; slot++) {
      final pageIndex = _windowStart + slot;
      if (pageIndex >= total) continue;
      final video = videos[pageIndex];
      final source = _resolvePlaybackSource(video);
      if (source == null) continue;
      final target = _SlotAssignment(
        slot: slot,
        pageIndex: pageIndex,
        video: video,
        source: source,
        playbackKey: _buildPlaybackKey(video, source),
      );
      targetsBySlot[slot] = target;
      windowPlaybackKeys.add(target.playbackKey);
    }

    final assignedEntryIndexes = <int>{};
    final pendingWarmups = <_PendingWarmup>[];
    final ownerIdSnapshot = _ownerRegistry.activeOwnerId;
    final ownerEpochSnapshot = _ownerRegistry.epoch;
    final generationSnapshot = _assignGeneration;
    Future<void> currentReady = Future<void>.value();
    var entriesChanged = false;

    for (var slot = 0; slot < _windowSize; slot++) {
      final target = targetsBySlot[slot];
      if (target == null) {
        if (_windowStart + slot >= total) {
          final staleEntryIndex = _positionToEntryIndex[slot];
          final staleController = _entries[staleEntryIndex].controller;
          if (staleController?.value.isPlaying ?? false) {
            unawaited(pauseVideoController(staleController));
          }
        }
        continue;
      }

      final reusedEntryIndex = _findReusableEntryIndex(
        playbackKey: target.playbackKey,
        videoId: target.video.id,
        assignedEntryIndexes: assignedEntryIndexes,
      );

      if (reusedEntryIndex != null) {
        _positionToEntryIndex[slot] = reusedEntryIndex;
        assignedEntryIndexes.add(reusedEntryIndex);
        if (slot != _currentSlot) {
          final reusedController = _entries[reusedEntryIndex].controller;
          if (reusedController?.value.isPlaying ?? false) {
            unawaited(pauseVideoController(reusedController));
          }
        }
        continue;
      }

      // Preserve a warmup that is already initializing this same video for a
      // neighbor slot: tearing it down and re-opening (the default path below)
      // throws away in-flight initialization, so during rapid scrolling
      // neighbors never finish warming. Keep the in-flight entry in place and
      // let its open complete. (The current slot still re-opens with autoplay.)
      if (slot != _currentSlot) {
        final inFlightEntryIndex = _findInFlightEntryIndex(
          playbackKey: target.playbackKey,
          videoId: target.video.id,
          assignedEntryIndexes: assignedEntryIndexes,
        );
        if (inFlightEntryIndex != null) {
          _positionToEntryIndex[slot] = inFlightEntryIndex;
          assignedEntryIndexes.add(inFlightEntryIndex);
          continue;
        }
      }

      final entryIndex = _selectEntryIndex(
        assignedEntryIndexes: assignedEntryIndexes,
        windowPlaybackKeys: windowPlaybackKeys,
      );
      _replaceEntryTarget(entryIndex, target);
      entriesChanged = true;
      _positionToEntryIndex[slot] = entryIndex;
      assignedEntryIndexes.add(entryIndex);

      if (slot == _currentSlot) {
        currentReady = _openEntry(
          entryIndex: entryIndex,
          target: target,
          ownerId: ownerIdSnapshot,
          ownerEpoch: ownerEpochSnapshot,
          autoplay: true,
          trackFailure: true,
        );
      } else {
        pendingWarmups.add(
          _PendingWarmup(
            slot: slot,
            entryIndex: entryIndex,
            target: target,
            generation: generationSnapshot,
            ownerId: ownerIdSnapshot,
            ownerEpoch: ownerEpochSnapshot,
          ),
        );
      }
    }

    _bindCurrentController();

    if (_entryIndexForPageIndex(_currentIndex) != null) {
      final currentEntry = _entries[_currentEntryIndex];
      final currentController = currentEntry.controller;
      final seekFromStart = previousIndex != _currentIndex;
      if (currentEntry.playbackKey != null &&
          currentEntry.completedKey == currentEntry.playbackKey &&
          currentController != null &&
          currentController.value.isInitialized) {
        SchedulerBinding.instance.addPostFrameCallback((_) {
          if (!_ownerRegistry.canMutate(ownerIdSnapshot) ||
              _ownerRegistry.isSuspended) {
            return;
          }
          final currentVideo = _currentVideo;
          final currentSource = _currentSource;
          if (currentVideo == null || currentSource == null) return;
          _beginStartupMeasurement(
            video: currentVideo,
            source: currentSource,
            ownerId: ownerIdSnapshot,
          );
          if (seekFromStart &&
              currentController.value.position > _restartSeekThreshold) {
            currentController.seekTo(Duration.zero).then((_) {
              playCurrent(ownerId: ownerIdSnapshot);
            });
            return;
          }
          playCurrent(ownerId: ownerIdSnapshot);
        });
      }
    }

    _scheduleWarmups(pendingWarmups, after: currentReady);

    final assignmentChanged =
        previousIndex != _currentIndex ||
        previousWindowStart != _windowStart ||
        !_listEquals(previousMapping, _positionToEntryIndex);
    if (assignmentChanged || entriesChanged) {
      _notifyListeners();
    }
  }

  void setCurrentIndex(int index, {String? ownerId}) {
    if (_shutdownPrepared || _disposed) {
      return;
    }
    if (!_ownerRegistry.canMutate(ownerId) || _ownerRegistry.isSuspended) {
      return;
    }
    if (index == _currentIndex) return;
    if (index < 0 || (_videos.isNotEmpty && index >= _videos.length)) return;
    assign(_videos, index, ownerId: ownerId);
  }

  void pauseAll({String? ownerId}) {
    if (_shutdownPrepared || _disposed) {
      return;
    }
    if (!_ownerRegistry.canMutate(ownerId)) return;
    _forcePauseAll();
  }

  void playCurrent({String? ownerId}) {
    if (_shutdownPrepared || _disposed) {
      return;
    }
    if (!_ownerRegistry.canMutate(ownerId) || _ownerRegistry.isSuspended) {
      return;
    }
    final controller = _currentController;
    if (controller == null || !controller.value.isInitialized) return;
    final video = _currentVideo;
    final source = _currentSource;
    if (video != null && source != null) {
      _beginStartupMeasurement(video: video, source: source, ownerId: ownerId);
    }
    unawaited(_playController(controller, entryIndex: _currentEntryIndex));
    _notifyListeners();
  }

  void pauseCurrent({String? ownerId}) {
    if (_shutdownPrepared || _disposed) {
      return;
    }
    if (!_ownerRegistry.canMutate(ownerId)) return;
    final controller = _currentController;
    if (controller == null || !controller.value.isInitialized) return;
    unawaited(pauseVideoController(controller));
    _notifyListeners();
  }

  void togglePlayPauseCurrent({String? ownerId}) {
    if (_shutdownPrepared || _disposed) {
      return;
    }
    if (!_ownerRegistry.canMutate(ownerId) || _ownerRegistry.isSuspended) {
      return;
    }
    final controller = _currentController;
    if (controller == null || !controller.value.isInitialized) return;
    if (controller.value.isPlaying) {
      unawaited(pauseVideoController(controller));
    } else {
      final video = _currentVideo;
      final source = _currentSource;
      if (video != null && source != null) {
        _beginStartupMeasurement(
          video: video,
          source: source,
          ownerId: ownerId,
        );
      }
      unawaited(_playController(controller, entryIndex: _currentEntryIndex));
    }
    _notifyListeners();
  }

  Future<void> _playController(
    VideoPlayerController controller, {
    required int entryIndex,
  }) async {
    if (_shutdownPrepared || _disposed || isAppShuttingDown) {
      return;
    }
    await _pauseAllExcept(entryIndex);
    await playVideoController(controller);
    _ensureExclusivePlayback(trigger: 'play_current');
    _maybeLogFirstFrame(controller);
  }

  Future<void> _retryFailedOpen() async {
    if (_shutdownPrepared || _disposed || isAppShuttingDown) {
      return;
    }
    final entryIndex = _failedOpenEntryIndex;
    final target = _failedOpenTarget;
    final ownerId = _failedOpenOwnerId;
    final ownerEpoch = _failedOpenOwnerEpoch;
    if (entryIndex == null ||
        target == null ||
        ownerId == null ||
        ownerEpoch == null) {
      return;
    }
    if (!_ownerRegistry.isActiveOwner(ownerId)) return;
    if (_ownerRegistry.epoch != ownerEpoch) return;
    if (target.slot != _currentSlot) return;
    _resetFailedOpen();
    await _openEntry(
      entryIndex: entryIndex,
      target: target,
      ownerId: ownerId,
      ownerEpoch: ownerEpoch,
      autoplay: true,
      trackFailure: true,
    );
    _notifyListeners();
  }

  String? _resolvePlaybackSource(FeedContent video) {
    return resolveVideoPlaybackSource(video);
  }

  String _buildPlaybackKey(FeedContent video, String source) {
    final kind = source.startsWith('file://') ? 'local' : 'remote';
    if (video.id.isNotEmpty) {
      return '$kind:${video.id}';
    }
    return '$kind:$source';
  }

  int? _entryIndexForPageIndex(int pageIndex) {
    final slot = pageIndex - _windowStart;
    if (slot < 0 || slot >= _windowSize) return null;
    return _positionToEntryIndex[slot];
  }

  int? _findReusableEntryIndex({
    required String playbackKey,
    required String videoId,
    required Set<int> assignedEntryIndexes,
  }) {
    for (var i = 0; i < _entries.length; i++) {
      final entry = _entries[i];
      if (assignedEntryIndexes.contains(i)) continue;
      if (entry.videoId != videoId) continue;
      if (entry.playbackKey != playbackKey) continue;
      if (entry.completedKey != playbackKey) continue;
      final controller = entry.controller;
      if (controller == null || !controller.value.isInitialized) continue;
      return i;
    }
    return null;
  }

  /// Like [_findReusableEntryIndex] but for an entry whose warmup has STARTED
  /// (controller built) yet not COMPLETED. Used to keep an in-flight neighbor
  /// warmup alive across re-assigns instead of disposing and restarting it.
  int? _findInFlightEntryIndex({
    required String playbackKey,
    required String videoId,
    required Set<int> assignedEntryIndexes,
  }) {
    for (var i = 0; i < _entries.length; i++) {
      final entry = _entries[i];
      if (assignedEntryIndexes.contains(i)) continue;
      if (entry.videoId != videoId) continue;
      if (entry.playbackKey != playbackKey) continue;
      // Completed entries are handled by reuse; here we want one still opening.
      if (entry.completedKey == playbackKey) continue;
      if (entry.controller == null) continue;
      return i;
    }
    return null;
  }

  int _selectEntryIndex({
    required Set<int> assignedEntryIndexes,
    required Set<String> windowPlaybackKeys,
  }) {
    for (var i = 0; i < _entries.length; i++) {
      if (assignedEntryIndexes.contains(i)) continue;
      final playbackKey = _entries[i].playbackKey;
      if (playbackKey == null || !windowPlaybackKeys.contains(playbackKey)) {
        return i;
      }
    }
    for (var i = 0; i < _entries.length; i++) {
      if (!assignedEntryIndexes.contains(i)) {
        return i;
      }
    }
    return 0;
  }

  void _replaceEntryTarget(int entryIndex, _SlotAssignment target) {
    final existingController = _entries[entryIndex].controller;
    final nextOpenToken = _entries[entryIndex].openToken + 1;
    _entries[entryIndex] = _PoolEntry(
      controller: null,
      videoId: target.video.id,
      playbackKey: target.playbackKey,
      source: target.source,
      completedKey: null,
      openToken: nextOpenToken,
    );
    if (identical(existingController, _boundCurrentController)) {
      _unbindCurrentController();
    }
    _disposeController(existingController);
  }

  Future<void> _openEntry({
    required int entryIndex,
    required _SlotAssignment target,
    required String? ownerId,
    required int ownerEpoch,
    required bool autoplay,
    required bool trackFailure,
  }) async {
    if (_shutdownPrepared || _disposed) {
      return;
    }
    final openToken = _entries[entryIndex].openToken;
    final controller = _buildController(target.source);
    _entries[entryIndex] = _entries[entryIndex].copyWith(
      controller: controller,
    );
    if (entryIndex == _currentEntryIndex) {
      _bindCurrentController();
    }
    if (autoplay) {
      _beginStartupMeasurement(
        video: target.video,
        source: target.source,
        ownerId: ownerId,
      );
    }

    try {
      final initialized = await initializeVideoController(controller);
      if (!initialized) {
        _detachEntryControllerIfMatches(entryIndex, controller);
        await _disposeControllers(<VideoPlayerController>[controller]);
        return;
      }
      if (!_isTargetStillAssigned(
        entryIndex: entryIndex,
        target: target,
        ownerId: ownerId,
        ownerEpoch: ownerEpoch,
        openToken: openToken,
      )) {
        _detachEntryControllerIfMatches(entryIndex, controller);
        await _disposeControllers(<VideoPlayerController>[controller]);
        return;
      }
      if (_shutdownPrepared || _disposed || isAppShuttingDown) {
        _detachEntryControllerIfMatches(entryIndex, controller);
        await _disposeControllers(<VideoPlayerController>[controller]);
        return;
      }

      await controller.setLooping(true);

      _entries[entryIndex] = _entries[entryIndex].copyWith(
        completedKey: target.playbackKey,
      );
      _resetFailedOpen();

      if (autoplay) {
        // Freshly initialized → already at 0. Skip the redundant seek that
        // would flush the decoder before the first frame even renders.
        if (controller.value.position > _restartSeekThreshold) {
          await controller.seekTo(Duration.zero);
        }
        if (_ownerRegistry.canMutate(ownerId) &&
            !_ownerRegistry.isSuspended &&
            _ownerRegistry.epoch == ownerEpoch) {
          await _playController(controller, entryIndex: entryIndex);
        }
      } else if (controller.value.isPlaying) {
        await pauseVideoController(controller);
        _ensureExclusivePlayback(trigger: 'warm_open_complete');
      }

      if (entryIndex == _currentEntryIndex) {
        _updateCurrentValues(controller);
      }
    } catch (error, stackTrace) {
      _detachEntryControllerIfMatches(entryIndex, controller);
      unawaited(_disposeControllers(<VideoPlayerController>[controller]));
      if (trackFailure) {
        _failedOpenEntryIndex = entryIndex;
        _failedOpenTarget = target;
        _failedOpenOwnerId = ownerId;
        _failedOpenOwnerEpoch = ownerEpoch;
      }
      unawaited(
        TelemetryService.instance.recordNonFatal(
          error,
          stackTrace,
          reason: 'video_player_pool_open_failed',
        ),
      );
    }
  }

  VideoPlayerController _buildController(String source) {
    if (source.startsWith('file://')) {
      return createFileVideoController(
        File.fromUri(Uri.parse(source)),
        videoPlayerOptions: _playerOptions,
      );
    }

    return createNetworkVideoController(
      Uri.parse(source),
      formatHint: _inferFormat(source),
      videoPlayerOptions: _playerOptions,
    );
  }

  VideoFormat? _inferFormat(String source) {
    final lower = source.toLowerCase();
    if (lower.contains('.m3u8') || lower.contains('m3u8')) {
      return VideoFormat.hls;
    }
    return null;
  }

  bool _isTargetStillAssigned({
    required int entryIndex,
    required _SlotAssignment target,
    required String? ownerId,
    required int ownerEpoch,
    required int openToken,
  }) {
    final entry = _entries[entryIndex];
    if (_ownerRegistry.activeOwnerId != ownerId) return false;
    if (_ownerRegistry.epoch != ownerEpoch) return false;
    if (entry.openToken != openToken) return false;
    if (entry.videoId != target.video.id) return false;
    if (entry.playbackKey != target.playbackKey) return false;
    if (entry.source != target.source) return false;
    return true;
  }

  void _scheduleWarmups(
    List<_PendingWarmup> pending, {
    required Future<void> after,
  }) {
    if (pending.isEmpty) return;
    _pendingWarmups
      ..clear()
      ..addAll(pending);
    after.whenComplete(() {
      final orderedSlots = buildWarmupSlotOrder(
        currentSlot: _currentSlot,
        slots: pending.map((warmup) => warmup.slot),
      );
      for (var i = 0; i < orderedSlots.length; i++) {
        final warmup = pending.firstWhere(
          (item) => item.slot == orderedSlots[i],
        );
        _scheduleDelayedWarmup(warmup, _warmupStepDelay * (i + 1));
      }
    });
  }

  void _scheduleDelayedWarmup(_PendingWarmup pending, Duration delay) {
    Future<void>.delayed(delay, () {
      if (!_pendingWarmups.contains(pending)) return;
      if (_assignGeneration != pending.generation) return;
      if (_ownerRegistry.activeOwnerId != pending.ownerId) return;
      if (_ownerRegistry.epoch != pending.ownerEpoch) return;
      if (_ownerRegistry.isSuspended) return;
      if (pending.slot == _currentSlot) return;
      if (!_isTargetStillAssigned(
        entryIndex: pending.entryIndex,
        target: pending.target,
        ownerId: pending.ownerId,
        ownerEpoch: pending.ownerEpoch,
        openToken: _entries[pending.entryIndex].openToken,
      )) {
        return;
      }
      unawaited(
        _openEntry(
          entryIndex: pending.entryIndex,
          target: pending.target,
          ownerId: pending.ownerId,
          ownerEpoch: pending.ownerEpoch,
          autoplay: false,
          trackFailure: false,
        ),
      );
    });
  }

  void _cancelPendingWarmups() {
    _pendingWarmups.clear();
  }

  bool _clearEntryControllerIfMatches(
    int entryIndex,
    VideoPlayerController controller,
  ) {
    final entry = _entries[entryIndex];
    if (!identical(entry.controller, controller)) {
      return false;
    }
    _entries[entryIndex] = _PoolEntry(
      controller: null,
      videoId: entry.videoId,
      playbackKey: entry.playbackKey,
      source: entry.source,
      completedKey: null,
      openToken: entry.openToken,
    );
    if (identical(_boundCurrentController, controller)) {
      _unbindCurrentController();
    }
    return true;
  }

  void _detachEntryControllerIfMatches(
    int entryIndex,
    VideoPlayerController controller,
  ) {
    if (!_clearEntryControllerIfMatches(entryIndex, controller)) {
      return;
    }
    if (!_disposed) {
      _notifyListeners();
    }
  }

  Future<void> _pauseAllExcept(int entryIndex) async {
    if (_shutdownPrepared || _disposed) {
      return;
    }
    for (var i = 0; i < _entries.length; i++) {
      if (i == entryIndex) continue;
      final controller = _entries[i].controller;
      if (controller == null ||
          !controller.value.isInitialized ||
          !controller.value.isPlaying) {
        continue;
      }
      await pauseVideoController(controller);
    }
  }

  void _forcePauseAll({bool notify = true}) {
    if (_shutdownPrepared ||
        _disposed ||
        AppShutdownCoordinator.instance.isDetached) {
      return;
    }
    for (final entry in _entries) {
      final controller = entry.controller;
      if (controller == null ||
          !controller.value.isInitialized ||
          !controller.value.isPlaying) {
        continue;
      }
      unawaited(pauseVideoController(controller));
    }
    if (notify) {
      _notifyListeners();
    }
  }

  void _ensureExclusivePlayback({required String trigger}) {
    if (_shutdownPrepared || _disposed || isAppShuttingDown) {
      return;
    }
    final currentEntryIndex = _currentEntryIndex;
    var playingCount = 0;
    var pausedCount = 0;
    for (var i = 0; i < _entries.length; i++) {
      final controller = _entries[i].controller;
      if (controller == null ||
          !controller.value.isInitialized ||
          !controller.value.isPlaying) {
        continue;
      }
      playingCount++;
      if (i == currentEntryIndex) continue;
      pausedCount++;
      unawaited(pauseVideoController(controller));
    }
    if (playingCount > 1) {
      unawaited(
        TelemetryService.instance.logEvent(
          'video_pool_concurrent_playback',
          parameters: {
            'owner_id': activeOwnerId ?? 'none',
            'playing_count': playingCount,
            'paused_count': pausedCount,
            'trigger': trigger,
          },
        ),
      );
    }
  }

  VideoPlayerController? get _currentController {
    final entryIndex = _entryIndexForPageIndex(_currentIndex);
    if (entryIndex == null) return null;
    return _entries[entryIndex].controller;
  }

  FeedContent? get _currentVideo {
    if (_currentIndex < 0 || _currentIndex >= _videos.length) return null;
    return _videos[_currentIndex];
  }

  String? get _currentSource {
    final video = _currentVideo;
    if (video == null) return null;
    return _resolvePlaybackSource(video);
  }

  void _bindCurrentController() {
    final controller = _currentController;
    if (identical(controller, _boundCurrentController)) {
      if (controller != null) {
        _updateCurrentValues(controller);
        _maybeLogFirstFrame(controller);
      }
      return;
    }

    _unbindCurrentController();
    _boundCurrentController = controller;
    if (controller == null) {
      currentPosition.value = Duration.zero;
      currentDuration.value = Duration.zero;
      return;
    }

    void listener() {
      if (!identical(controller, _boundCurrentController)) return;
      _updateCurrentValues(controller);
      _maybeLogFirstFrame(controller);
      _maybeAutoHealCurrent(controller);
    }

    _currentControllerListener = listener;
    controller.addListener(listener);
    _updateCurrentValues(controller);
    _maybeLogFirstFrame(controller);
  }

  void _unbindCurrentController() {
    final controller = _boundCurrentController;
    final listener = _currentControllerListener;
    if (controller != null && listener != null) {
      controller.removeListener(listener);
    }
    _boundCurrentController = null;
    _currentControllerListener = null;
  }

  void _updateCurrentValues(VideoPlayerController controller) {
    final value = controller.value;
    if (!value.isInitialized) {
      currentPosition.value = Duration.zero;
      currentDuration.value = Duration.zero;
      return;
    }
    final duration = value.duration;
    final position = value.position;
    currentDuration.value = duration;
    if (duration.inMilliseconds > 0 &&
        position.inMilliseconds >= duration.inMilliseconds) {
      currentPosition.value = duration;
      return;
    }
    currentPosition.value = position;
  }

  void _beginStartupMeasurement({
    required FeedContent video,
    required String source,
    required String? ownerId,
  }) {
    if (video.id.isEmpty) return;
    final sourceKind =
        video.playbackUrlSource ??
        (source.startsWith('file://') ? 'local_file' : 'unknown');
    final proxyCacheState = _proxyCacheState(video, source);

    final isSameRequest =
        _startupVideoId == video.id &&
        _startupOwnerId == ownerId &&
        _startupSourceKind == sourceKind &&
        _startupProxyCacheState == proxyCacheState &&
        _startupStopwatch != null &&
        _startupStopwatch!.isRunning;
    if (isSameRequest) return;

    _startupStopwatch = Stopwatch()..start();
    _startupOwnerId = ownerId;
    _startupVideoId = video.id;
    _startupSourceKind = sourceKind;
    _startupProxyCacheState = proxyCacheState;
    _didLogFirstFrame = false;

    unawaited(
      TelemetryService.instance.logEvent(
        'video_playback_start_requested',
        parameters: {
          'owner_id': ownerId ?? 'none',
          'video_id': video.id,
          'source_kind': sourceKind,
          'hls_proxy_cache': proxyCacheState,
        },
      ),
    );
    if (sourceKind == 'resolver_fallback') {
      unawaited(
        TelemetryService.instance.logEvent(
          'video_playback_missing_inline_hls',
          parameters: {'owner_id': ownerId ?? 'none', 'video_id': video.id},
        ),
      );
    }
  }

  String _proxyCacheState(FeedContent video, String source) {
    if (source.startsWith('file://')) return 'not_applicable';
    final rawHls = video.hlsUrl?.trim();
    if (rawHls == null || rawHls.isEmpty) return 'not_applicable';
    return HlsProxyCache.instance.isCached(rawHls) ? 'hit' : 'miss';
  }

  void _maybeLogFirstFrame(VideoPlayerController controller) {
    if (_didLogFirstFrame || _startupStopwatch == null) return;
    final value = controller.value;
    if (!value.isInitialized || value.isBuffering || !value.isPlaying) return;
    _didLogFirstFrame = true;
    // Playback genuinely started — clear the self-heal budget so a later,
    // unrelated failure on this video can heal again.
    _consecutiveAutoHeals = 0;
    final elapsedMs = _startupStopwatch!.elapsedMilliseconds;
    _startupStopwatch?.stop();
    unawaited(
      TelemetryService.instance.logEvent(
        'video_playback_first_frame',
        parameters: {
          'owner_id': _startupOwnerId ?? 'none',
          'video_id': _startupVideoId ?? 'unknown',
          'source_kind': _startupSourceKind ?? 'unknown',
          'hls_proxy_cache': _startupProxyCacheState ?? 'unknown',
          'ttff_ms': elapsedMs,
        },
      ),
    );
  }

  void _resetStartupMeasurement() {
    _startupStopwatch?.stop();
    _startupStopwatch = null;
    _startupOwnerId = null;
    _startupVideoId = null;
    _startupSourceKind = null;
    _startupProxyCacheState = null;
    _didLogFirstFrame = false;
  }

  void _resetFailedOpen() {
    _failedOpenEntryIndex = null;
    _failedOpenTarget = null;
    _failedOpenOwnerId = null;
    _failedOpenOwnerEpoch = null;
  }

  void _logOwnerChange(String action, String ownerId) {
    unawaited(
      TelemetryService.instance.logEvent(
        'video_pool_owner_changed',
        parameters: {'action': action, 'owner_id': ownerId},
      ),
    );
  }

  void _disposeController(VideoPlayerController? controller) {
    if (controller == null) return;
    unawaited(pauseVideoController(controller));
    unawaited(_disposeControllers(<VideoPlayerController>[controller]));
  }

  Future<void> shutdown() {
    final existing = _shutdownFuture;
    if (existing != null) {
      return existing;
    }
    final controllers = _prepareForShutdown();
    final future = _disposeControllers(controllers);
    _shutdownFuture = future;
    return future;
  }

  List<VideoPlayerController> _prepareForShutdown() {
    if (_shutdownPrepared) {
      return const <VideoPlayerController>[];
    }
    _shutdownPrepared = true;
    _connectivityRestoredSub?.cancel();
    _connectivityRestoredSub = null;
    _cancelPendingWarmups();
    _resetFailedOpen();
    _resetStartupMeasurement();
    _ownerRegistry.reset();

    final controllers = <VideoPlayerController>[];
    for (var i = 0; i < _entries.length; i++) {
      final controller = _entries[i].controller;
      if (controller != null) {
        controllers.add(controller);
      }
      _entries[i] = const _PoolEntry.empty();
      _positionToEntryIndex[i] = i;
    }

    _unbindCurrentController();
    _videos = const <FeedContent>[];
    _currentIndex = 0;
    _windowStart = 0;
    currentPosition.value = Duration.zero;
    currentDuration.value = Duration.zero;
    _notifyListeners();
    return controllers;
  }

  void _notifyListeners() {
    if (_disposed) {
      return;
    }
    final phase = SchedulerBinding.instance.schedulerPhase;
    if (phase == SchedulerPhase.idle ||
        phase == SchedulerPhase.postFrameCallbacks) {
      notifyListeners();
      return;
    }
    if (_notificationScheduled) {
      return;
    }
    _notificationScheduled = true;
    SchedulerBinding.instance.addPostFrameCallback((_) {
      _notificationScheduled = false;
      if (_disposed) {
        return;
      }
      notifyListeners();
    });
  }

  Future<void> _disposeControllers(
    List<VideoPlayerController> controllers,
  ) async {
    if (controllers.isEmpty) {
      return;
    }
    // Let listening widgets rebuild away from the detached controller set
    // before we start tearing platform players down.
    await Future<void>.delayed(_platformDisposeDetachDelay);
    for (final controller in controllers) {
      await disposeVideoController(controller, pauseFirst: false);
    }
  }

  @override
  void dispose() {
    if (_disposed) {
      return;
    }
    _disposed = true;
    final controllers = _prepareForShutdown();
    _shutdownFuture ??= _disposeControllers(controllers);
    currentPosition.dispose();
    currentDuration.dispose();
    super.dispose();
  }
}

bool _listEquals(List<int> a, List<int> b) {
  if (identical(a, b)) return true;
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}

class _PoolEntry {
  const _PoolEntry({
    required this.controller,
    required this.videoId,
    required this.playbackKey,
    required this.source,
    required this.completedKey,
    required this.openToken,
  });

  const _PoolEntry.empty()
    : this(
        controller: null,
        videoId: null,
        playbackKey: null,
        source: null,
        completedKey: null,
        openToken: 0,
      );

  final VideoPlayerController? controller;
  final String? videoId;
  final String? playbackKey;
  final String? source;
  final String? completedKey;
  final int openToken;

  _PoolEntry copyWith({
    VideoPlayerController? controller,
    String? videoId,
    String? playbackKey,
    String? source,
    String? completedKey,
    int? openToken,
  }) {
    return _PoolEntry(
      controller: controller ?? this.controller,
      videoId: videoId ?? this.videoId,
      playbackKey: playbackKey ?? this.playbackKey,
      source: source ?? this.source,
      completedKey: completedKey ?? this.completedKey,
      openToken: openToken ?? this.openToken,
    );
  }
}

class _SlotAssignment {
  const _SlotAssignment({
    required this.slot,
    required this.pageIndex,
    required this.video,
    required this.source,
    required this.playbackKey,
  });

  final int slot;
  final int pageIndex;
  final FeedContent video;
  final String source;
  final String playbackKey;
}

class _PendingWarmup {
  const _PendingWarmup({
    required this.slot,
    required this.entryIndex,
    required this.target,
    required this.generation,
    required this.ownerId,
    required this.ownerEpoch,
  });

  final int slot;
  final int entryIndex;
  final _SlotAssignment target;
  final int generation;
  final String? ownerId;
  final int ownerEpoch;
}
