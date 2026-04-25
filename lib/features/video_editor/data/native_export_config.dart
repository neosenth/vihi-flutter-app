/// Standardized configuration for native video export.
///
/// Replaces the hardcoded `ExportQualityProfile` enum with a flexible config
/// that supports arbitrary resolution, bitrate, frame rate, and playback speed.
/// Native code reads whatever fields are provided and uses sensible defaults
/// for anything omitted.
///
/// Predefined profiles are available via factory constructors for common use
/// cases. The raw constructor supports any combination for future needs.
class NativeExportConfig {
  static const double aiPreviewSpeedMultiplier = 1.0;
  static const bool aiPreviewRemoveAudio = false;

  /// Output width in pixels. Null = use profile default or source width.
  final int? outputWidth;

  /// Output height in pixels. Null = use profile default or source height.
  final int? outputHeight;

  /// Target bitrate in bits/sec. Null = auto based on resolution.
  final int? bitrate;

  /// Target frame rate. Null = source fps or 30.
  final int? frameRate;

  /// Playback speed multiplier. 1.0 = normal, 2.0 = 2x fast, 0.5 = half speed.
  final double speedMultiplier;

  /// Max stall timeout per segment in ms. Null = profile default.
  final int? segmentStallTimeoutMs;

  /// When true, strip all audio tracks from the output.
  final bool removeAudio;

  const NativeExportConfig({
    this.outputWidth,
    this.outputHeight,
    this.bitrate,
    this.frameRate,
    this.speedMultiplier = 1.0,
    this.segmentStallTimeoutMs,
    this.removeAudio = false,
  });

  /// 1080x1920, 8 Mbps, 30 fps — full quality for final post upload.
  const NativeExportConfig.ultra()
    : outputWidth = 1080,
      outputHeight = 1920,
      bitrate = 8000000,
      frameRate = 30,
      speedMultiplier = 1.0,
      segmentStallTimeoutMs = 6000,
      removeAudio = false;

  /// 720x1280, 5 Mbps, 30 fps — good balance of quality and speed.
  const NativeExportConfig.balanced()
    : outputWidth = 720,
      outputHeight = 1280,
      bitrate = 5000000,
      frameRate = 30,
      speedMultiplier = 1.0,
      segmentStallTimeoutMs = 9000,
      removeAudio = false;

  /// 540x960, 2.5 Mbps, 24 fps — low-end device fallback.
  const NativeExportConfig.safe()
    : outputWidth = 540,
      outputHeight = 960,
      bitrate = 2500000,
      frameRate = 24,
      speedMultiplier = 1.0,
      segmentStallTimeoutMs = 12000,
      removeAudio = false;

  /// 480x854, 0.9 Mbps, 24 fps, 1x speed with audio — for AI analysis upload.
  const NativeExportConfig.aiPreview()
    : outputWidth = 480,
      outputHeight = 854,
      bitrate = 900000,
      frameRate = 24,
      speedMultiplier = aiPreviewSpeedMultiplier,
      segmentStallTimeoutMs = 12000,
      removeAudio = aiPreviewRemoveAudio;

  /// Hard guard for the AI-analysis upload path.
  ///
  /// The analysis video must preserve natural speech timing so Gemini/audio
  /// language detection sees the same cadence users hear in the final post.
  NativeExportConfig normalizedForAiPreview() {
    return copyWith(
      speedMultiplier: aiPreviewSpeedMultiplier,
      removeAudio: aiPreviewRemoveAudio,
    );
  }

  /// True when resolution is 1080p or higher (ultra). Used to decide whether
  /// to apply resolution fallback at call time when export fails.
  bool get isUltraResolution {
    final w = outputWidth ?? 0;
    final h = outputHeight ?? 0;
    return w >= 1080 || h >= 1920;
  }

  /// Backwards-compatible profile name for the legacy `exportProfile` key.
  /// Returns null when this config doesn't map to a legacy profile.
  String? get legacyProfileName {
    if (speedMultiplier != 1.0 || removeAudio) return null;
    if (outputWidth == 1080 && outputHeight == 1920) return 'ultra';
    if (outputWidth == 720 && outputHeight == 1280) return 'balanced';
    if (outputWidth == 540 && outputHeight == 960) return 'safe';
    return null;
  }

  /// Serialize to the platform channel args map.
  /// Native code reads these keys; unset values are omitted so native
  /// falls back to its own defaults.
  Map<String, dynamic> toChannelArgs() {
    final args = <String, dynamic>{};
    if (outputWidth != null) args['configOutputWidth'] = outputWidth;
    if (outputHeight != null) args['configOutputHeight'] = outputHeight;
    if (bitrate != null) args['configBitrate'] = bitrate;
    if (frameRate != null) args['configFrameRate'] = frameRate;
    args['configSpeedMultiplier'] = speedMultiplier;
    if (segmentStallTimeoutMs != null) {
      args['configStallTimeoutMs'] = segmentStallTimeoutMs;
    }
    args['configRemoveAudio'] = removeAudio;

    // For backwards compatibility, also set the legacy profile key when applicable.
    final legacy = legacyProfileName;
    if (legacy != null) {
      args['exportProfile'] = legacy;
    }
    return args;
  }

  NativeExportConfig copyWith({
    int? outputWidth,
    int? outputHeight,
    int? bitrate,
    int? frameRate,
    double? speedMultiplier,
    int? segmentStallTimeoutMs,
    bool? removeAudio,
  }) {
    return NativeExportConfig(
      outputWidth: outputWidth ?? this.outputWidth,
      outputHeight: outputHeight ?? this.outputHeight,
      bitrate: bitrate ?? this.bitrate,
      frameRate: frameRate ?? this.frameRate,
      speedMultiplier: speedMultiplier ?? this.speedMultiplier,
      segmentStallTimeoutMs:
          segmentStallTimeoutMs ?? this.segmentStallTimeoutMs,
      removeAudio: removeAudio ?? this.removeAudio,
    );
  }

  @override
  String toString() =>
      'NativeExportConfig(${outputWidth}x$outputHeight @${bitrate}bps '
      '${frameRate}fps ${speedMultiplier}x removeAudio=$removeAudio)';
}
