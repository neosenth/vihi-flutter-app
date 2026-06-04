# Skeleton Loading UX Overhaul Report

## Executive Summary

The Flutter app currently mixes four loading languages: centered spinners, button spinners, hand-built skeleton blocks, and rich progress screens. A skeleton-first overhaul should replace most content-fetch spinners with screen-shaped placeholders while preserving explicit progress indicators for user-owned work such as upload, export, media conversion, camera capture, verification handoff, and destructive account actions.

Static audit scope:

- 70 Dart files under `lib/**/screens`.
- 118 `CircularProgressIndicator` usages and 4 `LinearProgressIndicator` usages under `lib`.
- At least 35 full-screen or surface-level spinner waits that can become skeleton or stale-content states.
- Existing skeleton wins in notifications, quote hydration, chat initial messages, identity verification, captions, ratings summary, and some quote cards.

The biggest UX pain is not simply the spinner itself. It is that several high-value surfaces erase structure while loading: discover, profile grids, quote/gig lists, inbox, comments, search results, media picker, location picker, and deep-link resolvers. These are precisely where users need continuity, spatial memory, and a quick sense of "what kind of thing is about to appear."

## Implementation Status: Current Slice

Decisions now reflected in code:

- Use shimmer, implemented in-house with a lightweight animated gradient and no new package dependency.
- Replace content-fetch spinners with skeletons; keep upload, export, verification, media conversion, send, follow, save, delete, and other user-action progress indicators.
- Add reusable `VihiImage` placeholder helpers first; keep image skeleton behavior opt-in per usage for now.
- Cover shared primitives and targeted high-risk loading states with widget tests; avoid broad golden churn.

Implemented:

- Shared skeleton foundation: `VihiSkeleton`, `VihiSkeletonGroup`, line/avatar/card/video-grid/user-row/conversation-row/quote/gig/profile/detail/fullscreen-video skeletons.
- `VihiImage.skeletonPlaceholder` and `VihiImage.avatarSkeletonPlaceholder` helper builders.
- P1 migrations across discover/search, profile/profile grids/fullscreen profile video routes, followers/blocked/gig/quote history, quotes hub, gig detail, quote detail, inbox, chat media/share bubbles, full-screen video loading, comments, create-post media grid, media picker, album picker, and location picker.
- Extra P2/P3 opportunistic migrations: edit profile initial form, ratings/reviews, app notification settings, notification feed pagination and inline hydration skeletons, shared profile/short-link resolvers, share-sheet recipient search, place-quote bottom sheet, and create-post video editor initial media loading.

Verification:

- `flutter analyze`: no issues found.
- Targeted tests passed:
  - `test/shared/widgets/skeletons/vihi_skeleton_test.dart`
  - `test/features/search/presentation/widgets/discover_common_widgets_test.dart`
  - `test/features/quotes/presentation/screens/quotes_hub_screen_test.dart`
  - `test/features/profile/presentation/screens/app_notifications_screen_test.dart`
  - `test/features/video_player/presentation/widgets/closed_caption_bottom_sheet_test.dart`
- Final raw-indicator audit shows remaining centered/progress indicators are in the intentional progress bucket, including verification/WebView handoff, avatar upload, save/follow/send actions, media conversion, upload/posting, camera/editor/export flows, debug buffering, and destructive/account actions.

Post-implementation audit fixes:

- Fixed a scroll regression risk: `VihiSkeletonGroup` no longer wraps the whole tree in `IgnorePointer`, so skeleton lists/grids remain scrollable and pull-refresh-capable while loading. Skeleton content is still excluded from semantics to avoid noisy placeholder announcements.
- Removed fake interactivity from the Discover loading shell by replacing the real tab control with inert tab-shaped skeleton pills.
- Moved shimmer controller start/stop logic out of `build()` and into lifecycle hooks.
- Added release-safe fallback handling for invalid shimmer periods and debug assertions for invalid skeleton dimensions/grid parameters.
- Added a regression widget test proving skeleton groups keep scroll gestures available.

