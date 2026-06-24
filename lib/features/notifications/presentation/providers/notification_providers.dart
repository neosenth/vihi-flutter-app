import 'dart:async';

import 'package:vihi_api/content/v1/content.pb.dart' as contentv1;
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vihi_api/notification/v1/notification.pb.dart' as notification;
import 'package:vihi_api/user/v1/user.pb.dart' as userv1;

import '../../../../core/cache/api_cache_policy.dart';
import '../../../../core/cache/cache_key_builder.dart';
import '../../../../core/cache/sqlite_api_cache_service.dart';
import '../../../../shared/providers/auth_state_provider.dart';
import '../../data/notification_cache_codecs.dart';
import '../../data/repositories/notification_hydration_repository.dart';
import '../../data/repositories/notification_repository.dart';
import 'notification_realtime_provider.dart';

enum NotificationsFilter { all, likes, comments }

class NotificationsState {
  const NotificationsState({
    this.filter = NotificationsFilter.all,
    this.alerts = const [],
    this.actorViews = const {},
    this.contentViews = const {},
    this.nextCursor = '',
    this.hasMore = true,
    this.isLoading = false,
    this.isLoadingMore = false,
    this.unreadCount = 0,
    this.streamConnected = false,
    this.error,
  });

  final NotificationsFilter filter;
  final List<notification.NotificationThread> alerts;
  final Map<String, userv1.NotificationActorView> actorViews;
  final Map<String, contentv1.NotificationContentView> contentViews;
  final String nextCursor;
  final bool hasMore;
  final bool isLoading;
  final bool isLoadingMore;
  final int unreadCount;
  final bool streamConnected;
  final String? error;

  NotificationsState copyWith({
    NotificationsFilter? filter,
    List<notification.NotificationThread>? alerts,
    Map<String, userv1.NotificationActorView>? actorViews,
    Map<String, contentv1.NotificationContentView>? contentViews,
    String? nextCursor,
    bool? hasMore,
    bool? isLoading,
    bool? isLoadingMore,
    int? unreadCount,
    bool? streamConnected,
    String? error,
    bool clearError = false,
  }) {
    return NotificationsState(
      filter: filter ?? this.filter,
      alerts: alerts ?? this.alerts,
      actorViews: actorViews ?? this.actorViews,
      contentViews: contentViews ?? this.contentViews,
      nextCursor: nextCursor ?? this.nextCursor,
      hasMore: hasMore ?? this.hasMore,
      isLoading: isLoading ?? this.isLoading,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      unreadCount: unreadCount ?? this.unreadCount,
      streamConnected: streamConnected ?? this.streamConnected,
      error: clearError ? null : (error ?? this.error),
    );
  }
}

class _NotificationsFilterSnapshot {
  const _NotificationsFilterSnapshot({
    required this.filter,
    required this.alerts,
    required this.actorViews,
    required this.contentViews,
    required this.nextCursor,
    required this.hasMore,
    required this.unreadCount,
  });

  final NotificationsFilter filter;
  final List<notification.NotificationThread> alerts;
  final Map<String, userv1.NotificationActorView> actorViews;
  final Map<String, contentv1.NotificationContentView> contentViews;
  final String nextCursor;
  final bool hasMore;
  final int unreadCount;
}

class NotificationsNotifier extends Notifier<NotificationsState> {
  static const int _pageSize = 20;

  StreamSubscription<notification.NotificationStreamEvent>? _streamEventSub;
  bool _bootstrapped = false;
  bool _bootstrapInFlight = false;
  String _currentUserId = '';
  int _sessionGeneration = 0;
  final List<notification.NotificationStreamEvent> _queuedRealtimeEvents =
      <notification.NotificationStreamEvent>[];
  final Set<String> _queuedActorHydrationIds = <String>{};
  final Set<String> _queuedContentHydrationIds = <String>{};
  final Map<NotificationsFilter, _NotificationsFilterSnapshot>
  _filterSnapshots = <NotificationsFilter, _NotificationsFilterSnapshot>{};
  bool _hydrationFlushScheduled = false;
  bool _persistCurrentPageScheduled = false;

  NotificationRepository get _repo => ref.read(notificationRepositoryProvider);
  NotificationHydrationRepository get _hydrationRepo =>
      ref.read(notificationHydrationRepositoryProvider);

  @override
  NotificationsState build() {
    ref.onDispose(_dispose);

    final realtimeNotifier = ref.read(
      notificationsRealtimeSessionProvider.notifier,
    );
    _streamEventSub ??= realtimeNotifier.events.listen(_handleRealtimeEvent);

    ref.listen<NotificationsRealtimeState>(
      notificationsRealtimeSessionProvider,
      _handleRealtimeStateChanged,
    );
    ref.listen<AsyncValue<AuthState>>(authStateProvider, (previous, next) {
      final userId =
          next
              .whenOrNull(
                data: (AuthState authState) =>
                    authState.status == AuthStatus.authenticated
                    ? authState.user?.id
                    : null,
              )
              ?.trim() ??
          '';
      if (userId.isEmpty) {
        reset();
        return;
      }
      if (userId != _currentUserId) {
        _startSession(userId);
      }
    });

    final realtimeState = ref.read(notificationsRealtimeSessionProvider);
    final initialUserId =
        ref
            .read(authStateProvider)
            .whenOrNull(
              data: (AuthState authState) =>
                  authState.status == AuthStatus.authenticated
                  ? authState.user?.id
                  : null,
            )
            ?.trim() ??
        '';
    if (initialUserId.isNotEmpty && !_bootstrapped) {
      _currentUserId = initialUserId;
      _sessionGeneration++;
      _bootstrapped = true;
      _bootstrapInFlight = true;
      final generation = _sessionGeneration;
      Future.microtask(
        () => _bootstrap(userId: initialUserId, generation: generation),
      );
    }

    return NotificationsState(
      unreadCount: realtimeState.unreadCount,
      streamConnected: realtimeState.streamConnected,
      isLoading: initialUserId.isNotEmpty,
    );
  }

