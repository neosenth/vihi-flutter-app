# First-Use Assistance Plan

## Purpose

New users should not finish onboarding and land in the feed with no clear next step. ViHi needs a first-use assistance system that helps users understand what the app is for, choose what they want to do first, and complete a meaningful first action.

This document plans the post-onboarding guidance experience for:

- Users who want to get help by posting a video request.
- Users who want to find local gig work and send quotes.
- Users who skip the guided path but still need contextual help later.

The system should feel like friendly assistance, not a forced tutorial.

## Product Language

Use these terms consistently.

Internal naming:

- Feature folder / system: `first_use_assistance`
- State keys: `first_use.v1.*`
- User intent enum: `getHelp`, `findWork`, `skipped`

User-facing naming:

- "Getting started"
- "Show me around"
- "Help me choose"
- "Get something done"
- "Find local work"

Agreed user-facing terminology direction:

- Use "Share a video" instead of "Normal post".
- Use "Request help" or "Post a request" instead of "Gig post" when speaking to clients.
- Use "Find local work" instead of "Browse gigs" when introducing the pro path.
- Use "Offer" for client-facing copy when talking about responses from helpers.
- Use "Quote" for pro-facing copy when talking about the action a professional takes.
- Keep internal code, API, and route names such as `gig`, `quote`, and `PostFlowKind.gig` unless a separate technical cleanup is planned.

Avoid calling the choice a permanent role. Many ViHi users can be both clients and pros. The question should be framed as:

> What do you want to do first?

## Reference Screens

The supplied screenshots suggest four design patterns:

1. Role choice / first-use landing screen:
  - "ViHi makes everyday help easy"
  - Two clear cards: get help or find work
  - Skip option
2. Client intro:
  - "Post your problem. Let the right people help."
  - Explains that the user will record or upload a short video
  - Sets expectation before camera/media permissions
3. Pro intro:
  - "Browse tasks. Send a quote. Get hired."
  - Explains finding nearby posted work
  - Includes trust-building reminder
4. Feed coach marks:
  - Dark overlay
  - Highlighted UI target
  - Step card with "Step X of Y"
  - Short explanation
  - Next / Got it CTA

These should be used as direction, not final copy.

## Current App Integration Points

The app already has most of the necessary routes and screens.

Relevant files:

- `lib/core/router/app_router.dart`
  - Authenticated users are sent to `/feed`.
  - Users in required onboarding are sent to `/onboarding`.
  - After onboarding, authenticated users currently get redirected through `/onboarding-intro?from=onboarding`.
- `lib/features/auth/presentation/screens/onboarding_intro_screen.dart`
  - Existing intro carousel.
  - When `afterOnboarding == true`, it currently finishes by going to feed.
  - This is the best current insertion point for the new first-use flow.
- `lib/shared/widgets/bottom_nav_bar.dart`
  - Plus button opens the create post dialog.
- `lib/features/create_post/presentation/widgets/create_post_dialog.dart`
  - Already separates normal posts and gig posts.
  - Good place for "Help me choose".
- `lib/features/create_post/presentation/screens/add_post_screen.dart`
  - Media picker / camera entry for recording or uploading video.
- `lib/features/create_post/presentation/screens/new_post_screen.dart`
  - Final post details screen.
  - Already has AI-assisted autofill for gig title, description, price, duration, urgency, and location.
- `lib/features/video_player/presentation/widgets/video_player_chrome.dart`
  - Feed video chrome with CC button, translation tag, actions, and gig CTA.
- `lib/features/quotes/presentation/screens/quotes_hub_screen.dart`
  - Received quotes and placed quotes live here.
- `lib/features/chat/presentation/screens/inbox_screen.dart`
  - Conversations and gig-related chats live here.
- `lib/app.dart`
  - Notification permission primer is scheduled after authentication and onboarding.
  - It should be deferred while first-use assistance is active.
- `lib/core/db/daos/preferences_dao.dart`
  - Existing local preference persistence can store guide state.

## Account Creation Friction Reduction

The current required onboarding has three steps:

1. Name
2. Date of birth
3. Username and optional profile photo

