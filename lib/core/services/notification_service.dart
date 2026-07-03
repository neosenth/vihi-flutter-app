import 'dart:convert';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:firebase_app_installations/firebase_app_installations.dart';
import 'package:permission_handler/permission_handler.dart';

import 'app_shutdown_coordinator.dart';

// Background handler must be top-level function
@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();
  if (kDebugMode) {
    debugPrint("Handling a background message: ${message.messageId}");
  }
}

enum NotificationOpenSource { terminated, background, localNotification }

class NotificationOpenIntent {
  const NotificationOpenIntent({required this.data, required this.source});

  final Map<String, String> data;
  final NotificationOpenSource source;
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

  /// Callback to handle token updates (e.g. save to backend). Set via [setTokenRefreshCallback].
  void Function(String)? _onTokenRefresh;

  /// Token received in [initialize] before app set the callback; flushed when callback is set.
  String? _pendingToken;

  /// Pending intent when app was opened from terminated state (tap on notification).
  NotificationOpenIntent? _pendingInitialIntent;

  /// Called when user taps a notification (background/terminated/local).
  void Function(NotificationOpenIntent)? _onNotificationOpen;

  /// Called for every FCM message received while the app is in the foreground,
  /// with the raw data payload. Lets the app react to pushes the user never
  /// taps (e.g. revalidate the profile when a provider decision arrives).
  void Function(Map<String, String> data)? _onForegroundDataMessage;

  bool _initialized = false;
  bool _messageOpenedListenerRegistered = false;
  int _foregroundNotificationSequence = 0;

  /// Sets the callback for FCM token updates. Call from app (e.g. VihiApp.initState) when auth/transport is ready.
  /// If a token was already obtained in [initialize] before this was set, the callback is invoked immediately with it.
  void setTokenRefreshCallback(void Function(String token) callback) {
    _onTokenRefresh = callback;
    if (AppShutdownCoordinator.instance.isShuttingDown) {
      _pendingToken = null;
      return;
    }
    if (_pendingToken != null) {
      final token = _pendingToken!;
      _pendingToken = null;
      callback(token);
    }
  }

  /// Register handler for foreground data messages (push arrives while the app
  /// is open, without a tap). Call from app when state is ready.
  void setForegroundDataMessageHandler(
    void Function(Map<String, String> data) onData,
  ) {
    _onForegroundDataMessage = onData;
  }

