import 'dart:convert';

import 'package:vihi_api/content/v1/content.pb.dart' as contentv1;
import 'package:vihi_api/gig/v1/gig.pb.dart' as gigv1;
import 'package:vihi_api/notification/v1/notification.pb.dart' as notification;
import 'package:vihi_api/user/v1/user.pb.dart' as userv1;

String encodeNotificationForCache(
  notification.NotificationThread notification,
) {
  return base64Encode(notification.writeToBuffer());
}

notification.NotificationThread decodeNotificationFromCache(String encoded) {
  return notification.NotificationThread.fromBuffer(base64Decode(encoded));
}

String encodeQuoteNotificationViewForCache(gigv1.QuoteNotificationView view) {
  return base64Encode(view.writeToBuffer());
}

gigv1.QuoteNotificationView decodeQuoteNotificationViewFromCache(
  String encoded,
) {
  return gigv1.QuoteNotificationView.fromBuffer(base64Decode(encoded));
}

String encodeNotificationActorViewForCache(userv1.NotificationActorView view) {
  return base64Encode(view.writeToBuffer());
}

userv1.NotificationActorView decodeNotificationActorViewFromCache(
  String encoded,
) {
  return userv1.NotificationActorView.fromBuffer(base64Decode(encoded));
}

String encodeNotificationContentViewForCache(
  contentv1.NotificationContentView view,
) {
  return base64Encode(view.writeToBuffer());
}

contentv1.NotificationContentView decodeNotificationContentViewFromCache(
  String encoded,
) {
  return contentv1.NotificationContentView.fromBuffer(base64Decode(encoded));
}
