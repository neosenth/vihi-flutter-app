import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Android permission configuration', () {
    test('declares runtime permissions used by shared permission flows', () {
      final manifest = File(
        'android/app/src/main/AndroidManifest.xml',
      ).readAsStringSync();

      const expectedPermissions = <String>[
        'android.permission.POST_NOTIFICATIONS',
        'android.permission.CAMERA',
        'android.permission.RECORD_AUDIO',
        'android.permission.ACCESS_FINE_LOCATION',
        'android.permission.ACCESS_COARSE_LOCATION',
        'android.permission.READ_MEDIA_IMAGES',
        'android.permission.READ_MEDIA_VIDEO',
        'android.permission.READ_MEDIA_VISUAL_USER_SELECTED',
      ];

      for (final permission in expectedPermissions) {
        expect(manifest, contains('android:name="$permission"'));
      }
    });

    test('keeps legacy photo permission scoped to pre-Android 13 devices', () {
      final manifest = File(
        'android/app/src/main/AndroidManifest.xml',
      ).readAsStringSync();

      expect(
        manifest,
        contains(
          'android:name="android.permission.READ_EXTERNAL_STORAGE" '
          'android:maxSdkVersion="32"',
        ),
      );
    });
  });
}