## Product UX Goals

1. Make loading feel like the app is preparing content, not blocking the user.
2. Keep layout stable across initial load, refresh, pagination, and hydration.
3. Preserve trust during long-running work by showing determinate progress, stage labels, or reassuring microcopy.
4. Avoid fake content: skeletons should communicate shape, density, and hierarchy, not pretend real values exist.
5. Make refreshes quiet when stale content exists; prefer stale-while-revalidate over clearing lists.
6. Respect accessibility and low-motion settings.

## Loading Taxonomy

Use this decision tree before replacing a spinner.

| Loading type | UX treatment | Examples |
| --- | --- | --- |
| Initial content fetch with predictable layout | Skeleton screen | Discover home, profile header, profile grids, quote lists, inbox, comments |
| Hydration of partial known content | Inline skeleton chips/lines/media blocks | Notification actor action, quote price, quote thumbnail, profile preview, shared content bubbles |
| Pagination/load more | Tail skeleton rows or low-key footer shimmer | Discover section, notifications, comments replies, quote history, followers |
| Pull-to-refresh while data exists | Keep current content and show subtle top refresh affordance | Feed/discover/profile grids/quotes/inbox |
| User action inside a control | Button spinner or disabled-progress state | Send OTP, follow, cancel quote, report, delete, post comment |
| Determinate or long-running work | Progress bar/ring plus stage copy | Video export, AI analysis, upload, thumbnail generation |
| Media playback buffering | In-place poster/thumbnail placeholder plus small spinner only if necessary | Video tiles, full-screen video player, chat video preview |
| External handoff / WebView boot | Stage card plus skeleton shell behind it | DigiLocker loading, short-link/profile-link resolving |

## Existing Strengths To Preserve

- `NotificationsScreen` already uses a card-shaped initial skeleton and inline skeletons for pending quote price, thumbnails, and follow action hydration.
- `ChatScreen` has `_ChatMessagesSkeleton`, which correctly mirrors incoming/outgoing bubble rhythm instead of showing a generic spinner.
- `IdentityVerificationScreen` has a card-based skeleton for its overview/status cards.
- `ClosedCaptionBottomSheet` has an animated low-contrast skeleton list that fits the dark video overlay.
- `QuoteHistoryScreen` uses thumbnail/title skeletons for partial gig hydration instead of leaking raw IDs.
- `ExportAndAnalysisProgressScreen` already behaves like a progress experience rather than a passive loading state.

These should become the reference behaviors for a shared skeleton system rather than remain isolated one-off widgets.

## Pain Points And Opportunities

### 1. Loading Often Removes The User's Mental Map

Centered spinners in discover, profile, quote/gig history, followers, blocked accounts, and media/location pickers do not communicate upcoming density or layout. Users cannot tell whether they are waiting for a grid, a list, a map, cards, or a full-screen video.

Recommendation: replace initial empty-content spinners with layout-faithful skeletons.

### 2. Loading States Are Inconsistent Across Similar Surfaces

Notifications has strong skeleton treatment, but profile grids, discover grids, and quote/gig lists still use spinners. Similar card/list surfaces should feel related.

Recommendation: create a shared skeleton kit with composable blocks, then migrate surfaces by pattern.

### 3. Some Refreshes Feel Like Blank-Slate Reloads

Inbox provider comments already mention stale-while-revalidate, but the `InboxScreen` loading branch can still render an empty scaffold. Several list providers track `isLoading` and `isLoadingMore`, which is good, but screens sometimes clear structure on initial load.

Recommendation: keep previous data visible whenever providers have cached or restored content; use small top shimmer bars or section-level pending rows for updates.

### 4. Media Loading Is Mostly Blank Or Spinner-Based

`VihiImage` accepts a placeholder but does not provide a default. Every caller must remember to pass an appropriate placeholder, so thumbnails and avatars can flash blank.

