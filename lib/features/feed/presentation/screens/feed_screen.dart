import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/foundation.dart';
import 'package:go_router/go_router.dart';
import 'package:vihi_api/feed/v1/feed.pb.dart' as feedv1;

import '../../../../app.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/router/app_router.dart' show currentRoutePathProvider;
import '../../../../core/router/shell_path_holder.dart';
import '../../../../core/services/system_ui_styles.dart';
import '../../../../shared/providers/auth_state_provider.dart';
import '../../../video_player/presentation/providers/global_video_player_pool_provider.dart';
import '../../../video_player/presentation/widgets/full_screen_video_player.dart';
import '../../../create_post/presentation/providers/video_post_provider.dart';
import '../../../create_post/presentation/providers/create_post_draft_provider.dart';
import '../../../create_post/domain/entities/create_post_flow.dart';
import '../../../create_post/data/repositories/content_repository.dart';
import '../../../first_use_assistance/presentation/providers/first_use_coach_target_keys_provider.dart';
import '../../../interaction/presentation/video_interaction_callbacks.dart';
import '../../domain/feed_content.dart';
import '../../data/repositories/feed_repository.dart';
import '../providers/feed_providers.dart';
import '../providers/feed_resolution_utils.dart';
import 'post_ready_video_overlay_screen.dart';
import '../../../create_post/data/repositories/video_repository.dart';
import '../../../video_player/domain/feed_content_mappers.dart';
import '../widgets/feed_upload_status_banner.dart';

class FeedScreen extends ConsumerStatefulWidget {
  const FeedScreen({super.key});

  @override
  ConsumerState<FeedScreen> createState() => _FeedScreenState();
}

class _FeedScreenState extends ConsumerState<FeedScreen> {
  bool _stuckLoadRetryScheduled = false;
  bool _openingReadyOverlay = false;
  static const int _readyVideoFetchAttempts = 5;

  @override
  void initState() {
    super.initState();
  }

