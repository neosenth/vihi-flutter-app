import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/util/user_facing_error.dart';
import '../../../feed/domain/video_comment.dart';
import 'package:vihi_api/interaction/v1/interaction.pb.dart' as iv1;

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
  int? initialCommentCount,
  String? currentUsername,
  String? currentUserId,
  String? currentUserAvatarUrl,
  Future<List<VideoComment>> Function(String videoId)? fetchComments,
  Future<List<VideoComment>> Function(String commentId)? fetchReplies,
  Future<int?> Function(String videoId)? fetchAuthoritativeCommentCount,
  Future<void> Function(
    BuildContext context,
    String videoId,
    String text, {
    String? parentId,
    int? currentCommentCount,
  })?
  postComment,
  Future<void> Function(
    BuildContext context,
    String commentId,
    String videoId,
    String text,
  )?
  updateComment,
  Future<void> Function(
    BuildContext context,
    String commentId,
    String videoId, {
    int? amount,
  })?
  deleteComment,
  Future<void> Function(
    BuildContext context,
    String commentId,
    iv1.ReportReason reason,
  )?
  onReportComment,
  Future<void> Function(VideoComment comment)? onLikeComment,
}) {
  _videoCommentSheetOpen = true;
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    useRootNavigator: true,
    builder: (ctx) => VideoCommentsBottomSheet(
      videoId: videoId,
      initialCommentCount: initialCommentCount,
      currentUsername: currentUsername,
      currentUserId: currentUserId,
      currentUserAvatarUrl: currentUserAvatarUrl,
      fetchComments: fetchComments,
      fetchReplies: fetchReplies,
      fetchAuthoritativeCommentCount: fetchAuthoritativeCommentCount,
      postComment: postComment,
      updateComment: updateComment,
      deleteComment: deleteComment,
      onReportComment: onReportComment,
      onLikeComment: onLikeComment,
    ),
  ).whenComplete(() {
    _videoCommentSheetOpen = false;
  });
}

class VideoCommentsBottomSheet extends StatefulWidget {
  const VideoCommentsBottomSheet({
    super.key,
    required this.videoId,
    this.initialCommentCount,
    this.currentUsername,
    this.currentUserId,
    this.currentUserAvatarUrl,
    this.fetchComments,
    this.fetchReplies,
    this.fetchAuthoritativeCommentCount,
    this.postComment,
    this.updateComment,
    this.deleteComment,
    this.onReportComment,
    this.onLikeComment,
  });

  final String videoId;
  final int? initialCommentCount;
  final String? currentUsername;
  final String? currentUserId;
  final String? currentUserAvatarUrl;
  final Future<List<VideoComment>> Function(String videoId)? fetchComments;
  final Future<List<VideoComment>> Function(String commentId)? fetchReplies;
  final Future<int?> Function(String videoId)? fetchAuthoritativeCommentCount;
  final Future<void> Function(
    BuildContext context,
    String videoId,
    String text, {
    String? parentId,
    int? currentCommentCount,
  })?
  postComment;
  final Future<void> Function(
    BuildContext context,
    String commentId,
    String videoId,
    String text,
  )?
  updateComment;
  final Future<void> Function(
    BuildContext context,
    String commentId,
    String videoId, {
    int? amount,
  })?
  deleteComment;
  final Future<void> Function(
    BuildContext context,
    String commentId,
    iv1.ReportReason reason,
  )?
  onReportComment;
  final Future<void> Function(VideoComment comment)? onLikeComment;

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
  String? _parentId;
  String? _replyingToUsername;
  VideoComment? _editingComment; // non-null when in inline-edit mode
  final Set<String> _loadingRepliesIds = {};
  final Set<String> _expandedCommentIds = {};
  int _authoritativeCommentCount = 0;

  @override
  void initState() {
    super.initState();
    _authoritativeCommentCount = widget.initialCommentCount ?? 0;
    _loadComments();
  }

