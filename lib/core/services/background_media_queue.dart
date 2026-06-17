import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

enum MediaTaskType { processing, upload }

enum MediaTaskStatus { queued, active, completed, failed, cancelled }

class MediaTask {
  final String id;
  final MediaTaskType type;
  final String? tag;
  MediaTaskStatus status;
  int attemptCount;
  double progress;
  String? error;

  MediaTask({
    required this.id,
    required this.type,
    this.tag,
    this.status = MediaTaskStatus.queued,
    this.attemptCount = 0,
    this.progress = 0.0,
    this.error,
  });

  MediaTask copyWith({
    MediaTaskStatus? status,
    int? attemptCount,
    double? progress,
    String? error,
  }) {
    return MediaTask(
      id: id,
      type: type,
      tag: tag,
      status: status ?? this.status,
      attemptCount: attemptCount ?? this.attemptCount,
      progress: progress ?? this.progress,
      error: error ?? this.error,
    );
  }
}

class UploadTask extends MediaTask {
  final String filePath;
  final String uploadUrl;
  final Map<String, String> headers;
  final int fileSize;
  final int? rangeStart;
  final int? rangeEnd;
  String? etag;

  UploadTask({
    required super.id,
    super.tag,
    required this.filePath,
    required this.uploadUrl,
    required this.headers,
    required this.fileSize,
    this.rangeStart,
    this.rangeEnd,
    this.etag,
  }) : super(type: MediaTaskType.upload);
}

class ProcessingResult {
  final String? outputPath;
  final String? error;

  const ProcessingResult({this.outputPath, this.error});
}

class ProcessingTask extends MediaTask {
  final Future<ProcessingResult> Function(
    void Function(double progress) onProgress,
  )
  execute;

  ProcessingTask({required super.id, super.tag, required this.execute})
    : super(type: MediaTaskType.processing);
}

class BackgroundMediaQueue {
  BackgroundMediaQueue._();
  static final instance = BackgroundMediaQueue._();

  static const _channel = MethodChannel('com.neosenth.vihi/media_processing');
  static const int maxConcurrentUploads = 2;
  static const int maxConcurrentProcessing = 1;
  static const int maxRetries = 3;
  static const List<Duration> _retryDelays = [
    Duration(seconds: 1),
    Duration(seconds: 2),
    Duration(seconds: 4),
  ];

  final _tasks = <String, MediaTask>{};
  final _uploadQueue = <String>[];
  final _processingQueue = <String>[];
  final _activeUploadClients = <String, HttpClient>{};
  int _activeUploads = 0;
  int _activeProcessing = 0;
  bool _wakeLockHeld = false;
  int _serverProcessingHoldCount = 0;
  String? _serverProcessingHoldPhase;
  int _generation = 0;

  final _statusController = StreamController<MediaTask>.broadcast();
  Stream<MediaTask> get statusStream => _statusController.stream;

  final _taskCompleters = <String, Completer<MediaTask>>{};

  int _idCounter = 0;
  String _nextId(String prefix) => '${prefix}_${++_idCounter}';

  Future<UploadTask> enqueueUpload({
    required String filePath,
    required String uploadUrl,
    required Map<String, String> headers,
    required int fileSize,
    String? tag,
    int? rangeStart,
    int? rangeEnd,
  }) async {
    final task = UploadTask(
      id: _nextId('upload'),
      tag: tag,
      filePath: filePath,
      uploadUrl: uploadUrl,
      headers: headers,
      fileSize: fileSize,
      rangeStart: rangeStart,
      rangeEnd: rangeEnd,
    );
    _tasks[task.id] = task;
    _uploadQueue.add(task.id);
    _taskCompleters[task.id] = Completer<MediaTask>();
    await _ensureWakeLock('uploading');
    _drainUploadQueue();
    return task;
  }

  Future<ProcessingTask> enqueueProcessing({
    required Future<ProcessingResult> Function(
      void Function(double progress) onProgress,
    )
    execute,
    String? tag,
  }) async {
    final task = ProcessingTask(
      id: _nextId('proc'),
      tag: tag,
      execute: execute,
    );
    _tasks[task.id] = task;
    _processingQueue.add(task.id);
    _taskCompleters[task.id] = Completer<MediaTask>();
    await _ensureWakeLock('compressing');
    _drainProcessingQueue();
    return task;
  }

  Future<void> cancel(String taskId) async {
    final task = _tasks[taskId];
    if (task == null) return;
    if (task.status == MediaTaskStatus.queued) {
      task.status = MediaTaskStatus.cancelled;
      _uploadQueue.remove(taskId);
      _processingQueue.remove(taskId);
      _emit(task);
      _completeTask(task);
    }
  }