This is functional, but it creates too much friction before the user understands why ViHi is useful.

Recommended direction:

- Remove the existing pre-auth/post-auth intro carousel from account creation.
- Reduce required account creation to one lightweight setup screen where possible.
- Keep only fields that are needed for safety, eligibility, or core app identity.
- Move trust-building profile work to contextual prompts after the user chooses what they want to do.

### Recommended Low-Friction Setup

Use one screen:

Title:

> Set up your account

Fields:

- Display name
- Date of birth

Primary CTA:

> Continue

Behind the scenes:

- Split display name into first name and last name for the existing profile API.
- Auto-generate a username from the display name.
- Check username availability in the background.
- If unavailable, append a short suffix and retry.
- Save the generated username automatically.
- Do not require avatar upload during account creation.

Why this is better:

- The user answers only what is truly needed.
- The username does not become a blocking decision.
- Avatar/photo setup moves to a higher-intent moment, especially for users who choose the pro path.
- The first real product choice appears faster.

### Display Name UX

The name step should feel lightweight and personal, not like a formal profile form.

Recommended title:

> What should we call you?

Field label:

> Display name

Placeholder:

> Your name

Helper text:

> This appears on your profile. You can change it later.

Behavior:

- Use one display name field instead of separate first name and last name fields.
- Allow single names.
- Do not force a last name.
- Auto-focus the display name field.
- Enable Continue after a simple valid name, such as two or more non-space characters.
- Trim extra spaces before saving.
- Split into first name and last name internally only because the current profile API accepts separate fields.
- If the user enters one word, send it as `firstName` and leave `lastName` empty.
- If the user enters multiple words, use the first word as `firstName` and the remaining words as `lastName`.
- Do not show username suggestions on this screen.
- Reassure the user that the display name can be changed later.

Suggested combined setup screen:

1. Display name
2. Date of birth
3. Continue

The screen should avoid dense explanatory text. The goal is to get the user to the first-use choice quickly.

### Fields To Defer

Avatar:

- Defer until Profile, first pro intro, first quote, or trust-building prompt.
- Copy:

> Add a photo later to help people recognize you.

Manual username selection:

- Defer to Edit Profile.
- Show the generated username after account creation, but do not require the user to choose one during onboarding.

Last name:

- Do not show as a separate required field in onboarding.
- If a full name is entered, split it internally.
- If only one name is entered, send it as first name and leave last name empty.

### Date Of Birth

Date of birth appears to be used for the 18+ eligibility check, so it should remain required unless product/legal explicitly decides otherwise.

Do not replace DOB with a simple "I am 18+" checkbox unless the compliance requirement is reviewed. The lower-friction improvement should be UI simplification, not weakening age verification.

### Account Creation Completion

After the lightweight setup succeeds:

1. Mark required onboarding complete.
2. Open the new first-use choice screen.
3. Ask what the user wants to do first:
   - Get something done
   - Find local work
   - Skip

## Accepted-Quote Safety Primer

The existing onboarding intro carousel is not a good fit for first account creation. Its current content is about trust, payment, and OTP safety:

- Hire trusted professionals
- Pay only after completion
- Keep your OTP secure

That education should move to the moment when it matters most: after a quote is accepted and either side opens the chat for that accepted job for the first time.

### Trigger

Show the safety primer when:

- The user opens a chat connected to an accepted quote / hired job.
- The user has not seen the accepted-job safety primer for the current guide version.
- The app is resumed.
- No other dialog, permission prompt, or guide overlay is active.

This should be local controlled only. No server-side guide state is needed for v1.

Suggested local keys:

- `work_safety.v1.accepted_chat_primer_seen`
- Optional role-specific keys:
  - `work_safety.v1.accepted_chat_primer_seen.client`
  - `work_safety.v1.accepted_chat_primer_seen.pro`

Global-once is simplest. Role-specific is better if the copy differs for clients and pros.

### Placement

Use a modal, bottom sheet, or compact carousel inside the chat entry flow.

Recommended behavior:

- Show before the user starts the first accepted-job chat interaction.
- Allow skip / got it.
- Do not block the user from messaging.
- Do not repeat once completed or skipped.

