import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/vihi_colors.dart';
import '../../../../core/util/safe_url.dart';
import '../../../../shared/providers/auth_state_provider.dart';
import '../../../profile/presentation/providers/user_feed_contents_provider.dart';
import '../../../profile/presentation/providers/user_videos_list_provider.dart';
import '../../../profile/presentation/widgets/profile_videos_grid.dart';
import '../widgets/take_upload_status_card.dart';

/// Full "Your Takes" management surface behind Studio's "See all": every posted
/// Take in a paginated grid. Tapping a Take opens the full-screen player where
/// the owner's manage actions (edit / delete) live, so this screen stays a
/// clean portfolio index. The background-upload status card is mirrored here
/// so an in-flight Take stays visible wherever the pro is managing content.
class ProTakesScreen extends ConsumerWidget {
  const ProTakesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = context.appFontScheme;
    final colors = context.colors;
    final l10n = context.l10n;
    final myId = ref.watch(authStateProvider).value?.user?.id ?? '';
    final videosState = myId.isEmpty
        ? const UserVideosListState()
        : ref.watch(userVideosListProvider(myId));
    final videos = myId.isEmpty
        ? const []
        : ref.watch(userFeedContentsProvider(myId)).asData?.value ?? const [];

    return Scaffold(
      backgroundColor: colors.bg,
      appBar: AppBar(
        backgroundColor: colors.bg,
        elevation: 0,
        leading: BackButton(color: colors.text),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              l10n.proStudioYourTakes,
              style: TextStyle(
                fontFamily: scheme.headingFontFamily,
                fontFamilyFallback: scheme.fontFamilyFallback,
                fontWeight: FontWeight.w600,
                fontSize: 20,
                color: colors.text,
              ),
            ),
            if (videosState.bestKnownTotalItems > 0)
              Text(
                l10n.proStudioPostedCount(videosState.bestKnownTotalItems),
                style: TextStyle(
                  fontFamily: scheme.bodyFontFamily,
                  fontFamilyFallback: scheme.fontFamilyFallback,
                  fontSize: 12,
                  color: colors.muted,
                ),
              ),
          ],
        ),
      ),
      body: RefreshIndicator(
        color: colors.gold,
        backgroundColor: colors.surface,
        onRefresh: () async {
          if (myId.isNotEmpty) {
            await ref.read(userVideosListProvider(myId).notifier).loadInitial();
          }
        },
        child: NotificationListener<ScrollNotification>(
          onNotification: (notification) {
            if (notification.metrics.extentAfter < 600 &&
                videosState.hasMore &&
                !videosState.isLoadingMore &&
                myId.isNotEmpty) {
              ref.read(userVideosListProvider(myId).notifier).loadMore();
            }
            return false;
          },
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 40),
            children: [
              const TakeUploadStatusCard(),
              const SizedBox(height: 12),
              if (videos.isEmpty)
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: colors.surface,
                    borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
                    border: Border.all(color: colors.line, width: 1),
                  ),
                  child: Text(
                    l10n.proStudioNoTakes,
                    style: TextStyle(
                      fontFamily: scheme.bodyFontFamily,
                      fontFamilyFallback: scheme.fontFamilyFallback,
                      fontSize: 13,
                      height: 1.45,
                      color: colors.muted,
                    ),
                  ),
                )
              else ...[
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    mainAxisSpacing: 9,
                    crossAxisSpacing: 9,
                    childAspectRatio: 9 / 16,
                  ),
                  itemCount: videos.length,
                  itemBuilder: (context, i) {
                    final v = videos[i];
                    final thumb = v.thumbnailUrl;
                    return ProfileVideosGrid.buildVideoGridCell(
                      thumbnailUrl: thumb != null && thumb.isNotEmpty
                          ? SafeUrl.sanitizeNetworkUrl(thumb)
                          : null,
                      viewCountLabel:
                          ProfileVideosGrid.formatViewCount(v.viewCount),
                      onTap: () => context.push(
                        AppRoutes.userVideosWith(myId),
                        extra: {'initialIndex': i, 'username': ''},
                      ),
                    );
                  },
                ),
                if (videosState.isLoadingMore) ...[
                  const SizedBox(height: 18),
                  Center(
                    child: SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.4,
                        color: colors.gold,
                      ),
                    ),
                  ),
                ] else if (videosState.hasMore) ...[
                  const SizedBox(height: 12),
                  Center(
                    child: TextButton(
                      onPressed: () => ref
                          .read(userVideosListProvider(myId).notifier)
                          .loadMore(),
                      child: Text(
                        l10n.proStudioLoadMore,
                        style: TextStyle(color: colors.gold),
                      ),
                    ),
                  ),
                ],
              ],
            ],
          ),
        ),
      ),
    );
  }
}
