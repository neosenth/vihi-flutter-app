import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../shared/providers/auth_state_provider.dart';
import '../../features/profile/presentation/providers/current_user_profile_provider.dart';
import '../../features/chat/presentation/providers/chat_session_notifier.dart';
import '../../features/chat/presentation/providers/in_app_chat_notification_provider.dart';
import '../../features/notifications/presentation/providers/notification_realtime_provider.dart';
import '../../features/chat/presentation/providers/inbox_state_notifier.dart';
import '../router/chat_route_args.dart';
import '../util/route_id_sanitizer.dart';
import '../network/network_recovery_notifier.dart';

enum ForegroundSyncReason { pushOpen, foregroundResume, connectivityRestore }

typedef ForegroundSyncAction = Future<void> Function();
typedef ActiveChatForegroundSyncAction =
    Future<void> Function({Map<String, String>? pushData});

final foregroundSyncClockProvider = Provider<DateTime Function()>((ref) {
  return DateTime.now;
});

final foregroundSyncConnectivityRestoredProvider = Provider<Stream<void>>((
  ref,
) {
  return ref.read(networkRecoveryServiceProvider).onConnectivityRestored;
});

final notificationsForegroundSyncActionProvider =
    Provider<ForegroundSyncAction>((ref) {
      return () async {
        await ref
            .read(notificationsRealtimeSessionProvider.notifier)
            .syncAfterForegroundGap();
      };
    });

final profileForegroundSyncActionProvider = Provider<ForegroundSyncAction>((
  ref,
) {
  return () async {
    // Re-runs currentUserProfileProvider's stale-while-revalidate read so
    // server-side profile changes (provider approval, verification results)
    // surface on resume/push-open without waiting out the cache TTL.
    revalidateCurrentUserProfile(ref);
  };
});

final inboxForegroundSyncActionProvider = Provider<ForegroundSyncAction>((ref) {
  return () async {
    try {
      await ref.read(inboxStateNotifierProvider.future);
    } catch (_) {
      // Recovery should still try an explicit foreground-gap sync even if the
      // initial inbox bootstrap previously failed.
    }
    await ref
        .read(inboxStateNotifierProvider.notifier)
        .syncAfterForegroundGap();
  };
});

final activeChatForegroundSyncActionProvider =
    Provider<ActiveChatForegroundSyncAction>((ref) {
      return ({Map<String, String>? pushData}) async {
        final currentOpenChat = ref.read(currentOpenChatNotifierProvider);
        final targetArgs = _chatArgsForSync(
          currentOpenChat: currentOpenChat,
          pushData: pushData,
        );
        if (targetArgs == null) {
          return;
        }
        await ref
            .read(
              chatSessionNotifierProvider(
                chatSessionFamilyKey(targetArgs),
              ).notifier,
            )
            .syncAfterForegroundGap();
      };
    });

final foregroundSyncCoordinatorProvider = Provider<ForegroundSyncCoordinator>((
  ref,
) {
  final coordinator = ForegroundSyncCoordinator(ref);
  ref.onDispose(coordinator.dispose);
  return coordinator;
});

class ForegroundSyncCoordinator {
  ForegroundSyncCoordinator(this._ref) {
    _connectivityRestoredSub = _ref
        .read(foregroundSyncConnectivityRestoredProvider)
        .listen((_) {
          unawaited(
            requestForegroundSync(
              reason: ForegroundSyncReason.connectivityRestore,
            ),
          );
        });
  }

  static const Duration _resumeThrottleWindow = Duration(seconds: 15);
  static const Duration _authReadyTimeout = Duration(seconds: 12);

  final Ref _ref;

  StreamSubscription<void>? _connectivityRestoredSub;
  DateTime? _lastNonPushSyncAt;
  Future<void>? _inFlightSync;
  bool _disposed = false;