### Suggested Safety Primer Copy

Client version:

1. Check who you hired
   - Review the helper's profile, quote, and chat details before work starts.
2. Pay after the work is done
   - Only transfer money once the job is completed and you are satisfied.
3. Keep your OTP safe
   - Share the completion OTP only after the work is finished.

Pro version:

1. Confirm the job details
   - Use chat to confirm timing, location, scope, and price before you start.
2. Complete the work first
   - Ask for completion confirmation only after the job is done.
3. Keep everything in ViHi
   - Use ViHi chat so both sides can track the work clearly.

## Experience Overview

The recommended flow:

1. User completes the lightweight account setup.
2. App shows the first-use choice screen instead of going straight to feed.
3. User chooses "Get something done", "Find local work", or "Skip".
4. App shows a short intent-specific intro.
5. App routes the user into a meaningful first task:
   - Client path: start a video request.
   - Pro path: browse gig posts and learn how quotes work.
6. Contextual help appears later on screens where the user needs it.
7. Accepted-job safety education appears later, when an accepted quote chat is opened for the first time.

## First-Use Choice Screen

Screen title:

> ViHi makes everyday help easy

Subtitle:

> Post a short video to get help, or find nearby work you can do.

Primary card:

Title:

> Get something done

Body:

> Show what you need with a short video. Nearby helpers can send offers.

Secondary card:

Title:

> Find local work

Body:

> Browse video requests, send a quote, and get hired nearby.

Actions:

- Tap "Get something done" to start the client path.
- Tap "Find local work" to start the pro path.
- Tap "Skip" to mark role choice as skipped and go to feed.

Important behavior:

- This screen should appear only once per guide version after required onboarding.
- It should not block users forever.
- If skipped, users can still access help from contextual prompts later.

## Client Path: Get Something Done

This path is for users who want to post a video request and hire someone.

### Client Intro Screen

Suggested title:

> Show what you need. Get offers faster.

Suggested body:

> Record or upload a short video so nearby helpers can understand the job and respond clearly.

Info card:

> Next, we will help you add details like location, urgency, and budget.

CTA:

> Post a video request

Skip action:

> Skip

On CTA:

- Route to the create post flow with `PostFlowKind.gig`.
- Do not open the system camera permission immediately from the intro screen.
- Let the user tap into the media/camera flow first, then use the app's existing permission handling.

### Assisted First Video Request

The app should guide the first request through existing screens instead of creating a separate wizard.

Media picker guidance:

- Target: camera tile and gallery area.
- Copy:

> Record the problem or choose a short video. Clear video helps helpers understand the work faster.

Editor guidance:

- Target: primary continue/next action.
- Copy:

> Keep the part that shows the issue clearly. Short and clear works best.

AI/export guidance:

- Target: progress screen or loading state.
- Copy:

> We are preparing your video and turning it into clear request details.

Details screen guidance:

- Target: AI-filled title/description area.
- Copy:

> Review the details we filled in. You can edit anything before posting.

- Target: location field.
- Copy:

> Add where the work needs to happen so nearby helpers can respond.

- Target: urgency and price fields.
- Copy:

> Set urgency and an estimated budget so helpers know what to offer.

Post completion guidance:

- Target: feed upload/status banner or post-ready overlay.
- Copy:

> Your request is live. Offers will appear in My Quotes, and questions will arrive in Inbox.

### Client Follow-Up Guidance

When the user first opens My Quotes:

> Offers from helpers appear here. Compare price, message, and profile before choosing.

When the user first opens a quote detail:

> You can chat, accept, reject, or hire from here.

When the user first opens Inbox:

> Chats about your requests live here, so the work stays easy to track.

## Pro Path: Find Local Work

This path is for users who want to browse posted work and send quotes.

### Pro Intro Screen

Suggested title:

> Find nearby work you can do

Suggested body:

> Watch local video requests, send a clear quote, and chat with people who need help.

Info card:

> Complete your profile and add work videos to build trust and get chosen faster.

CTA:

> Browse requests

Skip action:

