import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

import '../../../../core/constants/app_colors.dart';

// AUDIO PICKER HELPER - Shows bottom sheet with 3 options
void showAudioPickerMenu(
  BuildContext context,
  Function(String?) onAudioSelected,
) {
  showModalBottomSheet(
    context: context,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (context) {
      return Material(
        color: Colors.transparent,
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(height: 24),
                const Text(
                  "Add Audio",
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 24),

                // Option 1: Royalty Free Music
                _buildAudioOptionItem(
                  title: "Royalty Free Music",
                  subtitle: "Browse our built-in library",
                  icon: Iconsax.music_square_copy,
                  color: AppColors.primary,
                  onTap: () {
                    Navigator.pop(context);
                    // Show music library (implement separately)
                  },
                ),

                const SizedBox(height: 16),

                // Option 2: Your Music
                _buildAudioOptionItem(
                  title: "Your Music",
                  subtitle: "Pick from your device",
                  icon: Iconsax.document_upload_copy,
                  color: Colors.blue,
                  onTap: () async {
                    Navigator.pop(context);
                    FilePickerResult? result = await FilePicker.platform
                        .pickFiles(type: FileType.audio);
                    if (result != null && result.files.single.path != null) {
                      onAudioSelected(result.files.single.path);
                    }
                  },
                ),

                const SizedBox(height: 16),

                // Option 3: Record Voice
                _buildAudioOptionItem(
                  title: "Record Voice",
                  subtitle: "Record your own narration",
                  icon: Iconsax.microphone_copy,
                  color: Colors.red,
                  onTap: () {
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Voice recording feature coming soon!'),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      );
    },
  );
}

Widget _buildAudioOptionItem({
  required String title,
  required String subtitle,
  required IconData icon,
  required Color color,
  required VoidCallback onTap,
}) {
  return InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(16),
    child: Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
                ),
              ],
            ),
          ),
          Icon(Iconsax.arrow_right_copy, color: Colors.grey.shade400),
        ],
      ),
    ),
  );
}