  Future<void> requestForegroundSync({
    required ForegroundSyncReason reason,
    Map<String, String>? pushData,
  }) async {
    if (_disposed) {
      return;
    }
    final force = reason == ForegroundSyncReason.pushOpen;
    if (!force && !_shouldRunNonPushSync()) {
      return;
    }
    if (_inFlightSync != null) {
      return _inFlightSync!;
    }

    final completer = Completer<void>();
    _inFlightSync = completer.future;
    try {
      final isReady = await _waitForAuthenticatedSession();
      if (!isReady || _disposed) {
        return;
      }
      if (!force) {
        _lastNonPushSyncAt = _now();
      }
      await _runSyncBundle(pushData: pushData);
    } finally {
      completer.complete();
      _inFlightSync = null;
    }
  }

  void dispose() {
    _disposed = true;
    _connectivityRestoredSub?.cancel();
    _connectivityRestoredSub = null;
  }

  Future<void> _runSyncBundle({Map<String, String>? pushData}) async {
    await _runSyncStep(
      'profile',
      () => _ref.read(profileForegroundSyncActionProvider).call(),
    );
    if (_disposed) return;
    await _runSyncStep(
      'notifications',
      () => _ref.read(notificationsForegroundSyncActionProvider).call(),
    );
    if (_disposed) return;
    await _runSyncStep(
      'inbox',
      () => _ref.read(inboxForegroundSyncActionProvider).call(),
    );
    if (_disposed) return;
    await _runSyncStep(
      'chat',
      () => _ref
          .read(activeChatForegroundSyncActionProvider)
          .call(pushData: pushData),
    );
  }

  Future<void> _runSyncStep(
    String label,
    Future<void> Function() action,
  ) async {
    try {
      await action();
    } catch (e) {
      if (kDebugMode) {
        debugPrint('[ForegroundSync] $label sync failed: $e');
      }
    }
  }

  bool _shouldRunNonPushSync() {
    final last = _lastNonPushSyncAt;
    if (last == null) {
      return true;
    }
    return _now().difference(last) >= _resumeThrottleWindow;
  }

  Future<bool> _waitForAuthenticatedSession() async {
    final currentAuth = _ref
        .read(authStateProvider)
        .whenOrNull(data: (AuthState auth) => auth);
    if (_isAuthenticated(currentAuth)) {
      return true;
    }

    try {
      final auth = await _ref
          .read(authStateProvider.future)
          .timeout(_authReadyTimeout);
      return _isAuthenticated(auth);
    } on TimeoutException {
      if (kDebugMode) {
        debugPrint('[ForegroundSync] auth readiness timed out');
      }
      return false;
    } catch (e) {
      if (kDebugMode) {
        debugPrint('[ForegroundSync] auth readiness error: $e');
      }
      return false;
    }
  }

  bool _isAuthenticated(AuthState? auth) {
    return auth != null &&
        auth.status == AuthStatus.authenticated &&
        (auth.user?.id.trim().isNotEmpty ?? false);
  }

  DateTime _now() => _ref.read(foregroundSyncClockProvider).call();
}

ChatRouteArgs? _chatArgsForSync({
  required CurrentOpenChat currentOpenChat,
  Map<String, String>? pushData,
}) {
  final currentConversationId = sanitizeRouteId(currentOpenChat.conversationId);
  final currentOtherUserId = sanitizeRouteId(currentOpenChat.otherUserId);
  if (currentConversationId != null || currentOtherUserId != null) {
    return ChatRouteArgs(
      conversationId: currentConversationId,
      otherUserId: currentOtherUserId,
    );
  }

  if (pushData == null || pushData.isEmpty) {
    return null;
  }
  final type = (pushData['type'] ?? pushData['notification_type'] ?? '')
      .toLowerCase();
  if (type != 'chat' && type != 'message') {
    return null;
  }
  final conversationId = sanitizeRouteId(
    pushData['conversation_id'] ?? pushData['conversationId'],
  );
  final otherUserId = sanitizeRouteId(
    pushData['userId'] ?? pushData['sender_id'] ?? pushData['senderId'],
  );
  if (conversationId == null && otherUserId == null) {
    return null;
  }
  return ChatRouteArgs(
    conversationId: conversationId,
    otherUserId: otherUserId,
    hintDisplayName: pushData['userName'] ?? pushData['actor_display_name'],
    hintAvatarUrl: pushData['userAvatar'] ?? pushData['actor_avatar_url'],
  );
}