> Skip

On CTA:

- Route to feed.
- Show coach marks only when a gig post is visible and required targets exist.

### Pro Feed Guide

The screenshot shows a four-step guide, but the app should build the steps dynamically. For example, CC and "See original" should be shown only if the current video supports captions or translated content.

Recommended step order:

1. Understand the request
  - Target: video request content / caption area.
  - Copy:

> Watch the video and read the details to decide if the work fits you.

1. Read captions in your language
  - Target: CC button.
  - Condition: caption tracks exist.
  - Copy:

> Tap CC to see captions for the request.

1. View the original language
  - Target: "See original" translation tag.
  - Condition: translated content exists.
  - Copy:

> Tap See original to read the post exactly as the poster shared it.

1. Send your quote
  - Target: bottom `QUOTE` button.
  - Condition: current post is a quoteable gig.
  - Copy:

> Send your price and message when the job looks right for you.

1. Ask a quick question
  - Target: inbox / paper-plane icon.
  - Copy:

> Use chat if you need to confirm details before or after quoting.

1. Track your quotes
  - Target: briefcase / My Quotes icon.
  - Copy:

> Open My Quotes to view, track, and manage quotes you have sent.

The first release can use a shorter version:

- Quote button
- Inbox
- My Quotes
- Profile trust

This is likely more useful than making CC the first required step.

### Pro Follow-Up Guidance

When the user first taps Quote:

> Add a fair price, when you can do the work, and a short message.

When the quote is sent:

> Your quote is sent. You can track it from My Quotes and continue the conversation in Inbox.

When the user first opens Profile after choosing the pro path:

> Add work videos, profile details, and verification to help people trust you faster.

## Plus Button: Help Me Choose

The plus dialog is an important recurring assistance point. New users will often not understand the difference between a normal video and a gig/request.

Current options should be renamed or explained more clearly.

Recommended labels:

- "Share a video" instead of "Normal post"
- "Request help" instead of "Gig post"

Dialog title:

> What do you want to post?

Option 1:

Title:

> Share a video

Subtitle:

> Post an update, work sample, tip, or regular video.

Option 2:

Title:

> Request help

Subtitle:

> Post a job so helpers can send offers.

Add a small action:

> Help me choose

Help content:

Share a video:

> Use this for updates, work samples, tips, or regular videos. People can watch, like, comment, and share.

Request help:

> Use this when you need a real job done. Helpers can send offers, chat with you, and you can choose who to hire.

Behavior:

- Show "Help me choose" always.
- Optionally pulse it the first time the dialog opens.
- Do not force a modal explanation every time.

## Screen-by-Screen Assistance Map

### Home / Feed

Client intent:

- Minimal guidance.
- If user has not posted yet, highlight plus button:

> Tap plus when you are ready to post a video request.

Pro intent:

- Highlight quote workflow on a gig post.
- Explain Quote, Inbox, My Quotes, and Profile trust.

Skipped intent:

- Show only lightweight contextual hints after user interacts with a screen.

### Discover

Guidance:

> Search for services, people, topics, or local work.

Show only once, and only after the role intro has been completed or skipped.

### Create Post Dialog

Guidance:

> Choose Share a video for regular posts, or Request help when you want offers from helpers.

### Add Post / Media Picker

Client guidance:

> Record the issue or choose a short video from your gallery.

Pro guidance:

> Share work samples from past jobs to build trust on your profile.

### Editor

Guidance:

> Keep the clearest part of the video. Short, focused videos get better responses.

### New Post Details

Client guidance:

> Review the request details before posting. Clear title, location, urgency, and budget help helpers respond.

Normal post guidance:

> Add a caption so people understand your video.

### My Quotes

Client guidance:

> Received offers appear here.

Pro guidance:

> Quotes you sent appear here. You can also see your daily quote limit.

### Inbox

Guidance:

> Chats and gig conversations live here. Use Inbox to confirm details and track work conversations.

### Notifications

Guidance:

> Quote updates, messages, hires, likes, and comments appear here.

This should be low priority because the notification permission primer already exists.

### Profile

Client guidance:

