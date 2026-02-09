import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:media_kit/media_kit.dart';
import 'package:media_kit_video/media_kit_video.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/network/media_url.dart';
import '../media/chat_media_cache_manager.dart';
import '../../domain/entities/chat_media_item.dart';

/// WhatsApp-like full-screen gallery: swipe left/right through chat images and videos.
/// Videos show thumbnail + play button; tap play to play in place (media_kit).
class ChatMediaPreviewScreen extends StatefulWidget {
  final List<ChatMediaItem> mediaItems;
  final int initialIndex;
  final String? mediaToken;

  const ChatMediaPreviewScreen({
    super.key,
    required this.mediaItems,
    this.initialIndex = 0,
    this.mediaToken,
  });

  /// Build from route extra: extra['mediaItems'] (List<Map>), extra['initialIndex'] (int).
  static List<ChatMediaItem>? mediaItemsFromExtra(Object? extra) {
    if (extra is! Map) return null;
    final list = extra['mediaItems'];
    if (list is! List) return null;
    return ChatMediaItem.listFromJson(list.cast<Map<String, dynamic>>());
  }

  static int initialIndexFromExtra(Object? extra) {
    if (extra is! Map) return 0;
    return extra['initialIndex'] as int? ?? 0;
  }

  static String? mediaTokenFromExtra(Object? extra) {
    if (extra is! Map) return null;
    return extra['mediaToken'] as String?;
  }

  @override
  State<ChatMediaPreviewScreen> createState() => _ChatMediaPreviewScreenState();
}

class _ChatMediaPreviewScreenState extends State<ChatMediaPreviewScreen> {
  late PageController _pageController;
  late int _currentIndex;
  late Player _player;
  late VideoController _videoController;
  int? _playingVideoPageIndex;
  int? _loadingVideoPageIndex;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(
      initialPage: widget.initialIndex.clamp(0, widget.mediaItems.length - 1),
    );
    _currentIndex = widget.initialIndex.clamp(0, widget.mediaItems.length - 1);
    _player = Player();
    _videoController = VideoController(
      _player,
      configuration: const VideoControllerConfiguration(
        enableHardwareAcceleration: false,
      ),
    );
  }

  @override
  void dispose() {
    _player.dispose();
    _pageController.dispose();
    super.dispose();
  }

  void _onPageChanged(int index) {
    if (_playingVideoPageIndex != null) {
      _player.pause();
      _playingVideoPageIndex = null;
    }
    _loadingVideoPageIndex = null;
    setState(() => _currentIndex = index);
  }

  Future<void> _playVideoAt(int pageIndex) async {
    if (pageIndex < 0 || pageIndex >= widget.mediaItems.length) return;
    final item = widget.mediaItems[pageIndex];
    if (!item.isVideo) return;
    final path = item.path;
    if (path.startsWith('http://') || path.startsWith('https://')) {
      if (isMediaCdnUrl(path) &&
          (widget.mediaToken == null || widget.mediaToken!.isEmpty)) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Preparing media access… try again in a moment'),
          ),
        );
        return;
      }
      setState(() => _loadingVideoPageIndex = pageIndex);
      try {
        final resolved = addMediaTokenToCdnUrl(path, widget.mediaToken);
        final key = stableMediaCacheKey(path);
        final cached = await ChatMediaCacheManager.instance.getFileFromCache(
          key,
        );
        if (cached != null && await cached.file.exists()) {
          _player.open(Media(cached.file.path));
        } else {
          final file = await ChatMediaCacheManager.instance.getSingleFile(
            resolved,
            key: key,
          );
          _player.open(Media(file.path));
        }
        _player.play();
        if (mounted) {
          setState(() {
            _playingVideoPageIndex = pageIndex;
            _loadingVideoPageIndex = null;
          });
        }
      } catch (e) {
        if (!mounted) return;
        setState(() => _loadingVideoPageIndex = null);
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Failed to load video: $e')));
      }
    } else {
      _player.open(Media(path));
      _player.play();
      setState(() => _playingVideoPageIndex = pageIndex);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.mediaItems.isEmpty) {
      return Scaffold(
        backgroundColor: Colors.black,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          leading: IconButton(
            icon: const Icon(Icons.close, color: Colors.white),
            onPressed: () => context.pop(),
          ),
        ),
        body: const Center(
          child: Text('No media', style: TextStyle(color: Colors.white)),
        ),
      );
    }

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          PageView.builder(
            controller: _pageController,
            itemCount: widget.mediaItems.length,
            onPageChanged: _onPageChanged,
            itemBuilder: (context, index) {
              final item = widget.mediaItems[index];
              return item.isVideo
                  ? _VideoPage(
                      item: item,
                      isPlaying: _playingVideoPageIndex == index,
                      isLoading: _loadingVideoPageIndex == index,
                      videoController: _videoController,
                      onPlayTap: () => _playVideoAt(index),
                      mediaToken: widget.mediaToken,
                    )
                  : _ImagePage(item: item, mediaToken: widget.mediaToken);
            },
          ),
          SafeArea(
            child: Column(
              children: [
                Align(
                  alignment: Alignment.topLeft,
                  child: IconButton(
                    icon: const Icon(
                      Icons.close,
                      color: Colors.white,
                      size: 28,
                    ),
                    onPressed: () => context.pop(),
                  ),
                ),
                const Spacer(),
                if (widget.mediaItems.length > 1)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 24),
                    child: Text(
                      '${_currentIndex + 1} / ${widget.mediaItems.length}',
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 14,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ImagePage extends StatelessWidget {
  final ChatMediaItem item;
  final String? mediaToken;

  const _ImagePage({required this.item, this.mediaToken});

  @override
  Widget build(BuildContext context) {
    final path = item.path;
    final isUrl = path.startsWith('http://') || path.startsWith('https://');
    final resolved = isUrl ? addMediaTokenToCdnUrl(path, mediaToken) : null;
    return InteractiveViewer(
      minScale: 0.5,
      maxScale: 4,
      child: Center(
        child: isUrl
            ? CachedNetworkImage(
                imageUrl: resolved ?? path,
                cacheKey: stableMediaCacheKey(path),
                cacheManager: ChatMediaCacheManager.instance,
                useOldImageOnUrlChange: true,
                fit: BoxFit.contain,
                placeholder: (context, url) => const Center(
                  child: SizedBox(
                    width: 28,
                    height: 28,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                ),
                errorWidget: (context, url, error) => const Icon(
                  Icons.broken_image,
                  color: Colors.white54,
                  size: 64,
                ),
              )
            : Image.file(
                File(path),
                fit: BoxFit.contain,
                errorBuilder: (context, error, stackTrace) => const Icon(
                  Icons.broken_image,
                  color: Colors.white54,
                  size: 64,
                ),
              ),
      ),
    );
  }
}

class _VideoPage extends StatelessWidget {
  final ChatMediaItem item;
  final bool isPlaying;
  final bool isLoading;
  final VideoController videoController;
  final VoidCallback onPlayTap;
  final String? mediaToken;

  const _VideoPage({
    required this.item,
    required this.isPlaying,
    required this.isLoading,
    required this.videoController,
    required this.onPlayTap,
    this.mediaToken,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        if (isPlaying)
          Center(
            child: Video(
              controller: videoController,
              fit: BoxFit.contain,
              fill: Colors.black,
            ),
          )
        else
          _VideoThumbnail(
            path: item.path,
            thumbnailPath: item.thumbnailPath,
            mediaToken: mediaToken,
          ),
        if (!isPlaying)
          Center(
            child: GestureDetector(
              onTap: isLoading ? null : onPlayTap,
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.black45,
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 2),
                ),
                child: isLoading
                    ? const SizedBox(
                        width: 36,
                        height: 36,
                        child: CircularProgressIndicator(
                          strokeWidth: 3,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            Colors.white,
                          ),
                        ),
                      )
                    : const Icon(Iconsax.play, color: Colors.white, size: 48),
              ),
            ),
          ),
      ],
    );
  }
}

