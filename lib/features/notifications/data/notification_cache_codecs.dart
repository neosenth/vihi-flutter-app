import 'dart:convert';

import 'package:vihi_api/notification/v1/notification.pb.dart' as notification;

String encodeNotificationForCache(
  notification.NotificationThread notification,
) {
  return base64Encode(notification.writeToBuffer());
}

notification.NotificationThread decodeNotificationFromCache(String encoded) {
  return notification.NotificationThread.fromBuffer(base64Decode(encoded));
}
