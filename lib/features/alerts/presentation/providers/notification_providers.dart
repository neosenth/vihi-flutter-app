import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vihi_api/notification/v1/notification.pb.dart' as notif;

import '../../../../core/cache/api_cache_policy.dart';
import '../../../../core/cache/cache_key_builder.dart';
import '../../../../core/cache/sqlite_api_cache_service.dart';
import '../../../../core/network/network_recovery_notifier.dart';
import '../../../../shared/providers/auth_state_provider.dart';
import '../../data/notification_cache_codecs.dart';
import '../../data/repositories/notification_repository.dart';

enum AlertsFilter { all, bids, likes, comments, followers }

class AlertsState {
  const AlertsState({
    this.filter = AlertsFilter.all,
    this.notifications = const [],
    this.page = 1,
    this.hasMore = true,
    this.isLoading = false,
    this.isLoadingMore = false,
    this.unreadCount = 0,
    this.streamConnected = false,
    this.error,
  });

  final AlertsFilter filter;
  final List<notif.Notification> notifications;
  final int page;
  final bool hasMore;
  final bool isLoading;
  final bool isLoadingMore;
  final int unreadCount;
  final bool streamConnected;
  final String? error;

  AlertsState copyWith({
    AlertsFilter? filter,
    List<notif.Notification>? notifications,
    int? page,
    bool? hasMore,
    bool? isLoading,
    bool? isLoadingMore,
    int? unreadCount,
    bool? streamConnected,
    String? error,
    bool clearError = false,
  }) {
    return AlertsState(
      filter: filter ?? this.filter,
      notifications: notifications ?? this.notifications,
      page: page ?? this.page,
      hasMore: hasMore ?? this.hasMore,
      isLoading: isLoading ?? this.isLoading,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      unreadCount: unreadCount ?? this.unreadCount,
      streamConnected: streamConnected ?? this.streamConnected,
      error: clearError ? null : (error ?? this.error),
    );
  }
}

class AlertsNotifier extends Notifier<AlertsState> {
  static const int _pageSize = 20;
  static const Duration _unreadRefreshDebounce = Duration(milliseconds: 350);
  StreamSubscription<notif.Notification>? _streamSub;
  StreamSubscription<void>? _connectivityRestoredSub;
  int _streamRetryCount = 0;
  Timer? _streamRetryTimer;
  Timer? _unreadRefreshTimer;
  bool _markSeenInFlight = false;
  String _currentUserId = '';
  int _sessionGeneration = 0;

  NotificationRepository get _repo => ref.read(notificationRepositoryProvider);

