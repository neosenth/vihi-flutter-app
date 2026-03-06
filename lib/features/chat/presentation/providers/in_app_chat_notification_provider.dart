import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// App lifecycle state; updated by VihiApp.didChangeAppLifecycleState. Banner only shows when resumed.
final appLifecycleStateProvider =
    NotifierProvider<AppLifecycleNotifier, AppLifecycleState>(
      AppLifecycleNotifier.new,
    );

class AppLifecycleNotifier extends Notifier<AppLifecycleState> {
  @override
  AppLifecycleState build() => AppLifecycleState.resumed;

  void updateState(AppLifecycleState newState) {
    state = newState;
  }
}

/// Which chat is currently open (if any). Used to avoid showing in-app banner for that chat.
class CurrentOpenChat {
  final String? conversationId;
  final String? otherUserId;

  const CurrentOpenChat({this.conversationId, this.otherUserId});

  bool get isNone =>
      (conversationId == null || conversationId!.isEmpty) &&
      (otherUserId == null || otherUserId!.isEmpty);
}

/// Pending in-app chat notification (single item; last message wins).
class PendingInAppChatNotification {
  final String conversationId;
  final String senderId;
  final String contentPreview;
  final String senderName;

  const PendingInAppChatNotification({
    required this.conversationId,
    required this.senderId,
    required this.contentPreview,
    required this.senderName,
  });
}

/// Tracks which chat screen is currently open so we don't show banner for that conversation.
final currentOpenChatNotifierProvider =
    NotifierProvider<CurrentOpenChatNotifier, CurrentOpenChat>(
      CurrentOpenChatNotifier.new,
    );

class CurrentOpenChatNotifier extends Notifier<CurrentOpenChat> {
  @override
  CurrentOpenChat build() => const CurrentOpenChat();

  void setOpenChat({String? conversationId, String? otherUserId}) {
    state = CurrentOpenChat(
      conversationId: conversationId,
      otherUserId: otherUserId,
    );
  }

  void clear() {
    state = const CurrentOpenChat();
  }
}

/// Pending in-app notification to show (banner). Cleared on tap or dismiss.
final inAppChatNotificationNotifierProvider =
    NotifierProvider<
      InAppChatNotificationNotifier,
      PendingInAppChatNotification?
    >(InAppChatNotificationNotifier.new);

class InAppChatNotificationNotifier
    extends Notifier<PendingInAppChatNotification?> {
  @override
  PendingInAppChatNotification? build() => null;

  void setPending(PendingInAppChatNotification notification) {
    state = notification;
  }

  void clear() {
    state = null;
  }
}