class _VideoThumbnail extends StatelessWidget {
  final String path;
  final String? thumbnailPath;
  final String? mediaToken;

  const _VideoThumbnail({
    required this.path,
    this.thumbnailPath,
    this.mediaToken,
  });

  @override
  Widget build(BuildContext context) {
    final url = thumbnailPath ?? path;
    final isUrl = url.startsWith('http://') || url.startsWith('https://');
    if (isUrl) {
      // If we don't have a real image thumbnail, don't try to decode the video URL as an image.
      if (thumbnailPath == null ||
          thumbnailPath!.isEmpty ||
          looksLikeVideoUrl(url)) {
        return Container(
          color: AppColors.border,
          child: const Center(
            child: Icon(Iconsax.video, color: Colors.white54, size: 64),
          ),
        );
      }
      // Avoid fetching CDN content without token.
      if (isMediaCdnUrl(url) && (mediaToken == null || mediaToken!.isEmpty)) {
        return Container(
          color: AppColors.border,
          child: const Center(
            child: SizedBox(
              width: 28,
              height: 28,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
          ),
        );
      }
      final resolved = addMediaTokenToCdnUrl(url, mediaToken);
      return CachedNetworkImage(
        imageUrl: resolved,
        cacheKey: stableMediaCacheKey(url),
        cacheManager: ChatMediaCacheManager.instance,
        useOldImageOnUrlChange: true,
        fit: BoxFit.contain,
        placeholder: (context, url) => Container(
          color: AppColors.border,
          child: const Center(
            child: SizedBox(
              width: 28,
              height: 28,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
          ),
        ),
        errorWidget: (context, url, error) => Container(
          color: AppColors.border,
          child: const Center(
            child: Icon(Iconsax.video, color: Colors.white54, size: 64),
          ),
        ),
      );
    }
    if (File(url).existsSync()) {
      return Image.file(File(url), fit: BoxFit.contain);
    }
    return Container(
      color: AppColors.border,
      child: const Center(
        child: Icon(Iconsax.video, color: Colors.white54, size: 64),
      ),
    );
  }
}
