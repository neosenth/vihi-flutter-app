import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/cache/app_media_cache_manager.dart';
import '../../core/cache/hls_url_resolver.dart';
import '../../core/cache/sqlite_api_cache_service.dart';
import '../../core/db/app_database.dart';
import '../../core/l10n/locale_provider.dart';
import '../../core/network/media_token_provider.dart';
import '../../core/services/background_media_queue.dart';
import '../../core/services/notification_service.dart';
import '../../core/services/telemetry_service.dart';
import '../../core/storage/auth_storage.dart';
import '../../core/storage/inbox_cache_preferences.dart';
import '../../features/alerts/presentation/providers/notification_providers.dart';
import '../../features/auth/data/repositories/auth_repository.dart';
import '../../features/auth/presentation/providers/auth_provider.dart';
import '../../features/chat/presentation/providers/chat_providers.dart';
import '../../features/chat/presentation/providers/in_app_chat_notification_provider.dart';
import '../../features/chat/presentation/providers/inbox_state_notifier.dart';
import '../../features/chat/presentation/providers/presence_store.dart';
import 'auth_state_provider.dart';

enum LogoutReason { userInitiated, refreshFailure }

class SessionTeardownNotifier extends Notifier<bool> {
  Completer<void>? _logoutCompleter;

  @override
  bool build() => false;

  Future<void> logout({
    required LogoutReason reason,
    bool attemptRemoteRevoke = true,
  }) async {
    if (_logoutCompleter != null) {
      return;
    }

    final completer = Completer<void>();
    _logoutCompleter = completer;
    state = true;

    try {
      if (reason == LogoutReason.userInitiated && attemptRemoteRevoke) {
        await _runStep('remote logout failed', () async {
          await ref.read(authRepositoryProvider).logout();
        });
      }

      await _runStep('secure storage clear failed', () async {
        await ref.read(authStorageProvider).clearAll();
      });

      await _runStep('sqlite api cache clear failed', () async {
        await ref.read(sqliteApiCacheServiceProvider).clearAll();
      });

      await _runStep('drift data wipe failed', () async {
        final db = ref.read(appDatabaseProvider);
        await db.featureCacheDao.clearAll();
        await db.offlineActionsDao.clearActions();
        await db.preferencesDao.clearAll();
      });

      await _runStep('media file cache clear failed', () async {
        await AppMediaCacheManager.instance.emptyCache();
      });

      await _runStep('hls cache clear failed', () async {
        await clearHlsCache();
      });

      await _runStep('inbox snapshot clear failed', () async {
        await InboxCachePreferences.clearAll();
      });

      await _runStep('media token clear failed', () async {
        ref.read(mediaTokenProvider.notifier).clear();
      });

      await _runStep('notification reset failed', () async {
        await NotificationService().resetForLogout();
      });

      await _runStep('google sign out failed', () async {
        await ref.read(googleSignInProvider).signOut();
      });

      await _runStep('sms otp autofill reset failed', () async {
        ref.read(smsOtpAutofillProvider.notifier).setOtp(null);
      });

      await _runStep('chat messages reset failed', () async {
        ref.read(chatMessagesCacheProvider.notifier).clearAll();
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

      await _runStep('alerts reset failed', () async {
        ref.read(alertsNotifierProvider.notifier).reset();
      });

      await _runStep('background media queue reset failed', () async {
        await BackgroundMediaQueue.instance.reset(cancelActive: true);
      });

      await _runStep('locale reset failed', () async {
        ref.read(localeProvider.notifier).resetToDefault();
      });
    } finally {
      ref.read(authStateProvider.notifier).setUnauthenticated();
      state = false;
      completer.complete();
      _logoutCompleter = null;
    }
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

final sessionTeardownProvider = NotifierProvider<SessionTeardownNotifier, bool>(
  SessionTeardownNotifier.new,
);
