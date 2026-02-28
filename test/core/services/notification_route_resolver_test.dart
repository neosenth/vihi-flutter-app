import 'package:flutter_test/flutter_test.dart';
import 'package:vihi/core/services/notification_route_resolver.dart';

void main() {
  group('resolveNotificationRoute', () {
    test('returns null for empty payload', () {
      expect(resolveNotificationRoute({}), isNull);
    });

    test('builds chat route with query params when provided', () {
      final route = resolveNotificationRoute({
        'type': 'chat',
        'userId': 'u123',
        'userName': 'Alice',
        'userAvatar': 'https://example.com/avatar.jpg',
      });

      expect(
        route,
        '/chat/u123?userName=Alice&userAvatar=https%3A%2F%2Fexample.com%2Favatar.jpg',
      );
    });

    test('supports message payload with sender_id fallback', () {
      final route = resolveNotificationRoute({
        'type': 'message',
        'sender_id': 'sender-77',
      });

      expect(route, '/chat/sender-77');
    });

    test('supports notification_type alias and lowercase view_profile', () {
      final route = resolveNotificationRoute({
        'notification_type': 'view_profile',
        'userId': 'u88',
      });

      expect(route, '/viewProfile/u88');
    });

    test('returns null for unknown type', () {
      final route = resolveNotificationRoute({
        'type': 'unknown_event',
        'userId': 'u1',
      });

      expect(route, isNull);
    });

    test('returns null for malformed userId values', () {
      final route = resolveNotificationRoute({
        'type': 'chat',
        'userId': '../etc/passwd',
      });

      expect(route, isNull);
    });
  });
}
