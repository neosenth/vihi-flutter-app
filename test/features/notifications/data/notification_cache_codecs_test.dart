import 'package:fixnum/fixnum.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vihi/features/notifications/data/notification_cache_codecs.dart';
import 'package:vihi_api/notification/v1/notification.pb.dart' as notification;

void main() {
  test('alert cache codec round-trip keeps core fields', () {
    final original = notification.NotificationThread(
      id: 'alert-1',
      kind: notification.NotificationKind.NOTIFICATION_KIND_SOCIAL_LIKE,
      state: notification.NotificationState.NOTIFICATION_STATE_INFO,
      isRead: false,
      createdAt: Int64(1700000000),
      updatedAt: Int64(1700000001),
      presentation: notification.NotificationPresentation(
        messageKey: 'social_like',
        actorPreviews: [
          notification.NotificationActor(
            userId: 'u-1',
            username: 'alice',
            displayName: 'Alice Johnson',
          ),
        ],
        snippet: 'Nice work',
        groupedCount: 1,
        lastActivityAt: Int64(1700000001),
      ),
      media: notification.AlertMedia(
        thumbnailUrl: 'https://cdn.example.com/thumb.jpg',
      ),
      navigationTarget: notification.AlertNavigationTarget(
        routeType:
            notification.AlertRouteTargetType.ALERT_ROUTE_TARGET_TYPE_VIDEO,
        userId: 'u-1',
        contentId: 'v-1',
      ),
    );

    final decoded = decodeNotificationFromCache(
      encodeNotificationForCache(original),
    );

    expect(decoded.id, original.id);
    expect(decoded.kind, original.kind);
    expect(decoded.state, original.state);
    expect(decoded.presentation.messageKey, 'social_like');
    expect(decoded.presentation.actorPreviews.first.userId, 'u-1');
    expect(decoded.presentation.actorPreviews.first.username, 'alice');
    expect(decoded.media.thumbnailUrl, 'https://cdn.example.com/thumb.jpg');
    expect(decoded.navigationTarget.contentId, 'v-1');
  });
}