  @override
  AlertsState build() {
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
      return const AlertsState();
    }
    _startSession(initialUserId);
    return const AlertsState(isLoading: true);
  }

  void _dispose() {
    _streamSub?.cancel();
    _connectivityRestoredSub?.cancel();
    _streamRetryTimer?.cancel();
    _unreadRefreshTimer?.cancel();
  }

  void _cancelLiveWork() {
    _streamSub?.cancel();
    _streamSub = null;
    _streamRetryTimer?.cancel();
    _streamRetryTimer = null;
    _unreadRefreshTimer?.cancel();
    _unreadRefreshTimer = null;
  }

  bool _isSessionActive({required String userId, required int generation}) {
    return userId.isNotEmpty &&
        _currentUserId == userId &&
        _sessionGeneration == generation;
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
    _markSeenInFlight = false;
    state = AlertsState(filter: state.filter, isLoading: true);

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
    _markSeenInFlight = false;
    state = const AlertsState();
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
        debugPrint('[AlertsStream] bootstrap error: $e');
      }
      state = state.copyWith(isLoading: false, error: 'Alerts unavailable');
    }
  }

  Future<void> _hydrateFromCache({
    required String userId,
    required int generation,
  }) async {
    final policy = ApiCachePolicies.alertsList;
    final cacheKey = buildApiCacheKey(
      namespace: policy.namespace,
      userScope: userId,
      args: {'filter': state.filter.name, 'page': 1},
    );
    final cached = await ref
        .read(sqliteApiCacheServiceProvider)
        .get<AlertsState>(
          cacheKey: cacheKey,
          namespace: policy.namespace,
          userScope: userId,
          decode: (json) {
            final notifications =
                (json['notifications'] as List<dynamic>? ?? const [])
                    .whereType<String>()
                    .map(decodeNotificationFromCache)
                    .toList(growable: false);
            return AlertsState(
              filter: state.filter,
              notifications: notifications,
              page: 2,
              hasMore: true,
              isLoading: false,
              isLoadingMore: false,
              unreadCount: (json['unreadCount'] as num?)?.toInt() ?? 0,
            );
          },
        );
    if (!_isSessionActive(userId: userId, generation: generation)) return;
    if (cached == null || cached.value.notifications.isEmpty) return;
    state = state.copyWith(
      notifications: cached.value.notifications,
      page: 2,
      hasMore: true,
      unreadCount: cached.value.unreadCount,
      isLoading: false,
      isLoadingMore: false,
      clearError: true,
    );
  }

  Future<void> setFilter(AlertsFilter filter) async {
    if (state.filter == filter) return;
    state = state.copyWith(
      filter: filter,
      notifications: const [],
      page: 1,
      hasMore: true,
      isLoading: _currentUserId.isNotEmpty,
      clearError: true,
    );
    if (_currentUserId.isEmpty) return;
    await _loadPage(page: 1, replace: true);
  }

  Future<void> refresh() async {
    if (_currentUserId.isEmpty) return;
    state = state.copyWith(
      notifications: const [],
      page: 1,
      hasMore: true,
      isLoading: true,
      isLoadingMore: false,
      clearError: true,
    );
    await _loadPage(page: 1, replace: true);
  }

  Future<void> loadMore() async {
    if (_currentUserId.isEmpty ||
        state.isLoading ||
        state.isLoadingMore ||
        !state.hasMore) {
      return;
    }
    state = state.copyWith(isLoadingMore: true, clearError: true);
    await _loadPage(page: state.page, replace: false);
  }

  Future<void> markAsRead(String notificationId) async {
    if (_currentUserId.isEmpty) return;
    final id = notificationId.trim();
    if (id.isEmpty) return;
    final index = state.notifications.indexWhere((n) => n.id == id);
    if (index < 0) return;
    if (state.notifications[index].isRead) return;

    final updated = List<notif.Notification>.from(state.notifications);
    final next = notif.Notification()..mergeFromMessage(updated[index]);
    next.isRead = true;
    updated[index] = next;
    state = state.copyWith(
      notifications: updated,
      unreadCount: (state.unreadCount - 1).clamp(0, 1 << 30),
    );

    final res = await _repo.markAsRead(id);
    if (!res.isSuccess) {
      await _fetchUnreadCount();
      state = state.copyWith(error: res.error ?? 'Failed to mark as read');
    }
  }

  Future<void> markAllAsRead() async {
    if (_currentUserId.isEmpty) return;
    final updated = state.notifications
        .map((n) {
          if (n.isRead) return n;
          final next = notif.Notification()..mergeFromMessage(n);
          next.isRead = true;
          return next;
        })
        .toList(growable: false);
    state = state.copyWith(notifications: updated, unreadCount: 0);
    final res = await _repo.markAllAsRead();
    if (!res.isSuccess) {
      await _fetchUnreadCount();
      state = state.copyWith(error: res.error ?? 'Failed to mark all as read');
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

  Future<void> _loadPage({required int page, required bool replace}) async {
    final userId = _currentUserId;
    final generation = _sessionGeneration;
    if (userId.isEmpty) return;
    final typeFilter = _mapFilterToType(state.filter);
    final res = await _repo.getNotifications(
      page: page,
      pageSize: _pageSize,
      typeFilter: typeFilter,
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
    final incoming = response.notifications.toList(growable: false);
    final merged = replace
        ? incoming
        : _mergeById(state.notifications, incoming).toList(growable: false);

    state = state.copyWith(
      notifications: merged,
      page: page + 1,
      hasMore: response.pagination.hasNext || incoming.length >= _pageSize,
      isLoading: false,
      isLoadingMore: false,
      unreadCount: response.unreadCount,
      clearError: true,
    );
    if (replace && page == 1) {
      unawaited(_persistCurrentPage(userId: userId, generation: generation));
    }
  }

  Future<void> _persistCurrentPage({
    required String userId,
    required int generation,
  }) async {
    if (!_isSessionActive(userId: userId, generation: generation)) return;
    final policy = ApiCachePolicies.alertsList;
    final cacheKey = buildApiCacheKey(
      namespace: policy.namespace,
      userScope: userId,
      args: {'filter': state.filter.name, 'page': 1},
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
            'notifications': state.notifications
                .take(120)
                .map(encodeNotificationForCache)
                .toList(growable: false),
            'unreadCount': state.unreadCount,
          },
        );
  }

  Future<void> _fetchUnreadCount({String? userId, int? generation}) async {
    final activeUserId = userId ?? _currentUserId;
    final activeGeneration = generation ?? _sessionGeneration;
    if (activeUserId.isEmpty) return;
    final res = await _repo.getUnreadCount();
    if (!_isSessionActive(userId: activeUserId, generation: activeGeneration)) {
      return;
    }
    if (!res.isSuccess || res.data == null) return;
    state = state.copyWith(unreadCount: res.data!.count);
  }

  void _scheduleUnreadCountRefresh() {
    if (_currentUserId.isEmpty) return;
    _unreadRefreshTimer?.cancel();
    final userId = _currentUserId;
    final generation = _sessionGeneration;
    _unreadRefreshTimer = Timer(_unreadRefreshDebounce, () {
      if (!_isSessionActive(userId: userId, generation: generation)) return;
      unawaited(_fetchUnreadCount(userId: userId, generation: generation));
    });
  }

  void _startStream({required String userId, required int generation}) {
    if (!_isSessionActive(userId: userId, generation: generation)) return;
    _streamSub?.cancel();
    _streamRetryTimer?.cancel();
    try {
      _streamSub = _repo.streamNotifications().listen(
        (notifItem) {
          if (!_isSessionActive(userId: userId, generation: generation)) {
            return;
          }
          _streamRetryCount = 0;
          state = state.copyWith(streamConnected: true);
          try {
            _applyStreamNotification(notifItem);
          } catch (e) {
            if (kDebugMode) {
              debugPrint('[AlertsStream] apply error: $e');
            }
          }
        },
        onError: (Object e, StackTrace st) {
          if (!_isSessionActive(userId: userId, generation: generation)) {
            return;
          }
          if (kDebugMode) {
            debugPrint('[AlertsStream] error: $e');
          }
          state = state.copyWith(streamConnected: false);
          _scheduleStreamRetry(userId: userId, generation: generation);
        },
        onDone: () {
          if (!_isSessionActive(userId: userId, generation: generation)) {
            return;
          }
          state = state.copyWith(streamConnected: false);
          _scheduleStreamRetry(userId: userId, generation: generation);
        },
        cancelOnError: false,
      );
    } catch (e) {
      if (!_isSessionActive(userId: userId, generation: generation)) return;
      if (kDebugMode) {
        debugPrint('[AlertsStream] start error: $e');
      }
      state = state.copyWith(streamConnected: false);
      _scheduleStreamRetry(userId: userId, generation: generation);
    }
  }

  void _scheduleStreamRetry({required String userId, required int generation}) {
    if (!_isSessionActive(userId: userId, generation: generation)) return;
    _streamSub?.cancel();
    _streamSub = null;
    _streamRetryTimer?.cancel();
    _streamRetryCount++;
    final waitSeconds = _streamRetryCount > 5 ? 30 : (1 << _streamRetryCount);
    _streamRetryTimer = Timer(Duration(seconds: waitSeconds), () async {
      if (!_isSessionActive(userId: userId, generation: generation)) return;
      try {
        await _fetchUnreadCount(userId: userId, generation: generation);
        if (!_isSessionActive(userId: userId, generation: generation)) return;
        _startStream(userId: userId, generation: generation);
      } catch (e) {
        if (!_isSessionActive(userId: userId, generation: generation)) return;
        if (kDebugMode) {
          debugPrint('[AlertsStream] retry error: $e');
        }
      }
    });
  }

  void onAppPaused() {
    _streamSub?.cancel();
    _streamSub = null;
    _streamRetryTimer?.cancel();
    _streamRetryTimer = null;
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
    final userId = _currentUserId;
    final generation = _sessionGeneration;
    unawaited(_fetchUnreadCount(userId: userId, generation: generation));
    _startStream(userId: userId, generation: generation);
  }

  /// Called when connectivity is restored. Immediately reconnect instead of
  /// waiting for the next backoff.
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
    final userId = _currentUserId;
    final generation = _sessionGeneration;
    unawaited(_fetchUnreadCount(userId: userId, generation: generation));
    _startStream(userId: userId, generation: generation);
  }

  void _applyStreamNotification(notif.Notification item) {
    final eventType = (item.data['event_type'] ?? '').trim().toLowerCase();
    if (eventType.isNotEmpty) {
      if (eventType == 'heartbeat') return;
      if (eventType == 'mark_all_read') {
        final allRead = state.notifications
            .map((n) {
              if (n.isRead) return n;
              final next = notif.Notification()..mergeFromMessage(n);
              next.isRead = true;
              return next;
            })
            .toList(growable: false);
        state = state.copyWith(notifications: allRead, unreadCount: 0);
        return;
      }
      if (eventType == 'deleted') {
        final id = item.id.trim();
        if (id.isEmpty) return;
        state = state.copyWith(
          notifications: state.notifications
              .where((n) => n.id != id)
              .toList(growable: false),
        );
        _scheduleUnreadCountRefresh();
        return;
      }
      if (eventType == 'created' || eventType == 'updated') {
        final id = item.id.trim();
        if (id.isEmpty) return;
        final current = List<notif.Notification>.from(state.notifications);
        final existingIndex = current.indexWhere((n) => n.id == id);
        if (!_matchesFilter(item, state.filter)) {
          if (existingIndex >= 0) {
            current.removeAt(existingIndex);
            state = state.copyWith(notifications: current);
          }
          _scheduleUnreadCountRefresh();
          return;
        }
        if (existingIndex >= 0) {
          current[existingIndex] = item;
        } else {
          current.insert(0, item);
        }
        current.sort((a, b) => b.createdAt.compareTo(a.createdAt));
        state = state.copyWith(notifications: current);
        _scheduleUnreadCountRefresh();
        return;
      }
      return;
    }

    final id = item.id.trim();
    if (id.isEmpty) return;
    if (!_matchesFilter(item, state.filter)) {
      _scheduleUnreadCountRefresh();
      return;
    }
    final current = List<notif.Notification>.from(state.notifications);
    final index = current.indexWhere((n) => n.id == id);
    if (index >= 0) {
      current[index] = item;
    } else {
      current.insert(0, item);
    }
    current.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    state = state.copyWith(notifications: current);
    _scheduleUnreadCountRefresh();
  }

  static notif.NotificationType? _mapFilterToType(AlertsFilter filter) {
    switch (filter) {
      case AlertsFilter.all:
        return null;
      case AlertsFilter.bids:
        return notif.NotificationType.NOTIFICATION_TYPE_NEW_BID;
      case AlertsFilter.likes:
        return notif.NotificationType.NOTIFICATION_TYPE_LIKE;
      case AlertsFilter.comments:
        return notif.NotificationType.NOTIFICATION_TYPE_COMMENT;
      case AlertsFilter.followers:
        return notif.NotificationType.NOTIFICATION_TYPE_FOLLOW;
    }
  }

  static bool _matchesFilter(notif.Notification n, AlertsFilter filter) {
    if (filter == AlertsFilter.all) return true;
    if (filter == AlertsFilter.bids) {
      return n.type == notif.NotificationType.NOTIFICATION_TYPE_NEW_BID ||
          n.type == notif.NotificationType.NOTIFICATION_TYPE_BID_ACCEPTED ||
          n.type == notif.NotificationType.NOTIFICATION_TYPE_BID_REJECTED;
    }
    if (filter == AlertsFilter.likes) {
      return n.type == notif.NotificationType.NOTIFICATION_TYPE_LIKE;
    }
    if (filter == AlertsFilter.comments) {
      return n.type == notif.NotificationType.NOTIFICATION_TYPE_COMMENT;
    }
    // followers
    return n.type == notif.NotificationType.NOTIFICATION_TYPE_FOLLOW;
  }

  static Iterable<notif.Notification> _mergeById(
    List<notif.Notification> existing,
    List<notif.Notification> incoming,
  ) {
    final map = <String, notif.Notification>{for (final n in existing) n.id: n};
    for (final n in incoming) {
      map[n.id] = n;
    }
    final merged = map.values.toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return merged;
  }
}

final alertsNotifierProvider = NotifierProvider<AlertsNotifier, AlertsState>(
  AlertsNotifier.new,
);

final alertsUnreadCountProvider = Provider<int>((ref) {
  return ref.watch(alertsNotifierProvider).unreadCount;
});
