import 'dart:convert';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:firebase_app_installations/firebase_app_installations.dart';

// Background handler must be top-level function
@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();
  debugPrint("Handling a background message: ${message.messageId}");
}

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();

  factory NotificationService() => _instance;

  NotificationService._internal();

  final FirebaseMessaging _messaging = FirebaseMessaging.instance;

  // Create a local notifications plugin instance
  final FlutterLocalNotificationsPlugin _flutterLocalNotificationsPlugin =
      FlutterLocalNotificationsPlugin();

  // Create a high importance channel
  static const AndroidNotificationChannel _channel = AndroidNotificationChannel(
    'high_importance_channel', // id
    'High Importance Notifications', // title
    description:
        'This channel is used for important notifications.', // description
    importance: Importance.max,
  );

  /// Callback to handle token updates (e.g. save to backend)
  Function(String)? onTokenRefresh;

  /// Pending message when app was opened from terminated state (tap on notification).
  RemoteMessage? _pendingInitialMessage;

  /// Called when user taps a notification (background/terminated). Register from app
  /// once GoRouter is available; use [message.data] to build path and call router.go().
  void Function(RemoteMessage)? _onNotificationTap;

  /// Called when user taps a local notification (foreground). Payload is JSON string of data map.
  void Function(String?)? _onLocalNotificationPayload;

  /// Register handler for notification taps. Call from app (e.g. VihiApp) when router is ready.
  /// [onTap] handles FCM notification tap (background/terminated).
  /// [onPayloadTap] handles local notification tap (foreground); receives JSON payload from [message.data].
  void setNavigationHandler(
    void Function(RemoteMessage) onTap, {
    void Function(String? payload)? onPayloadTap,
  }) {
    _onNotificationTap = onTap;
    _onLocalNotificationPayload = onPayloadTap;
    if (_pendingInitialMessage != null) {
      final message = _pendingInitialMessage!;
      _pendingInitialMessage = null;
      onTap(message);
    }
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      _onNotificationTap?.call(message);
    });
  }

  Future<void> initialize() async {
    // 0. Initialize Local Notifications
    await _flutterLocalNotificationsPlugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.createNotificationChannel(_channel);

    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const DarwinInitializationSettings initializationSettingsDarwin =
        DarwinInitializationSettings(
          requestAlertPermission:
              false, // Defer to Firebase Messaging's request
          requestBadgePermission: false,
          requestSoundPermission: false,
        );

    final InitializationSettings initializationSettings =
        InitializationSettings(
          android: initializationSettingsAndroid,
          iOS: initializationSettingsDarwin,
        );

    await _flutterLocalNotificationsPlugin.initialize(
      settings: initializationSettings,
      onDidReceiveNotificationResponse: (NotificationResponse response) {
        if (response.payload != null && response.payload!.isNotEmpty) {
          _onLocalNotificationPayload?.call(response.payload);
        }
      },
    );

    // 1. Initialize Firebase App (if not already handled in main, but good to handle)
    // Assuming Firebase.initializeApp() is called in main, but strictly for notifications setup:

    // 2. Request Permissions
    NotificationSettings settings = await _messaging.requestPermission(
      alert: true,
      announcement: false,
      badge: true,
      carPlay: false,
      criticalAlert: false,
      provisional: false,
      sound: true,
    );

    debugPrint('User granted permission: ${settings.authorizationStatus}');

    // Enable foreground notifications (Show banner even when app is open)
    await _messaging.setForegroundNotificationPresentationOptions(
      alert: true,
      badge: true,
      sound: true,
    );

    // 3. Set up Background Handler
    FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

    // 4. Get FCM Token
    try {
      String? token = await _messaging.getToken();
      debugPrint('FCM Token: $token');
      if (token != null) {
        onTokenRefresh?.call(token);
      }

      // Get Installation ID for In-App Messaging Test
      final fid = await FirebaseInstallations.instance.getId();
      debugPrint('Firebase Installation ID (FID): $fid');
    } catch (e) {
      debugPrint('Error getting tokens: $e');
    }

    // 5. Foreground Messages
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      debugPrint('Got a message whilst in the foreground!');
      debugPrint('Message data: ${message.data}');

      RemoteNotification? notification = message.notification;
      AndroidNotification? android = message.notification?.android;

      // If `onMessage` is triggered with a notification, construct our own
      // local notification to show to users using the created channel.
      if (notification != null && android != null) {
        _flutterLocalNotificationsPlugin.show(
          id: notification.hashCode,
          title: notification.title,
          body: notification.body,
          notificationDetails: NotificationDetails(
            android: AndroidNotificationDetails(
              _channel.id,
              _channel.name,
              channelDescription: _channel.description,
              icon: android.smallIcon,
            ),
          ),
          payload:
              message.data.isNotEmpty ? jsonEncode(message.data) : null,
        );
      }
    });

    // 6. Message Opened App (Background -> Open) — handled in setNavigationHandler()

    // 7. Initial Message (Terminated -> Open) — stored for setNavigationHandler()
    _pendingInitialMessage = await _messaging.getInitialMessage();
    if (_pendingInitialMessage != null) {
      debugPrint('App opened from terminated state via notification');
    }
  }
}