  Future<void> cancelByTag(String tag) async {
    final ids = _tasks.entries
        .where((e) => e.value.tag == tag)
        .map((e) => e.key)
        .toList();
    for (final id in ids) {
      await cancel(id);
    }
  }

  Stream<MediaTask> watchTask(String taskId) async* {
    final task = _tasks[taskId];
    if (task != null) yield task;
    await for (final update in _statusController.stream) {
      if (update.id == taskId) {
        yield update;
        if (update.status == MediaTaskStatus.completed ||
            update.status == MediaTaskStatus.failed ||
            update.status == MediaTaskStatus.cancelled) {
          break;
        }
      }
    }
  }

  Future<MediaTask> awaitTask(String taskId) {
    final completer = _taskCompleters[taskId];
    if (completer != null) return completer.future;
    final task = _tasks[taskId];
    if (task != null) return Future.value(task);
    return Future.error(StateError('Task $taskId not found'));
  }

  Future<void> reset({bool cancelActive = true}) async {
    _generation++;

    if (cancelActive) {
      for (final client in _activeUploadClients.values.toList()) {
        try {
          client.close(force: true);
        } catch (_) {}
      }
    }
    _activeUploadClients.clear();

    final tasks = _tasks.values.toList(growable: false);
    for (final task in tasks) {
      if (task.status == MediaTaskStatus.completed ||
          task.status == MediaTaskStatus.failed ||
          task.status == MediaTaskStatus.cancelled) {
        continue;
      }
      task.status = MediaTaskStatus.cancelled;
      task.error = null;
      _emit(task);
      _completeTask(task);
    }

    _uploadQueue.clear();
    _processingQueue.clear();
    _tasks.clear();
    _taskCompleters.clear();
    _activeUploads = 0;
    _activeProcessing = 0;
    _serverProcessingHoldCount = 0;
    _serverProcessingHoldPhase = null;

    await _forceReleaseWakeLock();
  }

  /// Acquires foreground service for server-side processing.
  /// [phase]: 'ai_processing' = AI analysis, 'video_processing' = final video transcoding.
  /// Call [releaseServerProcessingHold] when done.
  Future<void> acquireServerProcessingHold({
    String phase = 'ai_processing',
  }) async {
    _serverProcessingHoldCount++;
    _serverProcessingHoldPhase = phase;
    try {
      if (!_wakeLockHeld) {
        await _channel.invokeMethod('acquireWakeLock', {'phase': phase});
        _wakeLockHeld = true;
      } else {
        await _channel.invokeMethod('updatePhase', {'phase': phase});
      }
    } catch (e) {
      _serverProcessingHoldCount = (_serverProcessingHoldCount - 1).clamp(
        0,
        999,
      );
      if (_serverProcessingHoldCount <= 0) _serverProcessingHoldPhase = null;
      debugPrint(
        'BackgroundMediaQueue: failed to acquire server processing hold: $e',
      );
      rethrow;
    }
  }

  /// Releases the server processing hold. Call after [acquireServerProcessingHold].
  void releaseServerProcessingHold() {
    _serverProcessingHoldCount = (_serverProcessingHoldCount - 1).clamp(0, 999);
    if (_serverProcessingHoldCount <= 0) _serverProcessingHoldPhase = null;
    _releaseWakeLockIfIdle();
  }

  void onAppPaused() {
    // Wake lock keeps Dart isolate alive; nothing to do here.
  }

  void onAppResumed() {
    final stuckIds = _tasks.entries
        .where((e) => e.value.status == MediaTaskStatus.active)
        .map((e) => e.key)
        .toList();

    for (final id in stuckIds) {
      // On resume, we can't know how long the task was stuck.
      // Re-queue active tasks so they restart cleanly.
      final task = _tasks[id]!;
      task.status = MediaTaskStatus.queued;
      task.error = null;
      if (task.type == MediaTaskType.upload) {
        _activeUploads = (_activeUploads - 1).clamp(0, maxConcurrentUploads);
        _uploadQueue.add(id);
      } else {
        _activeProcessing = (_activeProcessing - 1).clamp(
          0,
          maxConcurrentProcessing,
        );
        _processingQueue.add(id);
      }
      _emit(task);
    }

    final failedIds = _tasks.entries
        .where(
          (e) =>
              e.value.status == MediaTaskStatus.failed &&
              e.value.attemptCount < maxRetries,
        )
        .map((e) => e.key)
        .toList();

    for (final id in failedIds) {
      final task = _tasks[id]!;
      task.status = MediaTaskStatus.queued;
      task.error = null;
      if (task.type == MediaTaskType.upload) {
        _uploadQueue.add(id);
      } else {
        _processingQueue.add(id);
      }
      _emit(task);
    }

    _drainUploadQueue();
    _drainProcessingQueue();
  }

  // --- internal ---

