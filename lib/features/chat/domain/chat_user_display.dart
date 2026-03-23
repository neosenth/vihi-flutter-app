import 'package:vihi_api/chat/v1/chat.pb.dart' as chatpb;

/// Returns the display name for a chat participant using the priority pipeline:
/// 1. Full name (firstName + lastName, trimmed)
/// 2. Username
/// 3. Truncated userId (first 8 chars + '…')
/// 4. [l10nFallback] string (e.g. AppLocalizations.of(context).chatUnknownUser)
///
/// This is the **single place** in the app where participant display names are built.
/// Never return an empty string — always produces at least the l10n fallback.
///
/// Usage:
/// ```dart
/// final name = chatUserDisplayName(
///   userId: participant.userId,
///   firstName: participant.firstName,
///   lastName: participant.lastName,
///   username: participant.username,
///   l10nFallback: () => AppLocalizations.of(context).chatUnknownUser,
/// );
/// ```
String chatUserDisplayName({
  required String userId,
  String firstName = '',
  String lastName = '',
  String username = '',
  String Function()? l10nFallback,
}) {
  // 1. Full name
  final first = firstName.trim();
  final last = lastName.trim();
  final full = [first, last].where((s) => s.isNotEmpty).join(' ').trim();
  if (full.isNotEmpty) return full;

  // 2. Username
  final uname = username.trim();
  if (uname.isNotEmpty) return uname;

  // 3. Truncated userId
  final uid = userId.trim();
  if (uid.isNotEmpty) {
    return uid.length > 12 ? '${uid.substring(0, 8)}…' : uid;
  }

  // 4. l10n fallback
  return l10nFallback?.call() ?? 'Unknown';
}

/// Convenience overload that accepts a [chatpb.Participant] proto directly.
String chatUserDisplayNameFromParticipant(
  chatpb.Participant participant, {
  String Function()? l10nFallback,
}) {
  return chatUserDisplayName(
    userId: participant.userId,
    firstName: participant.firstName,
    lastName: participant.lastName,
    username: participant.username,
    l10nFallback: l10nFallback,
  );
}
