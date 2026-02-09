# Description page: Change cover, Post from screen, sticky buttons, smaller preview

## Goals
1. Add **"Change cover"** button below the description page thumbnail; enable it after video is exported (and auto thumbnail is done); tapping opens the cover selection screen; after selection user returns to the description page and the new thumbnail is shown.
2. Allow **posting directly** from the description page: replace the "Next" button with a **"Post"** button (no separate cover step required; cover is optional via "Change cover").
3. Make **Cancel** and **Post** buttons **sticky at the bottom**.
4. **Decrease** the cover/thumbnail preview size on the description page.

---

## Current flow (to change)
- **Description** (NewPostScreen, `isDescriptionFirstMode`) → "Next" → **ChooseThumbnailScreen** → "Next" → **Submit** (same NewPostScreen with `metadata`).
- Thumbnail on description: `draft.previewThumbnailFile` (auto frame from exported video). Submit step uses `metadata.thumbnailFile` (set by ChooseThumbnailScreen).

## Target flow
- **Description** is the main screen: smaller cover preview, "Change cover" (enabled when export + auto thumbnail done), description/location/urgency, **sticky Cancel + Post** at bottom.
- "Change cover" → push **ChooseThumbnailScreen** with `fromDescription: true` → user picks cover → tap **"Done"** → pop back to Description; thumbnail shown = `draft.selectedThumbnailFile` (or `previewThumbnailFile` if not set).
- **Post** from description: use `export.processedFile` and thumbnail = `draft.selectedThumbnailFile ?? draft.previewThumbnailFile`; then same createPost + go to feed.

---

## Implementation plan

### 1. NewPostScreen (description-first mode)

| Task | Details |
|------|--------|
| **1.1 Decrease cover preview size** | Change the video/thumbnail preview container width from `200` to **140** (or 150). Keep aspect ratio 9:16. |
| **1.2 Thumbnail display order** | Show cover in this order: **`draft.selectedThumbnailFile`** (if non-null and exists) → else **`draft.previewThumbnailFile`** → else asset/placeholder. So after "Change cover" the new selection is visible. |
| **1.3 Add "Change cover" button** | Place a button **below** the thumbnail preview (e.g. text "Change cover"). **Enable** when: `!export.isExporting && export.processedFile != null` (export done; auto thumbnail is set asynchronously after that, so enabling when export is ready is enough). **On tap**: `context.push(AppRoutes.chooseThumbnail, extra: { 'asset': widget.asset!, 'isTask': widget.isTask, 'fromDescription': true })`. |
| **1.4 Replace "Next" with "Post"** | In description-first mode the primary action is **Post**, not Next. Button label: **"Post"**. **On tap**: call the same submit logic as today’s submit step (validate description, then createPost with video file and thumbnail). |
| **1.5 Post logic for description-first** | Reuse/extend `_handlePost`: when `isDescriptionFirst` (no `widget.metadata`), use **video**: `ref.read(videoExportProvider).processedFile`, **thumbnail**: `draft.selectedThumbnailFile ?? draft.previewThumbnailFile`. If no thumbnail file, can use a frame from the video or show validation; prefer using `previewThumbnailFile` as fallback so posting works right after export. |
| **1.6 Sticky Cancel + Post** | Change body from a single `SingleChildScrollView` to: **Column** with **Expanded(SingleChildScrollView(...))** for the form content, then a **sticky bottom bar** (e.g. a Row with Cancel and Post). Remove the large bottom `SizedBox(height: 100)` spacer; add padding at the bottom of the scroll content so the last field isn’t hidden behind the bar. |

### 2. ChooseThumbnailScreen

| Task | Details |
|------|--------|
| **2.1 Support `fromDescription`** | Read from route **extra**: `fromDescription == true` (e.g. `extra['fromDescription'] == true` when extra is a Map). |
| **2.2 Button when opened from Description** | When `fromDescription` is true: show **"Done"** (or "Apply") instead of **"Next"**. On tap: **do not** push to newJobPost with metadata; instead **`context.pop()`** only. The selected cover is already stored in the draft via `setSelectedThumbnail` when the user picks a frame, so after pop the description page will show it. |

### 3. Router / extra

| Task | Details |
|------|--------|
| **3.1 chooseThumbnail route** | Ensure the route passes the full `extra` map (including `fromDescription`) to `ChooseThumbnailScreen` so it can read `fromDescription`. (Likely already passes `state.extra`; confirm and use a Map with keys `asset`, `isTask`, `fromDescription`.) |

### 4. Edge cases

| Case | Handling |
|------|----------|
| Post before any thumbnail | Use `draft.selectedThumbnailFile ?? draft.previewThumbnailFile`. If both null (e.g. export just finished and replace-thumbnail not yet run), either wait for preview or use a single frame from `processedFile`; prefer ensuring `_replacePreviewWithEditedThumbnail` runs so `previewThumbnailFile` is set before enabling Post (or enable Post when export is done and allow thumbnail to be optional if API allows). |
| Change cover without selecting | User can tap "Done" without picking; draft keeps previous `selectedThumbnailFile` or preview. No change needed. |
| Back from Choose Thumbnail (from Description) | Existing back confirmation and cleanup on ChooseThumbnailScreen remain; when user pops back to Description, state is unchanged. |

---

## File-level summary

| File | Changes |
|------|--------|
| **new_post_screen.dart** | Smaller preview (width 140); thumbnail order = selectedThumbnailFile then previewThumbnailFile; add "Change cover" below thumbnail (enabled when export ready); primary button = Post (description-first); _handlePost supports description-first (thumbnail from draft); body = Column + Expanded(ScrollView) + sticky bottom bar. |
| **choose_thumbnail_screen.dart** | Read `fromDescription` from extra; when true, primary button label "Done" and onPressed = pop only (no push to submit). |
| **app_router.dart** (if needed) | Confirm chooseThumbnail receives Map extra with fromDescription. |

---

## Order of implementation
1. NewPostScreen: sticky bar + smaller preview + thumbnail display order.
2. NewPostScreen: "Change cover" button + push with `fromDescription: true`.
3. ChooseThumbnailScreen: `fromDescription` handling and "Done" → pop.
4. NewPostScreen: Replace Next with Post in description-first and wire _handlePost for description-first (thumbnail from draft).