  void _dispose() {
    _streamEventSub?.cancel();
    _streamEventSub = null;
  }

  void _startSession(String userId) {
    final normalizedUserId = userId.trim();
    if (normalizedUserId.isEmpty) {
      reset();
      return;
    }
    _currentUserId = normalizedUserId;
    _sessionGeneration++;
    _bootstrapped = true;
    _bootstrapInFlight = true;
    _queuedRealtimeEvents.clear();
    _queuedActorHydrationIds.clear();
    _queuedContentHydrationIds.clear();
    _filterSnapshots.clear();
    _hydrationFlushScheduled = false;
    _persistCurrentPageScheduled = false;
    final realtimeState = ref.read(notificationsRealtimeSessionProvider);
    _replaceState(
      NotificationsState(
        filter: state.filter,
        unreadCount: realtimeState.unreadCount,
        streamConnected: realtimeState.streamConnected,
        isLoading: true,
      ),
    );
    final generation = _sessionGeneration;
    Future.microtask(
      () => _bootstrap(userId: normalizedUserId, generation: generation),
    );
  }

  void reset() {
    _currentUserId = '';
    _sessionGeneration++;
    _bootstrapped = false;
    _bootstrapInFlight = false;
    _queuedRealtimeEvents.clear();
    _queuedActorHydrationIds.clear();
    _queuedContentHydrationIds.clear();
    _filterSnapshots.clear();
    _hydrationFlushScheduled = false;
    _persistCurrentPageScheduled = false;
    final realtimeState = ref.read(notificationsRealtimeSessionProvider);
    _replaceState(
      NotificationsState(
        unreadCount: realtimeState.unreadCount,
        streamConnected: realtimeState.streamConnected,
      ),
    );
  }

  void _handleRealtimeStateChanged(
    NotificationsRealtimeState? previous,
    NotificationsRealtimeState next,
  ) {
    final connectionEpochChanged =
        previous != null && previous.connectionEpoch != next.connectionEpoch;
    _replaceState(
      state.copyWith(
        unreadCount: next.unreadCount,
        streamConnected: next.streamConnected,
        clearError: true,
      ),
    );
    if (connectionEpochChanged &&
        _currentUserId.isNotEmpty &&
        !_bootstrapInFlight &&
        _bootstrapped) {
      unawaited(refreshFromServer(showLoading: false));
    }
  }

  void _handleRealtimeEvent(notification.NotificationStreamEvent event) {
    if (_currentUserId.isEmpty) return;
    if (_bootstrapInFlight) {
      _queuedRealtimeEvents.add(event);
      return;
    }
    _applyRealtimeEvent(event);
  }

  Future<void> _bootstrap({
    required String userId,
    required int generation,
  }) async {
    try {
      await _hydrateFromCache(
        userId: userId,
        generation: generation,
        filter: state.filter,
      );
      if (!_isSessionActive(userId: userId, generation: generation)) return;
      await refreshFromServer(showLoading: state.alerts.isEmpty);
      if (!_isSessionActive(userId: userId, generation: generation)) return;
      _applyQueuedRealtimeEvents();
    } catch (error) {
      if (!_isSessionActive(userId: userId, generation: generation)) return;
      if (kDebugMode) {
        debugPrint('[NotificationsScreen] bootstrap error: $error');
      }
      _replaceState(
        state.copyWith(isLoading: false, error: 'Notifications unavailable'),
      );
    } finally {
      if (_isSessionActive(userId: userId, generation: generation)) {
        _bootstrapInFlight = false;
      }
    }
  }

  bool _isSessionActive({required String userId, required int generation}) {
    return userId.isNotEmpty &&
        _currentUserId == userId &&
        _sessionGeneration == generation;
  }

  void _applyQueuedRealtimeEvents() {
    if (_queuedRealtimeEvents.isEmpty) return;
    final queued = List<notification.NotificationStreamEvent>.from(
      _queuedRealtimeEvents,
    );
    _queuedRealtimeEvents.clear();
    for (final event in queued) {
      _applyRealtimeEvent(event);
    }
  }

