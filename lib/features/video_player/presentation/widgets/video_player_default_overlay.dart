import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_routes.dart';
import '../../../feed/domain/feed_video.dart';

/// Built-in overlay for the video player: creator avatar, username, and caption from [FeedVideo].
/// Caption is expandable: initially 2 lines with bold "more"; tap to expand, then bold "less" to shrink.
class VideoPlayerDefaultOverlay extends StatefulWidget {
  const VideoPlayerDefaultOverlay({super.key, required this.video});

  final FeedVideo video;

  @override
  State<VideoPlayerDefaultOverlay> createState() =>
      _VideoPlayerDefaultOverlayState();
}

class _VideoPlayerDefaultOverlayState extends State<VideoPlayerDefaultOverlay> {
  bool _captionExpanded = false;

  @override
  Widget build(BuildContext context) {
    final video = widget.video;
    final avatarUrl = video.creatorAvatarUrl;
    final creatorId = video.creatorId;
    final username = video.username.isEmpty
        ? '@username'
        : '@${video.username}';
    final caption = video.caption;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (video.isJob) ...[
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Material(
              color: Colors.white24,
              borderRadius: BorderRadius.circular(16),
              child: InkWell(
                onTap: video.jobSummary?.jobId != null
                    ? () => context.push(
                        AppRoutes.jobDetailWith(video.jobSummary!.jobId),
                      )
                    : null,
                borderRadius: BorderRadius.circular(16),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  child: Text(
                    video.jobSummary != null && video.jobSummary!.bidCount > 0
                        ? 'Job · ${video.jobSummary!.bidCount} bid${video.jobSummary!.bidCount == 1 ? '' : 's'}'
                        : 'Job',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
        InkWell(
          borderRadius: BorderRadius.circular(24),
          onTap: () {
            if (creatorId.isNotEmpty) {
              context.push(AppRoutes.viewProfileWithUser(creatorId));
            }
          },
          child: Row(
            children: [
              CircleAvatar(
                radius: 20,
                backgroundColor: Colors.white24,
                backgroundImage: (avatarUrl != null && avatarUrl.isNotEmpty)
                    ? NetworkImage(avatarUrl)
                    : null,
                child: (avatarUrl == null || avatarUrl.isEmpty)
                    ? Text(
                        video.username.isNotEmpty
                            ? video.username[0].toUpperCase()
                            : '?',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                          fontSize: 18,
                        ),
                      )
                    : null,
              ),
              const SizedBox(width: 8),
              Text(
                username,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),
        if (caption.isNotEmpty) ...[
          const SizedBox(height: 8),
          if (_captionExpanded)
            ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 120),
              child: SingleChildScrollView(
                child: Text(
                  caption,
                  style: const TextStyle(color: Colors.white, fontSize: 14),
                ),
              ),
            )
          else
            Text(
              caption,
              style: const TextStyle(color: Colors.white, fontSize: 14),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          GestureDetector(
            onTap: () {
              HapticFeedback.lightImpact();
              setState(() => _captionExpanded = !_captionExpanded);
            },
            behavior: HitTestBehavior.opaque,
            child: Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Text(
                _captionExpanded ? 'less' : 'more',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}
