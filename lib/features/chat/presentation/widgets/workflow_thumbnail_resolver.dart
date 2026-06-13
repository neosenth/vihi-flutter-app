import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/util/safe_url.dart';
import '../../../feed/domain/feed_content.dart';
import '../../../feed/presentation/providers/feed_providers.dart';

/// Resolves the display thumbnail URL for a workflow surface (ribbon, card,
/// dialog): prefers the shared video's thumbnail when a [contentId] is present,
/// otherwise falls back to [mediaUrl]. Returns a sanitized URL or null.
///
/// Single source of truth — previously duplicated verbatim in the gig ribbon
/// and the workflow details dialog.
String? resolveWorkflowThumbnailUrl(
  WidgetRef ref, {
  required String contentId,
  required String mediaUrl,
}) {
  final normalizedContentId = contentId.trim();
  final previewAsync = normalizedContentId.isNotEmpty
      ? ref.watch(singleVideoForShareProvider(normalizedContentId))
      : const AsyncValue<List<FeedContent>>.data(<FeedContent>[]);
  final previewThumbnail = previewAsync.maybeWhen(
    data: (videos) {
      if (videos.isEmpty) return null;
      final thumbnailUrl = videos.first.thumbnailUrl;
      if (thumbnailUrl == null || thumbnailUrl.isEmpty) return null;
      return SafeUrl.sanitizeNetworkUrl(thumbnailUrl);
    },
    orElse: () => null,
  );
  final trimmedMedia = mediaUrl.trim();
  final fallbackUrl = trimmedMedia.isEmpty
      ? null
      : SafeUrl.sanitizeNetworkUrl(trimmedMedia);
  return previewThumbnail ?? fallbackUrl;
}
