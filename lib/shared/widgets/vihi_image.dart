import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/widgets.dart';

import '../../core/cache/app_media_cache_keys.dart';
import '../../core/cache/app_media_cache_manager.dart';
import 'skeletons.dart';

/// Standard widget for loading any network image in the app.
///
/// Auth for media CDN hosts is handled transparently by
/// [AppMediaCacheManager]'s [AuthenticatedFileService] -- callers just pass
/// the raw URL. Non-CDN URLs work identically (no cookie injected).
///
/// Usage:
/// ```dart
/// VihiImage(url: avatarUrl)
/// VihiImage(url: thumbnailUrl, fit: BoxFit.cover)
/// ```
class VihiImage extends StatelessWidget {
  const VihiImage({
    super.key,
    required this.url,
    this.width,
    this.height,
    this.fit,
    this.placeholder,
    this.errorWidget,
  });

  final String url;
  final double? width;
  final double? height;
  final BoxFit? fit;
  final Widget Function(BuildContext, String)? placeholder;
  final Widget Function(BuildContext, String, Object)? errorWidget;

  /// [ImageProvider] for use with [CircleAvatar.backgroundImage],
  /// [DecorationImage.image], etc.
  ///
  /// Auth is handled by the cache manager -- no token or ref needed.
  ///
  /// ```dart
  /// CircleAvatar(backgroundImage: VihiImage.provider(avatarUrl))
  /// ```
  static CachedNetworkImageProvider provider(String url) {
    return CachedNetworkImageProvider(
      url,
      cacheKey: mediaCacheKey(url),
      cacheManager: AppMediaCacheManager.instance,
    );
  }

  static Widget Function(BuildContext, String) skeletonPlaceholder({
    double? width,
    double? height,
    BorderRadiusGeometry? borderRadius,
    VihiSkeletonTone tone = VihiSkeletonTone.light,
  }) {
    assert(width == null || width >= 0);
    assert(height == null || height >= 0);
    return (context, url) {
      return VihiSkeletonGroup(
        tone: tone,
        child: VihiSkeleton(
          width: width,
          height: height,
          borderRadius: borderRadius,
          tone: tone,
        ),
      );
    };
  }

  static Widget Function(BuildContext, String) avatarSkeletonPlaceholder({
    double size = 48,
    VihiSkeletonTone tone = VihiSkeletonTone.light,
  }) {
    assert(size >= 0);
    return (context, url) {
      return VihiSkeletonGroup(
        tone: tone,
        child: VihiSkeletonAvatar(size: size, tone: tone),
      );
    };
  }

  @override
  Widget build(BuildContext context) {
    final cacheKey = mediaCacheKey(url);

    return CachedNetworkImage(
      key: ValueKey<String>(cacheKey),
      imageUrl: url,
      cacheKey: cacheKey,
      cacheManager: AppMediaCacheManager.instance,
      width: width,
      height: height,
      fit: fit,
      placeholder: placeholder,
      // Fall back to a neutral box on load failure so a transient network error
      // never leaves a raw broken/blank image (and so callers that omit an
      // errorWidget still degrade gracefully).
      errorWidget: errorWidget ?? _defaultErrorWidget,
    );
  }

  Widget _defaultErrorWidget(BuildContext context, String url, Object error) {
    return SizedBox(
      width: width,
      height: height,
      child: const ColoredBox(color: Color(0x11000000)),
    );
  }
}