  Future<void> _retryPendingGigCreation({required FeedMode mode}) async {
    final ok = await ref
        .read(videoPostProvider.notifier)
        .retryPendingGigCreation();
    if (!mounted) return;

    final latest = ref.read(videoPostProvider);
    final messenger = ScaffoldMessenger.of(context);
    final failureMessage = latest.gigFailureMessage == gigPostBlockedUnpaidSentinel
        ? context.l10n.gigPostBlockedUnpaid
        : latest.gigFailureMessage;
    final message = ok
        ? context.l10n.gigCreatedSuccessfully
        : (failureMessage ?? latest.error ?? context.l10n.gigCreationRetryFailed);
    messenger.showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: ok ? Colors.green : Colors.orange,
        action: !ok && latest.pendingGigRetry != null
            ? SnackBarAction(
                label: context.l10n.retry,
                onPressed: () {
                  unawaited(_retryPendingGigCreation(mode: mode));
                },
              )
            : null,
      ),
    );

    if (ok) {
      await ref.read(feedFeedNotifierProvider(mode).notifier).refresh();
      if (!mounted) return;
      ref.read(videoPostProvider.notifier).reset();
    }
  }

  Future<void> _retryPendingPublish({required FeedMode mode}) async {
    final ok = await ref.read(videoPostProvider.notifier).retryPendingPublish();
    if (!mounted) return;

    final latest = ref.read(videoPostProvider);
    final messenger = ScaffoldMessenger.of(context);
    final message = ok
        ? context.l10n.gigCreatedSuccessfully
        : (latest.publishFailureMessage ??
              latest.error ??
              context.l10n.gigCreationRetryFailed);
    messenger.showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: ok ? Colors.green : Colors.orange,
        action: !ok && latest.pendingPublishRetry != null
            ? SnackBarAction(
                label: context.l10n.retry,
                onPressed: () {
                  unawaited(_retryPendingPublish(mode: mode));
                },
              )
            : null,
      ),
    );

    if (ok) {
      await ref.read(feedFeedNotifierProvider(mode).notifier).refresh();
      if (!mounted) return;
      ref.read(videoPostProvider.notifier).reset();
    }
  }

  static const SystemUiOverlayStyle _feedOverlayStyle =
      VihiSystemUiStyles.darkFullscreen;

  bool _isFeedForegroundVisible(bool isFeedTabVisible) {
    final lifecycle = WidgetsBinding.instance.lifecycleState;
    final appVisible =
        lifecycle == null || lifecycle == AppLifecycleState.resumed;
    return isFeedTabVisible && appVisible;
  }

  Future<FeedContent?> _fetchReadyVideoFromNetwork(String contentId) async {
    final feedRepository = ref.read(feedRepositoryProvider);
    final creatorResolver = ref.read(feedCreatorResolverProvider);
    final videoRepository = ref.read(videoRepositoryProvider);

    for (var attempt = 0; attempt < _readyVideoFetchAttempts; attempt++) {
      final result = await feedRepository.getFeedItem(contentId);
      if (result.isSuccess && result.data != null) {
        final hydrated = await hydrateReadyFeedContent(
          feedProtoToDomain(result.data!.item),
          resolveCreators: creatorResolver.resolve,
          resolvePlayback: (mediaAssetId) async {
            final playbackResult = await videoRepository.getPlaybackURLs(
              mediaAssetId,
            );
            if (!playbackResult.isSuccess || playbackResult.data == null) {
              return FeedContent(
                id: '',
                contentId: '',
                heroMediaAssetId: mediaAssetId,
                isResolved: true,
                error: playbackResult.error ?? 'Failed to load video',
              );
            }
            final playback = playbackResult.data!;
            return FeedContent(
              id: '',
              contentId: '',
              heroMediaAssetId: mediaAssetId,
              hlsUrl: playback.hlsUrl.isNotEmpty ? playback.hlsUrl : null,
              playbackUrlSource: playback.hlsUrl.isNotEmpty
                  ? 'resolver_fallback'
                  : null,
              thumbnailUrl: playback.thumbnailUrl.isNotEmpty
                  ? playback.thumbnailUrl
                  : null,
              captionTracks: playback.captionTracks
                  .where((track) => track.url.trim().isNotEmpty)
                  .map(VideoCaptionTrack.fromVideoProto)
                  .toList(growable: false),
              isResolved: true,
            );
          },
        );
        if (isNetworkReadyFeedContent(hydrated)) {
          return hydrated;
        }
        if (kDebugMode) {
          debugPrint(
            '[Feed] post-ready video not fully hydrated yet '
            'contentId=$contentId attempt=${attempt + 1}/$_readyVideoFetchAttempts',
          );
        }
      } else if (kDebugMode) {
        debugPrint(
          '[Feed] getFeedItem failed for post-ready video '
          'contentId=$contentId attempt=${attempt + 1}/$_readyVideoFetchAttempts '
          'error=${result.error ?? "unknown"}',
        );
      }

      if (attempt < _readyVideoFetchAttempts - 1) {
        await Future.delayed(Duration(milliseconds: 250 * (attempt + 1)));
      }
    }

    return null;
  }

  Future<void> _openReadyOverlayIfPossible({
    required FeedMode mode,
    required VideoPostState postState,
  }) async {
    if (_openingReadyOverlay) return;
    final contentId = (postState.contentId ?? '').trim();
    if (contentId.isEmpty) {
      ref.read(videoPostProvider.notifier).reset();
      return;
    }

    _openingReadyOverlay = true;
    try {
      final readyVideo =
          await _fetchReadyVideoFromNetwork(contentId) ??
          _buildReadyOverlayFallback(postState);
      if (readyVideo == null) {
        unawaited(ref.read(feedFeedNotifierProvider(mode).notifier).refresh());
        return;
      }

      if (readyVideo.playbackUrlSource == 'post_upload_fallback') {
        unawaited(ref.read(feedFeedNotifierProvider(mode).notifier).refresh());
      }

      await ref
          .read(feedFeedNotifierProvider(mode).notifier)
          .upsertVideo(readyVideo);

      if (!mounted) return;
      await context.push(
        AppRoutes.postReadyOverlay,
        extra: PostReadyVideoOverlayArgs(video: readyVideo),
      );
    } finally {
      _openingReadyOverlay = false;
      if (mounted) {
        ref.read(videoPostProvider.notifier).reset();
      }
    }
  }

  FeedContent? _buildReadyOverlayFallback(VideoPostState postState) {
    final contentId = (postState.contentId ?? '').trim();
    final videoId = (postState.videoId ?? '').trim();
    final hlsUrl = (postState.hlsUrl ?? '').trim();
    if (contentId.isEmpty || hlsUrl.isEmpty) {
      return null;
    }

    final authState = ref.read(authStateProvider).value;
    final userId = authState?.user?.id.trim() ?? '';

    return FeedContent(
      id: contentId,
      contentId: contentId,
      heroMediaAssetId: videoId.isNotEmpty ? videoId : contentId,
      creatorId: userId,
      username: authState?.username ?? '',
      displayName: authState?.displayName,
      creatorAvatarUrl: authState?.avatarUrl,
      hlsUrl: hlsUrl,
      playbackUrlSource: 'post_upload_fallback',
      thumbnailUrl: (postState.thumbnailUrl ?? '').trim().isNotEmpty
          ? postState.thumbnailUrl!.trim()
          : null,
      isResolved: true,
      videoStatus: 'ready',
    );
  }

  @override
  Widget build(BuildContext context) {
    // Only the on/off of the banner should rebuild the whole feed. The
    // high-frequency upload *progress* is watched inside _FeedUploadHeader so
    // it repaints just the banner, not the FullScreenVideoPlayer below.
    final showUploadBanner = ref.watch(
      videoPostProvider.select((s) => s.isUploading || s.isProcessing),
    );
    final authState = ref.watch(authStateProvider).value;
    final mode = ref.watch(feedModeProvider);
    final feedState = ref.watch(feedFeedNotifierProvider(mode));
    final videosAsync = ref.watch(feedVideosProvider(mode));
    final feedNotifier = ref.read(feedFeedNotifierProvider(mode).notifier);
    final coachTargetKeys = ref.watch(firstUseCoachTargetKeysProvider);
    final path = ref.watch(currentRoutePathProvider);
    final branchIndex = ShellPathHolder.currentBranchIndex.value;
    final isFeedTabVisible = branchIndex == 0 && path == AppRoutes.feed;

    // If we're stuck on loading (e.g. after hot reload or first load hung), retry once after 2s
    if (videosAsync.isLoading && !_stuckLoadRetryScheduled) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_stuckLoadRetryScheduled || !mounted) return;
        _stuckLoadRetryScheduled = true;
        final notifier = ref.read(feedFeedNotifierProvider(mode).notifier);
        Future.delayed(const Duration(seconds: 2), () {
          if (mounted) notifier.refresh();
        });
      });
    }

    ref.listen(videoPostProvider, (previous, next) {
      // Trigger when the entire post pipeline (upload + server processing) finishes.
      final wasInProgress = previous?.isPostInProgress ?? false;
      final isNowDone = !next.isPostInProgress;
      if (wasInProgress && isNowDone) {
        if (next.isSuccess) {
          if (isFeedTabVisible &&
              next.gigCreateFailed &&
              next.gigFailureMessage != null) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  next.gigFailureMessage == gigPostBlockedUnpaidSentinel
                      ? context.l10n.gigPostBlockedUnpaid
                      : next.gigFailureMessage!,
                ),
                backgroundColor: Colors.orange,
                action: next.pendingGigRetry != null
                    ? SnackBarAction(
                        label: context.l10n.retry,
                        onPressed: () {
                          unawaited(_retryPendingGigCreation(mode: mode));
                        },
                      )
                    : null,
              ),
            );
          }
          unawaited(
            ref
                .read(createPostDraftProvider.notifier)
                .softClearAfterUploadSuccess(),
          );
          if (_isFeedForegroundVisible(isFeedTabVisible)) {
            unawaited(_openReadyOverlayIfPossible(mode: mode, postState: next));
          } else {
            ref.read(videoPostProvider.notifier).reset();
          }
        } else if (next.publishFailed && next.pendingPublishRetry != null) {
          // Upload + processing succeeded; only the final publish failed. Offer a
          // resume (no re-upload) and keep state so the retry can run.
          if (isFeedTabVisible) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  next.publishFailureMessage ??
                      'We could not finish publishing your post.',
                ),
                backgroundColor: Colors.orange,
                action: SnackBarAction(
                  label: context.l10n.retry,
                  onPressed: () {
                    unawaited(_retryPendingPublish(mode: mode));
                  },
                ),
              ),
            );
          }
        } else if (next.error != null) {
          if (isFeedTabVisible) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(next.error!), backgroundColor: Colors.red),
            );
          }
          ref.read(videoPostProvider.notifier).reset();
        }
      }
    });

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: _feedOverlayStyle,
      child: Scaffold(
        backgroundColor: Colors.black,
        body: Stack(
          children: [
            FullScreenVideoPlayer(
              videos: videosAsync,
              poolOwnerId: 'feed',
              initialIndex: 0,
              onRefresh: feedNotifier.refresh,
              isRefreshing: feedState.isRefreshing,
              isLoadingMore: feedState.isLoadingMore,
              onLoadMore: feedNotifier.loadMore,
              onNotInterested: (video, {contentId, contentType, reason}) =>
                  feedNotifier.markNotInterested(
                    contentId: contentId ?? video.contentId,
                    contentType:
                        contentType ?? feedv1.ContentType.CONTENT_TYPE_VIDEO,
                    reason: reason,
                  ),
              onReport: (context, video, reason, {details}) => ref
                  .read(videoInteractionCallbacksProvider)
                  .onReportContent(
                    context,
                    video.contentId,
                    reason: reason,
                    details: details,
                  ),
              onReportComment: (context, commentId, reason, {details}) => ref
                  .read(videoInteractionCallbacksProvider)
                  .onReportComment(
                    context,
                    commentId,
                    reason: reason,
                    details: details,
                  ),
              onRetry: () => feedNotifier.refresh(),
              onDelete: (video) async {
                final result = await ref
                    .read(contentRepositoryProvider)
                    .archiveContent(video.contentId);
                if (result.isSuccess) {
                  feedNotifier.refresh();
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(context.l10n.postDeletedMessage)),
                    );
                  }
                } else {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          context.l10n.deleteFailedWithError(
                            result.error ?? '',
                          ),
                        ),
                        backgroundColor: Colors.red,
                      ),
                    );
                  }
                }
              },
              onEdit: (video) async {
                final result = await ref
                    .read(contentRepositoryProvider)
                    .getContent(video.contentId);
                if (result.isSuccess &&
                    result.data != null &&
                    context.mounted) {
                  final editResult = await context.push<PostEditResult>(
                    AppRoutes.newGigPost,
                    extra: PostDescriptionRouteArgs.editExisting(
                      content: result.data!.content,
                      flowKind: PostFlowKind.fromIsGig(video.isGigPost),
                    ),
                  );
                  if (editResult?.updated == true && context.mounted) {
                    await feedNotifier.refresh();
                  }
                } else if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(context.l10n.couldNotLoadVideoForEditing),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
              },
              reusePool: ref.watch(globalVideoPlayerPoolProvider),
              resumeOnAppLifecycleResumed: true,
              isPoolOwnerVisible: isFeedTabVisible,
              coachQuoteCtaKey: coachTargetKeys.gigQuoteCta,
              coachTranslationToggleKey: coachTargetKeys.translationToggle,
              coachCcButtonKey: coachTargetKeys.ccButton,
            ),
            // Top Protection Gradient (Dynamic UI protection)
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: showUploadBanner ? 220 : 180,
              child: IgnorePointer(
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.black.withValues(alpha: 0.45),
                        Colors.black.withValues(alpha: 0.1),
                        Colors.transparent,
                      ],
                      stops: const [0.0, 0.6, 1.0],
                    ),
                  ),
                ),
              ),
            ),
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: _FeedUploadHeader(
                username: authState?.username,
                quotesCoachKey: coachTargetKeys.feedQuotes,
                inboxCoachKey: coachTargetKeys.feedInbox,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Feed top header + background-upload status banner. Watches the upload
/// provider itself so high-frequency upload-progress updates repaint only this
/// small banner — not the whole FeedScreen / FullScreenVideoPlayer.
class _FeedUploadHeader extends ConsumerWidget {
  const _FeedUploadHeader({
    required this.username,
    this.quotesCoachKey,
    this.inboxCoachKey,
  });

  final String? username;
  final GlobalKey? quotesCoachKey;
  final GlobalKey? inboxCoachKey;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final uploadState = ref.watch(videoPostProvider);
    final draft = ref.watch(createPostDraftProvider);
    return FeedHeaderOverlay(
      showStatusBanner: uploadState.isUploading || uploadState.isProcessing,
      isUploading: uploadState.isUploading,
      isProcessing: uploadState.isProcessing,
      username: username,
      stage: uploadState.uploadStage ?? uploadState.processingMessage,
      progress: uploadState.uploadProgress,
      thumbnailUrl: uploadState.thumbnailUrl,
      thumbnailFilePath:
          draft.selectedThumbnailFile?.path ??
          draft.previewThumbnailFile?.path ??
          (draft.compositionThumbnails != null &&
                  draft.compositionThumbnails!.isNotEmpty
              ? draft.compositionThumbnails!.first.path
              : null),
      quotesCoachKey: quotesCoachKey,
      inboxCoachKey: inboxCoachKey,
    );
  }
}
