import '../router/app_routes.dart';
import '../util/route_id_sanitizer.dart';

String? resolveNotificationRoute(Map<String, String> data) {
  if (data.isEmpty) return null;

  final type = _firstNonEmpty(
    data['type'],
    data['notification_type'],
    data['kind'],
    data['notification_kind'],
  ).toLowerCase();
  final deepLinkRoute = _routeFromDeepLink(
    _firstNonEmpty(
      data['action_deep_link'],
      data['actionDeepLink'],
      data['deep_link'],
      data['deepLink'],
    ),
  );
  if (deepLinkRoute == AppRoutes.identityVerification ||
      data['route'] == 'identity_verification') {
    return AppRoutes.identityVerification;
  }
  switch (type) {
    case 'selfie_verification':
    case 'identity_verification':
    case 'verification_selfie_verified':
    case 'verification_selfie_failed':
      return AppRoutes.identityVerification;
    case 'chat':
    case 'message':
    case 'smart_message':
      final userId = sanitizeRouteId(data['userId']);
      final senderId = sanitizeRouteId(data['sender_id'] ?? data['senderId']);
      final routeUserId = userId ?? senderId;
      if (routeUserId == null) return null;
      final userName = data['userName'] ?? data['actor_display_name'];
      final userAvatar = data['userAvatar'] ?? data['actor_avatar_url'];
      final conversationId = sanitizeRouteId(
        data['conversation_id'] ?? data['conversationId'],
      );
      String path = AppRoutes.chatWithUser(routeUserId);
      final params = <String, String>{};
      if (userName != null) params['userName'] = userName;
      if (userAvatar != null) params['userAvatar'] = userAvatar;
      if (conversationId != null) params['conversationId'] = conversationId;
      if (params.isNotEmpty) {
        path = '$path?${Uri(queryParameters: params).query}';
      }
      return path;
    case 'follow':
    case 'follow_received':
      final profileUserId =
          sanitizeRouteId(
            _firstNonEmpty(
              data['actor_id'],
              data['actorId'],
              data['follower_id'],
              data['followerId'],
              data['userId'],
            ),
          ) ??
          _profileUserIdFromDeepLink(
            _firstNonEmpty(
              data['action_deep_link'],
              data['actionDeepLink'],
              data['deep_link'],
              data['deepLink'],
            ),
          );
      if (profileUserId == null) {
        return AppRoutes.notifications;
      }
      return AppRoutes.viewProfileWithUser(profileUserId);
    case 'new_quote':
    case 'quote_accepted':
    case 'quote_rejected':
    case 'quota_refunded':
      final quoteId =
          sanitizeRouteId(_firstNonEmpty(data['quote_id'], data['quoteId'])) ??
          _quoteIdFromDeepLink(
            _firstNonEmpty(
              data['action_deep_link'],
              data['actionDeepLink'],
              data['deep_link'],
              data['deepLink'],
            ),
          );
      if (quoteId == null) {
        return AppRoutes.notifications;
      }
      return AppRoutes.viewQuoteWith(quoteId);
    default:
      return deepLinkRoute ?? AppRoutes.notifications;
  }
}

String _firstNonEmpty(String? a, [String? b, String? c, String? d, String? e]) {
  for (final candidate in [a, b, c, d, e]) {
    final value = candidate?.trim() ?? '';
    if (value.isNotEmpty) {
      return value;
    }
  }
  return '';
}

String? _profileUserIdFromDeepLink(String? rawLink) {
  final link = rawLink?.trim();
  if (link == null || link.isEmpty) return null;

  final uri = Uri.tryParse(link);
  if (uri == null || uri.scheme != 'vihi' || uri.host != 'profile') {
    return null;
  }

  return sanitizeRouteId(
    uri.pathSegments.isEmpty ? null : uri.pathSegments.last,
  );
}

String? _quoteIdFromDeepLink(String? rawLink) {
  final link = rawLink?.trim();
  if (link == null || link.isEmpty) return null;

  final uri = Uri.tryParse(link);
  if (uri == null || uri.scheme != 'vihi' || uri.host != 'quote') {
    return null;
  }

  return sanitizeRouteId(
    uri.pathSegments.isEmpty ? null : uri.pathSegments.last,
  );
}

String? _routeFromDeepLink(String? rawLink) {
  final link = rawLink?.trim();
  if (link == null || link.isEmpty) return null;

  final uri = Uri.tryParse(link);
  if (uri == null || uri.scheme != 'vihi') return null;
  if (uri.host == 'settings' &&
      uri.pathSegments.length == 1 &&
      uri.pathSegments.first == 'identity-verification') {
    return AppRoutes.identityVerification;
  }
  return null;
}