Recommendation: add design-system-level defaults for image/avatar/video-thumbnail skeletons, with an escape hatch for custom placeholders.

### 5. Pagination Uses Spinner Footers

Load-more spinners appear in notifications, discover sections, search results, quotes, comments, chat older messages, and profile/video lists. They are low risk, but they visually interrupt feed/list rhythm.

Recommendation: migrate pagination footers to one to three skeleton rows/tiles that match the list.

### 6. Dark Video Surfaces Need A Separate Skeleton Language

The feed, full-screen video player, video editor, camera, comments, and captions use dark backgrounds. Light gray app skeletons would feel pasted-on.

Recommendation: define light and dark skeleton palettes and use low-opacity white bars on black surfaces.

### 7. Button Spinners Are Sometimes Correct But Should Be Standardized

Follow, send, cancel, post, report, delete, username update, and OTP actions should not become skeletons. They should use a consistent compact busy affordance, fixed button width/height, and unchanged label where possible.

Recommendation: standardize button busy behavior in `VihiButton` and related inline action buttons; keep button layout stable.

## Proposed Skeleton Foundation

Create shared widgets in `lib/shared/widgets/skeletons/`:

- `VihiSkeleton`: base rounded rectangle/circle with light/dark themes.
- `VihiSkeletonGroup`: shared shimmer wrapper with reduced-motion fallback.
- `VihiSkeletonLine`: text line with width factor.
- `VihiSkeletonAvatar`: circle avatar sizes matching `AppSpacing.avatar*`.
- `VihiSkeletonCard`: configurable card shell using app surface, border, and radius tokens.
- `VihiSkeletonGrid`: repeated 3-column or custom-aspect tiles.
- `VihiSkeletonList`: repeated row/card builder with separators.
- `VihiSkeletonVideoTile`: 9:16 tile with optional play/view-count ghosts.
- `VihiSkeletonConversationRow`: avatar, name line, message line, timestamp/unread shape.
- `VihiSkeletonQuoteCard` and `VihiSkeletonGigCard`: card skeletons for gig/quote history.
- `VihiSkeletonProfileHeader`: avatar, display name, username, stats, action buttons.
- `VihiSkeletonInlineChip`: price/status/follow/action chips.

Implementation notes:

- Use an in-house shimmer implemented with a lightweight animated gradient. Do not add a shimmer package dependency.
- Respect `MediaQuery.disableAnimations`; fall back to static fill.
- Use `AppColors.shimmer` as the base but define derived colors:
  - Light surface base: `AppColors.shimmer.withValues(alpha: 0.72)`.
  - Light secondary: `AppColors.shimmer.withValues(alpha: 0.45)`.
  - Dark base: `Colors.white.withValues(alpha: 0.13)`.
  - Dark secondary: `Colors.white.withValues(alpha: 0.08)`.
- Keep border radius aligned with the final UI: avatar circles, pill chips, 8-16px cards, 9:16 media thumbnails.
- Add stable keys only where tests assert skeleton presence.

## Surface Inventory And Recommendations

### App Shell And Bootstrap

| Surface | Current state | Recommendation | Priority |
| --- | --- | --- | --- |
| `app.dart` session teardown overlay | Modal barrier plus spinner | Keep spinner. This is a blocking teardown operation, not content loading. Add short accessible label if possible. | P3 |
| `SplashScreen` | Branded animated splash with retry after timeout | Keep bespoke splash. Do not skeleton. Improve by making startup retry/error clearer and avoiding indefinite auth wait. | P3 |
| Router first-use gate | Redirects while `firstUseAssistanceProvider` is loading | Use the destination first-use skeleton or compact branded transition if users see a pause. | P2 |
| `InAppChatNotificationBanner` | Overlay banner surface | No skeleton needed unless it hydrates actor/content previews later. | P4 |

### Auth, Onboarding, And First-Use