  Future<void> _hydrateFromCache({
    required String userId,
    required int generation,
    required NotificationsFilter filter,
  }) async {
    final policy = ApiCachePolicies.notificationsList;
    final cacheKey = buildApiCacheKey(
      namespace: policy.namespace,
      userScope: userId,
      args: {'filter': filter.name},
    );
    final cached = await ref
        .read(sqliteApiCacheServiceProvider)
        .get<_NotificationsFilterSnapshot>(
          cacheKey: cacheKey,
          namespace: policy.namespace,
          userScope: userId,
          decode: (json) {
            final alerts = (json['alerts'] as List<dynamic>? ?? const [])
                .whereType<String>()
                .map(decodeNotificationFromCache)
                .where((thread) => _matchesFilter(thread, filter))
                .toList(growable: false);
            final actorViews = _decodeActorViews(
              json['actorViews'] as List<dynamic>?,
            );
            final contentViews = _decodeContentViews(
              json['contentViews'] as List<dynamic>?,
            );
            return _NotificationsFilterSnapshot(
              filter: filter,
              alerts: alerts,
              actorViews: _prunedActorViewsForAlerts(
                alerts,
                current: actorViews,
              ),
              contentViews: _prunedContentViewsForAlerts(
                alerts,
                current: contentViews,
              ),
              nextCursor: (json['nextCursor'] as String?) ?? '',
              hasMore: (json['nextCursor'] as String?)?.isNotEmpty ?? false,
              unreadCount: (json['unreadCount'] as num?)?.toInt() ?? 0,
            );
          },
        );
    if (!_isSessionActive(userId: userId, generation: generation)) return;
    if (cached == null) return;
    final snapshot = cached.value;
    _replaceState(
      state.copyWith(
        filter: filter,
        alerts: snapshot.alerts,
        actorViews: snapshot.actorViews,
        contentViews: snapshot.contentViews,
        nextCursor: snapshot.nextCursor,
        hasMore: snapshot.hasMore,
        unreadCount: snapshot.unreadCount,
        isLoading: false,
        isLoadingMore: false,
        clearError: true,
      ),
    );
    _rememberSnapshot(snapshot);
  }

  Future<void> setFilter(NotificationsFilter filter) async {
    if (state.filter == filter) return;
    final snapshot =
        _filterSnapshots[filter] ?? _deriveSnapshotFromCurrentState(filter);
    _replaceState(
      state.copyWith(
        filter: filter,
        alerts: snapshot?.alerts ?? const [],
        actorViews: snapshot?.actorViews ?? const {},
        contentViews: snapshot?.contentViews ?? const {},
        nextCursor: snapshot?.nextCursor ?? '',
        hasMore: snapshot?.hasMore ?? true,
        isLoading: _currentUserId.isNotEmpty && snapshot == null,
        clearError: true,
      ),
    );
    if (snapshot != null) {
      _rememberSnapshot(snapshot);
    }
    if (_currentUserId.isEmpty) return;
    if (snapshot == null) {
      await _hydrateFromCache(
        userId: _currentUserId,
        generation: _sessionGeneration,
        filter: filter,
      );
      if (!_isSessionActive(
        userId: _currentUserId,
        generation: _sessionGeneration,
      )) {
        return;
      }
    }
    await refreshFromServer(showLoading: state.alerts.isEmpty);
  }

  Future<void> refresh() async {
    await refreshFromServer(showLoading: true);
  }

  Future<void> refreshFromServer({bool showLoading = true}) async {
    if (_currentUserId.isEmpty) return;
    _replaceState(
      state.copyWith(
        isLoading: showLoading,
        isLoadingMore: false,
        clearError: true,
      ),
    );
    await _loadPage(cursor: '', replace: true);
  }

  Future<void> syncAfterForegroundGap() async {
    await refreshFromServer(showLoading: false);
  }

  Future<void> loadMore() async {
    if (_currentUserId.isEmpty ||
        state.isLoading ||
        state.isLoadingMore ||
        !state.hasMore ||
        state.nextCursor.isEmpty) {
      return;
    }
    _replaceState(state.copyWith(isLoadingMore: true, clearError: true));
    await _loadPage(cursor: state.nextCursor, replace: false);
  }

  Future<void> markAsRead(String notificationId) async {
    if (_currentUserId.isEmpty) return;
    final id = notificationId.trim();
    if (id.isEmpty) return;
    final index = state.alerts.indexWhere((n) => n.id == id);
    if (index < 0 || state.alerts[index].isRead) return;

    final previousAlerts = state.alerts;
    final previousUnreadCount = state.unreadCount;
    final updated = List<notification.NotificationThread>.from(previousAlerts);
    final next = notification.NotificationThread()
      ..mergeFromMessage(updated[index]);
    next.isRead = true;
    updated[index] = next;
    _replaceState(
      state.copyWith(
        alerts: _sortThreads(updated),
        unreadCount: (state.unreadCount - 1).clamp(0, 1 << 30).toInt(),
      ),
    );

    final res = await _repo.markNotificationRead(id);
    if (!res.isSuccess) {
      _replaceState(
        state.copyWith(
          alerts: previousAlerts,
          unreadCount: previousUnreadCount,
          error: res.error ?? 'Failed to mark as read',
        ),
      );
      return;
    }

    final returned = res.data?.notification;
    if (returned != null) {
      _upsertThread(returned);
    }
  }

  Future<void> markAllAsRead() async {
    if (_currentUserId.isEmpty) return;
    final previousAlerts = state.alerts;
    final previousUnreadCount = state.unreadCount;
    final updated = previousAlerts
        .map((n) {
          if (n.isRead) return n;
          final next = notification.NotificationThread()..mergeFromMessage(n);
          next.isRead = true;
          return next;
        })
        .toList(growable: false);
    _replaceState(
      state.copyWith(alerts: _sortThreads(updated), unreadCount: 0),
    );
    final res = await _repo.markAllNotificationsRead();
    if (!res.isSuccess) {
      _replaceState(
        state.copyWith(
          alerts: previousAlerts,
          unreadCount: previousUnreadCount,
          error: res.error ?? 'Failed to mark all as read',
        ),
      );
    }
  }

