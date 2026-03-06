import 'package:fixnum/fixnum.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vihi/features/alerts/data/notification_cache_codecs.dart';
import 'package:vihi_api/notification/v1/notification.pb.dart' as notif;

void main() {
  test('notification cache codec round-trip keeps core fields', () {
    final original = notif.Notification(
      id: 'n-1',
      title: 'Title',
      body: 'Body',
      isRead: false,
      data: {'video_id': 'v-1'},
      type: notif.NotificationType.NOTIFICATION_TYPE_LIKE,
      createdAt: Int64(1700000000),
    );

    final decoded = decodeNotificationFromCache(
      encodeNotificationForCache(original),
    );
    expect(decoded.id, original.id);
    expect(decoded.title, original.title);
    expect(decoded.type, original.type);
    expect(decoded.data['video_id'], 'v-1');
  });
}
