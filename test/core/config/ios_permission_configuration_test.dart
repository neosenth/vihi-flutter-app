import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  group('iOS permission configuration', () {
    test('enables permission_handler macros used by the app', () {
      final podfile = File('ios/Podfile').readAsStringSync();

      const expectedDefinitions = <String>[
        'PERMISSION_CAMERA=1',
        'PERMISSION_MICROPHONE=1',
        'PERMISSION_PHOTOS=1',
        'PERMISSION_LOCATION=0',
        'PERMISSION_LOCATION_WHENINUSE=1',
        'PERMISSION_NOTIFICATIONS=1',
      ];

      for (final definition in expectedDefinitions) {
        expect(podfile, contains("'$definition'"));
      }
    });

    test('declares matching Info.plist usage descriptions', () {
      final infoPlist = File('ios/Runner/Info.plist').readAsStringSync();

      expect(infoPlist, contains('NSCameraUsageDescription'));
      expect(infoPlist, contains('NSMicrophoneUsageDescription'));
      expect(infoPlist, contains('NSPhotoLibraryUsageDescription'));
      expect(infoPlist, contains('NSPhotoLibraryAddUsageDescription'));
      expect(
        infoPlist,
        contains('PHPhotoLibraryPreventAutomaticLimitedAccessAlert'),
      );
      expect(infoPlist, contains('NSLocationWhenInUseUsageDescription'));
      expect(
        infoPlist,
        contains('NSLocationAlwaysAndWhenInUseUsageDescription'),
      );
      expect(infoPlist, isNot(contains('needs access')));
    });

    test('can use iOS-specific or shared maps key config', () {
      final appDelegate = File(
        'ios/Runner/AppDelegate.swift',
      ).readAsStringSync();
      final infoPlist = File('ios/Runner/Info.plist').readAsStringSync();
      final secrets = File('ios/Flutter/Secrets.xcconfig').readAsStringSync();
      final envExample = File('.env.example').readAsStringSync();
      final pubspec = File('pubspec.yaml').readAsStringSync();

      expect(infoPlist, contains(r'$(GOOGLE_MAPS_IOS_API_KEY)'));
      expect(infoPlist, contains(r'$(GOOGLE_MAPS_API_KEY)'));
      expect(secrets, contains('GOOGLE_MAPS_IOS_API_KEY='));
      expect(secrets, contains('GOOGLE_MAPS_API_KEY='));
      expect(envExample, contains('GOOGLE_MAPS_IOS_API_KEY='));
      expect(envExample, contains('GOOGLE_MAPS_API_KEY='));
      expect(
        appDelegate,
        contains('Frameworks/App.framework/flutter_assets/.env'),
      );
      expect(appDelegate, contains('GOOGLE_MAPS_IOS_API_KEY'));
      expect(appDelegate, contains('GOOGLE_MAPS_API_KEY'));
      expect(appDelegate, contains('GMSServices.provideAPIKey(apiKey)'));
      // .env must NOT ship in the app bundle (release-safety: it holds local
      // config). iOS maps keys flow via Secrets.xcconfig → Info.plist
      // ($(GOOGLE_MAPS_IOS_API_KEY) substitution); the AppDelegate .env
      // reader is a dev-only fallback for when the asset exists locally.
      expect(pubspec, isNot(contains('- .env')));
    });

    test('can use Android-specific or shared maps key config', () {
      final buildGradle = File(
        'android/app/build.gradle.kts',
      ).readAsStringSync();
      final envExample = File('.env.example').readAsStringSync();

      expect(buildGradle, contains('GOOGLE_MAPS_ANDROID_API_KEY'));
      expect(buildGradle, contains('GOOGLE_MAPS_API_KEY'));
      expect(buildGradle, isNot(contains('System.getenv("MAPS_API_KEY")')));
      expect(
        buildGradle,
        isNot(contains('localProperties.getProperty("MAPS_API_KEY")')),
      );
      expect(buildGradle, contains('manifestPlaceholders["MAPS_API_KEY"]'));
      expect(envExample, contains('GOOGLE_MAPS_ANDROID_API_KEY='));
      expect(envExample, contains('GOOGLE_MAPS_API_KEY='));
    });

    test(
      'keeps push notification entitlement wired into the Runner target',
      () {
        final entitlements = File(
          'ios/Runner/Runner.entitlements',
        ).readAsStringSync();
        final project = File(
          'ios/Runner.xcodeproj/project.pbxproj',
        ).readAsStringSync();

        expect(entitlements, contains('aps-environment'));
        expect(
          project,
          contains('CODE_SIGN_ENTITLEMENTS = Runner/Runner.entitlements;'),
        );
      },
    );
  });
}
