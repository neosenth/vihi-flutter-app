import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_sign_in/google_sign_in.dart';
// import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'package:media_kit/media_kit.dart';
import 'app.dart';
import 'core/services/notification_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  MediaKit.ensureInitialized();
  await Firebase.initializeApp();
  await NotificationService().initialize();

  // Load .env (optional; copy .env.example to .env and set SERVER_CLIENT_ID)
  try {
    await dotenv.load(fileName: '.env');
  } catch (_) {
    // .env missing; use --dart-define=SERVER_CLIENT_ID=... or add .env
  }

  // Google Sign-In: serverClientId from .env (SERVER_CLIENT_ID) or --dart-define
  final serverClientId = dotenv.env['SERVER_CLIENT_ID']?.trim() ??
      const String.fromEnvironment('SERVER_CLIENT_ID', defaultValue: '');
  if (serverClientId.isNotEmpty) {
    await GoogleSignIn.instance.initialize(serverClientId: serverClientId);
  }

  // Set preferred orientations
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);
  // TEMP: Clear storage
  // ignore: unused_local_variable
  // const storage = FlutterSecureStorage(
  //   aOptions: AndroidOptions(encryptedSharedPreferences: true),
  //   iOptions: IOSOptions(accessibility: KeychainAccessibility.first_unlock),
  // );
  // await storage.deleteAll();

  // Set system UI overlay style
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      systemNavigationBarColor: Colors.white,
      systemNavigationBarIconBrightness: Brightness.dark,
    ),
  );

  runApp(const ProviderScope(child: VihiApp()));
}
