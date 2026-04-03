import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/cache/app_media_cache_manager.dart';
import '../../core/cache/hls_preload_coordinator.dart';
import '../../core/cache/hls_proxy_cache.dart';
import '../../core/cache/sqlite_api_cache_service.dart';
import '../../core/db/app_database.dart';
import '../../core/l10n/locale_provider.dart';
import '../../core/network/action_queue_service.dart';
import '../../core/network/media_token_provider.dart';
import '../../core/network/sync_manager.dart';
import '../../core/services/background_media_queue.dart';
import '../../core/services/notification_service.dart';
import '../../core/services/telemetry_service.dart';
import '../../core/storage/auth_storage.dart';
import '../../core/storage/inbox_cache_preferences.dart';
import '../../features/ai_post_analysis/presentation/providers/ai_post_analysis_provider.dart';
import '../../features/notifications/presentation/providers/notification_providers.dart';
import '../../features/notifications/presentation/providers/notification_realtime_provider.dart';
import '../../features/auth/data/repositories/auth_repository.dart';
import '../../features/auth/presentation/providers/auth_provider.dart';
import '../../features/chat/presentation/providers/chat_providers.dart';
import '../../features/chat/presentation/providers/chat_outbox_provider.dart';
import '../../features/chat/presentation/providers/in_app_chat_notification_provider.dart';
import '../../features/chat/presentation/providers/inbox_state_notifier.dart';
import '../../features/chat/presentation/providers/presence_store.dart';
import '../../features/presence/presentation/providers/global_presence_providers.dart';
import '../../features/create_post/presentation/providers/create_post_draft_provider.dart';
import '../../features/create_post/presentation/providers/post_location_capture_provider.dart';
import '../../features/create_post/presentation/providers/video_export_provider.dart';
import '../../features/create_post/presentation/providers/video_post_provider.dart';
import '../../features/feed/presentation/providers/feed_providers.dart';
import '../../features/interaction/presentation/content_interaction_overrides.dart';
import '../../features/video_player/presentation/providers/global_video_player_pool_provider.dart';
import '../../features/video_player/presentation/providers/video_playback_preload_provider.dart';
import 'auth_state_provider.dart';

enum LogoutReason { userInitiated, refreshFailure }

enum SessionResetPhase {
  idle,
  remoteRevoke,
  quiescing,
  invalidating,
  wiping,
  reinitializing,
  finalizing,
}

class SessionResetState {
  const SessionResetState({
    this.phase = SessionResetPhase.idle,
    this.inProgress = false,
    this.epoch = 0,
  });

  final SessionResetPhase phase;
  final bool inProgress;
  final int epoch;

  SessionResetState copyWith({
    SessionResetPhase? phase,
    bool? inProgress,
    int? epoch,
  }) {
    return SessionResetState(
      phase: phase ?? this.phase,
      inProgress: inProgress ?? this.inProgress,
      epoch: epoch ?? this.epoch,
    );
  }
}

class SessionTeardownNotifier extends Notifier<SessionResetState> {
  Completer<void>? _logoutCompleter;

  @override
  SessionResetState build() => const SessionResetState();

  Future<void> logout({
    required LogoutReason reason,
    bool attemptRemoteRevoke = true,
  }) async {
    if (_logoutCompleter != null) {
      await _logoutCompleter!.future;
      return;
    }

    final completer = Completer<void>();
    _logoutCompleter = completer;
    state = state.copyWith(
      phase: SessionResetPhase.remoteRevoke,
      inProgress: true,
    );

    try {
      if (reason == LogoutReason.userInitiated && attemptRemoteRevoke) {
        await _runStep('remote logout failed', () async {
          await ref.read(authRepositoryProvider).logout();
        });
      }

      state = state.copyWith(phase: SessionResetPhase.quiescing);
      await _quiesceAuthenticatedProducers();

      state = state.copyWith(
        phase: SessionResetPhase.invalidating,
        epoch: state.epoch + 1,
      );

      state = state.copyWith(phase: SessionResetPhase.wiping);
      await _wipeLocalStateAndData();

      state = state.copyWith(phase: SessionResetPhase.reinitializing);
      await _runStep('hls proxy reinitialize failed', () async {
        await HlsProxyCache.instance.reset(restart: true);
      });

      state = state.copyWith(phase: SessionResetPhase.finalizing);
      ref.read(authStateProvider.notifier).setUnauthenticated();

      await _runStep('sync providers invalidate failed', () async {
        ref.invalidate(syncManagerProvider);
        ref.invalidate(actionQueueServiceProvider);
      });
    } finally {
      state = state.copyWith(phase: SessionResetPhase.idle, inProgress: false);
      completer.complete();
      _logoutCompleter = null;
    }
  }