> Your posts, saved videos, and request history live here.

Pro guidance:

> Add work videos, verification, and profile details to build trust before people hire you.

## Trigger Strategy

Use local preference state first. Server sync can be added later if multi-device consistency becomes important.

Suggested local keys:

- `first_use.v1.role_choice_seen`
- `first_use.v1.selected_intent`
- `first_use.v1.client_intro_seen`
- `first_use.v1.pro_intro_seen`
- `first_use.v1.client_assisted_post_started`
- `first_use.v1.client_assisted_post_completed`
- `first_use.v1.pro_feed_guide_completed`
- `first_use.v1.plus_help_seen`
- `first_use.v1.inbox_help_seen`
- `first_use.v1.quotes_help_seen`
- `first_use.v1.profile_trust_help_seen`
- `first_use.v1.skipped_at_ms`

Rules:

- Show role choice only after required onboarding is complete.
- Never show first-use UI on public share routes or deep links.
- Do not show coach marks while:
  - A system permission prompt is in flight.
  - A dialog or bottom sheet is open.
  - Upload/export is actively blocking UI.
  - The app is backgrounded or not resumed.
  - The target widget is missing.
- Do not stack with the notification permission primer.
- If user skips, do not show the same intro again for the current guide version.
- Contextual "Help me choose" can still remain available after skip.
- Dynamic feed coach marks should wait until a gig post is loaded.

## Notification Primer Coordination

The notification primer currently becomes eligible after authentication and onboarding completion.

First-use assistance should add a condition:

- If role choice or a first-use intro is pending, defer notification primer.
- If first-use assistance is completed or skipped, notification primer can resume.

This avoids overwhelming the user with multiple prompts immediately after onboarding.

## Implementation Architecture

Recommended new feature folder:

```text
lib/features/first_use_assistance/
  data/
    first_use_assistance_repository.dart
  domain/
    first_use_intent.dart
    first_use_guide_id.dart
    first_use_step.dart
    first_use_state.dart
  presentation/
    providers/
      first_use_assistance_provider.dart
    screens/
      first_use_choice_screen.dart
      client_getting_started_screen.dart
      pro_getting_started_screen.dart
    widgets/
      coach_mark_overlay.dart
      coach_mark_card.dart
      coach_target.dart
      coach_target_registry.dart
```

### Repository

Responsibilities:

- Read/write guide state through `PreferencesDao`.
- Version state with `first_use.v1`.
- Reset old guide state when guide version changes.

### Controller / Provider

Responsibilities:

- Decide whether role choice should be shown.
- Decide whether client/pro intro should be shown.
- Decide whether contextual help is eligible.
- Mark steps completed or skipped.
- Emit analytics events.

### Screens

`FirstUseChoiceScreen`:

- Visual direction based on screenshot #7.
- Two intent cards and skip action.
- Writes selected intent.
- Routes to client/pro intro or feed.

`ClientGettingStartedScreen`:

- Visual direction based on screenshot #2.
- CTA starts `PostFlowKind.gig`.

`ProGettingStartedScreen`:

- Visual direction based on screenshot #1.
- CTA routes to feed and enables pro feed guide.

### Coach Mark Overlay

Build natively rather than adding a new dependency.

Reasons:

- Feed targets are dynamic.
- Steps should be conditional.
- Dark video UI needs custom scrim and highlight behavior.
- Overlay must respect bottom nav, safe areas, and active video controls.

Implementation approach:

- Register targets with stable keys or a target registry.
- Measure target bounds after frame render.
- Draw a dark scrim with highlighted target area.
- Position the card away from the target and safe areas.
- Support next, back, skip, and got it.
- Support a no-target fallback card for content-only guidance.

Potential target keys to add:

- Feed CC button
- Translation edge tag
- Gig quote CTA
- Inbox icon
- My Quotes / briefcase icon
- Bottom nav plus
- Create post dialog option cards
- Add post camera tile
- New post title/details/location/urgency/post button

## Analytics

Use the existing telemetry service. Do not include video text, location names, user-entered descriptions, or other sensitive values.

Suggested events:

