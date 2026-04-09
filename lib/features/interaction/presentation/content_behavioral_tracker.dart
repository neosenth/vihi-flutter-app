import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/action_queue_service.dart';
import '../data/repositories/interaction_repository.dart';

class ContentBehavioralTracker {
  ContentBehavioralTracker({
    required InteractionRepository repository,
    required ActionQueueService queueService,
    Connectivity? connectivity,
  }) : _repository = repository,
       _queueService = queueService,
       _connectivity = connectivity ?? Connectivity();

  static const Duration flushDebounce = Duration(seconds: 2);
  static const int maxBatchSize = 20;
  static const Duration _dedupeCacheRetention = Duration(minutes: 2);

  final InteractionRepository _repository;
  final ActionQueueService _queueService;
  final Connectivity _connectivity;

  final List<BufferedContentEvent> _buffer = <BufferedContentEvent>[];
  final Map<String, DateTime> _recentEventKeys = <String, DateTime>{};
  Timer? _flushTimer;
  bool _flushInProgress = false;

  void recordEvent(
    BufferedContentEvent event, {
    String? dedupeKey,
    Duration? dedupeWindow,
    bool flushImmediately = false,
  }) {
    final trimmedContentId = event.contentId.trim();
    final trimmedSessionId = event.sessionId.trim();
    if (trimmedContentId.isEmpty ||
        trimmedSessionId.isEmpty ||
        event.eventType.value == 0) {
      return;
    }

    final now = DateTime.now();
    _pruneRecentKeys(now);
    if (dedupeKey != null && dedupeKey.isNotEmpty && dedupeWindow != null) {
      final lastSeenAt = _recentEventKeys[dedupeKey];
      if (lastSeenAt != null && now.difference(lastSeenAt) < dedupeWindow) {
        return;
      }
      _recentEventKeys[dedupeKey] = now;
    }

    _buffer.add(event);
    if (flushImmediately || _buffer.length >= maxBatchSize) {
      unawaited(flush());
      return;
    }
    _scheduleFlush();
  }

  Future<void> flush() async {
    _flushTimer?.cancel();
    _flushTimer = null;

    if (_flushInProgress || _buffer.isEmpty) {
      return;
    }

    _flushInProgress = true;
    List<_SessionBatch> pendingBatches = const <_SessionBatch>[];
    var nextBatchIndex = 0;
    try {
      while (_buffer.isNotEmpty) {
        final pending = List<BufferedContentEvent>.from(_buffer);
        _buffer.clear();
        pendingBatches = _sessionBatches(pending).toList(growable: false);
        nextBatchIndex = 0;
        final isOnline = await _isOnline();
        for (final batch in pendingBatches) {
          if (!isOnline) {
            await _queueBatch(batch.sessionId, batch.events);
            nextBatchIndex++;
            continue;
          }

          final result = await _repository.batchTrackEvents(
            sessionId: batch.sessionId,
            events: batch.events,
          );
          if (!result.isSuccess) {
            await _queueBatch(batch.sessionId, batch.events);
            nextBatchIndex++;
            continue;
          }

          final rejectedCount = result.data?.rejectedCount ?? 0;
          if (rejectedCount > 0 && kDebugMode) {
            debugPrint(
              '[ContentBehavioralTracker] Rejected $rejectedCount events for session ${batch.sessionId}',
            );
          }
          nextBatchIndex++;
        }
        pendingBatches = const <_SessionBatch>[];
      }
    } catch (error, stackTrace) {
      if (pendingBatches.isNotEmpty && nextBatchIndex < pendingBatches.length) {
        final remainingEvents = pendingBatches
            .skip(nextBatchIndex)
            .expand((batch) => batch.events)
            .toList(growable: false);
        if (remainingEvents.isNotEmpty) {
          _buffer.insertAll(0, remainingEvents);
        }
      }
      if (kDebugMode) {
        debugPrint(
          '[ContentBehavioralTracker] Flush failed: $error\n$stackTrace',
        );
      }
    } finally {
      _flushInProgress = false;
      if (_buffer.isNotEmpty) {
        _scheduleFlush();
      }
    }
  }

  void dispose() {
    _flushTimer?.cancel();
    _flushTimer = null;
    if (_buffer.isNotEmpty && !_flushInProgress) {
      unawaited(flush());
    }
  }

  Future<bool> _isOnline() async {
    final connectivityResult = await _connectivity.checkConnectivity();
    return connectivityResult.any((result) => result != ConnectivityResult.none);
  }

  void _scheduleFlush() {
    _flushTimer?.cancel();
    _flushTimer = Timer(flushDebounce, () {
      unawaited(flush());
    });
  }

  void _pruneRecentKeys(DateTime now) {
    _recentEventKeys.removeWhere(
      (_, timestamp) => now.difference(timestamp) > _dedupeCacheRetention,
    );
  }

  Iterable<_SessionBatch> _sessionBatches(List<BufferedContentEvent> events) sync* {
    final grouped = <String, List<BufferedContentEvent>>{};
    for (final event in events) {
      grouped.putIfAbsent(event.sessionId, () => <BufferedContentEvent>[]).add(event);
    }

    for (final entry in grouped.entries) {
      final sessionId = entry.key;
      final sessionEvents = entry.value;
      for (var start = 0; start < sessionEvents.length; start += maxBatchSize) {
        final end = (start + maxBatchSize) > sessionEvents.length
            ? sessionEvents.length
            : start + maxBatchSize;
        yield _SessionBatch(
          sessionId: sessionId,
          events: sessionEvents.sublist(start, end),
        );
      }
    }
  }

  Future<void> _queueBatch(
    String sessionId,
    List<BufferedContentEvent> events,
  ) async {
    if (events.isEmpty) {
      return;
    }
    await _queueService.queueAction(
      subjectId: sessionId,
      actionType: 'batch_track_events',
      payload: {
        'sessionId': sessionId,
        'events': events.map((event) => event.toJson()).toList(),
      },
    );
  }
}

class _SessionBatch {
  const _SessionBatch({
    required this.sessionId,
    required this.events,
  });

  final String sessionId;
  final List<BufferedContentEvent> events;
}

final contentBehavioralTrackerProvider = Provider<ContentBehavioralTracker>((
  ref,
) {
  final tracker = ContentBehavioralTracker(
    repository: ref.watch(interactionRepositoryProvider),
    queueService: ref.watch(actionQueueServiceProvider),
  );
  ref.onDispose(tracker.dispose);
  return tracker;
});
