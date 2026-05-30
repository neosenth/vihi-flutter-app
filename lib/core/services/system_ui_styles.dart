import 'package:flutter/services.dart';

class VihiSystemUiStyles {
  const VihiSystemUiStyles._();

  static const SystemUiOverlayStyle lightSurface = SystemUiOverlayStyle(
    statusBarIconBrightness: Brightness.dark,
    statusBarBrightness: Brightness.light,
    systemNavigationBarIconBrightness: Brightness.dark,
  );

  static const SystemUiOverlayStyle splash = lightSurface;

  static const SystemUiOverlayStyle darkFullscreen = SystemUiOverlayStyle(
    statusBarIconBrightness: Brightness.light,
    statusBarBrightness: Brightness.dark,
    systemNavigationBarIconBrightness: Brightness.light,
  );
}