| Surface | Current state | Recommendation | Priority |
| --- | --- | --- | --- |
| `LanguageScreen` auth | Static selection | No skeleton needed. | P4 |
| `PhoneScreen` | Button loading via `VihiButton`; phone hint has no visible wait | Keep button progress. Consider subtle suffix/busy affordance for Android phone hint only if it blocks field interaction. | P3 |
| `OtpScreen` | Button/loading states and SMS listener state | Keep button progress. Add inline "listening" affordance only if current copy is insufficient. | P3 |
| `OnboardingFlowScreen` | Continue button spinner | Keep. This is form submission. | P3 |
| `FirstUseChoiceScreen`, client intro, pro intro | Static educational screens | No skeleton needed. | P4 |

### Main Feed And Video Player

| Surface | Current state | Recommendation | Priority |
| --- | --- | --- | --- |
| `FeedScreen` / `FullScreenVideoPlayer` initial loading | Black screen with loading text/spinner in debug | Replace with dark full-screen video skeleton: poster block, right-side action rail ghosts, bottom creator/caption bars. Use cached previous feed when available. | P1 |
| Feed pagination / loading more | Overlay or player-level indicators | Use preloaded next-page poster skeletons when content is expected. Keep subtle buffering indicators only inside the current video. | P2 |
| `VideoPlayerPage` buffering | Spinner on video surface | Prefer thumbnail/poster placeholder with small center progress only for actual playback buffering. | P2 |
| `ClosedCaptionBottomSheet` | Existing animated skeleton list | Keep and align with shared dark skeleton tokens. | P3 |
| `ContentCommentsBottomSheet` initial comments | Center spinner | Replace with dark comment row skeletons: avatar, name, text lines, like/reply affordance ghosts. | P1 |
| Comment replies load-more | Tiny spinner beside replies | Replace with one or two indented reply skeleton rows. Keep posting/update/delete button spinners. | P2 |
| `FeedUploadStatusBanner` | Progress spinner/status | Keep progress. It represents user-owned posting/upload work. | P3 |
| `PostReadyVideoOverlayScreen` | Video success overlay | No skeleton expected. | P4 |

### Discover And Search

| Surface | Current state | Recommendation | Priority |
| --- | --- | --- | --- |
| `DiscoverScreen` initial home | Center spinner | Replace with full discover skeleton: search bar already visible, recommended rail, pinned tabs, 3-column video grid or people/topic rows based on default tab. | P1 |
| `DiscoverSectionScreen` initial section | Center spinner | Use section-specific list/grid skeleton based on `sectionType`. | P1 |
| Discover section load more | Footer spinner | Replace with 2-3 feed/user/topic skeleton rows. | P2 |
| `DiscoverSearchOverlayScreen` autocomplete | Center spinner when suggestions empty | Replace with suggestion row skeletons under the search field. | P2 |
| Search result initial load | Center spinner | Use tab-specific skeletons: video rows for videos, user rows for people, hashtag rows for topics. | P1 |
| Search result load more | Footer spinner | Replace with matching result skeleton rows. | P2 |
| Follow buttons in discover | Button spinner | Keep but standardize button busy size and label retention. | P3 |

### Notifications

| Surface | Current state | Recommendation | Priority |
| --- | --- | --- | --- |
| Notification list initial load | Existing card skeletons | Keep, move to shared skeleton primitives. | P3 |
| Notification load-more | Footer spinner | Replace with 2 card skeletons to preserve timeline rhythm. | P2 |
| Follow action hydration | Existing inline button skeleton | Keep. | P3 |
| Quote price/thumb hydration | Existing inline skeletons | Keep. | P3 |
| Follow action in-flight | Button spinner | Keep. | P3 |

### Inbox And Chat

