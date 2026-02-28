import '../router/app_routes.dart';
import '../util/route_id_sanitizer.dart';

String? resolveNotificationRoute(Map<String, String> data) {
  if (data.isEmpty) return null;

  final type = (data['type'] ?? data['notification_type'] ?? '').toLowerCase();
  switch (type) {
    case 'chat':
      final userId = sanitizeRouteId(data['userId']);
      if (userId == null) return null;
      final userName = data['userName'];
      final userAvatar = data['userAvatar'];
      String path = AppRoutes.chatWithUser(userId);
      if (userName != null || userAvatar != null) {
        final params = <String, String>{};
        if (userName != null) params['userName'] = userName;
        if (userAvatar != null) params['userAvatar'] = userAvatar;
        path = '$path?${Uri(queryParameters: params).query}';
      }
      return path;
    case 'message':
      final chatUserId = sanitizeRouteId(
        data['userId'] ?? data['sender_id'] ?? data['senderId'],
      );
      if (chatUserId == null) return null;
      return AppRoutes.chatWithUser(chatUserId);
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
