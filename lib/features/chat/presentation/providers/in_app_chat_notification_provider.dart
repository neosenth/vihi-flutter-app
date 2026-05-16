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
  final Object? _ownerToken;

  const CurrentOpenChat({
    this.conversationId,
    this.otherUserId,
    Object? ownerToken,
  }) : _ownerToken = ownerToken;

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

  void setOpenChat({
    String? conversationId,
    String? otherUserId,
    Object? ownerToken,
  }) {
    if (!ref.mounted) return;
    state = CurrentOpenChat(
      conversationId: _normalizeChatId(conversationId),
      otherUserId: _normalizeChatId(otherUserId),
      ownerToken: ownerToken,
    );
  }

  void clear() {
    if (!ref.mounted || (state.isNone && state._ownerToken == null)) return;
    state = const CurrentOpenChat();
  }

  void clearIfOpenedBy(Object ownerToken) {
    if (!ref.mounted || !identical(state._ownerToken, ownerToken)) return;
    clear();
  }
}

String? _normalizeChatId(String? value) {
  final trimmed = value?.trim() ?? '';
  return trimmed.isEmpty ? null : trimmed;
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