| Surface | Current state | Recommendation | Priority |
| --- | --- | --- | --- |
| `InboxScreen` initial load | Empty scaffold branch; `isLoading` passed false in loading case | Add conversation row skeletons below search/filter controls. Preserve restored list while refreshing. | P1 |
| Inbox refresh | Uses `isRefreshing` state | Use subtle top shimmer/refresh label while keeping conversations visible. | P2 |
| Chat initial messages | Existing `_ChatMessagesSkeleton` | Keep and align with shared dark/light tokens. | P3 |
| Chat older messages | Top spinner | Replace with older-message skeleton bubbles inserted at top. | P2 |
| Chat media bubbles | Image/video/file/profile share message bubbles use spinners | Replace media thumbnail/file preview loading with inline skeleton thumbnail/file rows. Keep upload progress for messages being sent. | P1 |
| `ChatMediaPreviewScreen` video page | Spinners while loading page/video | Use poster/video-frame skeleton with play control ghost. | P2 |
| `MediaPreviewScreen` send/conversion | Explicit conversion/send progress | Keep control spinner/progress. | P3 |
| `CameraScreen` capture/processing | Spinners around camera and capture | Keep for camera readiness/capture. Add skeleton only for gallery shortcut thumbnails if they load. | P3 |
| Chat dialogs and bottom sheets | Various button spinners | Keep for actions; add content skeletons only when fetching gig/workflow/verification details. | P2 |

### Create Post, Media Picker, And Editor

| Surface | Current state | Recommendation | Priority |
| --- | --- | --- | --- |
| `AddPostScreen` media grid initial load | Center spinner | Replace with 3-column 9:16 media tile skeletons plus camera tile placeholder. | P1 |
| `AddPostScreen` load more | Small tile spinner | Replace with tile skeletons appended to the grid. | P2 |
| `MediaPickerBottomSheet` initial content | Center spinner | Replace with album/media grid skeletons shaped to selected mode. | P1 |
| `SelectAlbumBottomSheet` | Center spinner | Replace with album row skeletons. | P2 |
| `CreatePostVideoEditorScreen` initial composition load | Black spinner | Use dark editor-shell skeleton: preview area, timeline strip, toolbar ghosts. | P2 |
| `ChooseThumbnailScreen` export/generation | Linear/circular progress | Keep determinate export progress. Use thumbnail strip skeleton while frames are being generated. | P2 |
| `NewPostScreen` location capture | Tiny spinner in row | Keep if capturing live location. Could use inline pending chip with text for clarity. | P3 |
| `NewPostScreen` posting/exporting | Button spinner/progress | Keep; this is user-owned submission. | P3 |
| `ExportAndAnalysisProgressScreen` | Rich progress experience | Keep as a progress screen. Opportunity: show timeline of AI preview export, upload, analysis, final export, with thumbnail carousel already present. | P3 |
| `VideoPreviewScreen` | Video init spinner | Use selected thumbnail/poster with a small playback-ready spinner. | P2 |

### Profile, Settings, And Social Graph

