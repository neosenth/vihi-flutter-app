# Video Editor – Security and Performance Audit Report

**Scope:** Video editor feature (composition, overlay layers, FFmpeg export, thumbnails, create-post flow).  
**Date:** 2025-02-13.

---

## 1. Executive Summary

| Area | Summary |
|------|--------|
| **Security** | FFmpeg and overlay paths are not validated (path traversal if any path were untrusted). Export and create-post error messages expose raw exceptions. Overlay text has no length limit. Overlay/sticker/drawing image paths are used in `Image.file()` without path sandboxing. |
| **Performance** | Thumbnail generation does 10 overlay rasterizations (each with 100 ms delay + 1080x1920 toImage) plus 10 FFmpeg frames; undo stack holds 20 full compositions (including layer bytes). Export overlay temp file is not deleted after use. No FFmpeg progress during export (0% until done). |

---

## 2. Security Findings

### 2.1 FFmpeg and overlay path validation (Medium)

**Location:**  
- [video_export_ffmpeg.dart](lib/features/video_editor/data/video_export_ffmpeg.dart) – [runExport](lib/features/video_editor/data/video_export_ffmpeg.dart): `videoPath`, `overlayPngPath`, `composition.musicPath`, `composition.voiceoverPath` are passed as separate args to FFmpeg.  
- [exportSingleFrameToJpeg](lib/features/video_editor/data/video_export_ffmpeg.dart): `videoPath`, `overlayPngPath`, `outputPath`.

**Issue:**  
Paths come from app-controlled sources (path_provider temp dir, FilePicker, photo_manager asset path, overlay_rasterizer temp file). There is no check that paths stay under a sandbox (e.g. app temp/cache or a dedicated export dir). If any path were ever supplied by an untrusted source (e.g. restored composition from disk, future API), path traversal (e.g. `../../../etc/passwd`) could be used to read or write outside the app sandbox. FFmpeg is invoked with a list of arguments (no shell), so command injection via path is not applicable; the risk is reading/writing unintended files.

**Recommendation:**  
- Normalize all paths and ensure they resolve under a single export root (e.g. `getTemporaryDirectory()` or a dedicated subdir). Reject or strip any path that escapes (e.g. `path.contains('..')` or `path.normalize()` then `path.startsWith(exportRoot)`).  
- Apply the same rule in [overlay_rasterizer.dart](lib/features/video_editor/presentation/widgets/overlay_rasterizer.dart) when using `layer.imagePath` in `Image.file()` for StickerLayer/DrawingLayer.

---

### 2.2 Overlay layer image paths in rasterizer (Low–Medium)

**Location:**  
- [overlay_rasterizer.dart](lib/features/video_editor/presentation/widgets/overlay_rasterizer.dart) – `_layerContent`: `StickerLayer` and `DrawingLayer` use `File(layer.imagePath!)` and `Image.file(f)` after `existsSync()`.

**Issue:**  
If `imagePath` were ever set from untrusted input (e.g. loaded composition), it could point outside app storage. Currently layers are created in-app (FilePicker, drawing canvas temp file), so risk is low unless you later allow loading compositions from storage or network.

**Recommendation:**  
- Before using `layer.imagePath` in overlay_rasterizer, validate that the path is under a known base (e.g. `getTemporaryDirectory()` or a dedicated editor cache dir).  
- If you add “load composition from file/API”, validate and optionally copy assets into a sandbox dir before use.

---

### 2.3 Export and create-post error exposure (Low)

**Location:**  
- [video_editor_screen.dart](lib/features/video_editor/presentation/screens/video_editor_screen.dart) – catch block: `onExportFailed(e.toString())`, SnackBar: `'Export failed: $e'`.  
- [create_post_video_editor_screen.dart](lib/features/create_post/presentation/screens/create_post_video_editor_screen.dart) – `_error` set from fixed strings; loading errors are user-facing but not raw exceptions.  
- [video_export_provider.dart](lib/features/create_post/presentation/providers/video_export_provider.dart) – `setExportFailed(String error)` stores and likely displays the string; callers may pass `e.toString()`.

**Issue:**  
In release, raw exception messages (and possibly stack traces if included in `e.toString()`) can be shown to the user or stored in state, leaking internal details.