- `first_use_choice_viewed`
- `first_use_intent_selected`
- `first_use_choice_skipped`
- `first_use_client_intro_viewed`
- `first_use_pro_intro_viewed`
- `first_use_intro_skipped`
- `first_use_assisted_post_started`
- `first_use_assisted_post_completed`
- `first_use_feed_guide_started`
- `first_use_coach_step_viewed`
- `first_use_coach_step_completed`
- `first_use_coach_skipped`
- `first_use_help_me_choose_opened`
- `first_use_first_quote_started`
- `first_use_first_quote_sent`

Recommended parameters:

- `guide_version`
- `intent`
- `step_id`
- `source_route`
- `completed`
- `skipped`

## Localization

All new user-facing strings must be added to ARB files and generated localizations.

This is a hard requirement for implementation:

- No new user-facing text should be hardcoded in Dart widgets.
- Every new screen, CTA, helper message, dialog, coach mark, safety primer, empty state, and error message must use generated localization accessors.
- ARB entries must include clear descriptions for non-obvious strings and placeholders.
- Existing hardcoded text touched by this project should be moved into localization as part of the same change.
- Localization generation must be run and verified before completion.

Keep strings:

- Short
- Plain language
- Easy to translate
- Free from idioms that may not localize well

Use "offer" for client-facing copy when talking about what helpers send.
Use "quote" for pro-facing copy when talking about what pros send.
Use "request" or "video request" for client-created gig posts.

The terminology update is an agreed product direction. Implement it as user-facing copy changes first, without renaming backend concepts or internal domain objects. This avoids unnecessary API churn while making the app clearer for new users.

Initial glossary:

| Technical / current term | Client-facing term | Pro-facing term |
| --- | --- | --- |
| Normal post | Share a video | Share a video |
| Gig post | Request help / Post a request | Video request / Local request |
| Gig | Request / Job | Job / Local work |
| Quote | Offer | Quote |
| Browse gigs | Find help / Explore requests | Find local work |
| Create gig | Post a request | Not usually shown |

The copy audit should include:

- Plus/create post dialog
- Feed gig CTA
- My Quotes / quote hub
- Quote detail screens
- Gig detail screen
- Profile tabs and empty states
- Notifications
- Discover/search copy
- Onboarding and first-use assistance strings

## Accessibility

Requirements:

- Coach cards must be reachable by screen readers.
- Highlighted targets need semantic labels.
- Skip and Next buttons must be large enough to tap.
- Overlay should not trap users without a skip path.
- Text should scale safely.
- Cards should avoid covering the highlighted action when possible.
- Color contrast must work over dark feed content and light screens.

## Rollout Plan

### Phase 0: Reduce Account Creation Friction

Deliver:

- Remove the existing onboarding intro carousel from the account creation path.
- Replace the three-step required profile onboarding with a lighter setup where feasible.
- Require a single display name field and date of birth.
- Allow single names and split display name internally for the existing profile API.
- Auto-generate and save username in the background.
- Defer avatar upload to Profile, pro onboarding, or later trust-building prompts.
- Keep age eligibility validation.

Outcome:

- Users reach the first-use choice faster with less form fatigue.

### Phase 1: Post-Onboarding Choice

Deliver:

- First-use choice screen.
- Local state for seen/skipped/selected intent.
- Router integration after required onboarding.
- Notification primer deferral.
- Initial user-facing terminology for the new first-use screens.

Outcome:

- New users no longer land blindly in feed.

### Phase 2: Intent Intro Screens

Deliver:

- Client intro screen.
- Pro intro screen.
- Routing to gig post flow or feed.

Outcome:

- Users understand what will happen before they enter the main app.

### Phase 3: Assisted Client Post

Deliver:

- First-time guidance in media picker.
- First-time guidance in post details screen.
- Completion message after first request is posted.

Outcome:

- New clients can create their first video request with less confusion.

### Phase 4: Pro Feed Coach Marks

Deliver:

- Dynamic coach mark system.
- Quote, Inbox, My Quotes, CC, and language steps.
- Target registration for feed controls.

Outcome:

- New pros understand how to find work and send quotes.

