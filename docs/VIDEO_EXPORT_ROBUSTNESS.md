# Video Export Robustness Strategy

This document describes the strategy and options for ensuring reliable video export across all device types, including low-end and problematic hardware.

## Problem

On some devices, video export fails with:

```
E_CODEC | Asset loader error
codec_generic_failure
```

Common causes (Media3/ExoPlayer):

- **Hardware encoder overload**: Macroblock rate exceeds device limit
- **MediaCodec init failure**: Encoder startup fails
- **OpenGL resource cleanup timeouts**
- **Unrecognized input format** or decoder issues

## Current Strategy Ladder (Android Media3)

All strategies use the **same resolution** from `ExportConfig`. Order:

| Strategy   | Codec | Resolution | Bitrate | Overlay | Color Effects |
|------------|-------|------------|---------|---------|---------------|
| primary    | AVC   | config     | full    | yes     | yes           |
| compat     | AVC   | config     | 70%     | yes     | no            |
| safe       | AVC   | config     | 55%     | yes     | yes           |
| hevc-safe  | HEVC  | config     | 65%     | yes     | yes           |

**Gap**: No resolution fallback. Devices that fail at 1080p fail all strategies.

---

## Options for Guaranteed On-Device Export

### Option A: Media3 Only (Resolution Fallback)

**Flow**: Media3 → patient strategy → 720p → 540p

| Aspect    | Details                                                                 |
|-----------|-------------------------------------------------------------------------|
| Guarantee | Export succeeds in almost all cases; resolution may drop to 720p or 540p |
| New deps  | None                                                                    |
| Effort    | Low – extend existing strategy ladder                                   |
| Output    | 1080p when possible; otherwise 720p or 540p                            |
| Speed     | Fast (hardware encoding)                                                |

**Pros**: No new dependencies, minimal code change, fast.  
**Cons**: User may receive lower resolution on weak devices.

**Implementation**: Add patient strategy (full features, 4–6× timeout) and 720p/540p fallback strategies when requested resolution is 1080p or higher.

---

### Option B: Media3 + FFmpeg Fallback

**Flow**: Media3 (all strategies) → if all fail → FFmpeg export

| Aspect    | Details                                                                 |
|-----------|-------------------------------------------------------------------------|
| Guarantee | Very high – FFmpeg software encoding works on nearly all devices        |
| New deps  | `ffmpeg_kit_flutter`                                                     |
| Effort    | Medium–high – implement FFmpeg pipeline for same composition           |
| Output    | Can maintain requested resolution (e.g. 1080p) when FFmpeg is used       |
| Speed     | Slower when FFmpeg fallback runs (software encoding)                    |

**Pros**: Strong fallback, can preserve 1080p on weak devices.  
**Cons**: App size increase (~20–50MB), more code to maintain, slower when fallback triggers.

---

### Option C: Hybrid (Recommended Long-Term)

**Flow**: Media3 (patient + resolution fallbacks) → if still failing → FFmpeg fallback

| Aspect    | Details                                                                 |
|-----------|-------------------------------------------------------------------------|
| Guarantee | Highest – resolution fallback first, then FFmpeg                         |
| New deps  | FFmpeg only if fallback is added                                        |
| Effort    | Start with Option A, add FFmpeg later if needed                         |
| Output    | 1080p when possible; 720p/540p from Media3; 1080p from FFmpeg when used |
| Speed     | Fast for most devices; slower only when FFmpeg fallback runs            |

**Pros**: Best success rate, minimal change first, FFmpeg only as last resort.  
**Cons**: FFmpeg implementation is non-trivial.

---

## Chosen Approach: Option A (Implemented)

We implement **Option A** with **fallbacks at call time** (Dart layer), not inside native:

1. **Patient strategy** (native) – Full features with 4–6× stall timeout. Helps slow encoders.
2. **Resolution fallbacks** (Dart) – When `exportWithConfig(ultra)` fails with a retriable error, the caller retries with `balanced` (720p) then `safe` (540p). Native code **never** renders at a different resolution than requested.
3. **Error classification** – Add `asset_loader_error` to telemetry for better diagnostics.

### Native Strategy Order (No Resolution Fallback)

```
primary → patient → compat → safe → hevc-safe
```

Native honors the export config: if 1080p is requested, it only tries strategies at 1080p.

### Call-Time Resolution Fallback (Dart)

In `VideoExportService.exportWithConfig`:

1. Call `VideoExportNative.exportWithConfig(composition, config: ultra)`
2. If success → return file
3. If failure and `config.isUltraResolution` and `VideoExportNative.isRetriableError(error)`:
   - Retry with `NativeExportConfig.balanced()` (720p)
   - If failure and retriable → retry with `NativeExportConfig.safe()` (540p)
4. Return last result (file or error)

### When Resolution Fallbacks Apply

- Only when config is ultra resolution (`outputWidth >= 1080` or `outputHeight >= 1920`)
- Only when error is retriable (E_CODEC, E_TIMEOUT, etc.)
- AI preview (480p) and balanced (720p) configs do not trigger fallback

---

## Server-Side Export (Not Implemented)

CapCut/TikTok-style **guaranteed 1080p** on all devices typically uses server-side transcoding:

- App uploads composition/project
- Server transcodes with FFmpeg in a controlled environment
- Returns final video

**Pros**: Same quality on all devices.  
**Cons**: Requires backend infrastructure, upload bandwidth, latency.

We do not use server-side export; all export is on-device.

---

## Summary Table

| Option        | Guarantee        | Effort      | App Size   | Speed              |
|---------------|------------------|-------------|------------|--------------------|
| A: Media3 only| High (may lower)  | Low         | No change  | Fast               |
| B: FFmpeg     | Very high        | Medium–high | +20–50MB   | Slower when used   |
| C: Hybrid     | Highest          | Start low   | +20–50MB*  | Fast for most      |

\* If FFmpeg fallback is added.

---

## Files Modified (Option A)

- `android/app/src/main/kotlin/com/neosenth/vihi/AndroidMedia3ExportEngine.kt`
  - `buildStrategyLadder()`: Add patient strategy only (no 720p/540p – native honors config)
  - `classifyCodecSubcode()`: Add `asset_loader_error`
- `lib/features/video_editor/data/video_export_service.dart`
  - `exportWithConfig()`: Resolution fallback at call time (ultra → balanced → safe)
- `lib/features/video_editor/data/native_export_config.dart`
  - Add `isUltraResolution` getter
- `lib/features/video_editor/data/video_export_native.dart`
  - Add public `isRetriableError()` for call-time fallback logic
