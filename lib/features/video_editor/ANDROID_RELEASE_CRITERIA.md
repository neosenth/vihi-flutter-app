# Video Editor – Android Release Criteria

Use this checklist before shipping the video editor on Android.

## Stability (P0)

- [ ] Timeline: full-width placeholder tiles show immediately; thumbnails replace progressively without spinner-only state.
- [ ] Timeline: horizontal drag is smooth; no “micro-move then stop”; playback pauses on drag start and resumes on play.
- [ ] No ancestor gesture steals horizontal timeline drag (preview handle is vertical-only; full editor has no competing drag).
- [ ] Export: completes on representative devices (low/medium/high) with strategy ladder fallback (`primary -> compat -> safe`, optional `hevc-safe` when supported).
- [ ] Export: long videos complete without OOM (video is streamed to muxer; audio buffered).
- [ ] Export: timeout (10 min), retries (2), and user-facing error messages (mapExportError) behave as expected.
- [ ] Export: capability preflight telemetry is emitted (`stage=preflight`) and includes strategy count + codec support flags.
- [ ] Export: every failure emits structured attempt metadata (`strategyId`, `attemptIndex`, `errorSubcode`) without leaking media file paths.
- [ ] Editor UX: tapping export arrow repeatedly starts exactly one export flow; button is locked while processing/export is in flight.
- [ ] Editor UX: a non-dismissible processing popup is shown while preparing redirect to export/analysis flow.
- [ ] Editor UX: all back/close paths in editor require confirmation; confirmed exit cancels export and performs cleanup.

## Feature completeness (P1)

- [ ] All exposed tools are either functional or clearly gated (e.g. Reorder shows “Coming in a future update”).
- [ ] Layer start/end time: preview visibility matches export (single overlay frame at current time; layer timing determines inclusion).
- [ ] Draft restore: host can persist composition and call `restoreState` when re-opening (API in place).
- [ ] Multi-segment export: works for same-source and multi-source clip lists, preserving segment order and trim bounds.
- [ ] Multi-segment export: original clip audio is stitched in timeline order (no dropped/duplicated transitions across segment boundaries).
- [ ] Multi-segment export: segment-boundary timestamps are monotonic (no muxer timestamp regressions).

## QA / observability (P2)

- [ ] Unit tests: `video_editor_provider_test`, `video_export_service_test`, `video_export_native_test` (mapExportError) pass.
- [ ] Unit tests: request contract includes `clientExportId` and `clientAttemptIndex`; failure clustering persistence is covered.
- [ ] Stale export temp files: call `VideoExportNative.clearStaleExportTempFiles()` on app start (or equivalent) to avoid disk buildup.
- [ ] Manual: timeline drag + seek, trim, add text/audio/stickers, undo/redo, export success and failure paths on at least one low-end and one high-end device.
- [ ] Manual (D2): 2+ segment exports with combinations: mute original on/off, music on/off, voiceover on/off, and cancel mid-export.
- [ ] Manual (D2): verify retry recovery rate by intentionally forcing first-attempt failure on at least one test device and confirming later strategy success.

## Sign-off

- No known P0 or P1 defects.
- Performance acceptable (time-to-first-thumbnail, export duration, no ANR on trim/export).