  Future<void> _quiesceAuthenticatedProducers() async {
    await _runStep('chat stream dispose failed', () async {
      ref.invalidate(chatStreamConnectionProvider);
    });

    await _runStep('global presence dispose failed', () async {
      ref.invalidate(globalPresenceConnectionProvider);
      ref.invalidate(presenceDemandControllerProvider);
      ref.invalidate(activityStatusSettingsProvider);
    });

    await _runStep('sync manager dispose failed', () async {
      ref.invalidate(syncManagerProvider);
      ref.invalidate(actionQueueServiceProvider);
    });

    await _runStep('media token clear failed', () async {
      ref.read(mediaTokenProvider.notifier).clear();
    });

    await _runStep('feed reset failed', () async {
      ref.read(feedFeedNotifierProvider(FeedMode.forYou).notifier).reset();
      ref.read(feedFeedNotifierProvider(FeedMode.following).notifier).reset();
      ref.read(feedModeProvider.notifier).reset();
    });

    await _runStep('video interaction reset failed', () async {
      ref.read(contentInteractionOverridesProvider.notifier).clearAll();
    });

    await _runStep('video player pool reset failed', () async {
      await ref.read(globalVideoPlayerPoolProvider).reset();
    });

    await _runStep('video preload reset failed', () async {
      await ref
          .read(videoPlaybackPreloadServiceProvider)
          .reset(cancelCoordinator: true);
    });

    await _runStep('hls preload reset failed', () async {
      await ref.read(hlsPreloadCoordinatorProvider).reset(cancelInFlight: true);
    });

    await _runStep('hls proxy stop failed', () async {
      await HlsProxyCache.instance.reset(restart: false);
    });

    await _runStep('notification reset failed', () async {
      await NotificationService().resetForLogout();
    });

    await _runStep('google auth reset failed', () async {
      ref.read(googleAuthProvider.notifier).reset();
      await ref.read(googleSignInProvider).signOut();
    });

    await _runStep('phone auth reset failed', () async {
      ref.invalidate(phoneAuthProvider);
    });

    await _runStep('sms otp autofill reset failed', () async {
      ref.read(smsOtpAutofillProvider.notifier).setOtp(null);
    });

    await _runStep('chat messages reset failed', () async {
      ref.read(chatMessagesCacheProvider.notifier).clearAll();
    });

    await _runStep('chat outbox dispose failed', () async {
      ref.invalidate(chatOutboxServiceProvider);
    });

    await _runStep('inbox state reset failed', () async {
      ref.read(inboxStateNotifierProvider.notifier).reset();
    });

    await _runStep('current open chat reset failed', () async {
      ref.read(currentOpenChatNotifierProvider.notifier).clear();
    });

    await _runStep('in-app chat notification reset failed', () async {
      ref.read(inAppChatNotificationNotifierProvider.notifier).clear();
    });

    await _runStep('presence store reset failed', () async {
      ref.read(presenceStoreProvider.notifier).resetAll();
    });

    await _runStep('notifications reset failed', () async {
      ref.invalidate(notificationsRealtimeSessionProvider);
      ref.invalidate(notificationsNotifierProvider);
    });

    await _runStep('background media queue reset failed', () async {
      await BackgroundMediaQueue.instance.reset(cancelActive: true);
    });

    await _runStep('video post reset failed', () async {
      ref.read(videoPostProvider.notifier).reset();
    });

    await _runStep('video export reset failed', () async {
      ref.read(videoExportProvider.notifier).reset();
    });

    await _runStep('post location capture reset failed', () async {
      ref.read(postLocationCaptureProvider.notifier).reset();
    });

    await _runStep('ai post analysis reset failed', () async {
      ref.read(aiPostAnalysisProvider.notifier).reset();
    });

    await _runStep('create post draft reset failed', () async {
      await ref
          .read(createPostDraftProvider.notifier)
          .discardDraftAndCleanupEverything();
    });
  }

  Future<void> _wipeLocalStateAndData() async {
    await _runStep('secure storage clear failed', () async {
      await ref.read(authStorageProvider).clearAll();
    });

    await _runStep('sqlite api cache clear failed', () async {
      await ref.read(sqliteApiCacheServiceProvider).clearAll();
    });

    await _runStep('drift data wipe failed', () async {
      final db = ref.read(appDatabaseProvider);
      await db.featureCacheDao.clearAll();
      await db.chatOutboxDao.clearEntries();
      await db.offlineActionsDao.clearActions();
      await db.preferencesDao.clearAll();
    });

    await _runStep('media file cache clear failed', () async {
      await AppMediaCacheManager.instance.emptyCache();
    });

    await _runStep('hls cache clear failed', () async {
      await HlsProxyCache.instance.clear();
    });

    await _runStep('inbox snapshot clear failed', () async {
      await InboxCachePreferences.clearAll();
    });

    await _runStep('locale reset failed', () async {
      ref.read(localeProvider.notifier).resetToDefault();
    });
  }

  Future<void> _runStep(String reason, FutureOr<void> Function() action) async {
    try {
      await Future<void>.sync(action);
    } catch (error, stackTrace) {
      await TelemetryService.instance.recordNonFatal(
        error,
        stackTrace,
        reason: reason,
      );
    }
  }
}

final sessionTeardownProvider =
    NotifierProvider<SessionTeardownNotifier, SessionResetState>(
      SessionTeardownNotifier.new,
    );

final sessionTeardownInProgressProvider = Provider<bool>((ref) {
  return ref.watch(sessionTeardownProvider).inProgress;
});

final sessionTeardownEpochProvider = Provider<int>((ref) {
  return ref.watch(sessionTeardownProvider).epoch;
});
