import 'package:flutter/material.dart';

/// A 3-column video grid that triggers [onLoadMore] when the user scrolls near
/// the bottom, and shows a trailing spinner while [isLoadingMore].
///
/// Uses a [NotificationListener] (no [ScrollController]) so it composes safely
/// inside a [TabBarView] under a `NestedScrollView` without attach/detach
/// lifecycle management or competing for the scroll position. Callers pass the
/// pagination flags from their list provider; [onLoadMore] is expected to be
/// idempotent / self-guarding (the profile list notifiers already early-return
/// when `isLoadingMore || !hasMore`).
class PaginatedGridView extends StatelessWidget {
  const PaginatedGridView({
    super.key,
    required this.itemCount,
    required this.itemBuilder,
    required this.hasMore,
    required this.isLoadingMore,
    required this.onLoadMore,
    this.loadMoreThreshold = 320,
  });

  final int itemCount;
  final IndexedWidgetBuilder itemBuilder;
  final bool hasMore;
  final bool isLoadingMore;
  final VoidCallback onLoadMore;

  /// How close (in logical pixels) to the bottom edge before loading the next
  /// page. Matches the proven ratings/reviews screen threshold.
  final double loadMoreThreshold;

  @override
  Widget build(BuildContext context) {
    return NotificationListener<ScrollNotification>(
      onNotification: (notification) {
        if (hasMore &&
            !isLoadingMore &&
            notification.metrics.extentAfter < loadMoreThreshold) {
          onLoadMore();
        }
        // Let the notification keep bubbling to the NestedScrollView.
        return false;
      },
      child: Stack(
        children: [
          GridView.builder(
            physics: const ClampingScrollPhysics(
              parent: AlwaysScrollableScrollPhysics(),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              mainAxisSpacing: 8,
              crossAxisSpacing: 8,
              childAspectRatio: 130 / 201,
            ),
            itemCount: itemCount,
            itemBuilder: itemBuilder,
          ),
          if (isLoadingMore)
            Positioned(
              left: 0,
              right: 0,
              bottom: 12,
              child: Center(
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.6),
                    shape: BoxShape.circle,
                  ),
                  child: const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