  Future<void> markSeenOnView() async {
    if (_currentUserId.isEmpty || state.unreadCount <= 0) return;
    await markAllAsRead();
  }

  Future<void> _loadPage({
    required String cursor,
    required bool replace,
  }) async {
    final userId = _currentUserId;
    final generation = _sessionGeneration;
    if (userId.isEmpty) return;
    final filter = state.filter;
    final kindFilter = _mapFilterToKind(filter);
    final res = await _repo.listNotifications(
      pageSize: _pageSize,
      cursor: cursor,
      kindFilter: kindFilter,
    );
    if (!_isSessionActive(userId: userId, generation: generation)) return;
    if (!res.isSuccess || res.data == null) {
      _replaceState(
        state.copyWith(
          isLoading: false,
          isLoadingMore: false,
          error: res.error ?? 'Failed to load notifications',
        ),
      );
      return;
    }

    final response = res.data!;
    final incoming = response.notifications
        .where((thread) => _matchesFilter(thread, filter))
        .toList(growable: false);
    final nextAlerts = replace && cursor.isEmpty
        ? incoming
        : _mergeById(state.alerts, incoming).toList(growable: false);

    _replaceState(
      state.copyWith(
        alerts: _sortThreads(nextAlerts),
        nextCursor: response.nextCursor,
        hasMore: response.nextCursor.isNotEmpty,
        isLoading: false,
        isLoadingMore: false,
        unreadCount: response.unreadCount,
        clearError: true,
      ),
    );
    await _hydrateThreads(
      nextAlerts,
      userId: userId,
      generation: generation,
      pruneToCurrentState: true,
    );
    if (replace && cursor.isEmpty) {
      _schedulePersistCurrentPage(userId: userId, generation: generation);
    }
  }

  Future<void> _persistCurrentPage({
    required String userId,
    required int generation,
  }) async {
    if (!ref.mounted ||
        !_isSessionActive(userId: userId, generation: generation)) {
      return;
    }
    final policy = ApiCachePolicies.notificationsList;
    final cacheKey = buildApiCacheKey(
      namespace: policy.namespace,
      userScope: userId,
      args: {'filter': state.filter.name},
    );
    final cachedAlerts = state.alerts.take(120).toList(growable: false);
    final cachedActorViews = _prunedActorViewsForAlerts(
      cachedAlerts,
      current: state.actorViews,
    );
    final cachedContentViews = _prunedContentViewsForAlerts(
      cachedAlerts,
      current: state.contentViews,
    );
    await ref
        .read(sqliteApiCacheServiceProvider)
        .put(
          cacheKey: cacheKey,
          namespace: policy.namespace,
          userScope: userId,
          ttl: policy.ttl,
          version: policy.version,
          payload: {
            'alerts': cachedAlerts
                .map(encodeNotificationForCache)
                .toList(growable: false),
            'actorViews': cachedActorViews.values
                .map(encodeNotificationActorViewForCache)
                .toList(growable: false),
            'contentViews': cachedContentViews.values
                .map(encodeNotificationContentViewForCache)
                .toList(growable: false),
            'nextCursor': state.nextCursor,
            'unreadCount': state.unreadCount,
          },
        );
  }

  void _applyRealtimeEvent(notification.NotificationStreamEvent event) {
    switch (event.whichPayload()) {
      case notification.NotificationStreamEvent_Payload.thread:
        final thread = event.thread;
        if (thread.id.trim().isEmpty) return;
        if (!_matchesFilter(thread, state.filter)) {
          final remaining = state.alerts
              .where((n) => n.id != thread.id.trim())
              .toList(growable: false);
          _replaceState(
            state.copyWith(
              alerts: remaining,
              actorViews: _prunedActorViewsForAlerts(
                remaining,
                current: state.actorViews,
              ),
              contentViews: _prunedContentViewsForAlerts(
                remaining,
                current: state.contentViews,
              ),
            ),
          );
          return;
        }
        _upsertThread(thread);
        _queueHydrationForThreads([thread]);
        return;
      case notification.NotificationStreamEvent_Payload.deleteThread:
        final id = event.deleteThread.notificationId.trim();
        if (id.isEmpty) return;
        final remaining = state.alerts
            .where((n) => n.id != id)
            .toList(growable: false);
        _replaceState(
          state.copyWith(
            alerts: remaining,
            actorViews: _prunedActorViewsForAlerts(
              remaining,
              current: state.actorViews,
            ),
            contentViews: _prunedContentViewsForAlerts(
              remaining,
              current: state.contentViews,
            ),
          ),
        );
        return;
      case notification.NotificationStreamEvent_Payload.markAllRead:
        final allRead = state.alerts
            .map((n) {
              if (n.isRead) return n;
              final next = notification.NotificationThread()
                ..mergeFromMessage(n);
              next.isRead = true;
              return next;
            })
            .toList(growable: false);
        _replaceState(
          state.copyWith(alerts: _sortThreads(allRead), unreadCount: 0),
        );
        return;
      case notification.NotificationStreamEvent_Payload.pong:
      case notification.NotificationStreamEvent_Payload.notSet:
        return;
    }
  }

