import 'dart:io';

import 'package:flutter/material.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

import '../../../../../core/theme/vihi_colors.dart';
import '../../../../../shared/widgets/vihi_image.dart';
import '../../../../../shared/widgets/vihi_pressable.dart';
import '../../../domain/entities/chat_message.dart';

class LocationMessageBubble extends StatelessWidget {
  final ChatMessage message;
  final VoidCallback onTap;

  const LocationMessageBubble({
    super.key,
    required this.message,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final data = message.data;
    final String address =
        (data?['address'] as String?) ?? (message.text ?? 'Location');
    final String? thumb = data?['thumbnail'] as String?;
    final bool isUrl =
        thumb != null &&
        (thumb.startsWith('http://') || thumb.startsWith('https://'));
    final bool isFile = thumb != null && !isUrl && File(thumb).existsSync();

    return VihiPressable(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      overlayAboveChild: true,
      child: SizedBox(
        width: 250,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 150,
              decoration: BoxDecoration(
                color: colors.surface2,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(16),
                ),
              ),
              clipBehavior: Clip.antiAlias,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  if (isUrl)
                    VihiImage(
                      url: thumb,
                      fit: BoxFit.cover,
                      placeholder: (_, _) => Container(color: colors.border),
                      errorWidget: (_, _, _) =>
                          Container(color: colors.border),
                    )
                  else if (isFile)
                    Image.file(File(thumb), fit: BoxFit.cover)
                  else
                    Container(color: colors.border),
                  Center(
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: const BoxDecoration(
                        color: Colors.blue,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.white,
                            blurRadius: 0,
                            spreadRadius: 2,
                          ),
                        ],
                      ),
                      child: const Icon(
                        Iconsax.location_copy,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                address,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: colors.textPrimary,
                  height: 1.3,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
