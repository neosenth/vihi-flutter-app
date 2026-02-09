import 'package:flutter/material.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:photo_manager/photo_manager.dart';
import '../../../../core/constants/app_colors.dart';
import 'package:permission_handler/permission_handler.dart';

class PermissionRequestDialog extends StatelessWidget {
  final VoidCallback onAllowed;
  final VoidCallback onDenied;

  const PermissionRequestDialog({
    super.key,
    required this.onAllowed,
    required this.onDenied,
  });

  static Future<void> show(
    BuildContext context, {
    required VoidCallback onAllowed,
    required VoidCallback onDenied,
  }) {
    return showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) =>
          PermissionRequestDialog(onAllowed: onAllowed, onDenied: onDenied),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      elevation: 0,
      backgroundColor: Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 50,
              height: 50,
              decoration: const BoxDecoration(
                color: AppColors.primary,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Iconsax.image_copy,
                color: Colors.white,
                size: 28,
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'Allow Vihi to access this device\'s camera and gallery?',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: Colors.black,
                height: 1.3,
              ),
            ),
            const SizedBox(height: 32),
            _buildOption(context, 'Allow all the time', () async {
              // Request permissions
              await [
                Permission.camera,
                Permission.photos,
                Permission.videos,
                Permission.storage,
              ].request();

              // Final source of truth for gallery
              final PermissionState galleryPs =
                  await PhotoManager.requestPermissionExtend();
              final isCameraGranted = await Permission.camera.isGranted;

              if (!context.mounted) return;
              if (galleryPs.isAuth || isCameraGranted) {
                Navigator.of(context).pop();
                onAllowed();
              } else {
                Navigator.of(context).pop();
                onDenied();
              }
            }),
            const Divider(height: 1),
            _buildOption(context, 'Allow only while using the app', () async {
              await [
                Permission.camera,
                Permission.photos,
                Permission.videos,
                Permission.storage,
              ].request();

              final PermissionState galleryPs =
                  await PhotoManager.requestPermissionExtend();
              final isCameraGranted = await Permission.camera.isGranted;

              if (!context.mounted) return;
              if (galleryPs.isAuth || isCameraGranted) {
                Navigator.of(context).pop();
                onAllowed();
              } else {
                Navigator.of(context).pop();
                onDenied();
              }
            }),
            const Divider(height: 1),
            _buildOption(context, 'Deny', () {
              Navigator.of(context).pop();
              onDenied();
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildOption(BuildContext context, String text, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        width: double.infinity,
        alignment: Alignment.center,
        child: Text(
          text,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: Colors.black87,
          ),
        ),
      ),
    );
  }
}
