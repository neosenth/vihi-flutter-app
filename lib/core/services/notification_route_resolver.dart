import '../router/app_routes.dart';
import '../util/route_id_sanitizer.dart';

String? resolveNotificationRoute(Map<String, String> data) {
  if (data.isEmpty) return null;

  final type = (data['type'] ?? data['notification_type'] ?? '').toLowerCase();
  switch (type) {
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
    case 'view_profile':
    case 'viewprofile':
    case 'profile':
      final userId = sanitizeRouteId(data['userId']);
      if (userId == null) return null;
      return AppRoutes.viewProfileWithUser(userId);
    default:
      return null;
  }
}
