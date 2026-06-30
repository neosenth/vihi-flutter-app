import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:video_player/video_player.dart';

import '../../../../app.dart';
import '../../../../core/cache/app_media_cache.dart';
import '../../../../core/network/media_url.dart';
import '../../../../core/theme/vihi_colors.dart';
import '../../../../core/services/app_shutdown_coordinator.dart';
import '../../../../core/services/video_controller.dart';
import '../../../../shared/widgets/vihi_image.dart';
import '../../domain/entities/chat_media_item.dart';

/// WhatsApp-like full-screen gallery: swipe left/right through chat images and videos.
/// Videos show thumbnail + play button; tap play to play in place (native video_player).
class ChatMediaPreviewScreen extends StatefulWidget {
  final List<ChatMediaItem> mediaItems;
  final int initialIndex;
  final Widget Function(VideoPlayerController controller)? videoBuilder;
  final VideoPlayerController Function(File file)? controllerFactory;

  const ChatMediaPreviewScreen({
    super.key,
    required this.mediaItems,
    this.initialIndex = 0,
    this.videoBuilder,
    this.controllerFactory,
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

  @override
  State<ChatMediaPreviewScreen> createState() => _ChatMediaPreviewScreenState();
}

class _ChatMediaPreviewScreenState extends State<ChatMediaPreviewScreen> {
  late PageController _pageController;
  late int _currentIndex;
  int? _playingVideoPageIndex;
  int? _loadingVideoPageIndex;
  late final ChatMediaPreviewPlaybackController _playbackController;
  final Object _shutdownHookToken = Object();

  @override
  void initState() {
    super.initState();
    _playbackController = ChatMediaPreviewPlaybackController(
      controllerFactory: widget.controllerFactory,
    );
    AppShutdownCoordinator.instance.registerShutdownHook(
      _shutdownHookToken,
      _shutdownActivePreview,
    );
    _pageController = PageController(
      initialPage: widget.initialIndex.clamp(0, widget.mediaItems.length - 1),
    );
    _currentIndex = widget.initialIndex.clamp(0, widget.mediaItems.length - 1);
  }

  @override
  void dispose() {
    AppShutdownCoordinator.instance.unregisterShutdownHook(_shutdownHookToken);
    unawaited(_shutdownActivePreview(notifyUi: false));
    _pageController.dispose();
    super.dispose();
  }

  void _onPageChanged(int index) {
    unawaited(_shutdownActivePreview());
    setState(() => _currentIndex = index);
  }

  Future<void> _shutdownActivePreview({bool notifyUi = true}) async {
    final disposeFuture = _playbackController.disposeActiveController();
    if (notifyUi && mounted) {
      setState(() {
        _playingVideoPageIndex = null;
        _loadingVideoPageIndex = null;
      });
    } else {
      _playingVideoPageIndex = null;
      _loadingVideoPageIndex = null;
    }
    await disposeFuture;
  }

  Future<void> _playVideoAt(int pageIndex) async {
    if (pageIndex < 0 || pageIndex >= widget.mediaItems.length) return;
    final item = widget.mediaItems[pageIndex];
    if (!item.isVideo) return;
    final path = item.path;
    if (path.startsWith('http://') || path.startsWith('https://')) {
      setState(() => _loadingVideoPageIndex = pageIndex);
      try {
        final key = mediaCacheKey(path);
        final cached = await AppMediaCacheManager.instance.getFileFromCache(
          key,
        );
        final file = cached != null && await cached.file.exists()
            ? cached.file
            : await AppMediaCacheManager.instance.getSingleFile(path, key: key);
        await _playbackController.openLocalVideo(file, pageIndex);
        if (mounted) {
          setState(() {
            _playingVideoPageIndex = pageIndex;
            _loadingVideoPageIndex = null;
          });
        }
      } catch (e) {
        if (!mounted) return;
        setState(() => _loadingVideoPageIndex = null);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(context.l10n.failedToLoadVideoWithError('$e')),
          ),
        );
      }
    } else {
      await _playbackController.openLocalVideo(File(path), pageIndex);
      if (mounted) {
        setState(() {
          if (_playbackController.activeControllerPageIndex == pageIndex) {
            _playingVideoPageIndex = pageIndex;
          }
        });
      }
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
        body: Center(
          child: Text(
            context.l10n.noMedia,
            style: const TextStyle(color: Colors.white),
          ),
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
                      videoController: isAppShuttingDown
                          ? null
                          : _playbackController.activeControllerPageIndex ==
                                index
                          ? _playbackController.activeController
                          : null,
                      videoBuilder: widget.videoBuilder,
                      onPlayTap: () => _playVideoAt(index),
                    )
                  : _ImagePage(item: item);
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

class ChatMediaPreviewPlaybackController {
  ChatMediaPreviewPlaybackController({this.controllerFactory});

  final VideoPlayerController Function(File file)? controllerFactory;
  VideoPlayerController? activeController;
  int? activeControllerPageIndex;

  Future<void> disposeActiveController() async {
    final controller = activeController;
    activeController = null;
    activeControllerPageIndex = null;
    await disposeVideoController(controller, pauseFirst: !isAppShuttingDown);
  }

  Future<void> openLocalVideo(File file, int pageIndex) async {
    await disposeActiveController();
    final controller =
        controllerFactory?.call(file) ??
        createFileVideoController(
          file,
          videoPlayerOptions: VideoPlayerOptions(
            mixWithOthers: true,
            allowBackgroundPlayback: false,
          ),
        );
    activeController = controller;
    activeControllerPageIndex = pageIndex;
    final configured = await configureVideoController(
      controller,
      looping: true,
      autoplay: false,
    );
    if (!configured) {
      if (identical(activeController, controller)) {
        activeController = null;
        activeControllerPageIndex = null;
      }
      await disposeVideoController(controller, pauseFirst: false);
      return;
    }
    if (activeController != controller) {
      await disposeVideoController(controller, pauseFirst: false);
      return;
    }
    if (isAppShuttingDown) {
      activeController = null;
      activeControllerPageIndex = null;
      await disposeVideoController(controller, pauseFirst: false);
      return;
    }
    await playVideoController(controller);
  }
}

class _ImagePage extends StatelessWidget {
  final ChatMediaItem item;

  const _ImagePage({required this.item});

  @override
  Widget build(BuildContext context) {
    final path = item.path;
    final isUrl = path.startsWith('http://') || path.startsWith('https://');
    return InteractiveViewer(
      minScale: 0.5,
      maxScale: 4,
      child: Center(
        child: isUrl
            ? VihiImage(
                url: path,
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
  final VideoPlayerController? videoController;
  final Widget Function(VideoPlayerController controller)? videoBuilder;
  final VoidCallback onPlayTap;

  const _VideoPage({
    required this.item,
    required this.isPlaying,
    required this.isLoading,
    required this.videoController,
    required this.videoBuilder,
    required this.onPlayTap,
  });

  @override
  Widget build(BuildContext context) {
    if (isAppShuttingDown) {
      return _VideoThumbnail(
        path: item.path,
        thumbnailPath: item.thumbnailPath,
      );
    }
    return Stack(
      fit: StackFit.expand,
      children: [
        if (isPlaying)
          videoController != null && videoController!.value.isInitialized
              ? Center(
                  child: AspectRatio(
                    aspectRatio: videoController!.value.aspectRatio > 0
                        ? videoController!.value.aspectRatio
                        : 1,
                    child:
                        videoBuilder?.call(videoController!) ??
                        VideoPlayer(videoController!),
                  ),
                )
              : const Center(
                  child: CircularProgressIndicator(
                    strokeWidth: 3,
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                  ),
                )
        else
          _VideoThumbnail(path: item.path, thumbnailPath: item.thumbnailPath),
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

  const _VideoThumbnail({required this.path, this.thumbnailPath});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final url = thumbnailPath ?? path;
    final isUrl = url.startsWith('http://') || url.startsWith('https://');
    if (isUrl) {
      if (thumbnailPath == null ||
          thumbnailPath!.isEmpty ||
          looksLikeVideoUrl(url)) {
        return Container(
          color: colors.border,
          child: const Center(
            child: Icon(Iconsax.video, color: Colors.white54, size: 64),
          ),
        );
      }
      return VihiImage(
        url: url,
        fit: BoxFit.contain,
        placeholder: (context, url) => Container(
          color: colors.border,
          child: const Center(
            child: SizedBox(
              width: 28,
              height: 28,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
          ),
        ),
        errorWidget: (context, url, error) => Container(
          color: colors.border,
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
      color: colors.border,
      child: const Center(
        child: Icon(Iconsax.video, color: Colors.white54, size: 64),
      ),
    );
  }
}
