# Video Editor – Android Release Criteria

Use this checklist before shipping the video editor on Android.

## Stability (P0)

- [ ] Timeline: full-width placeholder tiles show immediately; thumbnails replace progressively without spinner-only state.
- [ ] Timeline: horizontal drag is smooth; no “micro-move then stop”; playback pauses on drag start and resumes on play.
- [ ] No ancestor gesture steals horizontal timeline drag (preview handle is vertical-only; full editor has no competing drag).
- [ ] Export: completes on representative devices (low/medium/high); codec fallback (AVC → HEVC) works when AVC fails.
- [ ] Export: long videos complete without OOM (video is streamed to muxer; audio buffered).
- [ ] Export: timeout (10 min), retries (2), and user-facing error messages (mapExportError) behave as expected.

## Feature completeness (P1)

- [ ] All exposed tools are either functional or clearly gated (e.g. Reorder shows “Coming in a future update”).
- [ ] Layer start/end time: preview visibility matches export (single overlay frame at current time; layer timing determines inclusion).
- [ ] Draft restore: host can persist composition and call `restoreState` when re-opening (API in place).
- [ ] Multi-segment export: works for same-source and multi-source clip lists, preserving segment order and trim bounds.
- [ ] Multi-segment export: original clip audio is stitched in timeline order (no dropped/duplicated transitions across segment boundaries).
- [ ] Multi-segment export: segment-boundary timestamps are monotonic (no muxer timestamp regressions).

## QA / observability (P2)

- [ ] Unit tests: `video_editor_provider_test`, `video_export_service_test`, `video_export_native_test` (mapExportError) pass.
- [ ] Stale export temp files: call `VideoExportNative.clearStaleExportTempFiles()` on app start (or equivalent) to avoid disk buildup.
- [ ] Manual: timeline drag + seek, trim, add text/audio/stickers, undo/redo, export success and failure paths on at least one low-end and one high-end device.
- [ ] Manual (D2): 2+ segment exports with combinations: mute original on/off, music on/off, voiceover on/off, and cancel mid-export.

## Sign-off

- No known P0 or P1 defects.
- Performance acceptable (time-to-first-thumbnail, export duration, no ANR on trim/export).