  /// Register handler for notification taps. Call from app when routing/state
  /// is ready. The handler receives a typed intent with normalized data.
  void setNavigationHandler(
    void Function(NotificationOpenIntent intent) onOpen,
  ) {
    _onNotificationOpen = onOpen;
    if (AppShutdownCoordinator.instance.isShuttingDown) {
      _pendingInitialIntent = null;
      return;
    }
    if (_pendingInitialIntent != null) {
      final intent = _pendingInitialIntent!;
      _pendingInitialIntent = null;
      onOpen(intent);
    }
    if (!_messageOpenedListenerRegistered) {
      _messageOpenedListenerRegistered = true;
      FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
        if (AppShutdownCoordinator.instance.isShuttingDown) {
          return;
        }
        _onNotificationOpen?.call(
          _intentFromRemoteMessage(
            message,
            source: NotificationOpenSource.background,
          ),
        );
      });
    }
  }

  Future<void> initialize() async {
    if (_initialized) return;
    _initialized = true;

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
        if (AppShutdownCoordinator.instance.isShuttingDown) {
          return;
        }
        final intent = _intentFromPayload(response.payload);
        if (intent != null) {
          _onNotificationOpen?.call(intent);
        }
      },
    );

    // Enable foreground notifications (Show banner even when app is open)
    await _messaging.setForegroundNotificationPresentationOptions(
      alert: true,
      badge: true,
      sound: true,
    );

    // Set up Background Handler
    FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

    // Listen for token refresh (e.g. reinstall, token expiry); re-register with backend.
    _messaging.onTokenRefresh.listen((String token) {
      if (AppShutdownCoordinator.instance.isShuttingDown) {
        return;
      }
      if (_onTokenRefresh != null) {
        _onTokenRefresh!.call(token);
      } else {
        _pendingToken = token;
      }
    });

    // Get FCM token only if notification permission already granted (e.g. from a previous session).
    // Otherwise token is fetched after user grants via PermissionService (requestPermissionAndRefreshToken).
    // If callback not set yet (cold start), store so [setTokenRefreshCallback] can flush it.
    final notificationStatus = await Permission.notification.status;
    if (notificationStatus.isGranted || notificationStatus.isLimited) {
      try {
        final String? token = await _getFcmTokenWhenReady();
        if (AppShutdownCoordinator.instance.isShuttingDown) {
          return;
        }
        if (token != null) {
          if (_onTokenRefresh != null) {
            _onTokenRefresh!(token);
          } else {
            _pendingToken = token;
          }
        }
      } catch (e) {
        debugPrint('Error getting FCM token: $e');
      }
    }

    if (kDebugMode) {
      try {
        final fid = await FirebaseInstallations.instance.getId();
        debugPrint('Firebase Installation ID ready: ${fid.isNotEmpty}');
      } catch (e) {
        debugPrint('Error getting FID: $e');
      }
    }

    // 5. Foreground Messages
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      if (AppShutdownCoordinator.instance.isShuttingDown) {
        return;
      }
      if (kDebugMode) {
        debugPrint(
          'Foreground notification received: ${message.messageId ?? 'unknown'}',
        );
      }

      if (message.data.isNotEmpty) {
        _onForegroundDataMessage?.call(
          message.data.map(
            (key, value) => MapEntry(key, value?.toString() ?? ''),
          ),
        );
      }

      RemoteNotification? notification = message.notification;
      AndroidNotification? android = message.notification?.android;
      final dataTitle = message.data['title']?.toString().trim();
      final rawDataBody = message.data['body']?.toString().trim();
      final dataBody = (rawDataBody?.isNotEmpty ?? false)
          ? rawDataBody
          : message.data['message_preview']?.toString().trim();
      final notifTitle = notification?.title?.trim();
      final notifBody = notification?.body?.trim();
      final title = (notifTitle?.isNotEmpty ?? false) ? notifTitle : dataTitle;
      final body = (notifBody?.isNotEmpty ?? false) ? notifBody : dataBody;

      if (_shouldShowLocalNotification(message) &&
          title != null &&
          title.isNotEmpty) {
        _flutterLocalNotificationsPlugin.show(
          id: _foregroundNotificationId(message),
          title: title,
          body: body,
          notificationDetails: NotificationDetails(
            android: AndroidNotificationDetails(
              _channel.id,
              _channel.name,
              channelDescription: _channel.description,
              icon: android?.smallIcon,
              styleInformation: BigTextStyleInformation(body ?? ''),
            ),
          ),
          payload: message.data.isNotEmpty ? jsonEncode(message.data) : null,
        );
      }
    });

    // 6. Message Opened App (Background -> Open) — handled in setNavigationHandler()

    // Initial Message (Terminated -> Open) — stored for setNavigationHandler()
    final initialMessage = await _messaging.getInitialMessage();
    if (AppShutdownCoordinator.instance.isShuttingDown) {
      return;
    }
    if (initialMessage != null) {
      _pendingInitialIntent = _intentFromRemoteMessage(
        initialMessage,
        source: NotificationOpenSource.terminated,
      );
    }
    if (_pendingInitialIntent != null && kDebugMode) {
      debugPrint('App opened from terminated state via notification');
    }
  }

  /// Call after the user has granted notification permission (e.g. via PermissionService).
  /// Syncs with Firebase, gets FCM token, and invokes [onTokenRefresh] so the app can send it to the backend.
  /// Does not show any dialog; caller is responsible for requesting permission in the UI.
  Future<void> requestPermissionAndRefreshToken() async {
    if (AppShutdownCoordinator.instance.isShuttingDown) {
      return;
    }
    final status = await Permission.notification.status;
    if (!status.isGranted && !status.isLimited) {
      return;
    }
    // On iOS, Firebase may need requestPermission() once for FCM; if already granted it typically does not show again.
    final settings = await _messaging.requestPermission(
      alert: true,
      announcement: false,
      badge: true,
      carPlay: false,
      criticalAlert: false,
      provisional: false,
      sound: true,
    );
    if (settings.authorizationStatus == AuthorizationStatus.denied) {
      return;
    }
    try {
      final String? token = await _getFcmTokenWhenReady();
      if (AppShutdownCoordinator.instance.isShuttingDown) {
        return;
      }
      if (token != null) {
        if (_onTokenRefresh != null) {
          _onTokenRefresh!.call(token);
        } else {
          _pendingToken = token;
        }
      }
    } catch (e) {
      debugPrint('Error getting FCM token after grant: $e');
    }
  }

  Future<String?> _getFcmTokenWhenReady() async {
    if (!kIsWeb &&
        (defaultTargetPlatform == TargetPlatform.iOS ||
            defaultTargetPlatform == TargetPlatform.macOS)) {
      for (var attempt = 0; attempt < 10; attempt += 1) {
        final apnsToken = await _messaging.getAPNSToken();
        if (apnsToken != null) {
          break;
        }
        await Future<void>.delayed(Duration(milliseconds: 250 * (attempt + 1)));
      }

      final apnsToken = await _messaging.getAPNSToken();
      if (apnsToken == null) {
        if (kDebugMode) {
          debugPrint('APNs token not available yet; delaying FCM token sync.');
        }
        return null;
      }
    }

    return _messaging.getToken();
  }

  Future<void> resetForLogout() async {
    _pendingToken = null;
    _pendingInitialIntent = null;
    _foregroundNotificationSequence = 0;

    try {
      await _flutterLocalNotificationsPlugin.cancelAll();
    } catch (e) {
      debugPrint('Error clearing local notifications on logout: $e');
    }

    try {
      await _messaging.deleteToken();
    } catch (e) {
      debugPrint('Error deleting FCM token on logout: $e');
    }
  }

  bool _shouldShowLocalNotification(RemoteMessage message) {
    if (defaultTargetPlatform == TargetPlatform.iOS) {
      return message.notification == null;
    }
    return true;
  }

  int _foregroundNotificationId(RemoteMessage message) {
    final messageId = message.messageId?.trim();
    if (messageId != null && messageId.isNotEmpty) {
      return messageId.hashCode & 0x7fffffff;
    }
    _foregroundNotificationSequence =
        (_foregroundNotificationSequence + 1) & 0x7fffffff;
    return Object.hash(
          message.sentTime?.millisecondsSinceEpoch ?? 0,
          message.data.hashCode,
          _foregroundNotificationSequence,
        ) &
        0x7fffffff;
  }

  NotificationOpenIntent _intentFromRemoteMessage(
    RemoteMessage message, {
    required NotificationOpenSource source,
  }) {
    return NotificationOpenIntent(
      data: message.data.map(
        (key, value) => MapEntry(key, value?.toString() ?? ''),
      ),
      source: source,
    );
  }

  NotificationOpenIntent? _intentFromPayload(String? payload) {
    if (payload == null || payload.isEmpty) {
      return null;
    }
    try {
      final decoded = jsonDecode(payload) as Map<String, dynamic>?;
      if (decoded == null) {
        return null;
      }
      return NotificationOpenIntent(
        data: decoded.map((k, v) => MapEntry(k, v?.toString() ?? '')),
        source: NotificationOpenSource.localNotification,
      );
    } catch (_) {
      return null;
    }
  }
}
