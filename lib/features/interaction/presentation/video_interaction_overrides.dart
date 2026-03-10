import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Local overrides for a video's interaction state after like/bookmark/comment/share.
/// Only non-null fields are applied over the server state.
class VideoInteractionState {
  const VideoInteractionState({
    this.likeCount,
    this.isLiked,
    this.commentCount,
    this.saveCount,
    this.isBookmarked,
    this.isCommented,
    this.shareCount,
  });

  final int? likeCount;
  final bool? isLiked;
  final int? commentCount;
  final int? saveCount;
  final bool? isBookmarked;
  final bool? isCommented;
  final int? shareCount;
}

/// Notifier holding per-video interaction overrides (after local like/bookmark/comment/share).
class VideoInteractionOverridesNotifier
    extends Notifier<Map<String, VideoInteractionState>> {
  @override
  Map<String, VideoInteractionState> build() => {};

  void setLike(
    String videoId, {
    required bool isLiked,
    required int likeCount,
  }) {
    state = {
      ...state,
      videoId: _merge(
        state[videoId],
        VideoInteractionState(isLiked: isLiked, likeCount: likeCount),
      ),
    };
  }

  void setBookmark(
    String videoId, {
    required bool isBookmarked,
    required int saveCount,
  }) {
    state = {
      ...state,
      videoId: _merge(
        state[videoId],
        VideoInteractionState(isBookmarked: isBookmarked, saveCount: saveCount),
      ),
    };
  }

  void setCommentCount(String videoId, int commentCount) {
    state = {
      ...state,
      videoId: _merge(
        state[videoId],
        VideoInteractionState(commentCount: commentCount),
      ),
    };
  }

  void incrementCommentCount(String videoId, {int currentCount = 0}) {
    final prev = state[videoId];
    final base = prev?.commentCount ?? currentCount;
    state = {
      ...state,
      videoId: _merge(prev, VideoInteractionState(commentCount: base + 1)),
    };
  }

  void decrementCommentCount(
    String videoId, {
    int currentCount = 0,
    int amount = 1,
  }) {
    final prev = state[videoId];
    final base = prev?.commentCount ?? currentCount;
    state = {
      ...state,
      videoId: _merge(
        prev,
        VideoInteractionState(commentCount: base >= amount ? base - amount : 0),
      ),
    };
  }

  void setShareCount(String videoId, int shareCount) {
    state = {
      ...state,
      videoId: _merge(
        state[videoId],
        VideoInteractionState(shareCount: shareCount),
      ),
    };
  }

  void setCommented(String videoId, {required bool isCommented}) {
    state = {
      ...state,
      videoId: _merge(
        state[videoId],
        VideoInteractionState(isCommented: isCommented),
      ),
    };
  }

  static VideoInteractionState _merge(
    VideoInteractionState? a,
    VideoInteractionState b,
  ) {
    return VideoInteractionState(
      likeCount: b.likeCount ?? a?.likeCount,
      isLiked: b.isLiked ?? a?.isLiked,
      commentCount: b.commentCount ?? a?.commentCount,
      saveCount: b.saveCount ?? a?.saveCount,
      isBookmarked: b.isBookmarked ?? a?.isBookmarked,
      isCommented: b.isCommented ?? a?.isCommented,
      shareCount: b.shareCount ?? a?.shareCount,
    );
  }
}

final videoInteractionOverridesProvider =
    NotifierProvider<
      VideoInteractionOverridesNotifier,
      Map<String, VideoInteractionState>
    >(VideoInteractionOverridesNotifier.new);
