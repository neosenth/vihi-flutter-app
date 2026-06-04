import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

import '../../../../app.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/util/compact_time_formatter.dart';
import '../../../../core/util/user_facing_error.dart';
import '../../../../shared/widgets/skeletons.dart';
import '../../../../shared/widgets/vihi_empty_state.dart';
import '../../../../shared/widgets/vihi_image.dart';
import '../../../../shared/widgets/vihi_pressable.dart';
import '../../../../shared/widgets/vihi_report_bottom_sheet.dart';
import '../../../feed/domain/content_comment.dart';
import 'package:vihi_api/interaction/v1/interaction.pb.dart' as iv1;

/// Maximum allowed comment length (client-side). Backend should enforce the same.
const int maxContentCommentLength = 2000;

/// Whether the video comments bottom sheet is currently open.
/// Used so video playback is not paused when the sheet is shown.
bool get isContentCommentSheetOpen => _videoCommentSheetOpen;
bool _videoCommentSheetOpen = false;

/// Bottom sheet to view and write comments for a video.
/// Takes [videoId] and optional [fetchComments] / [postComment] / [updateComment] / [deleteComment].
/// [currentUsername] when set is used to show Edit/Delete only on the current user's comments.
void showContentCommentsBottomSheet(
  BuildContext context, {
  required String videoId,
  int? initialCommentCount,
  String? currentUsername,
  String? currentUserId,
  String? currentUserAvatarUrl,
  Future<List<ContentComment>> Function(String videoId)? fetchComments,
  Future<List<ContentComment>> Function(String commentId)? fetchReplies,
  Future<int?> Function(String videoId)? fetchAuthoritativeCommentCount,
  Future<ContentComment> Function(
    String videoId,
    String text, {
    String? parentId,
    int? currentCommentCount,
  })?
  postComment,
  Future<ContentComment> Function(String commentId, String text)? updateComment,
  Future<void> Function(String commentId, String videoId, {int? amount})?
  deleteComment,
  Future<void> Function(
    String commentId,
    iv1.ContentReportReason reason, {
    String? details,
  })?
  onReportComment,
  Future<void> Function(ContentComment comment)? onLikeComment,
}) {
  _videoCommentSheetOpen = true;
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    useRootNavigator: true,
    builder: (ctx) => ContentCommentsBottomSheet(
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

class ContentCommentsBottomSheet extends StatefulWidget {
  const ContentCommentsBottomSheet({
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
  final Future<List<ContentComment>> Function(String videoId)? fetchComments;
  final Future<List<ContentComment>> Function(String commentId)? fetchReplies;
  final Future<int?> Function(String videoId)? fetchAuthoritativeCommentCount;
  final Future<ContentComment> Function(
    String videoId,
    String text, {
    String? parentId,
    int? currentCommentCount,
  })?
  postComment;
  final Future<ContentComment> Function(String commentId, String text)?
  updateComment;
  final Future<void> Function(String commentId, String videoId, {int? amount})?
  deleteComment;
  final Future<void> Function(
    String commentId,
    iv1.ContentReportReason reason, {
    String? details,
  })?
  onReportComment;
  final Future<void> Function(ContentComment comment)? onLikeComment;

  @override
  State<ContentCommentsBottomSheet> createState() =>
      _ContentCommentsBottomSheetState();
}

class _ContentCommentsBottomSheetState
    extends State<ContentCommentsBottomSheet> {
  final TextEditingController _controller = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  List<ContentComment> _comments = [];
  bool _loading = true;
  String? _error;
  bool _posting = false;
  String? _updatingCommentId;
  String? _deletingCommentId;
  String? _parentId;
  String? _replyingToUsername;
  ContentComment? _editingComment; // non-null when in inline-edit mode
  final Set<String> _loadingRepliesIds = {};
  final Set<String> _expandedCommentIds = {};
  int _authoritativeCommentCount = 0;

  void _focusComposer({int? selectionOffset}) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final offset = (selectionOffset ?? _controller.text.length).clamp(
        0,
        _controller.text.length,
      );
      _focusNode.requestFocus();
      _controller.selection = TextSelection.collapsed(offset: offset);
    });
  }

  int _commentIndex(String commentId) {
    return _comments.indexWhere((c) => c.id == commentId);
  }

  ContentComment _localComment({
    required String id,
    required String text,
    String? parentId,
  }) {
    return ContentComment(
      id: id,
      authorUsername: widget.currentUsername ?? 'You',
      authorId: widget.currentUserId ?? '',
      authorAvatarUrl: widget.currentUserAvatarUrl,
      text: text,
      createdAt: DateTime.now().toUtc(),
      parentId: parentId,
    );
  }

  ContentComment _mergeServerComment(
    ContentComment optimistic,
    ContentComment server,
  ) {
    return server.copyWith(
      authorAvatarUrl: server.authorAvatarUrl ?? optimistic.authorAvatarUrl,
      createdAt: server.createdAt ?? optimistic.createdAt,
      likeCount: server.likeCount,
      replyCount: server.replyCount,
      isLiked: server.isLiked,
    );
  }

  void _replaceCommentById(String commentId, ContentComment next) {
    final index = _commentIndex(commentId);
    if (index == -1) return;
    _comments[index] = next;
  }

  void _updateParentReplyCount(String? parentId, int delta) {
    if (parentId == null || delta == 0) return;
    final index = _commentIndex(parentId);
    if (index == -1) return;
    final parent = _comments[index];
    final nextReplyCount = parent.replyCount + delta;
    _comments[index] = parent.copyWith(
      replyCount: nextReplyCount < 0 ? 0 : nextReplyCount,
    );
  }

  int _replyInsertIndex(String parentId) {
    final parentIndex = _commentIndex(parentId);
    if (parentIndex == -1) return _comments.length;

    final descendantIds = <String>{};
    _gatherDescendantIds(parentId, descendantIds);
    var insertIndex = parentIndex + 1;
    while (insertIndex < _comments.length &&
        descendantIds.contains(_comments[insertIndex].id)) {
      insertIndex++;
    }
    return insertIndex;
  }

  void _restoreComposerForFailure(
    String text, {
    String? parentId,
    String? replyingToUsername,
    ContentComment? editingComment,
  }) {
    _controller.text = text;
    _editingComment = editingComment;
    _parentId = parentId;
    _replyingToUsername = replyingToUsername;
    _focusComposer(selectionOffset: text.length);
  }

  void _ensureMutableComments() {
    _comments = List<ContentComment>.from(_comments);
  }

  String _commentTimestamp(ContentComment comment) {
    return formatCompactRelativeOrDateForContext(context, comment.createdAt);
  }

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
            _comments = List<ContentComment>.from(list);
            if (authoritativeCount != null) {
              _authoritativeCommentCount = authoritativeCount;
            }
          });

          // Re-fetch replies for already expanded comments
          for (final pid in _expandedCommentIds.toList()) {
            final parent = _comments.firstWhere(
              (c) => c.id == pid,
              orElse: () => ContentComment(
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

  Future<void> _fetchReplies(ContentComment parent) async {
    if (widget.fetchReplies == null) return;
    if (_loadingRepliesIds.contains(parent.id)) return;

    setState(() => _loadingRepliesIds.add(parent.id));
    try {
      final list = await widget.fetchReplies!(parent.id);
      if (mounted) {
        setState(() {
          _ensureMutableComments();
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
                genericMessage: context.l10n.noCommentsMessage,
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

  int _getCommentLevel(ContentComment c) {
    int level = 0;
    String? pid = c.parentId;
    while (pid != null) {
      level++;
      final parent = _comments.firstWhere(
        (x) => x.id == pid,
        orElse: () => const ContentComment(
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

  void _toggleReplies(ContentComment parent) {
    if (_expandedCommentIds.contains(parent.id)) {
      setState(() {
        _ensureMutableComments();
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

  bool _isOwnComment(ContentComment c) {
    if (widget.currentUsername == null || widget.currentUsername!.isEmpty) {
      return false;
    }
    return c.authorUsername == widget.currentUsername;
  }

  Future<void> _editComment(ContentComment c) async {
    if (widget.updateComment == null) return;
    setState(() {
      _editingComment = c;
      _parentId = null;
      _replyingToUsername = null;
    });
    _controller.text = c.text;
    _focusComposer(selectionOffset: c.text.length);
  }

  void _cancelEdit() {
    setState(() => _editingComment = null);
    _controller.clear();
    _focusNode.unfocus();
  }

  Future<void> _deleteComment(ContentComment c) async {
    if (widget.deleteComment == null) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.grey[900],
        title: Text(
          context.l10n.deleteCommentTitle,
          style: TextStyle(color: Colors.white),
        ),
        content: Text(
          context.l10n.deleteCommentConfirmation,
          style: TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(context.l10n.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(
              context.l10n.deletePostLabel,
              style: TextStyle(color: Colors.red),
            ),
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
    final removedComments = _comments
        .where((x) => toRemove.contains(x.id))
        .toList(growable: false);
    final removedExpandedIds = _expandedCommentIds
        .where((id) => toRemove.contains(id))
        .toSet();
    final removalIndex = _commentIndex(c.id);

    setState(() {
      _deletingCommentId = c.id;
      final next = _authoritativeCommentCount - finalAmount;
      _authoritativeCommentCount = next > 0 ? next : 0;
      _ensureMutableComments();
      _comments.removeWhere((x) => toRemove.contains(x.id));
      for (final id in toRemove) {
        _expandedCommentIds.remove(id);
      }
      _updateParentReplyCount(c.parentId, -1);
      if (_editingComment != null && toRemove.contains(_editingComment!.id)) {
        _editingComment = null;
        _controller.clear();
      }
      if (_parentId != null && toRemove.contains(_parentId!)) {
        _parentId = null;
        _replyingToUsername = null;
      }
    });
    try {
      await widget.deleteComment!(c.id, widget.videoId, amount: finalAmount);
    } catch (_) {
      if (mounted) {
        setState(() {
          final restoreIndex = removalIndex < 0
              ? _comments.length
              : removalIndex;
          _ensureMutableComments();
          _comments.insertAll(restoreIndex, removedComments);
          _expandedCommentIds.addAll(removedExpandedIds);
          _authoritativeCommentCount += finalAmount;
          _updateParentReplyCount(c.parentId, 1);
        });
      }
    } finally {
      if (mounted) setState(() => _deletingCommentId = null);
    }
  }

  Future<void> _onLikeComment(ContentComment c) async {
    if (widget.onLikeComment == null) return;
    HapticFeedback.lightImpact();

    // Optimistic update — flip instantly so the icon is immediately red.
    // GetContentComments doesn't return isLiked in list responses, so reloading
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

  void _startReply(ContentComment c) {
    setState(() {
      _editingComment = null;
      _parentId = c.id;
      _replyingToUsername = c.authorUsername;
    });
    _focusComposer();
  }

  void _cancelReply() {
    setState(() {
      _parentId = null;
      _replyingToUsername = null;
    });
  }

  void _showCommentOptions(ContentComment c) {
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
                        ? VihiImage.provider(c.authorAvatarUrl!)
                        : null,
                    child:
                        (c.authorAvatarUrl == null ||
                            c.authorAvatarUrl!.isEmpty)
                        ? Text(
                            c.authorUsername.isNotEmpty
                                ? c.authorUsername[0].toUpperCase()
                                : '?',
                            style: TextStyle(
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
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                            fontSize: 13,
                            fontFamily: Theme.of(
                              context,
                            ).textTheme.bodyMedium?.fontFamily,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          c.text,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                            height: 1.4,
                            fontFamily: Theme.of(
                              context,
                            ).textTheme.bodyMedium?.fontFamily,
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
                      label: context.l10n.editCommentAction,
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
                      label: context.l10n.deleteCommentAction,
                      color: Colors.red,
                      onTap: () {
                        Navigator.pop(ctx);
                        Future.microtask(() => _deleteComment(c));
                      },
                    ),
                  ] else ...[
                    _DialogOption(
                      icon: Iconsax.info_circle_copy,
                      label: context.l10n.reportLabel,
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

  void _showReportReasonSheet(ContentComment c) {
    final l10n = context.l10n;
    final reasons = [
      ReportOption(
        label: l10n.reportVideoReasonFake,
        value: iv1.ContentReportReason.CONTENT_REPORT_REASON_FAKE_OR_MISLEADING,
      ),
      ReportOption(
        label: l10n.reportVideoReasonScam,
        value:
            iv1.ContentReportReason.CONTENT_REPORT_REASON_SCAM_OR_FRAUD_ATTEMPT,
      ),
      ReportOption(
        label: l10n.reportVideoReasonInappropriate,
        value: iv1
            .ContentReportReason
            .CONTENT_REPORT_REASON_INAPPROPRIATE_OR_OFFENSIVE_CONTENT,
      ),
      ReportOption(
        label: l10n.reportVideoReasonDangerous,
        value: iv1
            .ContentReportReason
            .CONTENT_REPORT_REASON_DANGEROUS_OR_ILLEGAL_ACTIVITY,
      ),
      ReportOption(
        label: l10n.reportVideoReasonHarassment,
        value: iv1
            .ContentReportReason
            .CONTENT_REPORT_REASON_HARASSMENT_OR_ABUSIVE_LANGUAGE,
      ),
      ReportOption(
        label: l10n.reportVideoReasonNudity,
        value: iv1
            .ContentReportReason
            .CONTENT_REPORT_REASON_NUDITY_OR_SEXUAL_ACTIVITY,
      ),
      ReportOption(
        label: l10n.reportVideoReasonPrivacy,
        value: iv1.ContentReportReason.CONTENT_REPORT_REASON_PRIVACY_VIOLATION,
      ),
    ];

    VihiReportBottomSheet.show<iv1.ContentReportReason>(
      context,
      title: l10n.reportCommentTitle,
      subtitle: l10n.reportWhySubtitle,
      options: reasons,
      otherValue: iv1.ContentReportReason.CONTENT_REPORT_REASON_OTHER,
      onReport: (reason, otherText) async {
        try {
          if (widget.onReportComment != null) {
            await widget.onReportComment!(c.id, reason, details: otherText);
          }
          if (mounted) {
            // Remove reported comment from local list
            setState(() {
              _ensureMutableComments();
              _comments.removeWhere((x) => x.id == c.id);
            });
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(context.l10n.commentReportedMessage),
                duration: const Duration(seconds: 3),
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
              setState(() {
                _ensureMutableComments();
                _comments.removeWhere((x) => x.id == c.id);
              });
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(context.l10n.alreadyReportedComment),
                  duration: const Duration(seconds: 2),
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
      if (text.length > maxContentCommentLength) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                context.l10n.commentTooLongError(maxContentCommentLength),
              ),
            ),
          );
        }
        return;
      }
      setState(() {
        _replaceCommentById(editing.id, editing.copyWith(text: text));
        _editingComment = null;
        _controller.clear();
        _updatingCommentId = editing.id;
        _posting = true;
      });
      try {
        final updated = await widget.updateComment!(editing.id, text);
        if (mounted &&
            (updated.authorId.isNotEmpty ||
                updated.authorUsername.isNotEmpty ||
                updated.createdAt != null)) {
          setState(() {
            _replaceCommentById(
              editing.id,
              _mergeServerComment(editing.copyWith(text: text), updated),
            );
          });
        }
      } catch (_) {
        if (mounted) {
          setState(() {
            _replaceCommentById(editing.id, editing);
            _restoreComposerForFailure(editing.text, editingComment: editing);
          });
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
    if (text.length > maxContentCommentLength) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              context.l10n.commentTooLongError(maxContentCommentLength),
            ),
          ),
        );
      }
      return;
    }

    if (widget.postComment != null) {
      final postedParentId = _parentId;
      final replyingToUsername = _replyingToUsername;
      final commentCountBeforePost = _authoritativeCommentCount;
      final temporaryComment = _localComment(
        id: 'temp-${DateTime.now().microsecondsSinceEpoch}',
        text: text,
        parentId: postedParentId,
      );
      final insertedAt = postedParentId == null
          ? 0
          : _replyInsertIndex(postedParentId);
      final expandedForReply =
          postedParentId != null &&
          !_expandedCommentIds.contains(postedParentId);
      setState(() {
        _posting = true;
        _authoritativeCommentCount += 1;
        _ensureMutableComments();
        if (postedParentId == null) {
          _comments.insert(0, temporaryComment);
        } else {
          _expandedCommentIds.add(postedParentId);
          _comments.insert(insertedAt, temporaryComment);
          _updateParentReplyCount(postedParentId, 1);
        }
        _controller.clear();
        _parentId = null;
        _replyingToUsername = null;
      });
      try {
        final created = await widget.postComment!(
          widget.videoId,
          text,
          parentId: postedParentId,
          currentCommentCount: commentCountBeforePost,
        );
        if (mounted &&
            created.id.isNotEmpty &&
            (created.authorId.isNotEmpty ||
                created.authorUsername.isNotEmpty ||
                created.createdAt != null)) {
          setState(() {
            _replaceCommentById(
              temporaryComment.id,
              _mergeServerComment(temporaryComment, created),
            );
          });
        }
      } catch (_) {
        if (mounted) {
          setState(() {
            _ensureMutableComments();
            _comments.removeWhere((c) => c.id == temporaryComment.id);
            _authoritativeCommentCount = _authoritativeCommentCount > 0
                ? _authoritativeCommentCount - 1
                : 0;
            if (postedParentId != null) {
              _updateParentReplyCount(postedParentId, -1);
              if (expandedForReply) {
                _expandedCommentIds.remove(postedParentId);
              }
            }
            _restoreComposerForFailure(
              text,
              parentId: postedParentId,
              replyingToUsername: replyingToUsername,
            );
          });
        }
      } finally {
        if (mounted) setState(() => _posting = false);
      }
    } else {
      HapticFeedback.lightImpact();
      setState(() {
        final localComment = _localComment(
          id: 'stub-${DateTime.now().microsecondsSinceEpoch}',
          text: text,
          parentId: _parentId,
        );
        _ensureMutableComments();
        if (_parentId == null) {
          _comments.insert(0, localComment);
        } else {
          _expandedCommentIds.add(_parentId!);
          _comments.insert(_replyInsertIndex(_parentId!), localComment);
          _updateParentReplyCount(_parentId, 1);
        }
        _controller.clear();
        _parentId = null;
        _replyingToUsername = null;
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
    final viewInsetsBottom = MediaQuery.of(context).viewInsets.bottom;
    final safeAreaBottom = MediaQuery.of(context).padding.bottom;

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
              Text(
                context.l10n.commentsTitle,
                style: TextStyle(
                  color: Colors.white,
                  fontFamily: Theme.of(
                    context,
                  ).textTheme.bodyMedium?.fontFamily,
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: _loading
                    ? const _CommentsSkeleton()
                    : _error != null
                    ? Center(
                        child: Text(
                          _error!,
                          style: TextStyle(color: Colors.white70),
                          textAlign: TextAlign.center,
                        ),
                      )
                    : _comments.isEmpty
                    ? Center(
                        child: VihiEmptyState(
                          title: context.l10n.noCommentsMessage,
                          message: context.l10n.startConversationFirstComment,
                          iconBackgroundColor: const Color(0x1AFFFFFF),
                          iconColor: const Color(0x66FFFFFF),
                          titleStyle: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                          messageStyle: const TextStyle(
                            color: Colors.white70,
                            fontSize: 14,
                            fontWeight: FontWeight.w400,
                            height: 1.4,
                          ),
                        ),
                      )
                    : ListView.builder(
                        controller: scrollController,
                        itemCount: _comments.length,
                        itemBuilder: (itemCtx, index) {
                          final c = _comments[index];
                          final isUpdating = _updatingCommentId == c.id;
                          final isDeleting = _deletingCommentId == c.id;
                          return VihiPressable(
                            key: ValueKey('comment-${c.id}'),
                            onLongPress: () => _showCommentOptions(c),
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
                                        ? VihiImage.provider(c.authorAvatarUrl!)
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
                                      Wrap(
                                        spacing: 12,
                                        runSpacing: 4,
                                        crossAxisAlignment:
                                            WrapCrossAlignment.center,
                                        children: [
                                          Text(
                                            _commentTimestamp(c),
                                            style: Theme.of(context)
                                                .textTheme
                                                .bodySmall
                                                ?.copyWith(
                                                  color: Colors.white
                                                      .withValues(alpha: 0.5),
                                                  fontWeight: FontWeight.w500,
                                                  height: 1.6,
                                                  letterSpacing: 0.32,
                                                ),
                                          ),
                                          GestureDetector(
                                            onTap: () => _startReply(c),
                                            child: Text(
                                              context.l10n.replyAction,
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
                                        ],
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
                                                    ? context.l10n.hideReplies
                                                    : context.l10n.viewReplies(
                                                        c.replyCount,
                                                      ),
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
                                              )) ...[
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
                                if (isUpdating || isDeleting) ...[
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
                          );
                        },
                      ),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(
                  31.5,
                  8,
                  31.5,
                  40 + viewInsetsBottom + safeAreaBottom,
                ),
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
                            context.l10n.editingCommentLabel,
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
                            context.l10n.replyingToLabel(
                              _replyingToUsername ?? '',
                            ),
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
                              ? VihiImage.provider(widget.currentUserAvatarUrl!)
                              : null,
                          child:
                              (widget.currentUserAvatarUrl == null ||
                                  widget.currentUserAvatarUrl!.isEmpty)
                              ? Text(
                                  (widget.currentUsername?.isNotEmpty == true)
                                      ? widget.currentUsername![0].toUpperCase()
                                      : '?',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontFamily: Theme.of(
                                      context,
                                    ).textTheme.bodyMedium?.fontFamily,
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
                                hintText: context.l10n.writeCommentHint,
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
                                suffixIcon: _posting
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
                              maxLength: maxContentCommentLength,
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

class _CommentsSkeleton extends StatelessWidget {
  const _CommentsSkeleton();

  @override
  Widget build(BuildContext context) {
    return VihiSkeletonGroup(
      tone: VihiSkeletonTone.dark,
      child: ListView.builder(
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.only(top: 4, bottom: 16),
        itemCount: 6,
        itemBuilder: (context, index) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 18),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const VihiSkeletonAvatar(size: 34, tone: VihiSkeletonTone.dark),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      VihiSkeletonLine(
                        widthFactor: index.isEven ? 0.34 : 0.46,
                        height: 12,
                        tone: VihiSkeletonTone.dark,
                      ),
                      const SizedBox(height: 8),
                      VihiSkeletonLine(
                        widthFactor: index.isEven ? 0.84 : 0.68,
                        height: 14,
                        tone: VihiSkeletonTone.dark,
                      ),
                      const SizedBox(height: 7),
                      VihiSkeletonLine(
                        widthFactor: index.isEven ? 0.52 : 0.74,
                        height: 14,
                        tone: VihiSkeletonTone.dark,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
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
    return VihiPressable(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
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
              fontFamily: Theme.of(context).textTheme.bodyMedium?.fontFamily,
            ),
          ),
        ],
      ),
    );
  }
}
