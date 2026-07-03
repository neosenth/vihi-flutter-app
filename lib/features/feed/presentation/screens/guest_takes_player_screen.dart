import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:vihi_api/feed/v1/feed.pb.dart' as feedv1;

import '../../../../app.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/services/guest_funnel_service.dart';
import '../../../../core/storage/auth_storage.dart';
import '../../../../core/theme/vihi_colors.dart';
import '../../../../shared/widgets/vihi_button.dart';
import '../../../auth/presentation/widgets/guest_sign_in_panel.dart';
import '../../../video_player/domain/feed_content_mappers.dart';
import '../../../video_player/presentation/widgets/content_comment_bar.dart';
import '../../../video_player/presentation/widgets/full_screen_video_player.dart';
import '../../data/repositories/feed_repository.dart';
import '../../domain/feed_content.dart';

/// How long a guest may dwell on the final (or only) Take before the login wall
/// appears. When the player mounts already on the last page there is no swipe to
/// trip [FullScreenVideoPlayer.onReachedEnd], so a timer arms the wall instead.
const Duration _kMountAtEndPromptDelay = Duration(seconds: 10);

/// How many public Takes a guest can swipe through before the login wall.
/// Matches the Home "Watch pros at work" rail page size so a tapped rail card is
/// always present to anchor on. Adjust to taste.
const int kGuestTakesPreviewLimit = 12;

/// Capped, public, ready-to-play Takes for the guest swipeable player.
///
/// Fetches [getWatchProsFeed] (LIVE, public, shoppable, anonymous-safe — and it
/// inlines `hls_url`) and maps to playable [FeedContent] via [feedProtoToDomain]
/// (which marks items resolved when the HLS url is present). Only items with an
/// inline HLS url are kept, so the guest preview never shows an unresolved/blank
/// page — resolving a missing url needs an authenticated playback call.
final guestTakesFeedProvider = FutureProvider.autoDispose<List<FeedContent>>((
  ref,
) async {
  final r = await ref
      .read(feedRepositoryProvider)
      .getWatchProsFeed(page: 1, pageSize: kGuestTakesPreviewLimit);
  if (!r.isSuccess) {
    throw Exception(r.error ?? 'Failed to load takes');
  }
  final items = r.data?.items ?? const <feedv1.FeedItem>[];
  return items
      .map(feedProtoToDomain)
      .where((c) => c.hlsUrl != null && c.hlsUrl!.isNotEmpty)
      .take(kGuestTakesPreviewLimit)
      .toList();
});

/// The guest swipeable Takes player. Reuses [FullScreenVideoPlayer] in guest
/// mode (no view/behavioral tracking; every interaction routes to the login
/// wall), fed by the public watch-pros feed. When [initialContentId] is set (a
/// tapped "Watch pros at work" card), playback anchors on that Take. A login
/// popup appears when the guest taps an interaction or reaches the preview limit.
class GuestTakesPlayerScreen extends ConsumerStatefulWidget {
  const GuestTakesPlayerScreen({
    super.key,
    this.initialContentId,
    this.embeddedInTakesTab = false,
  });

  /// When set, anchor playback on this Take (from the Home watch-pros rail).
  final String? initialContentId;

  /// True for the instance mounted as the shell's Takes tab (branch 1). The
  /// IndexedStack keeps that instance alive when another tab is selected, so
  /// it must thread tab visibility into the player — otherwise the video keeps
  /// playing (audibly) behind Home/Bookings/Account. The pushed instance
  /// (/guest-takes/:contentId) relies on its own route's visibility instead.
  final bool embeddedInTakesTab;

  @override
  ConsumerState<GuestTakesPlayerScreen> createState() =>
      _GuestTakesPlayerScreenState();
}