**Recommendation:**  
- Use the same pattern as the video player audit: a `userFacingErrorMessage()` (or existing [user_facing_error.dart](lib/core/util/user_facing_error.dart)) so that in release only a generic message is shown and the full error is logged.  
- In video_editor_screen export catch: pass a sanitized message to `onExportFailed` and to the SnackBar.  
- Wherever `videoExportProvider` error is displayed (e.g. export progress screen), show a generic message in release.

---

### 2.4 Overlay text length (Low)

**Location:**  
- [video_editor_tool_panels.dart](lib/features/video_editor/presentation/widgets/video_editor_tool_panels.dart) – `showTextToolSheet`: user types into a `TextField` with no `maxLength`; the string is passed to `TextLayer(text: t)`.  
- [overlay_layer.dart](lib/features/video_editor/domain/overlay_layer.dart) – `TextLayer.text` has no documented limit.

**Issue:**  
Extremely long text could be stored in the composition and rendered during overlay rasterization and export, increasing memory and CPU and potentially affecting stability.

**Recommendation:**  
- Enforce a maximum character count for overlay text (e.g. 500–1000) in the text tool sheet (e.g. `maxLength` on TextField and validation before calling `onAddTextLayer`).  
- Optionally document the limit on `TextLayer` or enforce it in `addLayer` / `updateLayer`.

---

## 3. Performance Findings

### 3.1 Thumbnail generation cost (Medium)

**Location:**  
- [composition_thumbnails.dart](lib/features/video_editor/presentation/utils/composition_thumbnails.dart) – [getThumbnailsFromComposition](lib/features/video_editor/presentation/utils/composition_thumbnails.dart): for each of 10 thumbnails, calls `rasterizeOverlayToPngAtTime` (OverlayEntry, 100 ms delay, RepaintBoundary.toImage at 1080x1920), then runs FFmpeg in batches of 4 via `exportSingleFrameToJpeg`.  
- [overlay_rasterizer.dart](lib/features/video_editor/presentation/widgets/overlay_rasterizer.dart) – `rasterizeOverlayToPng`: 100 ms delay then `boundary.toImage(pixelRatio: 1)`.

**Issue:**  
10 overlay rasterizations (each with a 100 ms delay and a full-size toImage) plus 10 FFmpeg single-frame runs can make “Export” feel slow before the progress screen appears, especially on low-end devices or with many overlay layers.

**Recommendation:**  
- Consider reducing thumbnail count (e.g. 5 or 6) when under memory or time pressure, or make count configurable (e.g. 10 for description screen, fewer for a quick preview).  
- Keep batching of FFmpeg calls (e.g. 4) as is.  
- Optionally skip overlay rasterization for thumbnail N when composition has no layers, or use a single full-composition overlay for all thumbs if that matches product requirements.

---

### 3.2 Overlay rasterizer delay and resolution (Low)

**Location:**  
- [overlay_rasterizer.dart](lib/features/video_editor/presentation/widgets/overlay_rasterizer.dart) – `Future<void>.delayed(const Duration(milliseconds: 100))` before `toImage`; export size 1080x1920.

**Issue:**  
The 100 ms delay is a heuristic for layout; it may be unnecessary on fast devices or insufficient on slow ones. Export at 1080x1920 is required for final video; for thumbnails only, a lower resolution could be used if you had a separate “thumbnail overlay” path (not implemented today).

**Recommendation:**  
- Leave as-is unless you see flaky or slow thumbnails; then consider a single frame callback (e.g. `WidgetsBinding.instance.addPostFrameCallback`) instead of a fixed delay, or a short retry if the first capture is empty.  
- If you introduce a thumbnail-specific overlay render, consider a smaller size (e.g. 540x960) to reduce cost.

---

### 3.3 Undo stack memory (Low–Medium)

**Location:**  
- [video_editor_provider.dart](lib/features/video_editor/presentation/providers/video_editor_provider.dart) – `_undoStack` and `_redoStack` hold up to 20 full `VideoEditorComposition` snapshots. Each snapshot includes `layers`, and each layer can hold `imagePath` and/or `imageBytes` (e.g. sticker/drawing).

**Issue:**  
With many layers or large drawing/sticker images, 20 full states can use significant memory. `imageBytes` in particular duplicates pixel data across undo steps.

**Recommendation:**  
- Consider a cap on total undo memory or on the size of stored layers (e.g. limit `imageBytes` length per layer when pushing to undo, or store only deltas).  
- Alternatively, keep a single “base” composition and store only incremental changes (more complex).  
- Document or enforce a maximum number of overlay layers (e.g. 20–30) to bound worst-case memory.