| Surface | Current state | Recommendation | Priority |
| --- | --- | --- | --- |
| `ProfileScreen` own/viewer profile initial load | Center spinner | Replace with profile header skeleton plus tab bar and active grid skeleton. | P1 |
| Profile review strip | Card with spinner | Replace spinner inside `_ReviewStripLoadingState` with rating/review-card skeleton. | P2 |
| Follow button in profile | Button spinner | Keep but standardize busy state. | P3 |
| Profile video/saved/gig grids | Center spinner | Replace with 3-column 9:16 skeleton grid; keep previous tab content during reloads. | P1 |
| Full-screen profile video routes | White/black spinner while list loads | Use dark video-player skeleton with username/title header. | P1 |
| `EditProfileScreen` initial load | Center spinner | Replace with form skeleton: avatar, name field, bio field, location row. | P2 |
| `UpdateUsernameScreen` availability/save | Small spinners | Keep action/validation spinner; add inline field status copy to reduce ambiguity. | P3 |
| `FollowersFollowingScreen` initial load | Center spinner and linear loading | Replace with user row skeletons under tabs/search. Use tail skeletons for pagination. | P1 |
| `BlockedAccountsScreen` | Center spinner | Replace with user row skeletons. | P2 |
| `GigHistoryScreen` | Center spinner | Replace with gig card list skeletons. | P1 |
| `QuoteHistoryScreen` | Initial/list spinners plus existing inline skeletons | Add full quote-card list skeletons for initial load and pagination; keep inline gig hydration skeletons. | P1 |
| `RatingsReviewsScreen` | Summary skeleton exists; review list spinners remain | Keep summary skeleton; add review-card skeleton list and tail skeletons. | P2 |
| `AppNotificationsScreen` | Center spinner | Replace with settings-list skeleton rows/toggles. | P2 |
| `SettingsScreen` activity status | Toggle-level loading/action spinners | Use inline toggle skeleton only for initial status fetch; keep save progress. | P3 |
| `AppUpdateScreen` | App-update operation states | Keep progress/status, not skeleton. | P3 |
| `DeleteAccountScreen`, `AccountDeletionPendingScreen` | Destructive action spinners | Keep, with explicit status copy. | P3 |
| `ReportProblemScreen`, `ContactSupportScreen`, `HelpAndSupportScreen`, `TermsAndPrivacyScreen`, `LocationScreen` | Mostly forms/static content | Use skeletons only for remote form/profile/config data. Keep submission spinners. | P3 |
| Deep-link profile resolver | Center spinner | Use compact route resolver skeleton: avatar/header ghost or "opening profile" card. | P2 |

### Gigs, Quotes, Reviews

| Surface | Current state | Recommendation | Priority |
| --- | --- | --- | --- |
| `QuotesHubScreen` received quotes initial | Center spinner | Replace with received-gig card list skeleton matching filter tabs. | P1 |
| `QuotesHubScreen` load more | Footer spinner | Replace with card skeleton tail. | P2 |
| `ReceivedQuoteGigScreen` | Center spinner | Replace with gig detail skeleton, including hero thumbnail, details, and quote list preview. | P1 |
| `GigDetailScreen` | Center spinners for gig and quotes | Replace main detail spinner with gig detail skeleton; replace quotes subsection spinner with quote tile skeletons. | P1 |
| `ViewQuoteScreen` | FutureBuilder center spinner | Replace with quote detail skeleton including quote amount, gig preview, status, and bottom action bar placeholder. | P1 |
| `PlaceQuoteBottomSheet` | Center spinner while gig data loads | Replace with bottom-sheet skeleton: title lines, media preview, amount input area, CTA row. | P2 |
| `ReviewComposerDialog` | Attachment/upload spinner | Keep for upload/submit. Consider attachment thumbnail skeleton while processing. | P3 |
| Review/report bottom sheets | Button spinners | Keep for submit/report actions. | P3 |

### Shared Pickers, Sheets, And Dialogs

| Surface | Current state | Recommendation | Priority |
| --- | --- | --- | --- |
| `SharedLocationPickerScreen` map initialization | Full-screen spinner | Use map-shell skeleton: muted map block, search field, bottom sheet rows. Keep live location capture spinners. | P1 |
| Location search suggestions | Center spinner | Replace with suggestion row skeletons. | P2 |
| Nearby places loading | Center spinner | Replace with nearby-place row skeletons. | P2 |
| `UnifiedShareSheet` | Spinners for share target/content preparation | Use target row skeletons when contacts/share targets load; keep progress for link creation/share action. | P2 |
| `VihiReportBottomSheet` | Submit spinner | Keep button spinner. | P3 |
| `PostingDialog` | Spinner | Keep; this is modal action progress. Could use explicit upload stage copy if long. | P3 |
| Permission primer dialogs | Static | No skeleton needed. | P4 |
| Currency picker | Likely static list | No skeleton unless remote currency data is introduced. | P4 |

## Recommended Migration Phases