class _GuestTakesPlayerScreenState
    extends ConsumerState<GuestTakesPlayerScreen> {
  bool _endPromptShown = false;
  bool _endPromptArmed = false;
  bool _sheetOpen = false;
  Timer? _endPromptTimer;

  @override
  void dispose() {
    _endPromptTimer?.cancel();
    super.dispose();
  }

  /// Where to send the user after they log in. The pushed (anchored) player
  /// resumes to the authenticated shared-video feed for that Take; the Takes-tab
  /// player resumes to the Takes tab (which becomes the real feed once signed
  /// in). Stored as a single-consume target read by the shell's resume gate.
  String get _resumeRoute {
    final cid = widget.initialContentId;
    return (cid != null && cid.isNotEmpty)
        ? AppRoutes.chatSharedVideoFeedWith(cid)
        : AppRoutes.takes;
  }

  /// Fires the login wall once. Reached via swipe-to-end, the mount-at-end
  /// timer, or any tapped interaction.
  void _maybeShowEndPrompt() {
    if (_endPromptShown) return;
    // The mount-at-end timer can fire while the Takes tab is hidden (the
    // IndexedStack keeps this screen mounted) — never pop the login wall over
    // another tab. Interactions/swipes re-trigger it once the tab is visible.
    if (widget.embeddedInTakesTab && !ref.read(takesTabVisibleProvider)) {
      return;
    }
    _endPromptShown = true;
    _showLoginSheet();
  }

  /// When the player opens already on the last page (a single Take, or anchored
  /// on the final Take), no swipe will ever trip [onReachedEnd] — arm a timer so
  /// the preview limit still walls to login. Idempotent.
  void _armMountAtEndPrompt() {
    if (_endPromptArmed || _endPromptShown) return;
    _endPromptArmed = true;
    _endPromptTimer = Timer(_kMountAtEndPromptDelay, () {
      if (mounted) _maybeShowEndPrompt();
    });
  }

  Future<void> _showLoginSheet() async {
    if (_sheetOpen || !mounted) return;
    _sheetOpen = true;
    final resumeRoute = _resumeRoute;
    // Mirror the cart wall: hitting the video preview limit is the same funnel
    // stage (intent), so it lands in the guest-funnel console. Deduped per
    // session, so repeated interaction taps don't double-count.
    ref
        .read(guestFunnelProvider)
        .trackStageOnce(
          GuestFunnelEvents.hitWall,
          properties: {'resume': resumeRoute},
        );
    await showGuestVideoLoginSheet(
      context,
      onLogin: () async {
        // The sheet has already dismissed itself. Persist the resume target
        // first so a slow push can't race the shell's resume gate.
        await ref.read(authStorageProvider).setPendingResumeRoute(resumeRoute);
        if (mounted) context.push(AppRoutes.phone);
      },
    );
    _sheetOpen = false;
  }

  Widget _emptyState() => SafeArea(
    child: GuestSignInPanel(
      title: context.l10n.guestTakesTitle,
      message: context.l10n.guestTakesMessage,
    ),
  );

  @override
  Widget build(BuildContext context) {
    final async = ref.watch(guestTakesFeedProvider);
    final tabVisible =
        !widget.embeddedInTakesTab || ref.watch(takesTabVisibleProvider);
    return Scaffold(
      backgroundColor: Colors.black,
      body: async.when(
        loading: () =>
            const Center(child: CircularProgressIndicator(color: Colors.white)),
        // Never a broken tab — fall back to the plain sign-in panel.
        error: (_, _) => _emptyState(),
        data: (videos) {
          if (videos.isEmpty) return _emptyState();

          var initialIndex = 0;
          final anchorId = widget.initialContentId;
          if (anchorId != null && anchorId.isNotEmpty) {
            final i = videos.indexWhere((v) => v.contentId == anchorId);
            if (i >= 0) {
              initialIndex = i;
            } else {
              // The tapped rail card has no inline HLS (still processing), so it
              // was filtered out of the playable preview. Opening from the start
              // beats the old "Failed to load content"; just note it.
              debugPrint(
                'GuestTakesPlayer: take $anchorId not playable for guests; '
                'opening preview from the start.',
              );
            }
          }

          // Single Take, or anchored on the last one → onReachedEnd can't fire.
          if (initialIndex >= videos.length - 1) _armMountAtEndPrompt();

          return FullScreenVideoPlayer(
            videos: AsyncValue.data(videos),
            poolOwnerId: 'guest_takes',
            // Tab instance: suspend/resume with the Takes tab so switching to
            // Home/Bookings/Account pauses playback (the reported bug). The
            // pushed instance keeps the default (its route going non-current
            // already suspends it).
            isPoolOwnerVisible:
                widget.embeddedInTakesTab ? tabVisible : null,
            initialIndex: initialIndex,
            isGuest: true,
            onGuestInteraction: _showLoginSheet,
            onReachedEnd: _maybeShowEndPrompt,
            topBar: const _GuestTakesTopBar(),
            // Blank strip with the authed player's comment-bar footprint so
            // the video, captions and floating tab pill sit at identical
            // heights in guest and authenticated Takes.
            bottomCommentBarBuilder: (_, _) => const ContentCommentBarSpacer(),
          );
        },
      ),
    );
  }
}

/// Minimal top bar: a back button when this player was pushed (e.g. from the
/// Home watch-pros rail). On the Takes tab there is nothing to pop, so it stays
/// empty and the player is full-bleed like the logged-in feed.
class _GuestTakesTopBar extends StatelessWidget {
  const _GuestTakesTopBar();

  @override
  Widget build(BuildContext context) {
    if (!Navigator.of(context).canPop()) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(left: 4, top: 4),
      child: Align(
        alignment: Alignment.centerLeft,
        child: IconButton(
          onPressed: () => context.pop(),
          color: Colors.white,
          iconSize: 20,
          tooltip: MaterialLocalizations.of(context).backButtonTooltip,
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
        ),
      ),
    );
  }
}

/// Shows the guest video login wall. The sheet dismisses itself before invoking
/// [onLogin], so the caller's callback only performs the post-dismiss
/// navigation. Public so widget/screenshot tests can capture it directly.
Future<void> showGuestVideoLoginSheet(
  BuildContext context, {
  required VoidCallback onLogin,
}) {
  return showModalBottomSheet<void>(
    context: context,
    useRootNavigator: true,
    showDragHandle: true,
    backgroundColor: context.colors.surface,
    builder: (sheetContext) => _GuestVideoLoginSheet(onLogin: onLogin),
  );
}

/// Login wall shown when a guest taps an interaction or reaches the preview
/// limit. Logging in clears guest mode and (via the resume gate) returns here.
class _GuestVideoLoginSheet extends StatelessWidget {
  const _GuestVideoLoginSheet({required this.onLogin});

  final VoidCallback onLogin;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    final textTheme = Theme.of(context).textTheme;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.pagePaddingHorizontal,
          AppSpacing.sm,
          AppSpacing.pagePaddingHorizontal,
          AppSpacing.lg,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.play_circle_outline_rounded, size: 48, color: colors.gold),
            const SizedBox(height: AppSpacing.md),
            Text(
              l10n.guestVideoLimitTitle,
              textAlign: TextAlign.center,
              style: textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
                color: colors.text,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              l10n.guestVideoLimitMessage,
              textAlign: TextAlign.center,
              style: textTheme.bodyMedium?.copyWith(
                color: colors.muted,
                height: 1.45,
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            VihiButton(
              text: l10n.logInOrSignUp,
              onPressed: () {
                Navigator.of(context).pop();
                onLogin();
              },
            ),
          ],
        ),
      ),
    );
  }
}
