import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

import '../../../../core/util/user_facing_error.dart';
import '../../../feed/domain/video_comment.dart';

/// Maximum allowed comment length (client-side). Backend should enforce the same.
const int maxVideoCommentLength = 2000;

/// Whether the video comments bottom sheet is currently open.
/// Used so video playback is not paused when the sheet is shown.
bool get isVideoCommentSheetOpen => _videoCommentSheetOpen;
bool _videoCommentSheetOpen = false;

/// Bottom sheet to view and write comments for a video.
/// Takes [videoId] and optional [fetchComments] / [postComment] / [updateComment] / [deleteComment].
/// [currentUsername] when set is used to show Edit/Delete only on the current user's comments.
void showVideoCommentsBottomSheet(
  BuildContext context, {
  required String videoId,
  String? currentUsername,
  Future<List<VideoComment>> Function(String videoId)? fetchComments,
  Future<void> Function(
    String videoId,
    String text, {
    int? currentCommentCount,
  })?
  postComment,
  Future<void> Function(String commentId, String text)? updateComment,
  Future<void> Function(String commentId, String videoId)? deleteComment,
}) {
  _videoCommentSheetOpen = true;
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (context) => VideoCommentsBottomSheet(
      videoId: videoId,
      currentUsername: currentUsername,
      fetchComments: fetchComments,
      postComment: postComment,
      updateComment: updateComment,
      deleteComment: deleteComment,
    ),
  ).whenComplete(() {
    _videoCommentSheetOpen = false;
  });
}

class VideoCommentsBottomSheet extends StatefulWidget {
  const VideoCommentsBottomSheet({
    super.key,
    required this.videoId,
    this.currentUsername,
    this.fetchComments,
    this.postComment,
    this.updateComment,
    this.deleteComment,
  });

  final String videoId;
  final String? currentUsername;
  final Future<List<VideoComment>> Function(String videoId)? fetchComments;
  final Future<void> Function(
    String videoId,
    String text, {
    int? currentCommentCount,
  })?
  postComment;
  final Future<void> Function(String commentId, String text)? updateComment;
  final Future<void> Function(String commentId, String videoId)? deleteComment;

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
  String? _updatingCommentId;
  String? _deletingCommentId;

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
        if (mounted) {
          setState(
            () => _error = userFacingErrorMessage(
              e,
              genericMessage: genericLoadError,
            ),
          );
        }
      } finally {
        if (mounted) setState(() => _loading = false);
      }
    } else {
      if (mounted) setState(() => _loading = false);
    }
  }

  bool _isOwnComment(VideoComment c) {
    if (widget.currentUsername == null || widget.currentUsername!.isEmpty) {
      return false;
    }
    return c.authorUsername == widget.currentUsername;
  }

  Future<void> _editComment(VideoComment c) async {
    if (widget.updateComment == null) return;
    final textController = TextEditingController(text: c.text);
    final result = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.grey[900],
        title: const Text(
          'Edit comment',
          style: TextStyle(color: Colors.white),
        ),
        content: TextField(
          controller: textController,
          style: const TextStyle(color: Colors.white),
          decoration: InputDecoration(
            hintText: 'Comment text',
            hintStyle: TextStyle(color: Colors.white.withValues(alpha: 0.5)),
            counterText: '',
          ),
          maxLines: 3,
          maxLength: maxVideoCommentLength,
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(textController.text.trim()),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    textController.dispose();
    if (result == null || result.isEmpty || !mounted) return;
    if (result.length > maxVideoCommentLength) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Comment must be $maxVideoCommentLength characters or fewer',
            ),
          ),
        );
      }
      return;
    }
    setState(() => _updatingCommentId = c.id);
    try {
      await widget.updateComment!(c.id, result);
      if (mounted) await _loadComments();
    } finally {
      if (mounted) setState(() => _updatingCommentId = null);
    }
  }

  Future<void> _deleteComment(VideoComment c) async {
    if (widget.deleteComment == null) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.grey[900],
        title: const Text(
          'Delete comment?',
          style: TextStyle(color: Colors.white),
        ),
        content: const Text(
          'This comment will be removed.',
          style: TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    setState(() => _deletingCommentId = c.id);
    try {
      await widget.deleteComment!(c.id, widget.videoId);
      if (mounted) await _loadComments();
    } finally {
      if (mounted) setState(() => _deletingCommentId = null);
    }
  }

  Future<void> _sendComment() async {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    if (text.length > maxVideoCommentLength) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Comment must be $maxVideoCommentLength characters or fewer',
            ),
          ),
        );
      }
      return;
    }

    if (widget.postComment != null) {
      setState(() => _posting = true);
      try {
        await widget.postComment!(
          widget.videoId,
          text,
          currentCommentCount: _comments.length,
        );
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
                          horizontal: 16,
                          vertical: 8,
                        ),
                        itemCount: _comments.length,
                        itemBuilder: (context, index) {
                          final c = _comments[index];
                          final canEditDelete =
                              (widget.updateComment != null ||
                                  widget.deleteComment != null) &&
                              _isOwnComment(c);
                          final isUpdating = _updatingCommentId == c.id;
                          final isDeleting = _deletingCommentId == c.id;
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 16),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                CircleAvatar(
                                  radius: 18,
                                  backgroundColor: Colors.white24,
                                  child: Text(
                                    c.authorUsername.isNotEmpty
                                        ? c.authorUsername[0].toUpperCase()
                                        : '?',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w600,
                                    ),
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
                                if (canEditDelete)
                                  PopupMenuButton<String>(
                                    enabled: !isUpdating && !isDeleting,
                                    icon: isUpdating || isDeleting
                                        ? const SizedBox(
                                            width: 20,
                                            height: 20,
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2,
                                              color: Colors.white70,
                                            ),
                                          )
                                        : const Icon(
                                            Iconsax.more_copy,
                                            color: Colors.white54,
                                            size: 20,
                                          ),
                                    color: Colors.grey[850],
                                    onSelected: (value) {
                                      if (value == 'edit') {
                                        _editComment(c);
                                      } else if (value == 'delete') {
                                        _deleteComment(c);
                                      }
                                    },
                                    itemBuilder: (context) => [
                                      if (widget.updateComment != null)
                                        const PopupMenuItem<String>(
                                          value: 'edit',
                                          child: Text('Edit'),
                                        ),
                                      if (widget.deleteComment != null)
                                        const PopupMenuItem<String>(
                                          value: 'delete',
                                          child: Text(
                                            'Delete',
                                            style: TextStyle(color: Colors.red),
                                          ),
                                        ),
                                    ],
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
                          hintStyle: TextStyle(
                            color: Colors.white.withValues(alpha: 0.5),
                          ),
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
                          counterText: '',
                        ),
                        maxLength: maxVideoCommentLength,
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