### Phase 1: Skeleton Design System

1. Add shared skeleton primitives under `lib/shared/widgets/skeletons/`.
2. Add light/dark variants and reduced-motion support.
3. Add widget tests for:
   - Reduced motion renders static skeleton.
   - Light and dark themes choose correct colors.
   - Skeleton list/grid counts are stable.
4. Update `VihiImage` to offer an optional app-default placeholder strategy:
   - Avatar callers can use `VihiSkeletonAvatar`.
   - Thumbnail callers can use `VihiSkeletonVideoTile`.
   - Keep current `placeholder` override support.

### Phase 2: High-Impact Initial Loads

Convert the most visible blank waits:

1. Feed/full-screen video loading placeholder.
2. Discover home and discover section.
3. Profile header and profile grids.
4. Inbox conversation list.
5. Quotes hub, quote history, gig history, gig detail, view quote.
6. Comments bottom sheet.
7. Add-post media grid and media picker.
8. Shared location picker.

### Phase 3: Pagination And Partial Hydration

1. Replace load-more footers with tail skeletons in notifications, discover, search, comments, followers, quote/gig lists.
2. Convert chat older-message spinner to skeleton bubbles.
3. Standardize inline hydration skeletons for quote price, thumbnails, actor action, shared content previews, and user tiles.

### Phase 4: Polish Busy Controls

1. Standardize `VihiButton` busy sizing and label behavior.
2. Audit custom buttons that manually create `CircularProgressIndicator`.
3. Keep determinate progress for exports/uploads/verification, but improve stage copy and layout stability.

### Phase 5: QA And Performance

1. Add golden or screenshot smoke tests for representative skeleton states:
   - Discover home skeleton.
   - Profile skeleton.
   - Inbox skeleton.
   - Quote/gig card skeleton.
   - Comments skeleton.
   - Dark video skeleton.
2. Add widget tests for existing skeleton assertions where tests already expect keys.
3. Run `flutter analyze` and targeted widget tests.
4. Check low-end-device animation cost; use one shimmer controller per skeleton group and static fills when animations are disabled.

## Implementation Guidelines

- Do not replace spinners blindly. If progress is user-initiated and has real duration, keep progress explicit.
- Skeletons should match final layout dimensions closely enough to prevent reflow.
- Avoid skeleton text that looks like actual copy. Use bars, not fake words.
- Skeleton lists should use realistic item counts:
  - 4 notification cards.
  - 6 conversation rows.
  - 9-12 media grid tiles.
  - 3-5 quote/gig cards.
  - 8 user rows for followers/search.
- Prefer stale content plus a refresh affordance over clearing content.
- Keep pull-to-refresh indicators; they are user-initiated and standard.
- Use `IgnorePointer` for decorative skeletons.
- Wrap animated skeletons in `Semantics(label: context.l10n.loading)` only at the surface level, not every bar.
- Avoid nested card-in-card skeletons. Mirror the real page hierarchy.

## Proposed Shared Widget API Sketch

```dart
class VihiSkeleton extends StatelessWidget {
  const VihiSkeleton({
    super.key,
    this.width,
    this.height,
    this.shape = BoxShape.rectangle,
    this.borderRadius,
    this.variant = VihiSkeletonVariant.light,
  });
}

class VihiSkeletonGroup extends StatelessWidget {
  const VihiSkeletonGroup({
    super.key,
    required this.child,
    this.animate = true,
    this.variant = VihiSkeletonVariant.light,
  });
}

class VihiSkeletonList extends StatelessWidget {
  const VihiSkeletonList({
    super.key,
    required this.itemCount,
    required this.itemBuilder,
    this.padding,
  });
}
```

Then screen skeletons become small declarative compositions instead of hand-written gray containers.

## Suggested Priority Backlog

### P1

