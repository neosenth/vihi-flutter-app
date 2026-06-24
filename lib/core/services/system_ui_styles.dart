import 'package:flutter/services.dart';

class VihiSystemUiStyles {
  const VihiSystemUiStyles._();

  static const SystemUiOverlayStyle lightSurface = SystemUiOverlayStyle(
    statusBarIconBrightness: Brightness.dark,
    statusBarBrightness: Brightness.light,
    systemNavigationBarIconBrightness: Brightness.dark,
  );

  static const SystemUiOverlayStyle splash = lightSurface;

  /// Default chrome for the dark ViHi surfaces: light status-bar/nav icons so
  /// they stay legible against the dark background.
  static const SystemUiOverlayStyle darkSurface = SystemUiOverlayStyle(
    statusBarIconBrightness: Brightness.light,
    statusBarBrightness: Brightness.dark,
    systemNavigationBarIconBrightness: Brightness.light,
  );

  static const SystemUiOverlayStyle darkFullscreen = SystemUiOverlayStyle(
    statusBarIconBrightness: Brightness.light,
    statusBarBrightness: Brightness.dark,
    systemNavigationBarIconBrightness: Brightness.light,
  );
}