### Phase 5: Contextual Assistance

Deliver:

- Help me choose in create post dialog.
- First-use hints for Inbox, My Quotes, Profile, and Discover.
- Wider copy audit for "normal post", "gig post", "gig", "offer", and "quote" terminology across the app.

Outcome:

- Users who skip the main guide still get help at moments of confusion.
- User-facing terms become consistent across the core app experience.

### Phase 6: Analytics and Tuning

Deliver:

- Event tracking.
- Funnel review.
- Copy/order adjustments.

Outcome:

- Product can measure whether the flow improves first post, first quote, and retention.

### Phase 7: Accepted-Quote Safety Primer

Deliver:

- Repurpose the existing trust/payment/OTP intro content.
- Trigger it locally when a user first opens an accepted-job chat.
- Use role-aware copy for clients and pros.
- Store completion/skip state locally.

Outcome:

- Safety education appears at the moment it is relevant instead of adding friction during signup.

## Testing Plan

Unit tests:

- Repository reads/writes preference state.
- Controller chooses correct next guide.
- Skip/completion state suppresses repeated guides.
- Guide version reset works.

Widget tests:

- Choice screen renders both cards.
- Client intro CTA routes to gig post flow.
- Pro intro CTA routes to feed.
- Coach overlay renders target, card, next, skip.
- Missing target skips or falls back safely.

Integration / manual QA:

- Fresh install, new user, required onboarding complete.
- Fresh install, new user, lightweight account setup complete.
- Display name accepts a single name.
- Display name trims extra spaces before saving.
- Multi-word display name splits correctly for the existing profile API.
- Generated username is saved and unique.
- Avatar is not required during account creation.
- Returning user with guide completed.
- Returning user with guide skipped.
- Deep link open.
- Permission prompt during assisted post.
- Feed with gig post and captions.
- Feed with gig post and no captions.
- Feed with translated content.
- Feed with no gig post loaded yet.
- Notification primer does not overlap first-use assistance.
- Accepted quote chat opens safety primer the first time.
- Accepted quote chat does not show safety primer again after completion or skip.

## Resolved Product Decisions

These decisions are agreed and should guide implementation.

1. "Find local work" routes to feed first.
  - Reason: quote CTAs live directly on video gig posts, so feed is the clearest place to teach the pro workflow.
2. A dedicated "requests only" feed mode is not required for the first release.
  - It can be considered later if pros need a more focused browsing mode.
3. First-use state should be stored locally first.
  - Use the existing local preferences store for v1. Add backend sync later only if multi-device consistency becomes important.
4. The pro guide should not require verification before quoting.
  - Mention trust and verification contextually when the user visits Profile or sends the first quote.
5. User-facing post/gig wording should use the agreed friendly terminology.
  - Keep internal technical names for now, but use clearer labels such as "Share a video", "Post a request", "Find local work", "Offer", and "Quote" in the UI.
6. The existing onboarding intro carousel should be removed from account creation.
  - Its trust, payment, and OTP safety content should be repurposed as an accepted-job chat safety primer.
7. Accepted-job safety primer state should be local only for v1.
  - Store seen/skipped state in local preferences. No server-side guide state is needed.
8. Required account creation should be reduced.
  - Prefer one lightweight setup screen with display name and DOB, auto-generated username, and deferred avatar upload.
9. Date of birth should remain required unless product/legal decides otherwise.
  - It appears tied to 18+ eligibility, so friction should be reduced through UI simplification rather than removing age verification.

## Recommended First Implementation Slice

Start with:

1. Remove the existing onboarding intro carousel from the account creation path.
2. Simplify required account creation to the low-friction setup.
3. New `first_use_assistance` feature state.
4. Post-onboarding role choice screen.
5. Client and pro intro screens.
6. Client CTA into `PostFlowKind.gig`.
7. Pro CTA into feed.
8. Defer notification primer until first-use choice is completed or skipped.
9. Use the agreed friendly terminology in all new first-use surfaces.

This gives the largest UX improvement with the smallest implementation risk. It also leaves the more complex coach mark overlay for a focused second phase.
