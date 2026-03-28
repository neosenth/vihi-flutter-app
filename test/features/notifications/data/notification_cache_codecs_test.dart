import 'package:fixnum/fixnum.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vihi/features/notifications/data/notification_cache_codecs.dart';
import 'package:vihi_api/notification/v1/notification.pb.dart' as notification;

void main() {
  test('alert cache codec round-trip keeps core fields', () {
    final original = notification.NotificationThread(
      id: 'alert-1',
      sourceEventId: 'event-1',
      kind: notification.NotificationKind.NOTIFICATION_KIND_SOCIAL_LIKE,
      state: notification.NotificationState.NOTIFICATION_STATE_INFO,
      title: 'Title',
      body: 'Body',
      metadata: const {'video_id': 'v-1'},
      actor: notification.NotificationActor(
        userId: 'u-1',
        username: 'alice',
        displayName: 'Alice',
      ),
      target: notification.NotificationTarget(
        type:
            notification.NotificationTargetType.NOTIFICATION_TARGET_TYPE_VIDEO,
        id: 'v-1',
      ),
      createdAt: Int64(1700000000),
      updatedAt: Int64(1700000001),
    );

    final decoded = decodeNotificationFromCache(
      encodeNotificationForCache(original),
    );

    expect(decoded.id, original.id);
    expect(decoded.sourceEventId, original.sourceEventId);
    expect(decoded.title, original.title);
    expect(decoded.kind, original.kind);
    expect(decoded.metadata['video_id'], 'v-1');
    expect(decoded.actor.userId, 'u-1');
    expect(decoded.target.id, 'v-1');
  });
}