- Discover home skeleton.
- Discover section/search result skeletons.
- Profile header and profile grid skeletons.
- Feed/video initial loading skeleton.
- Inbox row skeletons.
- Comments bottom-sheet skeletons.
- Quote/gig list and detail skeletons.
- Add-post/media-picker grid skeletons.
- Shared location picker shell skeleton.

### P2

- Pagination tail skeletons across lists.
- Chat older-message skeletons.
- Full-screen profile video route skeletons.
- Edit profile form skeleton.
- App notification settings skeleton.
- Place quote bottom-sheet skeleton.
- Shared/deep-link route resolver skeletons.

### P3

- Standardize button busy states.
- Polish progress copy for export/upload/verification.
- Migrate existing one-off skeletons to shared primitives.
- Add accessibility semantics and reduced-motion fallback.

### P4

- Static/auth/intro/legal/help screens that do not fetch content.
- Existing progress workflows that are already clear and determinate.

## Success Metrics

Qualitative:

- First-load surfaces look like the destination screen within 100 ms.
- Users can infer whether content will be a grid, list, card stack, map, or video before data arrives.
- Refreshes no longer feel like losing the page.

Engineering:

- Fewer raw `CircularProgressIndicator` usages in content-loading branches.
- Shared skeleton primitives used by all new content loading states.
- Existing tests for notifications, quotes, captions, and chat skeletons continue to pass.
- New skeleton widget tests cover animation-disabled behavior.

Suggested numerical targets:

- Reduce full-screen/content-fetch centered spinners from about 35 to fewer than 8.
- Keep action/progress spinners where appropriate; do not chase a zero-spinner metric.
- Convert the top 10 most visible surfaces before polishing secondary settings/dialog flows.

## Files Most Likely To Change

Foundation:

- `lib/shared/widgets/skeletons/`
- `lib/shared/widgets/vihi_image.dart`
- `lib/shared/widgets/vihi_button.dart`
- `lib/core/constants/app_colors.dart` if additional skeleton colors are needed.

High-impact screens:

- `lib/features/feed/presentation/screens/feed_screen.dart`
- `lib/features/video_player/presentation/widgets/full_screen_video_player.dart`
- `lib/features/video_player/presentation/widgets/content_comments_bottom_sheet.dart`
- `lib/features/search/presentation/screens/discover_screen.dart`
- `lib/features/search/presentation/screens/discover_section_screen.dart`
- `lib/features/search/presentation/screens/discover_search_overlay_screen.dart`
- `lib/features/chat/presentation/screens/inbox_screen.dart`
- `lib/features/chat/presentation/screens/chat_screen.dart`
- `lib/features/chat/presentation/widgets/message_bubbles/*`
- `lib/features/profile/presentation/screens/profile_screen.dart`
- `lib/features/profile/presentation/widgets/profile_*_grid.dart`
- `lib/features/profile/presentation/screens/followers_following_screen.dart`
- `lib/features/profile/presentation/screens/gig_history_screen.dart`
- `lib/features/profile/presentation/screens/quote_history_screen.dart`
- `lib/features/quotes/presentation/screens/quotes_hub_screen.dart`
- `lib/features/quotes/presentation/screens/received_quote_gig_screen.dart`
- `lib/features/gig/presentation/screens/gig_detail_screen.dart`
- `lib/features/gig/presentation/screens/view_quote_screen.dart`
- `lib/features/gig/presentation/widgets/place_quote_bottom_sheet.dart`
- `lib/features/create_post/presentation/screens/add_post_screen.dart`
- `lib/shared/widgets/media_picker/media_picker_bottom_sheet.dart`
- `lib/shared/widgets/location/shared_location_picker_screen.dart`

## Final Recommendation

Implement the skeleton overhaul as a design-system migration, not as scattered spinner replacement. Start with shared primitives and the P1 surfaces, then use the same skeleton grammar for pagination and partial hydration. Preserve determinate progress for real work. This will make ViHi feel faster, calmer, and more premium without hiding the operations users actually need to trust.