  void _drainUploadQueue() {
    while (_activeUploads < maxConcurrentUploads && _uploadQueue.isNotEmpty) {
      final taskId = _uploadQueue.removeAt(0);
      final task = _tasks[taskId];
      if (task == null || task.status == MediaTaskStatus.cancelled) continue;
      _activeUploads++;
      _runUpload(task as UploadTask);
    }
  }

  void _drainProcessingQueue() {
    while (_activeProcessing < maxConcurrentProcessing &&
        _processingQueue.isNotEmpty) {
      final taskId = _processingQueue.removeAt(0);
      final task = _tasks[taskId];
      if (task == null || task.status == MediaTaskStatus.cancelled) continue;
      _activeProcessing++;
      _runProcessing(task as ProcessingTask);
    }
  }

  bool _isTaskRunCurrent(MediaTask task, int generation) {
    if (generation != _generation) return false;
    return identical(_tasks[task.id], task);
  }

  Future<void> _runUpload(UploadTask task) async {
    final generation = _generation;
    task.status = MediaTaskStatus.active;
    task.attemptCount++;
    task.progress = 0.0;
    task.error = null;
    _emit(task);
    _updatePhase('uploading');

    HttpClient? client;
    try {
      client = HttpClient();
      _activeUploadClients[task.id] = client;
      final uri = Uri.parse(task.uploadUrl);
      final request = await client.putUrl(uri);

      for (final entry in task.headers.entries) {
        request.headers.set(entry.key, entry.value);
      }

      final file = File(task.filePath);
      final int length = task.rangeStart != null && task.rangeEnd != null
          ? (task.rangeEnd! - task.rangeStart! + 1)
          : task.fileSize;
      request.headers.set('Content-Length', length.toString());

      final stream = task.rangeStart != null && task.rangeEnd != null
          ? file.openRead(task.rangeStart!, task.rangeEnd! + 1)
          : file.openRead();

      int bytesSent = 0;
      int lastReportedProgress = -1;
      final progressStream = stream.transform(
        StreamTransformer<List<int>, List<int>>.fromHandlers(
          handleData: (data, sink) {
            sink.add(data);
            bytesSent += data.length;
            if (!_isTaskRunCurrent(task, generation)) {
              return;
            }
            final p = length > 0 ? bytesSent / length : 0.0;
            task.progress = p.clamp(0.0, 1.0);

            // Emit at most once per whole percent. The raw byte stream fires
            // this handler per network chunk; emitting every chunk floods the
            // status stream and rebuilds UI listeners hundreds of times a
            // second, saturating the UI thread (dropped feed gestures).
            final intProgress = (task.progress * 100).toInt();
            if (intProgress != lastReportedProgress) {
              lastReportedProgress = intProgress;
              _updateProgress('uploading', task.progress);
              _emit(task);
            }
          },
        ),
      );

      await request.addStream(progressStream);
      final response = await request.close();
      if (!_isTaskRunCurrent(task, generation)) {
        return;
      }

      if (response.statusCode >= 200 && response.statusCode < 300) {
        task.etag = response.headers.value('etag');
        task.status = MediaTaskStatus.completed;
        task.progress = 1.0;
        _emit(task);
        _completeTask(task);
      } else {
        final body = await response.transform(systemEncoding.decoder).join();
        throw HttpException(
          'Upload failed: ${response.statusCode} $body',
          uri: uri,
        );
      }
    } catch (e) {
      if (!_isTaskRunCurrent(task, generation)) {
        return;
      }
      task.error = e.toString();
      if (task.attemptCount < maxRetries) {
        task.status = MediaTaskStatus.queued;
        _emit(task);
        final delay =
            _retryDelays[(task.attemptCount - 1).clamp(
              0,
              _retryDelays.length - 1,
            )];
        await Future.delayed(delay);
        if (!_isTaskRunCurrent(task, generation)) {
          return;
        }
        _uploadQueue.insert(0, task.id);
      } else {
        task.status = MediaTaskStatus.failed;
        _emit(task);
        _completeTask(task);
      }
    } finally {
      final trackedClient = _activeUploadClients.remove(task.id);
      trackedClient?.close(force: true);
      if (!identical(trackedClient, client)) {
        client?.close(force: true);
      }
      if (generation == _generation) {
        _activeUploads = (_activeUploads - 1).clamp(0, maxConcurrentUploads);
        _drainUploadQueue();
        _releaseWakeLockIfIdle();
      }
    }
  }

