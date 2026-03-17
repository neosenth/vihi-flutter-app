import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:google_sign_in/google_sign_in.dart';

import 'package:media_kit/media_kit.dart';
import 'app.dart';
import 'core/cache/app_media_cache_manager.dart';
import 'core/cache/hls_proxy_cache.dart';
import 'core/db/app_database.dart';
import 'core/native/app_config_channel.dart';
import 'core/services/notification_service.dart';
import 'core/services/telemetry_service.dart';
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
    // Access token expired - allow auth_state_provider to attempt refresh
    final refreshToken = await storage.read(key: 'refresh_token');
    if (refreshToken != null && refreshToken.isNotEmpty) {
      return AuthStatus.initial;
    }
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

/// Reads the persisted media CDN token into [MediaTokenAccessor] so
/// [AuthenticatedFileService] can attach it before Riverpod initializes.
Future<void> _hydrateMediaToken() async {
  const storage = FlutterSecureStorage(
    aOptions: AndroidOptions(),
    iOptions: IOSOptions(
      accessibility: KeychainAccessibility.unlocked_this_device,
    ),
  );
  final token = await storage.read(key: 'media_token');
  if (token != null && token.isNotEmpty) {
    MediaTokenAccessor.currentToken = token;
  }
}

bool _enforceReleaseChecks() {
  final fromEnv = dotenv.env['ENFORCE_RELEASE_CHECKS']?.trim().toLowerCase();
  if (fromEnv == '1' || fromEnv == 'true' || fromEnv == 'yes') {
    return true;
  }
  return const bool.fromEnvironment(
    'ENFORCE_RELEASE_CHECKS',
    defaultValue: false,
  );
}

Future<void> _runReleaseValidationChecks({
  required bool enforceChecks,
  required String serverClientId,
}) async {
  final mapsApiConfigured = await AppConfigChannel.isMapsApiKeyConfigured();
  if (!mapsApiConfigured) {
    final message = 'Maps API key is not configured for this build.';
    if (enforceChecks) {
      throw StateError(message);
    }
    debugPrint('Release validation warning: $message');
  }

  if (serverClientId.isEmpty) {
    final message =
        'SERVER_CLIENT_ID is empty. Google Sign-In may fail in this build.';
    if (enforceChecks) {
      throw StateError(message);
    }
    debugPrint('Release validation warning: $message');
  }
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  MediaKit.ensureInitialized();
  await HlsProxyCache.instance.ensureInitialized();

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

  await Firebase.initializeApp();
  await TelemetryService.instance.initialize(enableCollection: !kDebugMode);
  await NotificationService().initialize();
  // Ensure Drift database is initialized early.
  appDatabaseSingleton;

  // Validate critical integrations in release/profile validation builds.
  if (!kDebugMode) {
    await _runReleaseValidationChecks(
      enforceChecks: _enforceReleaseChecks(),
      serverClientId: serverClientId,
    );
  }

  // Pre-load auth status so router can skip splash for authenticated users
  final initialAuthStatus = await _determineInitialAuthStatus();

  // Eagerly hydrate media CDN token so images can auth before Riverpod inits
  await _hydrateMediaToken();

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