  void _upsertThread(notification.NotificationThread thread) {
    final id = thread.id.trim();
    if (id.isEmpty) return;
    final current = List<notification.NotificationThread>.from(state.alerts);
    final existingIndex = current.indexWhere((n) => n.id == id);
    if (existingIndex >= 0) {
      current[existingIndex] = thread;
    } else {
      current.insert(0, thread);
    }
    final sorted = _sortThreads(current);
    _replaceState(
      state.copyWith(
        alerts: sorted,
        actorViews: _prunedActorViewsForAlerts(
          sorted,
          current: state.actorViews,
        ),
        contentViews: _prunedContentViewsForAlerts(
          sorted,
          current: state.contentViews,
        ),
      ),
    );
  }

  void replaceThreadLocally(notification.NotificationThread thread) {
    _upsertThread(thread);
  }

  notification.NotificationThread? getThreadById(String notificationId) {
    final trimmed = notificationId.trim();
    if (trimmed.isEmpty) return null;
    for (final thread in state.alerts) {
      if (thread.id == trimmed) return thread;
    }
    return null;
  }

  userv1.NotificationActorView? getActorView(String userId) {
    final trimmed = userId.trim();
    if (trimmed.isEmpty) return null;
    return state.actorViews[trimmed];
  }

  void updateActorFollowState(String actorId, {required bool isFollowing}) {
    final trimmed = actorId.trim();
    if (trimmed.isEmpty ||
        !_isSessionActive(
          userId: _currentUserId,
          generation: _sessionGeneration,
        )) {
      return;
    }

    final existing = state.actorViews[trimmed];
    final nextView = existing == null
        ? (userv1.NotificationActorView()..userId = trimmed)
        : (userv1.NotificationActorView()..mergeFromMessage(existing));
    nextView.isFollowing = isFollowing;

    final nextViews = Map<String, userv1.NotificationActorView>.from(
      state.actorViews,
    )..[trimmed] = nextView;

    _replaceState(
      state.copyWith(
        actorViews: _prunedActorViewsForAlerts(
          state.alerts,
          current: nextViews,
        ),
      ),
    );
    _schedulePersistCurrentPage(
      userId: _currentUserId,
      generation: _sessionGeneration,
    );
  }

  Future<void> refreshActorHydration(Iterable<String> actorIds) async {
    await _hydrateActorIds(
      actorIds,
      userId: _currentUserId,
      generation: _sessionGeneration,
      pruneToCurrentState: true,
    );
  }

  void _queueHydrationForThreads(
    Iterable<notification.NotificationThread> threads,
  ) {
    for (final thread in threads) {
      for (final actorId in _missingActorHydrationIdsForThread(thread)) {
        _queuedActorHydrationIds.add(actorId);
      }
      for (final contentId in _missingContentHydrationIdsForThread(thread)) {
        _queuedContentHydrationIds.add(contentId);
      }
    }
    if (_hydrationFlushScheduled) return;
    _hydrationFlushScheduled = true;
    Future.microtask(_flushQueuedHydration);
  }

  Future<void> _flushQueuedHydration() async {
    _hydrationFlushScheduled = false;
    final userId = _currentUserId;
    final generation = _sessionGeneration;
    if (!_isSessionActive(userId: userId, generation: generation)) {
      _queuedActorHydrationIds.clear();
      _queuedContentHydrationIds.clear();
      return;
    }

    final actorIds = Set<String>.from(_queuedActorHydrationIds);
    final contentIds = Set<String>.from(_queuedContentHydrationIds);
    _queuedActorHydrationIds.clear();
    _queuedContentHydrationIds.clear();

    await Future.wait([
      _hydrateActorIds(
        actorIds,
        userId: userId,
        generation: generation,
        pruneToCurrentState: false,
      ),
      _hydrateContentIds(
        contentIds,
        userId: userId,
        generation: generation,
        pruneToCurrentState: false,
      ),
    ]);
  }

  Future<void> _hydrateThreads(
    Iterable<notification.NotificationThread> threads, {
    required String userId,
    required int generation,
    required bool pruneToCurrentState,
  }) async {
    if (!_isSessionActive(userId: userId, generation: generation)) return;
    await Future.wait([
      _hydrateActorIds(
        threads.expand(_missingActorHydrationIdsForThread),
        userId: userId,
        generation: generation,
        pruneToCurrentState: pruneToCurrentState,
      ),
      _hydrateContentIds(
        threads.expand(_missingContentHydrationIdsForThread),
        userId: userId,
        generation: generation,
        pruneToCurrentState: pruneToCurrentState,
      ),
    ]);
  }

  Future<void> _hydrateActorIds(
    Iterable<String> actorIds, {
    required String userId,
    required int generation,
    required bool pruneToCurrentState,
  }) async {
    final ids = actorIds
        .map((id) => id.trim())
        .where((id) => id.isNotEmpty)
        .toSet()
        .toList(growable: false);
    if (ids.isEmpty ||
        !_isSessionActive(userId: userId, generation: generation)) {
      if (pruneToCurrentState) {
        _replaceState(
          state.copyWith(
            actorViews: _prunedActorViewsForAlerts(
              state.alerts,
              current: state.actorViews,
            ),
          ),
        );
      }
      return;
    }

    final result = await _hydrationRepo.batchGetNotificationActorViews(ids);
    if (!_isSessionActive(userId: userId, generation: generation)) return;
    if (!result.isSuccess || result.data == null) {
      if (kDebugMode) {
        debugPrint(
          '[NotificationsScreen] actor hydration failed: ${result.error}',
        );
      }
      return;
    }

    final nextViews = Map<String, userv1.NotificationActorView>.from(
      state.actorViews,
    );
    for (final view in result.data!) {
      final actorId = view.userId.trim();
      if (actorId.isEmpty) continue;
      nextViews[actorId] = view;
    }
    _replaceState(
      state.copyWith(
        actorViews: pruneToCurrentState
            ? _prunedActorViewsForAlerts(state.alerts, current: nextViews)
            : nextViews,
      ),
    );
    _schedulePersistCurrentPage(userId: userId, generation: generation);
  }

