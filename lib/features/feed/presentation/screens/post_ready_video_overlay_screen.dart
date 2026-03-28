import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

import '../../../video_player/presentation/providers/global_video_player_pool_provider.dart';
import '../../../video_player/presentation/widgets/full_screen_video_player.dart';
import '../../domain/feed_content.dart';

class PostReadyVideoOverlayArgs {
  const PostReadyVideoOverlayArgs({required this.video});

  final FeedContent video;
}

class PostReadyVideoOverlayScreen extends ConsumerWidget {
  const PostReadyVideoOverlayScreen({super.key, required this.args});

  final PostReadyVideoOverlayArgs args;

  static const SystemUiOverlayStyle _overlayStyle = SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
    statusBarBrightness: Brightness.dark,
    systemNavigationBarColor: Colors.black,
    systemNavigationBarIconBrightness: Brightness.light,
  );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pool = ref.watch(globalVideoPlayerPoolProvider);
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: _overlayStyle,
      child: Scaffold(
        backgroundColor: Colors.black,
        body: FullScreenVideoPlayer(
          videos: AsyncValue.data([args.video]),
          poolOwnerId: 'post_ready',
          initialIndex: 0,
          reusePool: pool,
          topBar: _PostReadyTopBar(onClose: () => context.pop()),
        ),
      ),
    );
  }
}

class _PostReadyTopBar extends StatelessWidget {
  const _PostReadyTopBar({required this.onClose});

  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Iconsax.close_circle_copy, color: Colors.white),
            onPressed: onClose,
          ),
          const SizedBox(width: 4),
          const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Post ready',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                'Your processed video is now live.',
                style: TextStyle(color: Colors.white70, fontSize: 12),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
