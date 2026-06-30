import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

import '../../../../app.dart';
import '../../../../core/theme/vihi_colors.dart';
import '../../../../shared/widgets/vihi_pressable.dart';

// AUDIO PICKER HELPER - Shows bottom sheet with 3 options
void showAudioPickerMenu(
  BuildContext context,
  Function(String?) onAudioSelected,
) {
  showModalBottomSheet(
    context: context,
    backgroundColor: context.colors.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (context) {
      final colors = context.colors;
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
                    color: colors.line,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  context.l10n.addAudio,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 24),

                // Option 1: Royalty Free Music
                _buildAudioOptionItem(
                  context: context,
                  title: context.l10n.royaltyFreeMusic,
                  subtitle: context.l10n.browseBuiltInLibrary,
                  icon: Iconsax.music_square_copy,
                  color: colors.primary,
                  onTap: () {
                    Navigator.pop(context);
                    // Show music library (implement separately)
                  },
                ),

                const SizedBox(height: 16),

                // Option 2: Your Music
                _buildAudioOptionItem(
                  context: context,
                  title: context.l10n.yourMusic,
                  subtitle: context.l10n.pickFromDevice,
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
                  context: context,
                  title: context.l10n.recordVoice,
                  subtitle: context.l10n.recordOwnNarration,
                  icon: Iconsax.microphone_copy,
                  color: Colors.red,
                  onTap: () {
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(context.l10n.voiceRecordingComingSoon),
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
  required BuildContext context,
  required String title,
  required String subtitle,
  required IconData icon,
  required Color color,
  required VoidCallback onTap,
}) {
  final colors = context.colors;
  return VihiPressable(
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: colors.line),
    ),
    borderRadius: BorderRadius.circular(16),
    onTap: onTap,
    padding: const EdgeInsets.all(16),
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
                style: TextStyle(color: colors.muted, fontSize: 13),
              ),
            ],
          ),
        ),
        Icon(Iconsax.arrow_right_copy, color: colors.iconSecondary),
      ],
    ),
  );
}