---

### 3.4 Export overlay temp file not deleted (Low)

**Location:**  
- [video_editor_screen.dart](lib/features/video_editor/presentation/screens/video_editor_screen.dart) – after `rasterizeOverlayToPng` the path is passed to `VideoExportService().export(..., overlayPngPath: overlayPath)`. The temp file at `overlayPath` is never deleted after export (success or failure).

**Issue:**  
Temp overlay PNGs accumulate in the app temp dir (one per export when layers exist), wasting disk and not following a “create temp, use, delete” pattern.

**Recommendation:**  
- After `VideoExportService().export` returns (and optionally after callbacks have run), delete the overlay temp file in a `finally` block (e.g. `if (overlayPath != null) { try { File(overlayPath).deleteSync(); } catch (_) {} }`).  
- Ensure the file is not still in use by FFmpeg (export is awaited, so this is safe).

---

### 3.5 FFmpeg export progress (Informational)

**Location:**  
- [video_export_ffmpeg.dart](lib/features/video_editor/data/video_export_ffmpeg.dart) – [runExport](lib/features/video_editor/data/video_export_ffmpeg.dart) runs `FFmpegKit.executeWithArgumentsAsync` with a completion callback only; no statistics or progress callback.  
- [video_export_provider.dart](lib/features/create_post/presentation/providers/video_export_provider.dart) – progress is 0 until the ProVideoEditor path completes; for the FFmpeg (custom editor) path, progress is not updated during the run.

**Issue:**  
On the export progress screen, percentage stays at 0% until FFmpeg finishes. Users get no feedback on encoding progress.

**Recommendation:**  
- Optional improvement: use FFmpeg statistics callback (if supported by the kit) to report time/duration and derive a 0–100% value, and update `videoExportProvider` so the progress screen can show real progress.  
- Not a security or correctness issue; documented for completeness.

---

## 4. Summary Table

| ID | Area | Severity | Recommendation |
|----|------|----------|----------------|
| S1 | FFmpeg/path validation | Medium | Restrict all export/thumbnail paths to a single sandbox root; reject or normalize paths that escape. |
| S2 | Overlay layer imagePath in rasterizer | Low–Medium | Validate layer image paths against a sandbox base before `Image.file()`. |
| S3 | Export/create-post error exposure | Low | Use userFacingErrorMessage in export catch and wherever export error is shown. |
| S4 | Overlay text length | Low | Add maxLength and/or validation for overlay text (e.g. 500–1000 chars). |
| P1 | Thumbnail generation cost | Medium | Consider fewer thumbnails or configurable count; keep FFmpeg batching. |
| P2 | Overlay rasterizer delay/resolution | Low | Optional: use post-frame callback instead of fixed delay; consider lower-res for thumb-only path. |
| P3 | Undo stack memory | Low–Medium | Cap undo memory or layer size; consider deltas or max layer count. |
| P4 | Export overlay temp file | Low | Delete overlay temp file after export in a finally block. |
| P5 | FFmpeg progress | Info | Optional: add statistics callback for progress screen. |

---

## 5. References (file paths)

- **Export:** [video_export_ffmpeg.dart](lib/features/video_editor/data/video_export_ffmpeg.dart), [video_export_service.dart](lib/features/video_editor/data/video_export_service.dart), [video_export_provider.dart](lib/features/create_post/presentation/providers/video_export_provider.dart)  
- **Composition / state:** [video_editor_composition.dart](lib/features/video_editor/domain/video_editor_composition.dart), [video_editor_provider.dart](lib/features/video_editor/presentation/providers/video_editor_provider.dart), [overlay_layer.dart](lib/features/video_editor/domain/overlay_layer.dart)  
- **UI / flow:** [video_editor_screen.dart](lib/features/video_editor/presentation/screens/video_editor_screen.dart), [overlay_rasterizer.dart](lib/features/video_editor/presentation/widgets/overlay_rasterizer.dart), [video_editor_tool_panels.dart](lib/features/video_editor/presentation/widgets/video_editor_tool_panels.dart), [composition_thumbnails.dart](lib/features/video_editor/presentation/utils/composition_thumbnails.dart)  
- **Create-post:** [create_post_video_editor_screen.dart](lib/features/create_post/presentation/screens/create_post_video_editor_screen.dart)
