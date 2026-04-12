/// Typed route arguments for navigating to [ChatScreen].
///
/// [conversationId] and [otherUserId] are the authoritative identifiers.
/// [hintDisplayName] and [hintAvatarUrl] are **non-authoritative** optimistic hints —
/// they may be shown immediately while [ChatPeerResolverNotifier] resolves the real peer,
/// but are never used as the final source of truth.
///
/// Usage:
/// ```dart
/// context.push(AppRoutes.chat, extra: ChatRouteArgs(
///   conversationId: conv.id,
///   hintDisplayName: peerName,
///   hintAvatarUrl: peerAvatar,
/// ));
/// ```
class ChatRouteArgs {
  /// Authoritative conversation ID. Set when navigating from inbox.
  final String? conversationId;

  /// Authoritative peer user ID. Set when navigating from profile or alerts that
  /// only have a userId (no conversationId yet).
  final String? otherUserId;

  /// Non-authoritative display name hint (e.g. from inbox row).
  /// Used to seed the AppBar optimistically while the resolver fetches the real peer.
  final String? hintDisplayName;

  /// Non-authoritative avatar URL hint (e.g. from inbox row).
  final String? hintAvatarUrl;

  /// When set (e.g. from "Share to ViHi chat"), send one CONTENT_SHARE message on load.
  final String? shareContentId;

  /// When set, send one PROFILE_SHARE message on load.
  final String? shareProfileUserId;

  /// When set (from gig flow), enables gig actions: Cancel hiring, Complete gig.
  final String? gigId;

  const ChatRouteArgs({
    this.conversationId,
    this.otherUserId,
    this.hintDisplayName,
    this.hintAvatarUrl,
    this.shareContentId,
    this.shareProfileUserId,
    this.gigId,
  }) : assert(
         conversationId != null || otherUserId != null,
         'ChatRouteArgs requires at least one of conversationId or otherUserId',
       );

  @override
  String toString() =>
      'ChatRouteArgs('
      'conversationId: $conversationId, '
      'otherUserId: $otherUserId, '
      'hintDisplayName: $hintDisplayName, '
      'shareContentId: $shareContentId, '
      'shareProfileUserId: $shareProfileUserId'
      ')';
}
