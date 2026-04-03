import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app_shutdown_coordinator.dart';
import '../../features/chat/presentation/chat_stream_connection.dart';
import '../../features/chat/presentation/providers/chat_providers.dart';
import '../../features/notifications/presentation/providers/notification_realtime_provider.dart';
import '../../features/presence/presentation/global_presence_connection.dart';
import '../../features/presence/presentation/providers/global_presence_providers.dart';

class AppRealtimeSupervisor {
  const AppRealtimeSupervisor({
    required ChatStreamConnection? chatSession,
    required GlobalPresenceConnection? presenceSession,
    required NotificationsRealtimeSessionNotifier notificationsSession,
  }) : _chatSession = chatSession,
       _presenceSession = presenceSession,
       _notificationsSession = notificationsSession;

  final ChatStreamConnection? _chatSession;
  final GlobalPresenceConnection? _presenceSession;
  final NotificationsRealtimeSessionNotifier _notificationsSession;

  void onAppLifecycleChanged(AppLifecycleState state) {
    if (AppShutdownCoordinator.instance.isShuttingDown) {
      return;
    }
    switch (state) {
      case AppLifecycleState.inactive:
      case AppLifecycleState.paused:
      case AppLifecycleState.detached:
        _chatSession?.pause();
        _presenceSession?.pause();
        _notificationsSession.onAppPaused();
        break;
      case AppLifecycleState.resumed:
        _chatSession?.resume();
        _presenceSession?.resume();
        _notificationsSession.onAppResumed();
        break;
      default:
        break;
    }
  }

  void shutdown() {
    _chatSession?.dispose();
    _presenceSession?.dispose();
    _notificationsSession.shutdown();
  }
}

final appRealtimeSupervisorProvider = Provider<AppRealtimeSupervisor>((ref) {
  final chatSession = ref.watch(chatStreamConnectionProvider);
  final presenceSession = ref.watch(globalPresenceConnectionProvider);
  ref.watch(notificationsRealtimeSessionProvider);
  final notificationsSession = ref.read(
    notificationsRealtimeSessionProvider.notifier,
  );

  return AppRealtimeSupervisor(
    chatSession: chatSession,
    presenceSession: presenceSession,
    notificationsSession: notificationsSession,
  );
});
