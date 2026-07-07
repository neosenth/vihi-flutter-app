// Screenshot harness for the pivot audit (READ-ONLY tooling — renders existing
// screens to PNG; does NOT modify any app behavior). Produces real-font,
// phone-sized PNGs of individual screens/widgets by wrapping them in a themed
// MaterialApp + ProviderScope and exporting a RepaintBoundary via toImage().
//
// Run with: flutter test test/screenshots/
//
// Output: <repo>/pivot_audit/screenshots/<name>.png
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_core_platform_interface/test.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:vihi/core/theme/app_theme.dart';
import 'package:vihi/l10n/app_localizations.dart';

const String kScreenshotDir =
    '/Users/codesark/Workspace/neosenth/vihi-codebase/pivot_audit/screenshots';

const Locale kLocale = Locale('en', 'IN');
const Size kPhoneLogical = Size(390, 844);
const double kDpr = 3.0;

bool _fontsLoaded = false;

/// Loads every font declared in the app's FontManifest (Poppins, Nunito Sans,
/// the Noto Sans Indic set, plus package icon fonts) so captured text/icons
/// render with real glyphs instead of placeholder boxes.
Future<void> loadAppFonts() async {
  if (_fontsLoaded) return;
  final String manifest = await rootBundle.loadString('FontManifest.json');
  final List<dynamic> fonts = json.decode(manifest) as List<dynamic>;
  for (final dynamic entry in fonts) {
    final loader = FontLoader(entry['family'] as String);
    for (final dynamic f in entry['fonts'] as List<dynamic>) {
      loader.addFont(rootBundle.load(f['asset'] as String));
    }
    await loader.load();
  }
  _fontsLoaded = true;
}

/// One-time setup for screenshot tests: loads fonts, initializes an empty
/// dotenv (so provider code that reads `dotenv.env[...]` returns null instead
/// of throwing NotInitializedError — NO real secrets are loaded), and installs
/// Firebase core mocks. Call from setUpAll.
Future<void> prepareTestEnv() async {
  TestWidgetsFlutterBinding.ensureInitialized();
  await loadAppFonts();
  if (!dotenv.isInitialized) {
    // Non-secret placeholder so dotenv reports initialized; reads of unknown
    // keys return null and callers fall back to their defaults.
    dotenv.loadFromString(envString: 'SCREENSHOT_TEST=1', isOptional: true);
  }
  try {
    setupFirebaseCoreMocks();
    await Firebase.initializeApp();
  } catch (_) {
    // Firebase not required by most screens; ignore if unavailable.
  }
}

ThemeData _theme() => AppTheme.vihi(kLocale);

/// Light variant, for theme-verification captures.
ThemeData lightThemeForCapture() => AppTheme.light(kLocale);
ThemeData darkThemeForCapture() => AppTheme.dark(kLocale);

const List<LocalizationsDelegate<dynamic>> _delegates = [
  AppLocalizations.delegate,
  GlobalMaterialLocalizations.delegate,
  GlobalWidgetsLocalizations.delegate,
  GlobalCupertinoLocalizations.delegate,
];

const List<Locale> _supportedLocales = [kLocale, Locale('en')];