  Future<void> _hydrateContentIds(
    Iterable<String> contentIds, {
    required String userId,
    required int generation,
    required bool pruneToCurrentState,
  }) async {
    final ids = contentIds
        .map((id) => id.trim())
        .where((id) => id.isNotEmpty)
        .toSet()
        .toList(growable: false);
    if (ids.isEmpty ||
        !_isSessionActive(userId: userId, generation: generation)) {
      if (pruneToCurrentState) {
        _replaceState(
          state.copyWith(
            contentViews: _prunedContentViewsForAlerts(
              state.alerts,
              current: state.contentViews,
            ),
          ),
        );
      }
      return;
    }

    final result = await _hydrationRepo.batchGetNotificationContentViews(ids);
    if (!_isSessionActive(userId: userId, generation: generation)) return;
    if (!result.isSuccess || result.data == null) {
      if (kDebugMode) {
        debugPrint(
          '[NotificationsScreen] content hydration failed: ${result.error}',
        );
      }
      return;
    }

    final nextViews = Map<String, contentv1.NotificationContentView>.from(
      state.contentViews,
    );
    for (final view in result.data!) {
      final contentId = view.contentId.trim();
      if (contentId.isEmpty) continue;
      nextViews[contentId] = view;
    }
    _replaceState(
      state.copyWith(
        contentViews: pruneToCurrentState
            ? _prunedContentViewsForAlerts(
                state.alerts,
                current: nextViews,
              )
            : nextViews,
      ),
    );
    _schedulePersistCurrentPage(userId: userId, generation: generation);
  }

  void _replaceState(NotificationsState next, {bool rememberSnapshot = true}) {
    state = next;
    if (rememberSnapshot) {
      _rememberSnapshot(_snapshotFromState(next));
    }
  }

  _NotificationsFilterSnapshot _snapshotFromState([
    NotificationsState? source,
  ]) {
    final value = source ?? state;
    return _snapshotForFilter(
      value.filter,
      alerts: value.alerts,
      actorViews: value.actorViews,
      contentViews: value.contentViews,
      nextCursor: value.nextCursor,
      hasMore: value.hasMore,
      unreadCount: value.unreadCount,
    );
  }

  _NotificationsFilterSnapshot _snapshotForFilter(
    NotificationsFilter filter, {
    required Iterable<notification.NotificationThread> alerts,
    required Map<String, userv1.NotificationActorView> actorViews,
    required Map<String, contentv1.NotificationContentView> contentViews,
    required String nextCursor,
    required bool hasMore,
    required int unreadCount,
  }) {
    final filteredAlerts = alerts
        .where((thread) => _matchesFilter(thread, filter))
        .toList(growable: false);
    final filteredActorViews = _prunedActorViewsForAlerts(
      filteredAlerts,
      current: actorViews,
    );
    final filteredContentViews = _prunedContentViewsForAlerts(
      filteredAlerts,
      current: contentViews,
    );
    return _NotificationsFilterSnapshot(
      filter: filter,
      alerts: filteredAlerts,
      actorViews: filteredActorViews,
      contentViews: filteredContentViews,
      nextCursor: nextCursor,
      hasMore: hasMore,
      unreadCount: unreadCount,
    );
  }

  void _rememberSnapshot(_NotificationsFilterSnapshot snapshot) {
    if (snapshot.filter == NotificationsFilter.all) {
      _filterSnapshots
        ..clear()
        ..[snapshot.filter] = snapshot;
      return;
    }
    _filterSnapshots.remove(NotificationsFilter.all);
    _filterSnapshots[snapshot.filter] = snapshot;
  }

  _NotificationsFilterSnapshot? _deriveSnapshotFromCurrentState(
    NotificationsFilter filter,
  ) {
    final direct = _filterSnapshots[filter];
    if (direct != null) {
      return direct;
    }
    final source =
        _filterSnapshots[NotificationsFilter.all] ??
        ((state.filter == NotificationsFilter.all || state.filter == filter)
            ? _snapshotFromState()
            : null);
    if (source == null) {
      return null;
    }
    if (source.filter == filter) {
      return source;
    }
    if (source.filter != NotificationsFilter.all) {
      return null;
    }
    return _snapshotForFilter(
      filter,
      alerts: source.alerts,
      actorViews: source.actorViews,
      contentViews: source.contentViews,
      nextCursor: '',
      hasMore: false,
      unreadCount: source.unreadCount,
    );
  }

  void _schedulePersistCurrentPage({
    required String userId,
    required int generation,
  }) {
    if (_persistCurrentPageScheduled) {
      return;
    }
    _persistCurrentPageScheduled = true;
    Future.microtask(() async {
      _persistCurrentPageScheduled = false;
      if (!ref.mounted ||
          !_isSessionActive(userId: userId, generation: generation)) {
        return;
      }
      await _persistCurrentPage(userId: userId, generation: generation);
    });
  }

