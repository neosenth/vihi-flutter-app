import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:photo_manager/photo_manager.dart';
import '../../../../core/theme/vihi_colors.dart';

class AssetEntityImage extends StatelessWidget {
  final AssetEntity asset;
  final bool isOriginal;
  final ThumbnailSize? thumbnailSize;
  final BoxFit fit;
  final Widget Function(BuildContext, Object, StackTrace?)? errorBuilder;

  const AssetEntityImage(
    this.asset, {
    super.key,
    this.isOriginal = false,
    this.thumbnailSize,
    this.fit = BoxFit.cover,
    this.errorBuilder,
  });

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Uint8List?>(
      future: asset.thumbnailDataWithSize(
        thumbnailSize ?? const ThumbnailSize.square(400),
      ),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.done &&
            snapshot.data != null) {
          return Image.memory(
            snapshot.data!,
            fit: fit,
            errorBuilder:
                errorBuilder ??
                (context, error, stackTrace) => const SizedBox(),
          );
        }
        return Container(color: context.colors.shimmer);
      },
    );
  }
}

/// Custom TextEditingController that styles mentions with grey background
class MentionTextEditingController extends TextEditingController {
  @override
  TextSpan buildTextSpan({
    required BuildContext context,
    TextStyle? style,
    required bool withComposing,
  }) {
    final colors = context.colors;
    final text = this.text;
    final List<TextSpan> spans = [];
    // Combined regex for both mentions (@username) and hashtags (#tag)
    final combinedRegex = RegExp(r'(@\w+)|(#\w+)');
    int lastMatchEnd = 0;

    for (final match in combinedRegex.allMatches(text)) {
      // Add text before mention/hashtag
      if (match.start > lastMatchEnd) {
        spans.add(
          TextSpan(
            text: text.substring(lastMatchEnd, match.start),
            style: style,
          ),
        );
      }

      // Add styled mention or hashtag with grey background
      spans.add(
        TextSpan(
          text: match.group(0),
          style: style?.copyWith(
            backgroundColor: colors.surface2,
            color: colors.primary,
            fontWeight: FontWeight.w600,
          ),
        ),
      );

      lastMatchEnd = match.end;
    }

    // Add remaining text
    if (lastMatchEnd < text.length) {
      spans.add(TextSpan(text: text.substring(lastMatchEnd), style: style));
    }

    return TextSpan(style: style, children: spans);
  }
}
