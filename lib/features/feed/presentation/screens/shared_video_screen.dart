import 'package:flutter/material.dart';

import 'chat_shared_video_feed_screen.dart';

/// Backward-compatible wrapper for shared video deep-link route.
/// The actual experience is now unified with [ChatSharedVideoFeedScreen].
class SharedVideoScreen extends StatelessWidget {
  const SharedVideoScreen({super.key, required this.videoId});

  final String videoId;

  @override
  Widget build(BuildContext context) {
    return ChatSharedVideoFeedScreen(videoId: videoId);
  }
}
