import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  group('permission prompt compliance', () {
    test('shared primer cannot defer the native permission request', () {
      final dialog = File(
        'lib/shared/widgets/permission/permission_primer_dialog.dart',
      ).readAsStringSync();
      final service = File(
        'lib/core/services/permission_service.dart',
      ).readAsStringSync();

      expect(dialog, isNot(contains('cancelLabel')));
      expect(dialog, isNot(contains('Navigator.of(context).pop(false)')));
      expect(service, isNot(contains('l10n.allowAccess')));
      expect(service, isNot(contains('l10n.notNow')));
      expect(service, contains('confirmLabel: l10n.continueButton'));
    });

    test('blocked permissions use app settings result', () {
      final service = File(
        'lib/core/services/permission_service.dart',
      ).readAsStringSync();

      expect(service, contains('currentStatus.isBlocked'));
      expect(service, contains('newStatus.isBlocked'));
      expect(service, contains('return openAppSettings();'));
      expect(service, contains('status.isPermanentlyDenied'));
    });

    test('requestable camera and photo states use Continue', () {
      final mediaPicker = File(
        'lib/shared/widgets/media_picker/media_picker_bottom_sheet.dart',
      ).readAsStringSync();
      final addPost = File(
        'lib/features/create_post/presentation/screens/add_post_screen.dart',
      ).readAsStringSync();
      final camera = File(
        'lib/features/chat/presentation/screens/camera_screen.dart',
      ).readAsStringSync();

      for (final source in [mediaPicker, addPost, camera]) {
        expect(source, contains('l10n.continueButton'));
        expect(source, isNot(contains('l10n.allowAccess')));
      }
      expect(mediaPicker, contains('l10n.openSettings'));
      expect(addPost, contains('l10n.openSettings'));
      expect(camera, contains('l10n.openSettings'));
    });

    test('legacy allow and not-now permission strings are not generated', () {
      final localizations = File(
        'lib/l10n/app_localizations.dart',
      ).readAsStringSync();

      expect(localizations, isNot(contains('allowAccess')));
      expect(localizations, isNot(contains('notNow')));
      expect(localizations, isNot(contains('allowVihiCameraGallery')));
      expect(localizations, isNot(contains('allowAllTheTime')));
      expect(localizations, isNot(contains('allowOnlyWhileUsing')));
    });
  });
}
