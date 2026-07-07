import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'app.dart';
import 'core/cache/app_media_cache_manager.dart';
import 'core/cache/hls_proxy_cache.dart';
import 'core/db/app_database.dart';
import 'core/native/app_config_channel.dart';
import 'core/services/notification_service.dart';
import 'core/services/system_ui_styles.dart';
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

  // No usable/refreshable session resolves to guest IF the user explicitly
  // opted into browsing, else unauthenticated. Precedence: a valid or
  // refreshable token always wins over the guest opt-in.
  Future<AuthStatus> loggedOut() async {
    final guest = await storage.read(key: 'guest_opt_in');
    return guest == 'true' ? AuthStatus.guest : AuthStatus.unauthenticated;
  }

  // Check if logged in (has valid token)
  final accessToken = await storage.read(key: 'access_token');
  if (accessToken == null) {
    return loggedOut();
  }

  final expiresAtStr = await storage.read(key: 'expires_at');
  if (expiresAtStr == null) {
    return loggedOut();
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
    return loggedOut();
  }

  final deletionPending = await storage.read(key: 'deletion_pending');
  if (deletionPending == 'true') {
    return AuthStatus.deletionPending;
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
  final fromEnv = dotenv.isInitialized
      ? dotenv.env['ENFORCE_RELEASE_CHECKS']?.trim().toLowerCase()
      : null;
  if (fromEnv == '1' || fromEnv == 'true' || fromEnv == 'yes') {
    return true;
  }
  return const bool.fromEnvironment(
    'ENFORCE_RELEASE_CHECKS',
    defaultValue: false,
  );
}

Future<void> _runReleaseValidationChecks({required bool enforceChecks}) async {
  final mapsApiConfigured = await AppConfigChannel.isMapsApiKeyConfigured();
  if (!mapsApiConfigured) {
    final message = 'Maps API key is not configured for this build.';
    if (enforceChecks) {
      throw StateError(message);
    }
    debugPrint('Release validation warning: $message');
  }
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await HlsProxyCache.instance.ensureInitialized();

  // Load .env (optional; copy .env.example to .env for local secrets)
  try {
    await dotenv.load(fileName: '.env');
  } catch (_) {
    // .env missing; use --dart-define values or add .env
  }

  await Firebase.initializeApp();
  await TelemetryService.instance.initialize(enableCollection: !kDebugMode);
  await NotificationService().initialize();
  // Ensure Drift database is initialized early.
  appDatabaseSingleton;

  // Validate critical integrations in release/profile validation builds.
  if (!kDebugMode) {
    await _runReleaseValidationChecks(enforceChecks: _enforceReleaseChecks());
  }

  // Pre-load auth status so the router's redirect can resolve the destination
  // immediately (without awaiting async auth). Every launch now plays the
  // opening splash; the SplashScreen navigates onward once auth resolves.
  final initialAuthStatus = await _determineInitialAuthStatus();

  // Eagerly hydrate media CDN token so images can auth before Riverpod inits
  await _hydrateMediaToken();

  // Set preferred orientations
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  await SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  // ViHi is dark-only, so default to light status-bar/nav icons. The cream
  // splash screen overrides this with dark icons via its own AnnotatedRegion.
  SystemChrome.setSystemUIOverlayStyle(VihiSystemUiStyles.darkSurface);

  runApp(
    ProviderScope(
      overrides: [
        initialAuthStatusProvider.overrideWithValue(initialAuthStatus),
      ],
      child: const VihiApp(),
    ),
  );
}
