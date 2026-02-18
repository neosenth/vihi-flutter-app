import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:google_sign_in/google_sign_in.dart';

import 'package:media_kit/media_kit.dart';
import 'app.dart';
import 'core/cache/hls_proxy_cache.dart';
import 'core/services/notification_service.dart';
import 'shared/providers/auth_state_provider.dart';

/// Provider for pre-loaded initial auth status.
/// Loaded in main() before runApp so router can set correct initial route.
final initialAuthStatusProvider = Provider<AuthStatus>((ref) {
  throw UnimplementedError('initialAuthStatusProvider must be overridden');
});

/// Determines initial auth status from secure storage (run before app starts).
Future<AuthStatus> _determineInitialAuthStatus() async {
  const storage = FlutterSecureStorage(
    aOptions: AndroidOptions(),
    iOptions: IOSOptions(accessibility: KeychainAccessibility.first_unlock),
  );

  // Check if logged in (has valid token)
  final accessToken = await storage.read(key: 'access_token');
  if (accessToken == null) {
    return AuthStatus.unauthenticated;
  }

  final expiresAtStr = await storage.read(key: 'expires_at');
  if (expiresAtStr == null) {
    return AuthStatus.unauthenticated;
  }

  final expiresAt = DateTime.fromMillisecondsSinceEpoch(
    int.parse(expiresAtStr),
  );
  if (expiresAt.isBefore(DateTime.now())) {
    return AuthStatus.unauthenticated;
  }

  // Logged in - check if needs onboarding
  final onboardingCompleted = await storage.read(key: 'onboarding_completed');
  final isNewUser = await storage.read(key: 'is_new_user');
  final username = await storage.read(key: 'username');
  final displayName = await storage.read(key: 'display_name');

  final hasIncompleteProfile =
      (displayName == null || displayName.isEmpty) ||
      (username == null || username.isEmpty);
  final needsOnboarding =
      (isNewUser == 'true' || hasIncompleteProfile) &&
      onboardingCompleted != 'true';

  return needsOnboarding ? AuthStatus.onboarding : AuthStatus.authenticated;
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  MediaKit.ensureInitialized();
  await HlsProxyCache.instance.ensureInitialized();
  await Firebase.initializeApp();
  await NotificationService().initialize();

  // Pre-load auth status so router can skip splash for authenticated users
  final initialAuthStatus = await _determineInitialAuthStatus();

  // Load .env (optional; copy .env.example to .env and set SERVER_CLIENT_ID)
  try {
    await dotenv.load(fileName: '.env');
  } catch (_) {
    // .env missing; use --dart-define=SERVER_CLIENT_ID=... or add .env
  }

  // Google Sign-In: serverClientId from .env (SERVER_CLIENT_ID) or --dart-define
  final serverClientId =
      dotenv.env['SERVER_CLIENT_ID']?.trim() ??
      const String.fromEnvironment('SERVER_CLIENT_ID', defaultValue: '');
  if (serverClientId.isNotEmpty) {
    await GoogleSignIn.instance.initialize(serverClientId: serverClientId);
  }

  // Set preferred orientations
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // Set system UI overlay style
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      systemNavigationBarColor: Colors.white,
      systemNavigationBarIconBrightness: Brightness.dark,
    ),
  );

  runApp(
    ProviderScope(
      overrides: [
        initialAuthStatusProvider.overrideWithValue(initialAuthStatus),
      ],
      child: const VihiApp(),
    ),
  );
}
