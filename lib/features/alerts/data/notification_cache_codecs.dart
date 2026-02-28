import 'dart:convert';

import 'package:vihi_api/notification/v1/notification.pb.dart' as notif;

String encodeNotificationForCache(notif.Notification notification) {
  return base64Encode(notification.writeToBuffer());
}

notif.Notification decodeNotificationFromCache(String encoded) {
  return notif.Notification.fromBuffer(base64Decode(encoded));
}