  Future<void> _loadComments({bool clearExpanded = true}) async {
    if (widget.fetchComments != null) {
      if (mounted) {
        setState(() {
          _loading = true;
          _error = null;
          if (clearExpanded) _expandedCommentIds.clear();
        });
      }
      try {
        final list = await widget.fetchComments!(widget.videoId);
        int? authoritativeCount;
        if (widget.fetchAuthoritativeCommentCount != null) {
          authoritativeCount = await widget.fetchAuthoritativeCommentCount!(
            widget.videoId,
          );
        }
        if (mounted) {
          setState(() {
            _comments = list;
            if (authoritativeCount != null) {
              _authoritativeCommentCount = authoritativeCount;
            }
          });

          // Re-fetch replies for already expanded comments
          for (final pid in _expandedCommentIds.toList()) {
            final parent = _comments.firstWhere(
              (c) => c.id == pid,
              orElse: () => VideoComment(
                id: '',
                authorUsername: '',
                authorId: '',
                text: '',
              ),
            );
            if (parent.id.isNotEmpty) {
              _fetchReplies(parent);
            } else {
              _expandedCommentIds.remove(pid);
            }
          }
        }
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

  Future<void> _fetchReplies(VideoComment parent) async {
    if (widget.fetchReplies == null) return;
    if (_loadingRepliesIds.contains(parent.id)) return;

    setState(() => _loadingRepliesIds.add(parent.id));
    try {
      final list = await widget.fetchReplies!(parent.id);
      if (mounted) {
        setState(() {
          // Find the parent's current index
          final index = _comments.indexWhere((c) => c.id == parent.id);
          if (index != -1) {
            // Remove existing descendants
            final toRemove = <String>{};
            _gatherDescendantIds(parent.id, toRemove);
            _comments.removeWhere((c) => toRemove.contains(c.id));
            // Insert the fetched replies
            _comments.insertAll(index + 1, list);
            _expandedCommentIds.add(parent.id);
          }
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              userFacingErrorMessage(
                e,
                genericMessage: 'Failed to load replies',
              ),
            ),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _loadingRepliesIds.remove(parent.id));
      }
    }
  }

  void _gatherDescendantIds(String parentId, Set<String> idsToClear) {
    for (final c in _comments) {
      if (c.parentId == parentId) {
        if (!idsToClear.contains(c.id)) {
          idsToClear.add(c.id);
          _gatherDescendantIds(c.id, idsToClear);
        }
      }
    }
  }

  int _getCommentLevel(VideoComment c) {
    int level = 0;
    String? pid = c.parentId;
    while (pid != null) {
      level++;
      final parent = _comments.firstWhere(
        (x) => x.id == pid,
        orElse: () => const VideoComment(
          id: '',
          authorUsername: '',
          authorId: '',
          text: '',
        ),
      );
      if (parent.id.isEmpty) break;
      pid = parent.parentId;
      if (level > 10) break;
    }
    return level;
  }

  void _toggleReplies(VideoComment parent) {
    if (_expandedCommentIds.contains(parent.id)) {
      setState(() {
        _expandedCommentIds.remove(parent.id);
        final toRemove = <String>{};
        _gatherDescendantIds(parent.id, toRemove);
        _comments.removeWhere((c) => toRemove.contains(c.id));
        for (final id in toRemove) {
          _expandedCommentIds.remove(id);
        }
      });
    } else {
      _fetchReplies(parent);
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
    // Inline edit: populate the text field and show the banner
    setState(() {
      _editingComment = c;
      _parentId = null;
      _replyingToUsername = null;
    });
    _controller.text = c.text;
    _controller.selection = TextSelection.collapsed(offset: c.text.length);
    _focusNode.requestFocus();
  }

  void _cancelEdit() {
    setState(() => _editingComment = null);
    _controller.clear();
    _focusNode.unfocus();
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

    final toRemove = <String>{c.id};
    _gatherDescendantIds(c.id, toRemove);

    // If the comment has replies but they weren't fully loaded into memory,
    // toRemove.length will be an undercount. We use replyCount as a fallback.
    final loadedAmount = toRemove.length;
    final expectedAmount = 1 + c.replyCount;
    final finalAmount = loadedAmount > expectedAmount
        ? loadedAmount
        : expectedAmount;

    setState(() {
      _deletingCommentId = c.id;
      // Optimistic removal from list
      _comments.removeWhere((x) => toRemove.contains(x.id));
      final next = _authoritativeCommentCount - finalAmount;
      _authoritativeCommentCount = next > 0 ? next : 0;
      for (final id in toRemove) {
        _expandedCommentIds.remove(id);
      }
    });

    try {
      await widget.deleteComment!(
        context,
        c.id,
        widget.videoId,
        amount: finalAmount,
      );
      // Success — no need to fully reload if it worked
    } catch (_) {
      // Revert on failure (best effort)
      if (mounted) {
        await _loadComments(clearExpanded: false);
      }
    } finally {
      if (mounted) setState(() => _deletingCommentId = null);
    }
  }

  Future<void> _onLikeComment(VideoComment c) async {
    if (widget.onLikeComment == null) return;
    HapticFeedback.lightImpact();

    // Optimistic update — flip instantly so the icon is immediately red.
    // GetVideoComments doesn't return isLiked in list responses, so reloading
    // from the server would wipe the liked state back to false.
    final nowLiked = !c.isLiked;
    final optimistic = c.copyWith(
      isLiked: nowLiked,
      likeCount: c.likeCount + (nowLiked ? 1 : -1),
    );
    setState(() {
      final idx = _comments.indexWhere((x) => x.id == c.id);
      if (idx != -1) _comments[idx] = optimistic;
    });

    try {
      await widget.onLikeComment!(c);
      // Success — keep the optimistic state, no full reload needed.
    } catch (_) {
      // Revert on failure
      if (mounted) {
        setState(() {
          final idx = _comments.indexWhere((x) => x.id == c.id);
          if (idx != -1) _comments[idx] = c;
        });
      }
    }
  }

  void _startReply(VideoComment c) {
    setState(() {
      _parentId = c.id;
      _replyingToUsername = c.authorUsername;
    });
    _focusNode.requestFocus();
  }

  void _cancelReply() {
    setState(() {
      _parentId = null;
      _replyingToUsername = null;
    });
  }

  void _showCommentOptions(VideoComment c) {
    HapticFeedback.mediumImpact();
    final isOwn = _isOwnComment(c);

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      useRootNavigator: true,
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(
          16,
          0,
          16,
          MediaQuery.of(ctx).padding.bottom + 16,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // ── Comment preview card ─────────────────────────────────────
            Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color: const Color(0xFF262626),
                borderRadius: BorderRadius.circular(16),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CircleAvatar(
                    radius: 18,
                    backgroundColor: Colors.white24,
                    backgroundImage:
                        (c.authorAvatarUrl != null &&
                            c.authorAvatarUrl!.isNotEmpty)
                        ? NetworkImage(c.authorAvatarUrl!)
                        : null,
                    child:
                        (c.authorAvatarUrl == null ||
                            c.authorAvatarUrl!.isEmpty)
                        ? Text(
                            c.authorUsername.isNotEmpty
                                ? c.authorUsername[0].toUpperCase()
                                : '?',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          )
                        : null,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '@${c.authorUsername}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                            fontSize: 13,
                            fontFamily: 'Nunito Sans',
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          c.text,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                            height: 1.4,
                            fontFamily: 'Nunito Sans',
                          ),
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            // ── Action options card ──────────────────────────────────────
            Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color: const Color(0xFF262626),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (isOwn) ...[
                    _DialogOption(
                      icon: Iconsax.edit_2_copy,
                      label: 'Edit comment',
                      onTap: () {
                        Navigator.pop(ctx);
                        Future.microtask(() => _editComment(c));
                      },
                    ),
                    Divider(
                      height: 1,
                      color: Colors.white.withValues(alpha: 0.08),
                      indent: 56,
                    ),
                    _DialogOption(
                      icon: Iconsax.trash_copy,
                      label: 'Delete comment',
                      color: Colors.red,
                      onTap: () {
                        Navigator.pop(ctx);
                        Future.microtask(() => _deleteComment(c));
                      },
                    ),
                  ] else ...[
                    _DialogOption(
                      icon: Iconsax.info_circle_copy,
                      label: 'Report',
                      color: Colors.red,
                      onTap: () {
                        Navigator.pop(ctx);
                        Future.microtask(() => _showReportReasonSheet(c));
                      },
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showReportReasonSheet(VideoComment c) {
    final reasons = [
      {'label': 'Spam', 'value': iv1.ReportReason.REPORT_REASON_SPAM},
      {
        'label': 'Harassment',
        'value': iv1.ReportReason.REPORT_REASON_HARASSMENT,
      },
      {
        'label': 'Hate Speech',
        'value': iv1.ReportReason.REPORT_REASON_HATE_SPEECH,
      },
      {'label': 'Violence', 'value': iv1.ReportReason.REPORT_REASON_VIOLENCE},
      {'label': 'Nudity', 'value': iv1.ReportReason.REPORT_REASON_NUDITY},
      {
        'label': 'Misinformation',
        'value': iv1.ReportReason.REPORT_REASON_MISINFORMATION,
      },
      {'label': 'Copyright', 'value': iv1.ReportReason.REPORT_REASON_COPYRIGHT},
      {'label': 'Self-Harm', 'value': iv1.ReportReason.REPORT_REASON_SELF_HARM},
      {'label': 'Other', 'value': iv1.ReportReason.REPORT_REASON_OTHER},
    ];

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      useRootNavigator: true,
      isScrollControlled: true,
      builder: (ctx) => Container(
        decoration: const BoxDecoration(
          color: Color(0xFF1E1E1E),
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(28),
            topRight: Radius.circular(28),
          ),
        ),
        child: SafeArea(
          bottom: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 8),
              Container(
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.white24,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Report Comment',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 16),
              ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.of(ctx).size.height * 0.6,
                ),
                child: ListView.separated(
                  shrinkWrap: true,
                  itemCount: reasons.length,
                  separatorBuilder: (sepCtx, index) => Divider(
                    color: Colors.white.withValues(alpha: 0.1),
                    height: 1,
                  ),
                  itemBuilder: (listCtx, i) {
                    final item = reasons[i];
                    return ListTile(
                      title: Text(
                        item['label'] as String,
                        style: const TextStyle(color: Colors.white),
                      ),
                      onTap: () async {
                        Navigator.pop(ctx);
                        try {
                          if (widget.onReportComment != null) {
                            await widget.onReportComment!(
                              context,
                              c.id,
                              item['value'] as iv1.ReportReason,
                            );
                          }
                          if (mounted) {
                            // Remove reported comment from local list
                            setState(() {
                              _comments.removeWhere((x) => x.id == c.id);
                            });
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  '✓ Comment reported. Thank you for keeping the community safe.',
                                ),
                                duration: Duration(seconds: 3),
                              ),
                            );
                          }
                        } catch (e) {
                          if (mounted) {
                            final msg = e.toString().toLowerCase();
                            final alreadyReported =
                                msg.contains('already reported') ||
                                msg.contains('failed_precondition');
                            if (alreadyReported) {
                              // Already reported — still remove from local list
                              // and show a friendly message.
                              setState(() {
                                _comments.removeWhere((x) => x.id == c.id);
                              });
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    'You\'ve already reported this comment.',
                                  ),
                                  duration: Duration(seconds: 2),
                                ),
                              );
                            } else {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    userFacingErrorMessage(
                                      e,
                                      genericMessage:
                                          'Failed to report comment. Please try again.',
                                    ),
                                  ),
                                ),
                              );
                            }
                          }
                        }
                      },
                    );
                  },
                ),
              ),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _sendComment() async {
    final text = _controller.text.trim();
    if (text.isEmpty) return;

    // ── Inline edit mode ─────────────────────────────────────────────────────
    if (_editingComment != null) {
      final editing = _editingComment!;
      // Skip API call if text hasn't changed
      if (text == editing.text) {
        _cancelEdit();
        return;
      }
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
      setState(() {
        _updatingCommentId = editing.id;
        _posting = true;
        // Optimistic update
        final idx = _comments.indexWhere((c) => c.id == editing.id);
        if (idx != -1) {
          _comments[idx] = _comments[idx].copyWith(text: text);
        }
      });
      try {
        await widget.updateComment!(context, editing.id, widget.videoId, text);
        if (mounted) {
          setState(() => _editingComment = null);
          _controller.clear();
        }
      } catch (_) {
        // Revert on failure
        if (mounted) {
          await _loadComments(clearExpanded: false);
        }
      } finally {
        if (mounted) {
          setState(() {
            _updatingCommentId = null;
            _posting = false;
          });
        }
      }
      return;
    }

    // ── New comment / reply ───────────────────────────────────────────────────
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
      final postedParentId = _parentId;
      final stubComment = VideoComment(
        id: 'optimistic-${DateTime.now().millisecondsSinceEpoch}',
        authorUsername: widget.currentUsername ?? 'You',
        authorId: widget.currentUserId ?? '',
        authorAvatarUrl: widget.currentUserAvatarUrl,
        text: text,
        createdAt: DateTime.now(),
        parentId: postedParentId,
      );

      setState(() {
        _posting = true;
        // Optimistic UI: insert into list
        if (postedParentId == null) {
          _comments = [stubComment, ..._comments];
        } else {
          final parentIdx = _comments.indexWhere((c) => c.id == postedParentId);
          if (parentIdx != -1) {
            _comments.insert(parentIdx + 1, stubComment);
            _expandedCommentIds.add(postedParentId);
          } else {
            _comments = [..._comments, stubComment];
          }
        }
      });

      try {
        await widget.postComment!(
          context,
          widget.videoId,
          text,
          parentId: postedParentId,
          currentCommentCount: _authoritativeCommentCount,
        );
        _authoritativeCommentCount += 1;
        if (_controller.text == text) _controller.clear();
        _parentId = null;
        _replyingToUsername = null;
        if (mounted) {
          await _loadComments(clearExpanded: false);
        }
      } catch (_) {
        // Rollback optimistic add
        if (mounted) {
          setState(() {
            _comments.removeWhere((c) => c.id == stubComment.id);
          });
        }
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
            authorId: widget.currentUserId ?? '',
            authorAvatarUrl: widget.currentUserAvatarUrl,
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
      initialChildSize: 0.75,
      minChildSize: 0.4,
      maxChildSize: 0.95,
      builder: (sheetCtx, scrollController) {
        return Container(
          decoration: const BoxDecoration(
            color: Color(0xFF1E1E1E),
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(32),
              topRight: Radius.circular(32),
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Drag handle header — 16px padding, 36px total height
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                child: Center(
                  child: Container(
                    width: 36,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.3),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
              ),
              const Text(
                'Comments',
                style: TextStyle(
                  color: Colors.white,
                  fontFamily: 'Nunito Sans',
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: _loading
                    ? (kDebugMode
                          ? const Center(
                              child: CircularProgressIndicator(
                                color: Colors.white70,
                              ),
                            )
                          : const SizedBox.shrink())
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
                        itemCount: _comments.length,
                        itemBuilder: (itemCtx, index) {
                          final c = _comments[index];
                          final isUpdating = _updatingCommentId == c.id;
                          final isDeleting = _deletingCommentId == c.id;
                          return InkWell(
                            key: ValueKey('comment-${c.id}'),
                            onLongPress: () => _showCommentOptions(c),
                            child: Padding(
                              padding: EdgeInsets.only(
                                bottom: 20,
                                left:
                                    31.5 +
                                    (_getCommentLevel(c) * 40.0).clamp(
                                      0.0,
                                      160.0,
                                    ),
                                right: 31.5,
                              ),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  GestureDetector(
                                    onTap: () {
                                      if (c.authorId.isNotEmpty) {
                                        itemCtx.push(
                                          '${AppRoutes.viewProfileWithUser(c.authorId)}?overlay=1',
                                        );
                                      }
                                    },
                                    child: CircleAvatar(
                                      radius: c.parentId != null ? 14 : 20,
                                      backgroundColor: Colors.white24,
                                      backgroundImage:
                                          (c.authorAvatarUrl != null &&
                                              c.authorAvatarUrl!.isNotEmpty)
                                          ? CachedNetworkImageProvider(
                                              c.authorAvatarUrl!,
                                            )
                                          : null,
                                      child:
                                          (c.authorAvatarUrl == null ||
                                              c.authorAvatarUrl!.isEmpty)
                                          ? Text(
                                              c.authorUsername.isNotEmpty
                                                  ? c.authorUsername[0]
                                                        .toUpperCase()
                                                  : '?',
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .bodyMedium
                                                  ?.copyWith(
                                                    color: Colors.white,
                                                    fontWeight: FontWeight.w600,
                                                  ),
                                            )
                                          : null,
                                    ),
                                  ),
                                  // Gap: 20px
                                  const SizedBox(width: 20),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        GestureDetector(
                                          onTap: () {
                                            if (c.authorId.isNotEmpty) {
                                              itemCtx.push(
                                                '${AppRoutes.viewProfileWithUser(c.authorId)}?overlay=1',
                                              );
                                            }
                                          },
                                          child: Text(
                                            '@${c.authorUsername}',
                                            style: Theme.of(context)
                                                .textTheme
                                                .bodyMedium
                                                ?.copyWith(
                                                  color: Colors.white,
                                                  fontWeight: FontWeight.w500,
                                                  height: 1.6,
                                                  letterSpacing: 0.32,
                                                ),
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          c.text,
                                          style: Theme.of(context)
                                              .textTheme
                                              .bodyMedium
                                              ?.copyWith(
                                                color: Colors.white.withValues(
                                                  alpha: 0.8,
                                                ),
                                                fontWeight: FontWeight.w500,
                                                height: 1.6,
                                                letterSpacing: 0.32,
                                              ),
                                        ),
                                        const SizedBox(height: 4),
                                        GestureDetector(
                                          onTap: () => _startReply(c),
                                          child: Text(
                                            'Reply',
                                            style: Theme.of(context)
                                                .textTheme
                                                .bodyMedium
                                                ?.copyWith(
                                                  color: Colors.white
                                                      .withValues(alpha: 0.5),
                                                  fontWeight: FontWeight.w500,
                                                  height: 1.6,
                                                  letterSpacing: 0.32,
                                                ),
                                          ),
                                        ),
                                        if (c.replyCount > 0) ...[
                                          const SizedBox(height: 4),
                                          GestureDetector(
                                            onTap: () => _toggleReplies(c),
                                            child: Row(
                                              children: [
                                                Container(
                                                  width: 24,
                                                  height: 1,
                                                  color: Colors.white24,
                                                ),
                                                const SizedBox(width: 8),
                                                Text(
                                                  _expandedCommentIds.contains(
                                                        c.id,
                                                      )
                                                      ? 'Hide replies'
                                                      : 'View ${c.replyCount} replies',
                                                  style: Theme.of(context)
                                                      .textTheme
                                                      .bodySmall
                                                      ?.copyWith(
                                                        color: Colors.white60,
                                                        fontWeight:
                                                            FontWeight.w600,
                                                      ),
                                                ),
                                                if (_loadingRepliesIds.contains(
                                                      c.id,
                                                    ) &&
                                                    kDebugMode) ...[
                                                  const SizedBox(width: 8),
                                                  const SizedBox(
                                                    width: 10,
                                                    height: 10,
                                                    child:
                                                        CircularProgressIndicator(
                                                          strokeWidth: 1.5,
                                                          color: Colors.white60,
                                                        ),
                                                  ),
                                                ],
                                              ],
                                            ),
                                          ),
                                        ],
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      GestureDetector(
                                        onTap: () => _onLikeComment(c),
                                        child: AnimatedSwitcher(
                                          duration: const Duration(
                                            milliseconds: 200,
                                          ),
                                          transitionBuilder: (child, anim) =>
                                              ScaleTransition(
                                                scale: anim,
                                                child: child,
                                              ),
                                          child: Icon(
                                            c.isLiked
                                                ? Iconsax.heart
                                                : Iconsax.heart_copy,
                                            key: ValueKey(c.isLiked),
                                            size: 18,
                                            color: c.isLiked
                                                ? Colors.red
                                                : Colors.white60,
                                          ),
                                        ),
                                      ),
                                      if (c.likeCount > 0) ...[
                                        const SizedBox(height: 4),
                                        Text(
                                          '${c.likeCount}',
                                          style: Theme.of(context)
                                              .textTheme
                                              .bodySmall
                                              ?.copyWith(
                                                color: Colors.white60,
                                                fontSize: 10,
                                              ),
                                        ),
                                      ],
                                    ],
                                  ),
                                  if ((isUpdating || isDeleting) &&
                                      kDebugMode) ...[
                                    const SizedBox(width: 12),
                                    const SizedBox(
                                      width: 20,
                                      height: 20,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: Colors.white70,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          );
                        },
                      ),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(31.5, 8, 31.5, 40 + bottomPadding),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (_editingComment != null) ...[
                      Row(
                        children: [
                          const SizedBox(width: 50),
                          const Icon(
                            Iconsax.edit_2_copy,
                            size: 14,
                            color: Colors.white54,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            'Editing comment',
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(color: Colors.white70, fontSize: 12),
                          ),
                          const Spacer(),
                          GestureDetector(
                            onTap: _cancelEdit,
                            child: const Icon(
                              Iconsax.close_circle_copy,
                              size: 16,
                              color: Colors.white38,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                    ] else if (_parentId != null) ...[
                      Row(
                        children: [
                          const SizedBox(width: 50),
                          Text(
                            'Replying to @$_replyingToUsername',
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(color: Colors.white70, fontSize: 12),
                          ),
                          const Spacer(),
                          GestureDetector(
                            onTap: _cancelReply,
                            child: const Icon(
                              Iconsax.close_circle_copy,
                              size: 16,
                              color: Colors.white38,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                    ],
                    Row(
                      children: [
                        // Avatar — 44x44px (current user's profile photo)
                        CircleAvatar(
                          radius: 22,
                          backgroundColor: Colors.white24,
                          backgroundImage:
                              (widget.currentUserAvatarUrl != null &&
                                  widget.currentUserAvatarUrl!.isNotEmpty)
                              ? CachedNetworkImageProvider(
                                  widget.currentUserAvatarUrl!,
                                )
                              : null,
                          child:
                              (widget.currentUserAvatarUrl == null ||
                                  widget.currentUserAvatarUrl!.isEmpty)
                              ? Text(
                                  (widget.currentUsername?.isNotEmpty == true)
                                      ? widget.currentUsername![0].toUpperCase()
                                      : '?',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontFamily: 'Nunito Sans',
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                  ),
                                )
                              : null,
                        ),
                        // Gap: 6px
                        const SizedBox(width: 6),
                        // Input field — fills remaining width, 44px tall, #343A40
                        Expanded(
                          child: SizedBox(
                            height: 44,
                            child: TextField(
                              controller: _controller,
                              focusNode: _focusNode,
                              style: Theme.of(context).textTheme.bodyMedium
                                  ?.copyWith(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w500,
                                  ),
                              decoration: InputDecoration(
                                hintText: 'What do you think of this?',
                                hintStyle: Theme.of(context)
                                    .textTheme
                                    .bodyMedium
                                    ?.copyWith(
                                      color: Colors.white.withValues(
                                        alpha: 0.4,
                                      ),
                                      fontWeight: FontWeight.w500,
                                    ),
                                filled: true,
                                fillColor: const Color(0xFF343A40),
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 1,
                                ),
                                counterText: '',
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(32),
                                  borderSide: BorderSide(
                                    color: Colors.white.withValues(alpha: 0.2),
                                    width: 1,
                                  ),
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(32),
                                  borderSide: BorderSide(
                                    color: Colors.white.withValues(alpha: 0.2),
                                    width: 1,
                                  ),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(32),
                                  borderSide: BorderSide(
                                    color: Colors.white.withValues(alpha: 0.5),
                                    width: 1,
                                  ),
                                ),
                                suffixIcon: _posting && kDebugMode
                                    ? const SizedBox(
                                        width: 24,
                                        height: 24,
                                        child: Padding(
                                          padding: EdgeInsets.all(10),
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                            color: Colors.white70,
                                          ),
                                        ),
                                      )
                                    : IconButton(
                                        onPressed: _sendComment,
                                        icon: const Icon(
                                          Iconsax.send_1_copy,
                                          color: Colors.white,
                                          size: 20,
                                        ),
                                      ),
                              ),
                              maxLength: maxVideoCommentLength,
                              onSubmitted: (_) => _sendComment(),
                            ),
                          ), // closes SizedBox
                        ), // closes Expanded
                      ],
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

/// A single row option inside the centered comment-options dialog.
class _DialogOption extends StatelessWidget {
  const _DialogOption({
    required this.icon,
    required this.label,
    required this.onTap,
    this.color,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final effectiveColor = color ?? Colors.white;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
        child: Row(
          children: [
            Icon(icon, color: effectiveColor, size: 24),
            const SizedBox(width: 16),
            Text(
              label,
              style: TextStyle(
                color: effectiveColor,
                fontSize: 16,
                fontWeight: FontWeight.w500,
                fontFamily: 'Nunito Sans',
              ),
            ),
          ],
        ),
      ),
    );
  }
}
