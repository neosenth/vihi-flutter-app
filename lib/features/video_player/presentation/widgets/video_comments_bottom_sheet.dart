import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

import '../../../feed/domain/video_comment.dart';

/// Whether the video comments bottom sheet is currently open.
/// Used so video playback is not paused when the sheet is shown.
bool get isVideoCommentSheetOpen => _videoCommentSheetOpen;
bool _videoCommentSheetOpen = false;

/// Bottom sheet to view and write comments for a video.
/// Takes [videoId] and optional [fetchComments] / [postComment].
/// When not provided, uses a stub: empty list and local-only post so the UI can be wired later.
void showVideoCommentsBottomSheet(
  BuildContext context, {
  required String videoId,
  Future<List<VideoComment>> Function(String videoId)? fetchComments,
  Future<void> Function(String videoId, String text)? postComment,
}) {
  _videoCommentSheetOpen = true;
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (context) => VideoCommentsBottomSheet(
      videoId: videoId,
      fetchComments: fetchComments,
      postComment: postComment,
    ),
  ).whenComplete(() {
    _videoCommentSheetOpen = false;
  });
}

class VideoCommentsBottomSheet extends StatefulWidget {
  const VideoCommentsBottomSheet({
    super.key,
    required this.videoId,
    this.fetchComments,
    this.postComment,
  });

  final String videoId;
  final Future<List<VideoComment>> Function(String videoId)? fetchComments;
  final Future<void> Function(String videoId, String text)? postComment;

  @override
  State<VideoCommentsBottomSheet> createState() =>
      _VideoCommentsBottomSheetState();
}

class _VideoCommentsBottomSheetState extends State<VideoCommentsBottomSheet> {
  final TextEditingController _controller = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  List<VideoComment> _comments = [];
  bool _loading = true;
  String? _error;
  bool _posting = false;

  @override
  void initState() {
    super.initState();
    _loadComments();
  }

  Future<void> _loadComments() async {
    if (widget.fetchComments != null) {
      setState(() {
        _loading = true;
        _error = null;
      });
      try {
        final list = await widget.fetchComments!(widget.videoId);
        if (mounted) setState(() => _comments = list);
      } catch (e) {
        if (mounted) setState(() => _error = e.toString());
      } finally {
        if (mounted) setState(() => _loading = false);
      }
    } else {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _sendComment() async {
    final text = _controller.text.trim();
    if (text.isEmpty) return;

    if (widget.postComment != null) {
      setState(() => _posting = true);
      try {
        await widget.postComment!(widget.videoId, text);
        _controller.clear();
        await _loadComments();
      } finally {
        if (mounted) setState(() => _posting = false);
      }
    } else {
      HapticFeedback.lightImpact();
      setState(() {
        _comments = [
          ..._comments,
          VideoComment(
            id: 'stub-${DateTime.now().millisecondsSinceEpoch}',
            authorUsername: 'You',
            text: text,
            createdAt: DateTime.now(),
          ),
        ];
        _controller.clear();
      });
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bottomPadding = MediaQuery.of(context).viewInsets.bottom;

    return DraggableScrollableSheet(
      initialChildSize: 0.6,
      minChildSize: 0.4,
      maxChildSize: 0.95,
      builder: (context, scrollController) {
        return Container(
          decoration: const BoxDecoration(
            color: Colors.black87,
            borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 12),
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.white24,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Comments',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: _loading
                    ? const Center(
                        child: CircularProgressIndicator(color: Colors.white70),
                      )
                    : _error != null
                        ? Center(
                            child: Text(
                              _error!,
                              style: const TextStyle(color: Colors.white70),
                              textAlign: TextAlign.center,
                            ),
                          )
                        : _comments.isEmpty
                            ? const Center(
                                child: Text(
                                  'No comments yet.',
                                  style: TextStyle(color: Colors.white54),
                                ),
                              )
                            : ListView.builder(
                                controller: scrollController,
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 16, vertical: 8),
                                itemCount: _comments.length,
                                itemBuilder: (context, index) {
                                  final c = _comments[index];
                                  return Padding(
                                    padding: const EdgeInsets.only(bottom: 16),
                                    child: Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        CircleAvatar(
                                          radius: 18,
                                          backgroundColor: Colors.white24,
                                          child: Text(
                                            c.authorUsername.isNotEmpty
                                                ? c.authorUsername[0]
                                                    .toUpperCase()
                                                : '?',
                                            style: const TextStyle(
                                                color: Colors.white,
                                                fontWeight: FontWeight.w600),
                                          ),
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                '@${c.authorUsername}',
                                                style: const TextStyle(
                                                  color: Colors.white70,
                                                  fontSize: 12,
                                                ),
                                              ),
                                              const SizedBox(height: 2),
                                              Text(
                                                c.text,
                                                style: const TextStyle(
                                                  color: Colors.white,
                                                  fontSize: 14,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  );
                                },
                              ),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(16, 8, 16, 8 + bottomPadding),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _controller,
                        focusNode: _focusNode,
                        style: const TextStyle(color: Colors.white),
                        decoration: InputDecoration(
                          hintText: 'Add a comment...',
                          hintStyle: TextStyle(color: Colors.white.withValues(alpha: 0.5)),
                          filled: true,
                          fillColor: Colors.white12,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(24),
                            borderSide: BorderSide.none,
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 12,
                          ),
                        ),
                        onSubmitted: (_) => _sendComment(),
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton(
                      onPressed: _posting ? null : _sendComment,
                      icon: _posting
                          ? const SizedBox(
                              width: 24,
                              height: 24,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white70,
                              ),
                            )
                          : const Icon(
                              Iconsax.send_1_copy,
                              color: Colors.white,
                            ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
