import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vihi_api/chat/v1/chat.pb.dart' as chatpb;

import '../../../../core/router/chat_route_args.dart';
import '../../../../shared/providers/auth_state_provider.dart';
import '../../data/repositories/chat_repository.dart';
import '../../domain/chat_participant_helpers.dart';
import '../../domain/chat_user_display.dart';
import '../../domain/entities/peer_profile.dart';
import '../providers/inbox_state_notifier.dart';

/// Key for [chatPeerResolverProvider] family.
///
/// Two keys are equal when they refer to the same conversation or user,
/// regardless of which hints were provided (hints don't affect cache identity).
class ChatPeerResolverKey {
  final String? conversationId;
  final String? otherUserId;

  /// Non-authoritative display name hint — used to seed the UI optimistically.
  final String? hintDisplayName;

  /// Non-authoritative avatar hint.
  final String? hintAvatarUrl;

  const ChatPeerResolverKey({
    this.conversationId,
    this.otherUserId,
    this.hintDisplayName,
    this.hintAvatarUrl,
  }) : assert(
          conversationId != null || otherUserId != null,
          'ChatPeerResolverKey requires at least one of conversationId or otherUserId',
        );

  /// Equality is based only on the authoritative identifiers —
  /// hints are not part of the cache key.
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ChatPeerResolverKey &&
          runtimeType == other.runtimeType &&
          conversationId == other.conversationId &&
          otherUserId == other.otherUserId;

  @override
  int get hashCode => Object.hash(conversationId, otherUserId);

  @override
  String toString() =>
      'ChatPeerResolverKey(convId: $conversationId, uid: $otherUserId)';

  factory ChatPeerResolverKey.fromArgs(ChatRouteArgs args) =>
      ChatPeerResolverKey(
        conversationId: args.conversationId,
        otherUserId: args.otherUserId,
        hintDisplayName: args.hintDisplayName,
        hintAvatarUrl: args.hintAvatarUrl,
      );
}

PeerProfile _profileFromParticipant(chatpb.Participant p) {
  return PeerProfile(
    userId: p.userId,
    displayName: chatUserDisplayNameFromParticipant(p),
    avatarUrl: p.avatarUrl.isNotEmpty ? p.avatarUrl : null,
  );
}

/// Provider family that resolves [PeerProfile] for the other participant in a
/// direct chat conversation.
///
/// **Resolution waterfall** (stops at first success):
/// 1. Inbox state lookup by conversationId (in-memory, no network).
/// 2. [ChatRepository.getOrCreateConversation] by otherUserId (API call).
/// 3. If a hinf was provided but steps 1-2 failed, the hint is returned as-is.
///
/// Step 3a (GetConversation RPC) will be activated once the backend ships Phase 5.1.
///
/// **Error contract:** if all steps fail and no hint was provided, the provider
/// throws. Callers must show an error UI — never fall back to a synthetic name.
final chatPeerResolverProvider =
    FutureProvider.autoDispose.family<PeerProfile, ChatPeerResolverKey>(
      (ref, key) async {
        final hint = key.hintDisplayName?.trim();
        final currentUserId =
            ref.read(authStateProvider).whenOrNull(data: (s) => s.user?.id) ??
            '';

        // Step 1: Inbox state lookup (synchronous, in-memory).
        final inboxState =
            ref.read(inboxStateNotifierProvider).whenOrNull(data: (v) => v);
        if (inboxState != null) {
          final convId = key.conversationId;
          if (convId != null && convId.isNotEmpty) {
            final allConvs = [
              ...?inboxState.baseConversations,
              ...inboxState.streamDiscoveredConversations.values,
            ];
            for (final c in allConvs) {
              if (c.id == convId) {
                final peer = otherParticipantForDirectChat(
                  currentUserId,
                  c.participants,
                );
                if (peer != null) return _profileFromParticipant(peer);
              }
            }
          }
        }

        // Step 2: Network resolution.
        final repo = ref.read(chatRepositoryProvider);

        // 2a. GetConversation(conversationId) RPC
        final convIdNullable = key.conversationId?.trim();
        if (convIdNullable != null && convIdNullable.isNotEmpty) {
          final result = await repo.getConversation(convIdNullable);
          if (result.isSuccess && result.data != null) {
            final conv = result.data!.conversation;
            final peer = otherParticipantForDirectChat(
              currentUserId,
              conv.participants,
            );
            if (peer != null) return _profileFromParticipant(peer);
          }
        }

        // 2b. Fallback: GetOrCreateConversation(otherUserId) when we have a userId but no convId (or getConv failed).
        final otherUserId = key.otherUserId?.trim();
        if (otherUserId != null && otherUserId.isNotEmpty) {
          final result = await repo.getOrCreateConversation(otherUserId);
          if (result.isSuccess && result.data != null) {
            final conv = result.data!.conversation;
            final peer = otherParticipantForDirectChat(
              currentUserId,
              conv.participants,
            );
            if (peer != null) return _profileFromParticipant(peer);
          }
        }

        // Step 3: Fall back to hint if provided (better than an error for UX).
        if (hint != null && hint.isNotEmpty) {
          return PeerProfile(
            userId: key.otherUserId ?? '',
            displayName: hint,
            avatarUrl: key.hintAvatarUrl,
          );
        }

        // All steps failed — no synthetic fallback.
        throw Exception('Could not resolve peer profile');
      },
    );
