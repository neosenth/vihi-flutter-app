# Video Export Fallback License Checklist

ViHi keeps native Android/iOS export as the primary path. The FFmpeg fallback is upload-only WebM using VP8 video and Opus audio through the LGPL `ffmpeg_kit_flutter_new_full` package.

This checklist is a release gate, not legal advice. Have counsel review the final production package before broad rollout.

## Package Policy

- Allowed mobile fallback package: `ffmpeg_kit_flutter_new_full`.
- Banned mobile packages: any `*_gpl` FFmpegKit package.
- Banned mobile codec libraries: `x264`, `x265`, `xvid`, `xvidcore`.
- Fallback output must stay WebM/VP8/Opus. Do not add H.264/H.265 encoding to the mobile FFmpeg fallback.
- Server-side MediaConvert may continue producing HLS H.264/AAC for playback compatibility.

## Required Notices

Include third-party notices in the production app/legal bundle for:

- FFmpegKit
- FFmpeg
- libvpx
- Opus

If ViHi modifies any LGPL library source, publish or provide those modifications as required by the applicable LGPL terms. If a release uses a custom native FFmpeg bundle, keep the exact build scripts and enabled libraries in source control.

## Pre-Release Checks

Run these checks before every release that includes the fallback:

```sh
rg -n "ffmpeg_kit_flutter_new_.*gpl|x264|x265|xvid|xvidcore" pubspec.yaml pubspec.lock android ios macos linux windows
flutter pub deps | rg -n "ffmpeg|x264|x265|xvid|gpl"
```

Expected result:

- `ffmpeg_kit_flutter_new_full` is present.
- No `ffmpeg_kit_flutter_new_*_gpl` package is present.
- No `x264`, `x265`, `xvid`, or `xvidcore` dependency is present.

## Size Gates

Compare release artifacts against the last production build that did not include FFmpeg fallback.

- Android: fail rollout if per-device install delta is greater than 25 MB.
- iOS: fail rollout if IPA delta is greater than 60 MB.

If a gate fails, replace `ffmpeg_kit_flutter_new_full` with a custom LGPL build containing only the needed FFmpeg/FFprobe, libvpx, libopus, and required platform/system libraries.

## Functional Gates

Before production rollout, validate these paths on Android and iOS:

- Native MP4 export succeeds on healthy devices.
- Native export failure triggers WebM fallback without changing the public `VideoExportService` API.
- Forced fallback QA works with `--dart-define=VIHI_FORCE_WEBM_EXPORT_FALLBACK=true`.
- Final fallback output uploads as `video/webm`.
- AI preview fallback output uploads as `video/webm`.
- Backend accepts WebM, preserves the `.webm` source key, and MediaConvert completes HLS output.
- Playback uses server-transcoded HLS, not local WebM playback on iOS.