  static Map<String, userv1.NotificationActorView> _decodeActorViews(
    List<dynamic>? raw,
  ) {
    final next = <String, userv1.NotificationActorView>{};
    for (final encoded in raw ?? const <dynamic>[]) {
      if (encoded is! String || encoded.isEmpty) {
        continue;
      }
      final view = decodeNotificationActorViewFromCache(encoded);
      final userId = view.userId.trim();
      if (userId.isEmpty) {
        continue;
      }
      next[userId] = view;
    }
    return next;
  }

  static Map<String, contentv1.NotificationContentView> _decodeContentViews(
    List<dynamic>? raw,
  ) {
    final next = <String, contentv1.NotificationContentView>{};
    for (final encoded in raw ?? const <dynamic>[]) {
      if (encoded is! String || encoded.isEmpty) {
        continue;
      }
      final view = decodeNotificationContentViewFromCache(encoded);
      final contentId = view.contentId.trim();
      if (contentId.isEmpty) {
        continue;
      }
      next[contentId] = view;
    }
    return next;
  }

  static notification.NotificationKind? _mapFilterToKind(
    NotificationsFilter filter,
  ) {
    switch (filter) {
      case NotificationsFilter.all:
        return null;
      case NotificationsFilter.likes:
        return notification.NotificationKind.NOTIFICATION_KIND_SOCIAL_LIKE;
      case NotificationsFilter.comments:
        return notification.NotificationKind.NOTIFICATION_KIND_SOCIAL_COMMENT;
    }
  }

  static bool _matchesFilter(
    notification.NotificationThread thread,
    NotificationsFilter filter,
  ) {
    if (_isHiddenLegacyWorkflowKind(thread.kind)) {
      return false;
    }
    final isIdentityVerification = _isIdentityVerificationThread(thread);
    if (!_isSupportedAlertKind(thread.kind) && !isIdentityVerification) {
      return false;
    }
    if (filter == NotificationsFilter.all) {
      return true;
    }
    if (isIdentityVerification) {
      return false;
    }
    if (filter == NotificationsFilter.likes) {
      return thread.kind ==
          notification.NotificationKind.NOTIFICATION_KIND_SOCIAL_LIKE;
    }
    if (filter == NotificationsFilter.comments) {
      return thread.kind ==
              notification.NotificationKind.NOTIFICATION_KIND_SOCIAL_COMMENT ||
          thread.kind ==
              notification.NotificationKind.NOTIFICATION_KIND_SOCIAL_REPLY ||
          thread.kind ==
              notification.NotificationKind.NOTIFICATION_KIND_SOCIAL_MENTION;
    }
    return false;
  }

  static bool _isPaymentKind(notification.NotificationKind kind) {
    switch (kind) {
      case notification.NotificationKind.NOTIFICATION_KIND_PAYMENT_ADVANCE_PAID:
      case notification.NotificationKind.NOTIFICATION_KIND_PAYMENT_ESCROW_HELD:
      case notification
          .NotificationKind
          .NOTIFICATION_KIND_PAYMENT_PAYOUT_COMPLETED:
      case notification
          .NotificationKind
          .NOTIFICATION_KIND_PAYMENT_REFUND_COMPLETED:
      case notification
          .NotificationKind
          .NOTIFICATION_KIND_PAYMENT_DISPUTE_RAISED:
        return true;
      default:
        return false;
    }
  }

  static Iterable<notification.NotificationThread> _mergeById(
    List<notification.NotificationThread> existing,
    List<notification.NotificationThread> incoming,
  ) {
    final map = <String, notification.NotificationThread>{
      for (final thread in existing) thread.id: thread,
    };
    for (final thread in incoming) {
      map[thread.id] = thread;
    }
    return map.values;
  }

  static List<notification.NotificationThread> _sortThreads(
    Iterable<notification.NotificationThread> threads,
  ) {
    final sorted = threads.toList(growable: false);
    sorted.sort((a, b) {
      final byUpdated = b.updatedAt.compareTo(a.updatedAt);
      if (byUpdated != 0) return byUpdated;
      final byCreated = b.createdAt.compareTo(a.createdAt);
      if (byCreated != 0) return byCreated;
      return b.id.compareTo(a.id);
    });
    return sorted;
  }

  // The gig/quote notification kinds were retired with the gig→booking pivot,
  // so no thread can be a quote thread anymore.
  static bool _isQuoteThread(notification.NotificationThread thread) => false;

  static bool _isIdentityVerificationThread(
    notification.NotificationThread thread,
  ) {
    return thread.kind ==
            notification.NotificationKind.NOTIFICATION_KIND_SYSTEM &&
        thread.presentation.messageKey == 'identity_verification';
  }

  static bool _isSupportedAlertKind(notification.NotificationKind kind) {
    switch (kind) {
      case notification.NotificationKind.NOTIFICATION_KIND_SOCIAL_LIKE:
      case notification.NotificationKind.NOTIFICATION_KIND_SOCIAL_COMMENT:
      case notification.NotificationKind.NOTIFICATION_KIND_SOCIAL_MENTION:
      case notification.NotificationKind.NOTIFICATION_KIND_SOCIAL_REPLY:
      case notification.NotificationKind.NOTIFICATION_KIND_FOLLOW_RECEIVED:
        return true;
      default:
        return _isPaymentKind(kind);
    }
  }

