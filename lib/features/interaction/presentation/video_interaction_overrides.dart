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
    this.isFollowing,
    this.bidCount,
    this.hasBid,
  });

  final int? likeCount;
  final bool? isLiked;
  final int? commentCount;
  final int? saveCount;
  final bool? isBookmarked;
  final bool? isCommented;
  final int? shareCount;
  final bool? isFollowing;
  final int? bidCount;
  final bool? hasBid;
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

  void setIsFollowing(String creatorId, {required bool isFollowing}) {
    state = {
      ...state,
      creatorId: _merge(
        state[creatorId],
        VideoInteractionState(isFollowing: isFollowing),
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
      isFollowing: b.isFollowing ?? a?.isFollowing,
      bidCount: b.bidCount ?? a?.bidCount,
      hasBid: b.hasBid ?? a?.hasBid,
    );
  }

  void incrementBidCount(String videoId, {int currentCount = 0}) {
    final prev = state[videoId];
    final base = prev?.bidCount ?? currentCount;
    state = {
      ...state,
      videoId: _merge(
        prev,
        VideoInteractionState(bidCount: base + 1, hasBid: true),
      ),
    };
  }

  void clearAll() {
    if (state.isEmpty) return;
    state = {};
  }
}

final videoInteractionOverridesProvider =
    NotifierProvider<
      VideoInteractionOverridesNotifier,
      Map<String, VideoInteractionState>
    >(VideoInteractionOverridesNotifier.new);