/// Renders [child] full-screen and writes a PNG named [name].png.
///
/// [child] is placed as the MaterialApp `home`, so pass a full screen
/// (Scaffold) for a device-frame capture. Async image loads get a runAsync
/// window; perpetual animations are torn down after capture so the test does
/// not fail on pending timers.
Future<void> captureScreen(
  WidgetTester tester, {
  required String name,
  required Widget child,
  List<Override> overrides = const [],
  Size size = kPhoneLogical,
  Duration settle = const Duration(milliseconds: 700),
  ThemeData? theme,
  // Runs after the screen settles and before the frame is rasterized —
  // for staging gestures (e.g. scrolling content clear of floating bars).
  Future<void> Function(WidgetTester tester)? beforeCapture,
}) async {
  final GlobalKey key = GlobalKey();
  tester.view.devicePixelRatio = kDpr;
  tester.view.physicalSize = Size(size.width * kDpr, size.height * kDpr);
  addTearDown(() {
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });

  await tester.pumpWidget(
    ProviderScope(
      overrides: overrides,
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: theme ?? _theme(),
        locale: kLocale,
        supportedLocales: _supportedLocales,
        localizationsDelegates: _delegates,
        home: RepaintBoundary(key: key, child: child),
      ),
    ),
  );

  // Give async asset image decodes a real-time window to resolve. Pumps must
  // happen OUTSIDE runAsync; the delay that lets real async work proceed must
  // happen INSIDE runAsync.
  await tester.pump(const Duration(milliseconds: 50));
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 350)),
  );
  await tester.pump(const Duration(milliseconds: 50));
  await tester.pump(settle);

  if (beforeCapture != null) {
    await beforeCapture(tester);
    await tester.pump(settle);
  }

  // toImage()/toByteData() perform real GPU + codec work that the fake-async
  // test clock cannot drive, so they MUST run inside runAsync().
  late Uint8List pngBytes;
  await tester.runAsync(() async {
    final RenderRepaintBoundary boundary =
        key.currentContext!.findRenderObject() as RenderRepaintBoundary;
    final ui.Image image = await boundary.toImage(pixelRatio: kDpr);
    final ByteData? bytes =
        await image.toByteData(format: ui.ImageByteFormat.png);
    image.dispose();
    pngBytes = bytes!.buffer.asUint8List();
  });

  final Directory dir = Directory(kScreenshotDir);
  if (!dir.existsSync()) dir.createSync(recursive: true);
  File('$kScreenshotDir/$name.png').writeAsBytesSync(pngBytes);

  // Tear down any animating widgets (Lottie/AnimationController) so no timers
  // remain pending when the test completes.
  await tester.pumpWidget(const SizedBox.shrink());
  // Flush any post-dispose microtasks/timers a screen schedules in dispose()
  // (e.g. ChatScreen asynchronously clears global "open chat" state) so they
  // don't trip the pending-timer assertion at test teardown.
  await tester.pump(const Duration(milliseconds: 50));
}

/// Wraps a widget that expects to be shown inside a bottom sheet / dialog so it
/// captures nicely on a neutral backdrop.
Widget sheetHost(Widget child) => Scaffold(
  backgroundColor: const Color(0xFF141009),
  body: Align(alignment: Alignment.bottomCenter, child: child),
);

/// Captures a real modal route (e.g. `showModalBottomSheet`) for the screens
/// whose content is a PRIVATE widget only reachable through a `show…()` helper.
/// Unlike [captureScreen], the RepaintBoundary wraps the WHOLE app (above
/// MaterialApp) so the modal — which renders in the root Overlay, a sibling of
/// `home` — is included. [openModal] is invoked post-frame with a BuildContext
/// under the Navigator, so it can call the app's real `show…(context, …)`.
Future<void> captureModal(
  WidgetTester tester, {
  required String name,
  required void Function(BuildContext context, WidgetRef ref) openModal,
  List<Override> overrides = const [],
  Size size = kPhoneLogical,
  Duration settle = const Duration(milliseconds: 650),
}) async {
  final GlobalKey rootKey = GlobalKey();
  tester.view.devicePixelRatio = kDpr;
  tester.view.physicalSize = Size(size.width * kDpr, size.height * kDpr);
  addTearDown(() {
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });

  bool opened = false;
  await tester.pumpWidget(
    RepaintBoundary(
      key: rootKey,
      child: ProviderScope(
        overrides: overrides,
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: _theme(),
          locale: kLocale,
          supportedLocales: _supportedLocales,
          localizationsDelegates: _delegates,
          home: Consumer(
            builder: (context, ref, _) {
              if (!opened) {
                opened = true;
                WidgetsBinding.instance.addPostFrameCallback(
                  (_) => openModal(context, ref),
                );
              }
              return const Scaffold(backgroundColor: Color(0xFF101317));
            },
          ),
        ),
      ),
    ),
  );

  // Run the post-frame callback, push + animate the modal route, settle.
  await tester.pump();
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 50));
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 350)),
  );
  await tester.pump(settle);

  late Uint8List pngBytes;
  await tester.runAsync(() async {
    final RenderRepaintBoundary boundary =
        rootKey.currentContext!.findRenderObject() as RenderRepaintBoundary;
    final ui.Image image = await boundary.toImage(pixelRatio: kDpr);
    final ByteData? bytes =
        await image.toByteData(format: ui.ImageByteFormat.png);
    image.dispose();
    pngBytes = bytes!.buffer.asUint8List();
  });

  final Directory dir = Directory(kScreenshotDir);
  if (!dir.existsSync()) dir.createSync(recursive: true);
  File('$kScreenshotDir/$name.png').writeAsBytesSync(pngBytes);

  // Replace the whole tree to dispose the modal route + its animations.
  await tester.pumpWidget(const SizedBox.shrink());
  // Flush any post-dispose microtasks/timers a screen schedules in dispose()
  // (e.g. ChatScreen asynchronously clears global "open chat" state) so they
  // don't trip the pending-timer assertion at test teardown.
  await tester.pump(const Duration(milliseconds: 50));
}
