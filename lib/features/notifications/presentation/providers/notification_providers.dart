import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vihi_api/content/v1/content.pb.dart' as contentv1;
import 'package:vihi_api/gig/v1/gig.pb.dart' as gigv1;
import 'package:vihi_api/notification/v1/notification.pb.dart' as notification;
import 'package:vihi_api/user/v1/user.pb.dart' as userv1;

import '../../../../core/cache/api_cache_policy.dart';
import '../../../../core/cache/cache_key_builder.dart';
import '../../../../core/cache/sqlite_api_cache_service.dart';
import '../../../../core/network/network_recovery_notifier.dart';
import '../../../../shared/providers/auth_state_provider.dart';
import '../../data/notification_cache_codecs.dart';
import '../../data/repositories/notification_hydration_repository.dart';
import '../../data/repositories/notification_repository.dart';

enum NotificationsFilter { all, quotes, likes, comments, followers }

class NotificationsState {
  const NotificationsState({
    this.filter = NotificationsFilter.all,
    this.alerts = const [],
    this.quoteViews = const {},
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
  final Map<String, gigv1.QuoteNotificationView> quoteViews;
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
    Map<String, gigv1.QuoteNotificationView>? quoteViews,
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
      quoteViews: quoteViews ?? this.quoteViews,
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

class NotificationsNotifier extends Notifier<NotificationsState> {
  static const int _pageSize = 20;
  static const Duration _staleStreamThreshold = Duration(seconds: 180);
  static const Duration _fallbackPollInterval = Duration(seconds: 60);
  static const int _fallbackPollFailureThreshold = 5;
  static const int _baseStreamBackoffMs = 1000;
  static const int _maxStreamBackoffMs = 30000;
  static const double _streamBackoffJitterFraction = 0.2;

  StreamSubscription<notification.StreamNotificationsResponse>? _streamSub;
  StreamController<notification.NotificationStreamCommand>?
  _streamRequestController;
  StreamSubscription<void>? _connectivityRestoredSub;
  int _streamRetryCount = 0;
  bool _streamRetryScheduled = false;
  Timer? _streamRetryTimer;
  Timer? _streamStaleTimer;
  Timer? _fallbackPollTimer;
  bool _markSeenInFlight = false;
  String _currentUserId = '';
  int _sessionGeneration = 0;
  Object? _streamToken;

  NotificationRepository get _repo => ref.read(notificationRepositoryProvider);
  NotificationHydrationRepository get _hydrationRepo =>
      ref.read(notificationHydrationRepositoryProvider);

  @override
  NotificationsState build() {
    ref.onDispose(_dispose);
    _connectivityRestoredSub ??= ref
        .read(networkRecoveryServiceProvider)
        .onConnectivityRestored
        .listen((_) => _onConnectivityRestored());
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
    if (initialUserId.isEmpty) {
      _currentUserId = '';
      return const NotificationsState();
    }
    _startSession(initialUserId);
    return const NotificationsState(isLoading: true);
  }

  void _dispose() {
    _cancelLiveWork();
    _connectivityRestoredSub?.cancel();
  }

  void _cancelActiveStream() {
    _streamToken = Object();
    _streamSub?.cancel();
    _streamSub = null;
    final requestController = _streamRequestController;
    _streamRequestController = null;
    if (requestController != null && !requestController.isClosed) {
      unawaited(requestController.close());
    }
    _streamStaleTimer?.cancel();
    _streamStaleTimer = null;
  }

  void _cancelLiveWork() {
    _cancelActiveStream();
    _streamRetryTimer?.cancel();
    _streamRetryTimer = null;
    _streamRetryScheduled = false;
    _fallbackPollTimer?.cancel();
    _fallbackPollTimer = null;
  }

  bool _isSessionActive({required String userId, required int generation}) {
    return userId.isNotEmpty &&
        _currentUserId == userId &&
        _sessionGeneration == generation;
  }

  bool _isStreamAttemptActive({
    required String userId,
    required int generation,
    required Object token,
  }) {
    return _isSessionActive(userId: userId, generation: generation) &&
        identical(_streamToken, token);
  }

  void _startSession(String userId) {
    final normalizedUserId = userId.trim();
    if (normalizedUserId.isEmpty) {
      reset();
      return;
    }

    _cancelLiveWork();
    _currentUserId = normalizedUserId;
    _sessionGeneration++;
    _streamRetryCount = 0;
    _streamRetryScheduled = false;
    _markSeenInFlight = false;
    state = NotificationsState(filter: state.filter, isLoading: true);

    final generation = _sessionGeneration;
    Future.microtask(
      () => _bootstrap(userId: normalizedUserId, generation: generation),
    );
  }

  void reset() {
    _cancelLiveWork();
    _currentUserId = '';
    _sessionGeneration++;
    _streamRetryCount = 0;
    _streamRetryScheduled = false;
    _markSeenInFlight = false;
    state = const NotificationsState();
  }

  Future<void> _bootstrap({
    required String userId,
    required int generation,
  }) async {
    try {
      await _hydrateFromCache(userId: userId, generation: generation);
      if (!_isSessionActive(userId: userId, generation: generation)) return;
      await refresh();
      if (!_isSessionActive(userId: userId, generation: generation)) return;
      await _fetchUnreadCount(userId: userId, generation: generation);
      if (!_isSessionActive(userId: userId, generation: generation)) return;
      _startStream(userId: userId, generation: generation);
    } catch (e) {
      if (!_isSessionActive(userId: userId, generation: generation)) return;
      if (kDebugMode) {
        debugPrint('[NotificationsStream] bootstrap error: $e');
      }
      state = state.copyWith(
        isLoading: false,
        error: 'Notifications unavailable',
      );
    }
  }

  Future<void> _hydrateFromCache({
    required String userId,
    required int generation,
  }) async {
    final policy = ApiCachePolicies.notificationsList;
    final cacheKey = buildApiCacheKey(
      namespace: policy.namespace,
      userScope: userId,
      args: {'filter': state.filter.name},
    );
    final cached = await ref
        .read(sqliteApiCacheServiceProvider)
        .get<NotificationsState>(
          cacheKey: cacheKey,
          namespace: policy.namespace,
          userScope: userId,
          decode: (json) {
            final alerts = (json['alerts'] as List<dynamic>? ?? const [])
                .whereType<String>()
                .map(decodeNotificationFromCache)
                .toList(growable: false);
            return NotificationsState(
              filter: state.filter,
              alerts: alerts,
              nextCursor: (json['nextCursor'] as String?) ?? '',
              hasMore: (json['nextCursor'] as String?)?.isNotEmpty ?? false,
              isLoading: false,
              isLoadingMore: false,
              unreadCount: (json['unreadCount'] as num?)?.toInt() ?? 0,
            );
          },
        );
    if (!_isSessionActive(userId: userId, generation: generation)) return;
    if (cached == null || cached.value.alerts.isEmpty) return;
    state = state.copyWith(
      alerts: cached.value.alerts,
      nextCursor: cached.value.nextCursor,
      hasMore: cached.value.hasMore,
      unreadCount: cached.value.unreadCount,
      isLoading: false,
      isLoadingMore: false,
      clearError: true,
    );
  }

  Future<void> setFilter(NotificationsFilter filter) async {
    if (state.filter == filter) return;
    state = state.copyWith(
      filter: filter,
      alerts: const [],
      quoteViews: const {},
      actorViews: const {},
      contentViews: const {},
      nextCursor: '',
      hasMore: true,
      isLoading: _currentUserId.isNotEmpty,
      clearError: true,
    );
    if (_currentUserId.isEmpty) return;
    await _loadPage(cursor: '', replace: true);
  }

  Future<void> refresh() async {
    await refreshFromServer(showLoading: true, refreshUnreadCount: false);
  }

  Future<void> refreshFromServer({
    bool showLoading = true,
    bool refreshUnreadCount = false,
  }) async {
    if (_currentUserId.isEmpty) return;
    state = state.copyWith(
      isLoading: showLoading,
      isLoadingMore: false,
      clearError: true,
    );
    await _loadPage(cursor: '', replace: true);
    if (refreshUnreadCount) {
      await _fetchUnreadCount();
    }
  }

  Future<void> syncAfterForegroundGap() async {
    if (_currentUserId.isEmpty) return;
    final userId = _currentUserId;
    final generation = _sessionGeneration;
    await refresh();
    if (!_isSessionActive(userId: userId, generation: generation)) return;
    await _fetchUnreadCount(userId: userId, generation: generation);
    if (!_isSessionActive(userId: userId, generation: generation)) return;
    _streamRetryCount = 0;
    _startStream(userId: userId, generation: generation);
  }

  Future<void> loadMore() async {
    if (_currentUserId.isEmpty ||
        state.isLoading ||
        state.isLoadingMore ||
        !state.hasMore ||
        state.nextCursor.isEmpty) {
      return;
    }
    state = state.copyWith(isLoadingMore: true, clearError: true);
    await _loadPage(cursor: state.nextCursor, replace: false);
  }

  Future<void> markAsRead(String notificationId) async {
    if (_currentUserId.isEmpty) return;
    final id = notificationId.trim();
    if (id.isEmpty) return;
    final index = state.alerts.indexWhere((n) => n.id == id);
    if (index < 0) return;
    if (state.alerts[index].isRead) return;

    final previousAlerts = state.alerts;
    final previousUnreadCount = state.unreadCount;
    final updated = List<notification.NotificationThread>.from(previousAlerts);
    final next = notification.NotificationThread()
      ..mergeFromMessage(updated[index]);
    next.isRead = true;
    updated[index] = next;
    state = state.copyWith(
      alerts: _sortThreads(updated),
      unreadCount: (state.unreadCount - 1).clamp(0, 1 << 30).toInt(),
    );

    final res = await _repo.markNotificationRead(id);
    if (!res.isSuccess) {
      state = state.copyWith(
        alerts: previousAlerts,
        unreadCount: previousUnreadCount,
        error: res.error ?? 'Failed to mark as read',
      );
      await _fetchUnreadCount();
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
    state = state.copyWith(alerts: _sortThreads(updated), unreadCount: 0);
    final res = await _repo.markAllNotificationsRead();
    if (!res.isSuccess) {
      state = state.copyWith(
        alerts: previousAlerts,
        unreadCount: previousUnreadCount,
        error: res.error ?? 'Failed to mark all as read',
      );
      await _fetchUnreadCount();
    }
  }

  Future<void> markSeenOnView() async {
    if (_currentUserId.isEmpty) return;
    if (_markSeenInFlight) return;
    if (state.unreadCount <= 0) return;
    _markSeenInFlight = true;
    try {
      await markAllAsRead();
    } finally {
      _markSeenInFlight = false;
    }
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
      state = state.copyWith(
        isLoading: false,
        isLoadingMore: false,
        error: res.error ?? 'Failed to load notifications',
      );
      return;
    }

    final response = res.data!;
    final incoming = response.notifications
        .where((thread) => _matchesFilter(thread, filter))
        .toList(growable: false);
    final merged = _mergeById(state.alerts, incoming).toList(growable: false);

    state = state.copyWith(
      alerts: _sortThreads(merged),
      nextCursor: response.nextCursor,
      hasMore: response.nextCursor.isNotEmpty,
      isLoading: false,
      isLoadingMore: false,
      unreadCount: response.unreadCount,
      clearError: true,
    );
    await _hydrateThreads(
      merged,
      userId: userId,
      generation: generation,
      pruneToCurrentState: true,
    );
    if (replace && cursor.isEmpty) {
      unawaited(_persistCurrentPage(userId: userId, generation: generation));
    }
  }

  Future<void> _persistCurrentPage({
    required String userId,
    required int generation,
  }) async {
    if (!_isSessionActive(userId: userId, generation: generation)) return;
    final policy = ApiCachePolicies.notificationsList;
    final cacheKey = buildApiCacheKey(
      namespace: policy.namespace,
      userScope: userId,
      args: {'filter': state.filter.name},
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
            'alerts': state.alerts
                .take(120)
                .map(encodeNotificationForCache)
                .toList(growable: false),
            'nextCursor': state.nextCursor,
            'unreadCount': state.unreadCount,
          },
        );
  }

  Future<void> _fetchUnreadCount({String? userId, int? generation}) async {
    final activeUserId = userId ?? _currentUserId;
    final activeGeneration = generation ?? _sessionGeneration;
    if (activeUserId.isEmpty) return;
    final res = await _repo.getUnreadNotificationCount();
    if (!_isSessionActive(userId: activeUserId, generation: activeGeneration)) {
      return;
    }
    if (!res.isSuccess || res.data == null) return;
    state = state.copyWith(unreadCount: res.data!.count);
  }

  Future<void> _refreshFirstPageAndUnread({
    required String userId,
    required int generation,
  }) async {
    await _loadPage(cursor: '', replace: true);
    if (!_isSessionActive(userId: userId, generation: generation)) return;
    await _fetchUnreadCount(userId: userId, generation: generation);
  }

  void _stopFallbackPolling() {
    _fallbackPollTimer?.cancel();
    _fallbackPollTimer = null;
  }

  void _startFallbackPolling({
    required String userId,
    required int generation,
  }) {
    if (!_isSessionActive(userId: userId, generation: generation)) return;
    if (_fallbackPollTimer != null) return;
    if (kDebugMode) {
      debugPrint('[NotificationsStream] enabling foreground fallback polling');
    }
    _fallbackPollTimer = Timer.periodic(_fallbackPollInterval, (_) async {
      if (!_isSessionActive(userId: userId, generation: generation)) {
        _stopFallbackPolling();
        return;
      }
      await _refreshFirstPageAndUnread(userId: userId, generation: generation);
    });
  }

  int _streamRetryDelayMs() {
    final exponent = (_streamRetryCount - 1).clamp(0, 5);
    final baseMs = (_baseStreamBackoffMs * (1 << exponent)).clamp(
      _baseStreamBackoffMs,
      _maxStreamBackoffMs,
    );
    final jitter =
        baseMs *
        _streamBackoffJitterFraction *
        (Random().nextDouble() - 0.5) *
        2;
    return (baseMs + jitter.round()).clamp(500, _maxStreamBackoffMs + 5000);
  }

  void _armStaleStreamTimer({required String userId, required int generation}) {
    _streamStaleTimer?.cancel();
    _streamStaleTimer = Timer(_staleStreamThreshold, () {
      if (!_isSessionActive(userId: userId, generation: generation)) return;
      if (kDebugMode) {
        debugPrint(
          '[NotificationsStream] stale for ${_staleStreamThreshold.inSeconds}s, reconnecting',
        );
      }
      state = state.copyWith(streamConnected: false);
      _cancelActiveStream();
      _scheduleStreamRetry(userId: userId, generation: generation);
    });
  }

  void _startStream({required String userId, required int generation}) {
    if (!_isSessionActive(userId: userId, generation: generation)) return;
    _cancelActiveStream();
    _streamRetryTimer?.cancel();
    _streamRetryTimer = null;
    _streamRetryScheduled = false;
    final token = Object();
    _streamToken = token;
    final requestController =
        StreamController<notification.NotificationStreamCommand>();
    _streamRequestController = requestController;
    _armStaleStreamTimer(userId: userId, generation: generation);
    try {
      _streamSub = _repo
          .notificationStream(requestController.stream)
          .listen(
            (streamItem) {
              if (!_isStreamAttemptActive(
                userId: userId,
                generation: generation,
                token: token,
              )) {
                return;
              }
              _streamRetryCount = 0;
              _streamRetryScheduled = false;
              _stopFallbackPolling();
              _armStaleStreamTimer(userId: userId, generation: generation);
              state = state.copyWith(
                streamConnected: true,
                unreadCount: streamItem.unreadCount,
              );
              try {
                _applyStreamEvent(streamItem.event);
              } catch (e) {
                if (kDebugMode) {
                  debugPrint('[NotificationsStream] apply error: $e');
                }
              }
            },
            onError: (Object e, StackTrace st) {
              if (!_isStreamAttemptActive(
                userId: userId,
                generation: generation,
                token: token,
              )) {
                return;
              }
              if (kDebugMode) {
                debugPrint('[NotificationsStream] error: $e');
              }
              state = state.copyWith(streamConnected: false);
              _cancelActiveStream();
              _scheduleStreamRetry(userId: userId, generation: generation);
            },
            onDone: () {
              if (!_isStreamAttemptActive(
                userId: userId,
                generation: generation,
                token: token,
              )) {
                return;
              }
              state = state.copyWith(streamConnected: false);
              _cancelActiveStream();
              _scheduleStreamRetry(userId: userId, generation: generation);
            },
            cancelOnError: false,
          );
    } catch (e) {
      if (!_isSessionActive(userId: userId, generation: generation)) return;
      if (kDebugMode) {
        debugPrint('[NotificationsStream] start error: $e');
      }
      state = state.copyWith(streamConnected: false);
      _cancelActiveStream();
      _scheduleStreamRetry(userId: userId, generation: generation);
    }
  }

  void _scheduleStreamRetry({required String userId, required int generation}) {
    if (!_isSessionActive(userId: userId, generation: generation)) return;
    if (_streamRetryScheduled) return;
    _streamRetryScheduled = true;
    _cancelActiveStream();
    _streamRetryTimer?.cancel();
    _streamRetryTimer = null;
    _streamRetryCount++;
    if (_streamRetryCount >= _fallbackPollFailureThreshold) {
      _startFallbackPolling(userId: userId, generation: generation);
    }
    final delayMs = _streamRetryDelayMs();
    if (kDebugMode) {
      debugPrint(
        '[NotificationsStream] reconnecting in ${delayMs}ms (retry $_streamRetryCount)',
      );
    }
    _streamRetryTimer = Timer(Duration(milliseconds: delayMs), () async {
      if (!_isSessionActive(userId: userId, generation: generation)) return;
      try {
        _streamRetryScheduled = false;
        await _refreshFirstPageAndUnread(
          userId: userId,
          generation: generation,
        );
        if (!_isSessionActive(userId: userId, generation: generation)) return;
        _startStream(userId: userId, generation: generation);
      } catch (e) {
        if (!_isSessionActive(userId: userId, generation: generation)) return;
        _streamRetryScheduled = false;
        if (kDebugMode) {
          debugPrint('[NotificationsStream] retry error: $e');
        }
        _scheduleStreamRetry(userId: userId, generation: generation);
      }
    });
  }

  void onAppPaused() {
    _cancelActiveStream();
    _streamRetryTimer?.cancel();
    _streamRetryTimer = null;
    _streamRetryScheduled = false;
    _stopFallbackPolling();
    if (_currentUserId.isNotEmpty) {
      state = state.copyWith(streamConnected: false);
    }
  }

  void onAppResumed() {
    final auth = ref.read(authStateProvider);
    final isAuthenticated =
        auth.whenOrNull(
          data: (AuthState authState) =>
              authState.status == AuthStatus.authenticated &&
              ((authState.user?.id ?? '').trim().isNotEmpty),
        ) ??
        false;
    if (!isAuthenticated) {
      reset();
      return;
    }
    if (_currentUserId.isEmpty) return;
    _streamRetryCount = 0;
    _streamRetryScheduled = false;
    final userId = _currentUserId;
    final generation = _sessionGeneration;
    unawaited(() async {
      await _refreshFirstPageAndUnread(userId: userId, generation: generation);
      if (!_isSessionActive(userId: userId, generation: generation)) return;
      _startStream(userId: userId, generation: generation);
    }());
  }

  void _onConnectivityRestored() {
    final auth = ref.read(authStateProvider);
    final isAuthenticated =
        auth.whenOrNull(
          data: (AuthState authState) =>
              authState.status == AuthStatus.authenticated &&
              ((authState.user?.id ?? '').trim().isNotEmpty),
        ) ??
        false;
    if (!isAuthenticated) {
      reset();
      return;
    }
    if (_currentUserId.isEmpty) return;
    _streamRetryTimer?.cancel();
    _streamRetryTimer = null;
    _streamRetryCount = 0;
    _streamRetryScheduled = false;
    final userId = _currentUserId;
    final generation = _sessionGeneration;
    unawaited(() async {
      await _refreshFirstPageAndUnread(userId: userId, generation: generation);
      if (!_isSessionActive(userId: userId, generation: generation)) return;
      _startStream(userId: userId, generation: generation);
    }());
  }

  void _applyStreamEvent(notification.NotificationStreamEvent? event) {
    if (event == null) return;
    switch (event.whichPayload()) {
      case notification.NotificationStreamEvent_Payload.thread:
        final thread = event.thread;
        if (thread.id.trim().isEmpty) return;
        if (!_matchesFilter(thread, state.filter)) {
          final remaining = state.alerts
              .where((n) => n.id != thread.id.trim())
              .toList(growable: false);
          state = state.copyWith(
            alerts: remaining,
            quoteViews: _prunedQuoteViewsForAlerts(
              remaining,
              current: state.quoteViews,
            ),
            actorViews: _prunedActorViewsForAlerts(
              remaining,
              current: state.actorViews,
            ),
          );
          return;
        }
        _upsertThread(thread);
        unawaited(
          _hydrateThreads(
            [thread],
            userId: _currentUserId,
            generation: _sessionGeneration,
            pruneToCurrentState: false,
          ),
        );
        return;
      case notification.NotificationStreamEvent_Payload.deleteThread:
        final id = event.deleteThread.notificationId.trim();
        if (id.isEmpty) return;
        final remaining = state.alerts
            .where((n) => n.id != id)
            .toList(growable: false);
        state = state.copyWith(
          alerts: remaining,
          quoteViews: _prunedQuoteViewsForAlerts(
            remaining,
            current: state.quoteViews,
          ),
          actorViews: _prunedActorViewsForAlerts(
            remaining,
            current: state.actorViews,
          ),
          contentViews: _prunedContentViewsForAlerts(
            remaining,
            current: state.contentViews,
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
        state = state.copyWith(alerts: _sortThreads(allRead), unreadCount: 0);
        return;
      case notification.NotificationStreamEvent_Payload.pong:
        return;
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
    state = state.copyWith(
      alerts: sorted,
      quoteViews: _prunedQuoteViewsForAlerts(sorted, current: state.quoteViews),
      actorViews: _prunedActorViewsForAlerts(sorted, current: state.actorViews),
      contentViews: _prunedContentViewsForAlerts(
        sorted,
        current: state.contentViews,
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

  gigv1.QuoteNotificationView? getQuoteView(String quoteId) {
    final trimmed = quoteId.trim();
    if (trimmed.isEmpty) return null;
    return state.quoteViews[trimmed];
  }

  userv1.NotificationActorView? getActorView(String userId) {
    final trimmed = userId.trim();
    if (trimmed.isEmpty) return null;
    return state.actorViews[trimmed];
  }

  contentv1.NotificationContentView? getContentView(String contentId) {
    final trimmed = contentId.trim();
    if (trimmed.isEmpty) return null;
    return state.contentViews[trimmed];
  }

  Future<void> refreshQuoteHydration(Iterable<String> quoteIds) async {
    await _hydrateQuoteIds(
      quoteIds,
      userId: _currentUserId,
      generation: _sessionGeneration,
      pruneToCurrentState: true,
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

  Future<void> refreshContentHydration(Iterable<String> contentIds) async {
    await _hydrateContentIds(
      contentIds,
      userId: _currentUserId,
      generation: _sessionGeneration,
      pruneToCurrentState: true,
    );
  }

  static notification.NotificationKind? _mapFilterToKind(
    NotificationsFilter filter,
  ) {
    switch (filter) {
      case NotificationsFilter.all:
        return null;
      case NotificationsFilter.quotes:
        return null;
      case NotificationsFilter.likes:
        return notification.NotificationKind.NOTIFICATION_KIND_SOCIAL_LIKE;
      case NotificationsFilter.comments:
        return null;
      case NotificationsFilter.followers:
        return notification.NotificationKind.NOTIFICATION_KIND_FOLLOW_RECEIVED;
    }
  }

  static bool _matchesFilter(
    notification.NotificationThread thread,
    NotificationsFilter filter,
  ) {
    if (_isHiddenLegacyWorkflowKind(thread.kind)) {
      return false;
    }
    if (filter == NotificationsFilter.all) return true;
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
    if (filter == NotificationsFilter.followers) {
      return thread.kind ==
          notification.NotificationKind.NOTIFICATION_KIND_FOLLOW_RECEIVED;
    }
    return thread.kind ==
            notification
                .NotificationKind
                .NOTIFICATION_KIND_GIG_QUOTE_RECEIVED ||
        thread.kind ==
            notification.NotificationKind.NOTIFICATION_KIND_GIG_QUOTE_OUTCOME ||
        thread.kind ==
            notification.NotificationKind.NOTIFICATION_KIND_GIG_QUOTA_REFUNDED;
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

  Future<void> _hydrateThreads(
    Iterable<notification.NotificationThread> threads, {
    required String userId,
    required int generation,
    required bool pruneToCurrentState,
  }) async {
    if (!_isSessionActive(userId: userId, generation: generation)) return;
    await Future.wait([
      _hydrateQuoteIds(
        threads.map(_quoteIdForThread),
        userId: userId,
        generation: generation,
        pruneToCurrentState: pruneToCurrentState,
      ),
      _hydrateActorIds(
        threads.map(_actorIdForThread),
        userId: userId,
        generation: generation,
        pruneToCurrentState: pruneToCurrentState,
      ),
      _hydrateContentIds(
        threads.map(_contentIdForThread),
        userId: userId,
        generation: generation,
        pruneToCurrentState: pruneToCurrentState,
      ),
    ]);
  }

  Future<void> _hydrateQuoteIds(
    Iterable<String> quoteIds, {
    required String userId,
    required int generation,
    required bool pruneToCurrentState,
  }) async {
    final ids = quoteIds
        .map((id) => id.trim())
        .where((id) => id.isNotEmpty)
        .toSet()
        .toList(growable: false);
    if (ids.isEmpty ||
        !_isSessionActive(userId: userId, generation: generation)) {
      if (pruneToCurrentState) {
        state = state.copyWith(
          quoteViews: _prunedQuoteViewsForAlerts(
            state.alerts,
            current: state.quoteViews,
          ),
        );
      }
      return;
    }

    final result = await _hydrationRepo.batchGetQuoteNotificationViews(ids);
    if (!_isSessionActive(userId: userId, generation: generation)) return;
    if (!result.isSuccess || result.data == null) {
      if (kDebugMode) {
        debugPrint('[Notifications] quote hydration failed: ${result.error}');
      }
      return;
    }

    final nextViews = Map<String, gigv1.QuoteNotificationView>.from(
      state.quoteViews,
    );
    for (final view in result.data!) {
      final quoteId = view.quoteId.trim();
      if (quoteId.isEmpty) continue;
      nextViews[quoteId] = view;
    }
    state = state.copyWith(
      quoteViews: pruneToCurrentState
          ? _prunedQuoteViewsForAlerts(state.alerts, current: nextViews)
          : nextViews,
    );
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
        state = state.copyWith(
          actorViews: _prunedActorViewsForAlerts(
            state.alerts,
            current: state.actorViews,
          ),
        );
      }
      return;
    }

    final result = await _hydrationRepo.batchGetNotificationActorViews(ids);
    if (!_isSessionActive(userId: userId, generation: generation)) return;
    if (!result.isSuccess || result.data == null) {
      if (kDebugMode) {
        debugPrint('[Notifications] actor hydration failed: ${result.error}');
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
    state = state.copyWith(
      actorViews: pruneToCurrentState
          ? _prunedActorViewsForAlerts(state.alerts, current: nextViews)
          : nextViews,
    );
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
        state = state.copyWith(
          contentViews: _prunedContentViewsForAlerts(
            state.alerts,
            current: state.contentViews,
          ),
        );
      }
      return;
    }

    final result = await _hydrationRepo.batchGetNotificationContentViews(ids);
    if (!_isSessionActive(userId: userId, generation: generation)) return;
    if (!result.isSuccess || result.data == null) {
      if (kDebugMode) {
        debugPrint('[Notifications] content hydration failed: ${result.error}');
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
    state = state.copyWith(
      contentViews: pruneToCurrentState
          ? _prunedContentViewsForAlerts(state.alerts, current: nextViews)
          : nextViews,
    );
  }

  static bool _isQuoteThread(notification.NotificationThread thread) {
    return thread.kind ==
            notification
                .NotificationKind
                .NOTIFICATION_KIND_GIG_QUOTE_RECEIVED ||
        thread.kind ==
            notification.NotificationKind.NOTIFICATION_KIND_GIG_QUOTE_OUTCOME ||
        thread.kind ==
            notification.NotificationKind.NOTIFICATION_KIND_GIG_QUOTA_REFUNDED;
  }

  static bool _isHiddenLegacyWorkflowKind(notification.NotificationKind kind) {
    return kind == notification.NotificationKind.NOTIFICATION_KIND_GIG_HIRED ||
        kind == notification.NotificationKind.NOTIFICATION_KIND_GIG_COMPLETED ||
        kind == notification.NotificationKind.NOTIFICATION_KIND_GIG_CANCELLED ||
        kind == notification.NotificationKind.NOTIFICATION_KIND_GIG_RATING ||
        kind == notification.NotificationKind.NOTIFICATION_KIND_SMART_GIG;
  }

  static String _quoteIdForThread(notification.NotificationThread thread) {
    final quoteId = thread.quoteId.trim();
    if (quoteId.isNotEmpty) return quoteId;
    return thread.metadata['quote_id']?.trim() ?? '';
  }

  static String _actorIdForThread(notification.NotificationThread thread) {
    final actorId = thread.actor.userId.trim();
    if (actorId.isNotEmpty) return actorId;
    return thread.metadata['actor_user_id']?.trim() ?? '';
  }

  static String _contentIdForThread(notification.NotificationThread thread) {
    final contentId = thread.contentId.trim();
    if (contentId.isNotEmpty) return contentId;
    final metadataId = thread.metadata['content_id']?.trim() ?? '';
    if (metadataId.isNotEmpty) return metadataId;
    if (thread.target.type ==
        notification.NotificationTargetType.NOTIFICATION_TARGET_TYPE_VIDEO) {
      return thread.target.id.trim();
    }
    return '';
  }

  static Map<String, gigv1.QuoteNotificationView> _prunedQuoteViewsForAlerts(
    Iterable<notification.NotificationThread> alerts, {
    required Map<String, gigv1.QuoteNotificationView> current,
  }) {
    final activeIds = alerts
        .where(_isQuoteThread)
        .map(_quoteIdForThread)
        .where((id) => id.isNotEmpty)
        .toSet();
    if (activeIds.isEmpty) return const {};
    return Map<String, gigv1.QuoteNotificationView>.fromEntries(
      current.entries.where((entry) => activeIds.contains(entry.key)),
    );
  }

  static Map<String, userv1.NotificationActorView> _prunedActorViewsForAlerts(
    Iterable<notification.NotificationThread> alerts, {
    required Map<String, userv1.NotificationActorView> current,
  }) {
    final activeIds = alerts
        .map(_actorIdForThread)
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
    NotifierProvider<NotificationsNotifier, NotificationsState>(
      NotificationsNotifier.new,
    );

final notificationsUnreadCountProvider = Provider<int>((ref) {
  return ref.watch(notificationsNotifierProvider).unreadCount;
});