  Iterable<String> _missingActorHydrationIdsForThread(
    notification.NotificationThread thread,
  ) sync* {
    final refreshFollowRelationship =
        thread.kind ==
        notification.NotificationKind.NOTIFICATION_KIND_FOLLOW_RECEIVED;
    for (final actorId in _actorHydrationIdsForThread(thread)) {
      final existing = state.actorViews[actorId];
      final hasDisplayName = existing?.displayName.trim().isNotEmpty == true;
      if (hasDisplayName && !refreshFollowRelationship) {
        continue;
      }
      yield actorId;
    }
  }

  // The retired gig lifecycle notification kinds no longer exist post-pivot.
  static bool _isHiddenLegacyWorkflowKind(notification.NotificationKind kind) =>
      false;

  static String _actorIdForThread(notification.NotificationThread thread) {
    if (thread.hasPresentation() &&
        thread.presentation.actorPreviews.isNotEmpty) {
      final actorId = thread.presentation.actorPreviews.first.userId.trim();
      if (actorId.isNotEmpty) return actorId;
    }
    if (thread.hasNavigationTarget()) {
      return thread.navigationTarget.userId.trim();
    }
    return '';
  }

  static String _contentIdForThread(
    notification.NotificationThread thread,
  ) {
    if (!thread.hasNavigationTarget()) return '';
    final contentId = thread.navigationTarget.contentId.trim();
    if (contentId.isEmpty) {
      return '';
    }
    if (thread.navigationTarget.routeType ==
        notification.AlertRouteTargetType.ALERT_ROUTE_TARGET_TYPE_VIDEO) {
      return contentId;
    }
    if (_isQuoteThread(thread)) {
      return contentId;
    }
    return '';
  }

  static Iterable<String> _actorHydrationIdsForThread(
    notification.NotificationThread thread,
  ) sync* {
    final primaryActorId = _actorIdForThread(thread);
    final refreshFollowRelationship =
        thread.kind ==
        notification.NotificationKind.NOTIFICATION_KIND_FOLLOW_RECEIVED;
    if (primaryActorId.isNotEmpty &&
        (refreshFollowRelationship ||
            !_hasRenderablePrimaryActorIdentity(thread))) {
      yield primaryActorId;
    }

    if (!thread.hasPresentation()) return;
    for (final actor in thread.presentation.actorPreviews) {
      final actorId = actor.userId.trim();
      if (actorId.isEmpty) continue;
      if (_hasRenderablePreviewActorIdentity(actor)) continue;
      if (actorId == primaryActorId) continue;
      yield actorId;
    }
  }

  static bool _hasRenderablePrimaryActorIdentity(
    notification.NotificationThread thread,
  ) {
    if (!thread.hasPresentation() ||
        thread.presentation.actorPreviews.isEmpty) {
      return false;
    }
    return _hasRenderablePreviewActorIdentity(
      thread.presentation.actorPreviews.first,
    );
  }

  static bool _hasRenderablePreviewActorIdentity(
    notification.NotificationActor actor,
  ) {
    final name = _firstNonEmptyStatic(actor.displayName, actor.username);
    final avatar = actor.avatarUrl.trim();
    return name.isNotEmpty && avatar.isNotEmpty;
  }

  Iterable<String> _missingContentHydrationIdsForThread(
    notification.NotificationThread thread,
  ) sync* {
    final contentId = _contentIdForThread(thread);
    if (contentId.isEmpty) return;
    if (thread.hasMedia() && thread.media.thumbnailUrl.trim().isNotEmpty) {
      return;
    }
    final existing = state.contentViews[contentId];
    if (existing?.thumbnailUrl.trim().isNotEmpty == true) {
      return;
    }
    yield contentId;
  }

  static String _firstNonEmptyStatic(
    String? first, [
    String? second,
    String? third,
    String? fourth,
    String? fifth,
    String? sixth,
  ]) {
    final values = <String?>[first, second, third, fourth, fifth, sixth];
    for (final value in values) {
      final trimmed = value?.trim() ?? '';
      if (trimmed.isNotEmpty) {
        return trimmed;
      }
    }
    return '';
  }

  static Map<String, userv1.NotificationActorView> _prunedActorViewsForAlerts(
    Iterable<notification.NotificationThread> alerts, {
    required Map<String, userv1.NotificationActorView> current,
  }) {
    final activeIds = alerts
        .expand(_actorHydrationIdsForThread)
        .where((id) => id.isNotEmpty)
        .toSet();
    if (activeIds.isEmpty) return const {};
    return Map<String, userv1.NotificationActorView>.fromEntries(
      current.entries.where((entry) => activeIds.contains(entry.key)),
    );
  }

  static Map<String, contentv1.NotificationContentView>
  _prunedContentViewsForAlerts(
    Iterable<notification.NotificationThread> alerts, {
    required Map<String, contentv1.NotificationContentView> current,
  }) {
    final activeIds = alerts
        .map(_contentIdForThread)
        .where((id) => id.isNotEmpty)
        .toSet();
    if (activeIds.isEmpty) return const {};
    return Map<String, contentv1.NotificationContentView>.fromEntries(
      current.entries.where((entry) => activeIds.contains(entry.key)),
    );
  }
}

final notificationsNotifierProvider =
    NotifierProvider.autoDispose<NotificationsNotifier, NotificationsState>(
      NotificationsNotifier.new,
    );

final notificationsUnreadCountProvider = Provider<int>((ref) {
  return ref.watch(notificationsRealtimeSessionProvider).unreadCount;
});
