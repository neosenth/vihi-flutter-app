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

    test(
      'prefers conversationId query param for chat payloads when present',
      () {
        final route = resolveNotificationRoute({
          'type': 'chat',
          'userId': 'u123',
          'conversation_id': 'c456',
        });

        expect(route, '/chat/u123?conversationId=c456');
      },
    );

    test('supports message payload with sender_id fallback', () {
      final route = resolveNotificationRoute({
        'type': 'message',
        'sender_id': 'sender-77',
      });

      expect(route, '/chat/sender-77');
    });

    test('supports smart_message payload as chat route', () {
      final route = resolveNotificationRoute({
        'type': 'smart_message',
        'sender_id': 'sender-77',
        'conversation_id': 'conv-9',
      });

      expect(route, '/chat/sender-77?conversationId=conv-9');
    });

    test('routes follow payloads to the follower profile', () {
      final route = resolveNotificationRoute({
        'type': 'follow',
        'follower_id': 'user-42',
      });

      expect(route, '/viewProfile/user-42');
    });

    test('routes follow_received payloads via profile deep link', () {
      final route = resolveNotificationRoute({
        'notification_kind': 'follow_received',
        'action_deep_link': 'vihi://profile/user-99',
      });

      expect(route, '/viewProfile/user-99');
    });

    test('routes notification_type alias payloads to notifications page', () {
      final route = resolveNotificationRoute({
        'notification_type': 'view_profile',
        'userId': 'u88',
      });

      expect(route, '/notifications');
    });

    test('routes unknown notification types to notifications page', () {
      final route = resolveNotificationRoute({
        'type': 'unknown_event',
        'userId': 'u1',
      });

      expect(route, '/notifications');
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
