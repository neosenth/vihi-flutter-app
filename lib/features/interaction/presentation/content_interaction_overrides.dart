import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Local overrides for a content item's interaction state after
/// like/bookmark/comment/share.
/// Only non-null fields are applied over the server state.
class ContentInteractionState {
  const ContentInteractionState({
    this.viewCount,
    this.likeCount,
    this.isLiked,
    this.commentCount,
    this.saveCount,
    this.isBookmarked,
    this.isCommented,
    this.shareCount,
    this.isFollowing,
    this.quoteCount,
    this.hasQuote,
  });

  final int? viewCount;
  final int? likeCount;
  final bool? isLiked;
  final int? commentCount;
  final int? saveCount;
  final bool? isBookmarked;
  final bool? isCommented;
  final int? shareCount;
  final bool? isFollowing;
  final int? quoteCount;
  final bool? hasQuote;
}

/// Notifier holding per-content interaction overrides after local mutations.
class ContentInteractionOverridesNotifier
    extends Notifier<Map<String, ContentInteractionState>> {
  @override
  Map<String, ContentInteractionState> build() => {};

  void setViewCount(String contentId, int viewCount) {
    state = {
      ...state,
      contentId: _merge(
        state[contentId],
        ContentInteractionState(viewCount: viewCount),
      ),
    };
  }

  void incrementViewCount(String contentId, {int currentCount = 0}) {
    final prev = state[contentId];
    final base = prev?.viewCount ?? currentCount;
    state = {
      ...state,
      contentId: _merge(prev, ContentInteractionState(viewCount: base + 1)),
    };
  }

  void setLike(
    String contentId, {
    required bool isLiked,
    required int likeCount,
  }) {
    state = {
      ...state,
      contentId: _merge(
        state[contentId],
        ContentInteractionState(isLiked: isLiked, likeCount: likeCount),
      ),
    };
  }

  void setBookmark(
    String contentId, {
    required bool isBookmarked,
    required int saveCount,
  }) {
    state = {
      ...state,
      contentId: _merge(
        state[contentId],
        ContentInteractionState(
          isBookmarked: isBookmarked,
          saveCount: saveCount,
        ),
      ),
    };
  }

  void setCommentCount(String contentId, int commentCount) {
    state = {
      ...state,
      contentId: _merge(
        state[contentId],
        ContentInteractionState(commentCount: commentCount),
      ),
    };
  }

  void incrementCommentCount(
    String contentId, {
    int currentCount = 0,
    int amount = 1,
  }) {
    final prev = state[contentId];
    final base = prev?.commentCount ?? currentCount;
    state = {
      ...state,
      contentId: _merge(
        prev,
        ContentInteractionState(commentCount: base + amount),
      ),
    };
  }

  void decrementCommentCount(
    String contentId, {
    int currentCount = 0,
    int amount = 1,
  }) {
    final prev = state[contentId];
    final base = prev?.commentCount ?? currentCount;
    state = {
      ...state,
      contentId: _merge(
        prev,
        ContentInteractionState(
          commentCount: base >= amount ? base - amount : 0,
        ),
      ),
    };
  }

  void setShareCount(String contentId, int shareCount) {
    state = {
      ...state,
      contentId: _merge(
        state[contentId],
        ContentInteractionState(shareCount: shareCount),
      ),
    };
  }

  void setCommented(String contentId, {required bool isCommented}) {
    state = {
      ...state,
      contentId: _merge(
        state[contentId],
        ContentInteractionState(isCommented: isCommented),
      ),
    };
  }

  void setIsFollowing(String creatorId, {required bool isFollowing}) {
    state = {
      ...state,
      creatorId: _merge(
        state[creatorId],
        ContentInteractionState(isFollowing: isFollowing),
      ),
    };
  }

  static ContentInteractionState _merge(
    ContentInteractionState? a,
    ContentInteractionState b,
  ) {
    return ContentInteractionState(
      viewCount: b.viewCount ?? a?.viewCount,
      likeCount: b.likeCount ?? a?.likeCount,
      isLiked: b.isLiked ?? a?.isLiked,
      commentCount: b.commentCount ?? a?.commentCount,
      saveCount: b.saveCount ?? a?.saveCount,
      isBookmarked: b.isBookmarked ?? a?.isBookmarked,
      isCommented: b.isCommented ?? a?.isCommented,
      shareCount: b.shareCount ?? a?.shareCount,
      isFollowing: b.isFollowing ?? a?.isFollowing,
      quoteCount: b.quoteCount ?? a?.quoteCount,
      hasQuote: b.hasQuote ?? a?.hasQuote,
    );
  }

  void incrementQuoteCount(String contentId, {int currentCount = 0}) {
    final prev = state[contentId];
    final base = prev?.quoteCount ?? currentCount;
    state = {
      ...state,
      contentId: _merge(
        prev,
        ContentInteractionState(quoteCount: base + 1, hasQuote: true),
      ),
    };
  }

  void clearAll() {
    if (state.isEmpty) return;
    state = {};
  }
}

final contentInteractionOverridesProvider =
    NotifierProvider<
      ContentInteractionOverridesNotifier,
      Map<String, ContentInteractionState>
    >(ContentInteractionOverridesNotifier.new);