  Future<void> _runProcessing(ProcessingTask task) async {
    final generation = _generation;
    task.status = MediaTaskStatus.active;
    task.attemptCount++;
    task.progress = 0.0;
    task.error = null;
    _emit(task);
    _updatePhase('compressing');

    try {
      int lastReportedProgress = -1;
      final result = await task.execute((progress) {
        if (!_isTaskRunCurrent(task, generation)) {
          return;
        }
        task.progress = progress.clamp(0.0, 1.0);

        final intProgress = (task.progress * 100).toInt();
        if (intProgress != lastReportedProgress && intProgress % 2 == 0) {
          lastReportedProgress = intProgress;
          _updateProgress('compressing', task.progress);
          _emit(task);
        }
      });
      if (!_isTaskRunCurrent(task, generation)) {
        return;
      }

      if (result.error != null) {
        throw Exception(result.error);
      }

      task.status = MediaTaskStatus.completed;
      task.progress = 1.0;
      _emit(task);
      _completeTask(task);
    } catch (e) {
      if (!_isTaskRunCurrent(task, generation)) {
        return;
      }
      task.error = e.toString();
      if (task.attemptCount < maxRetries) {
        task.status = MediaTaskStatus.queued;
        _emit(task);
        final delay =
            _retryDelays[(task.attemptCount - 1).clamp(
              0,
              _retryDelays.length - 1,
            )];
        await Future.delayed(delay);
        if (!_isTaskRunCurrent(task, generation)) {
          return;
        }
        _processingQueue.insert(0, task.id);
      } else {
        task.status = MediaTaskStatus.failed;
        _emit(task);
        _completeTask(task);
      }
    } finally {
      if (generation == _generation) {
        _activeProcessing = (_activeProcessing - 1).clamp(
          0,
          maxConcurrentProcessing,
        );
        _drainProcessingQueue();
        _releaseWakeLockIfIdle();
      }
    }
  }

  void _emit(MediaTask task) {
    if (!_statusController.isClosed) {
      _statusController.add(task);
    }
  }

  void _completeTask(MediaTask task) {
    final completer = _taskCompleters.remove(task.id);
    if (completer != null && !completer.isCompleted) {
      completer.complete(task);
    }
  }

  Future<void> _ensureWakeLock(String phase) async {
    if (_wakeLockHeld) return;
    try {
      await _channel.invokeMethod('acquireWakeLock', {'phase': phase});
      _wakeLockHeld = true;
    } catch (e) {
      debugPrint('BackgroundMediaQueue: failed to acquire wake lock: $e');
      // Retry once after short delay (platform may not be ready yet).
      await Future<void>.delayed(const Duration(milliseconds: 200));
      if (!_wakeLockHeld) {
        try {
          await _channel.invokeMethod('acquireWakeLock', {'phase': phase});
          _wakeLockHeld = true;
        } catch (e2) {
          debugPrint('BackgroundMediaQueue: retry failed: $e2');
        }
      }
    }
  }

  Future<void> _releaseWakeLockIfIdle() async {
    if (!_wakeLockHeld) return;
    final hasActiveTasks = _tasks.values.any(
      (t) =>
          t.status == MediaTaskStatus.active ||
          t.status == MediaTaskStatus.queued,
    );
    final hasServerProcessingHold = _serverProcessingHoldCount > 0;
    if (!hasActiveTasks && !hasServerProcessingHold) {
      _wakeLockHeld = false;
      try {
        await _channel.invokeMethod('releaseWakeLock');
      } catch (e) {
        _wakeLockHeld = true;
        debugPrint('BackgroundMediaQueue: failed to release wake lock: $e');
      }
      if (!_wakeLockHeld) {
        _tasks.removeWhere(
          (_, t) =>
              t.status == MediaTaskStatus.completed ||
              t.status == MediaTaskStatus.failed ||
              t.status == MediaTaskStatus.cancelled,
        );
      }
    }
  }

  Future<void> _forceReleaseWakeLock() async {
    final hadWakeLock = _wakeLockHeld;
    _wakeLockHeld = false;
    if (!hadWakeLock) return;
    try {
      await _channel.invokeMethod('releaseWakeLock');
    } catch (e) {
      debugPrint('BackgroundMediaQueue: failed to force release wake lock: $e');
    }
  }

  void _updatePhase(String phase) {
    // Don't overwrite when caller holds with a combined phase (e.g. processing_with_ai).
    if (_serverProcessingHoldCount > 0) return;
    unawaited(
      _channel.invokeMethod('updatePhase', {'phase': phase}).catchError((_) {}),
    );
  }

  void _updateProgress(String phase, double progress) {
    final effectivePhase = _serverProcessingHoldCount > 0
        ? _serverProcessingHoldPhase ?? phase
        : phase;
    final clamped = (progress.clamp(0.0, 1.0) * 100).round().clamp(0, 100);
    unawaited(
      _channel
          .invokeMethod('updateProgress', {
            'phase': effectivePhase,
            'progress': clamped,
          })
          .catchError((_) {}),
    );
  }
}
