import 'dart:async';
import 'dart:io';

import 'package:ffmpeg_kit_flutter_new_full/ffmpeg_kit.dart';
import 'package:ffmpeg_kit_flutter_new_full/ffmpeg_session.dart';
import 'package:ffmpeg_kit_flutter_new_full/ffmpeg_session_complete_callback.dart';
import 'package:ffmpeg_kit_flutter_new_full/log.dart';
import 'package:ffmpeg_kit_flutter_new_full/log_callback.dart';
import 'package:ffmpeg_kit_flutter_new_full/return_code.dart';
import 'package:ffmpeg_kit_flutter_new_full/statistics.dart';
import 'package:ffmpeg_kit_flutter_new_full/statistics_callback.dart';
import 'package:flutter/foundation.dart' show debugPrint, kDebugMode, kIsWeb;
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../domain/color_pipeline.dart';
import '../domain/video_editor_composition.dart';
import '../domain/video_segment.dart';
import 'native_export_config.dart';
import 'video_export_native.dart';

class FfmpegWebmExportProfile {
  final String name;
  final int width;
  final int height;
  final int frameRate;
  final int videoBitrate;
  final int audioBitrate;
  final int? maxBytes;

  const FfmpegWebmExportProfile({
    required this.name,
    required this.width,
    required this.height,
    required this.frameRate,
    required this.videoBitrate,
    required this.audioBitrate,
    this.maxBytes,
  });

  static const FfmpegWebmExportProfile finalUpload = FfmpegWebmExportProfile(
    name: 'webm-final-720p',
    width: 720,
    height: 1280,
    frameRate: 30,
    videoBitrate: 2500000,
    audioBitrate: 96000,
    maxBytes: 26 * 1024 * 1024,
  );

  static const FfmpegWebmExportProfile safeUpload = FfmpegWebmExportProfile(
    name: 'webm-safe-540p',
    width: 540,
    height: 960,
    frameRate: 24,
    videoBitrate: 1500000,
    audioBitrate: 80000,
    maxBytes: 18 * 1024 * 1024,
  );

  static const FfmpegWebmExportProfile aiPreview = FfmpegWebmExportProfile(
    name: 'webm-ai-preview',
    width: 480,
    height: 854,
    frameRate: 1,
    videoBitrate: 220000,
    audioBitrate: 48000,
    maxBytes: 20 * 1024 * 1024,
  );
}

class FfmpegExportSessionToken {
  FfmpegExportSessionToken(this.id);

  final String id;
  int? _sessionId;
  bool _cancelRequested = false;

  void bindSessionId(int sessionId) {
    _sessionId = sessionId;
    if (_cancelRequested) {
      unawaited(FFmpegKit.cancel(sessionId));
    }
  }

  Future<void> cancel() async {
    _cancelRequested = true;
    final sessionId = _sessionId;
    if (sessionId != null) {
      await FFmpegKit.cancel(sessionId);
    }
  }

  @override
  String toString() => 'ffmpeg:$id';
}

/// Internal WebM fallback used by [VideoExportService].
///
/// This is intentionally not a second app-level export service. It only owns
/// the FFmpeg-specific encode command, progress, and cancellation details.
class FfmpegWebmFallbackEncoder {
  FfmpegWebmFallbackEncoder({
    MediaInspectionLoader? inspectMedia,
    this.execute = FFmpegKit.executeWithArgumentsAsync,
  }) : _inspectMedia = inspectMedia ?? VideoExportNative.inspectMedia;

  final MediaInspectionLoader _inspectMedia;
  final FfmpegExecuteWithArgumentsAsync execute;

  Future<(File?, String?)> export(
    VideoEditorComposition composition, {
    required NativeExportConfig config,
    required FfmpegWebmExportProfile profile,
    String? overlayPngPath,
    String foregroundPhase = 'exporting',
    void Function(Object sessionId)? onSessionStarted,
    void Function(double progress)? onProgress,
  }) async {
    if (kIsWeb) return (null, null);
    if (composition.segments.isEmpty) return (null, 'E_ARGS|No segments');

    final effectiveConfig = foregroundPhase == 'ai_preview_export'
        ? config.normalizedForAiPreview()
        : config;
    final output = await _createOutputFile(profile);
    final token = FfmpegExportSessionToken(
      '${profile.name}-${DateTime.now().microsecondsSinceEpoch.toRadixString(36)}',
    );
    onSessionStarted?.call(token);

    final buildResult =
        await FfmpegWebmCommandBuilder(inspectMedia: _inspectMedia).build(
          composition: composition,
          config: effectiveConfig,
          profile: profile,
          outputPath: output.path,
          overlayPngPath: overlayPngPath,
        );
    if (buildResult.error != null) {
      return (null, buildResult.error);
    }

    final totalMs = composition.totalDuration.inMilliseconds;
    final completer = Completer<(File?, String?)>();
    String? lastLog;

    try {
      final session = await execute(
        buildResult.arguments,
        (session) {
          unawaited(() async {
            final returnCode = await session.getReturnCode();
            if (ReturnCode.isSuccess(returnCode)) {
              final exists = await output.exists();
              final size = exists ? await output.length() : 0;
              if (!exists || size <= 0) {
                _completeOnce(completer, (null, 'E_FFMPEG|empty output'));
                return;
              }
              final maxBytes = profile.maxBytes;
              if (maxBytes != null && size > maxBytes) {
                try {
                  await output.delete();
                } catch (_) {}
                _completeOnce(completer, (
                  null,
                  'E_FFMPEG_SIZE|${profile.name} output exceeded $maxBytes bytes',
                ));
                return;
              }
              onProgress?.call(1);
              _completeOnce(completer, (output, null));
              return;
            }
            if (ReturnCode.isCancel(returnCode)) {
              _completeOnce(completer, (null, 'E_CANCELLED|cancelled'));
              return;
            }
            final logs = await session.getAllLogsAsString(1000);
            final reason = _compactFfmpegReason(logs ?? lastLog ?? '');
            _completeOnce(completer, (null, 'E_FFMPEG|$reason'));
          }());
        },
        (Log log) {
          final message = log.getMessage().trim();
          if (message.isNotEmpty) lastLog = message;
          if (kDebugMode && message.isNotEmpty) {
            debugPrint('FfmpegWebmFallback ${profile.name}: $message');
          }
        },
        (Statistics statistics) {
          if (totalMs <= 0) return;
          final progress = statistics.getTime() / totalMs;
          onProgress?.call(progress.clamp(0.0, 0.98));
        },
      );
      final sessionId = session.getSessionId();
      if (sessionId != null) {
        token.bindSessionId(sessionId);
      }
    } catch (e) {
      _completeOnce(completer, (null, 'E_FFMPEG|$e'));
    }

    return completer.future.timeout(
      const Duration(minutes: 10),
      onTimeout: () async {
        await token.cancel();
        return (null, 'E_TIMEOUT|FFmpeg fallback timed out');
      },
    );
  }

  static Future<void> cancelToken(Object token) async {
    if (token is FfmpegExportSessionToken) {
      await token.cancel();
      return;
    }
    await VideoExportNative.cancelExport(token);
  }

  static Future<File> _createOutputFile(FfmpegWebmExportProfile profile) async {
    final dir = await getTemporaryDirectory();
    final path =
        '${dir.path}/video_editor_export_${DateTime.now().millisecondsSinceEpoch}_${profile.name}.webm';
    return File(path);
  }

  static String _compactFfmpegReason(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return 'fallback export failed';
    final lines = trimmed
        .split('\n')
        .map((line) => line.trim())
        .where((line) => line.isNotEmpty)
        .toList(growable: false);
    final reason = lines.isEmpty ? trimmed : lines.last;
    return reason.length <= 220 ? reason : reason.substring(0, 220);
  }

  static void _completeOnce(
    Completer<(File?, String?)> completer,
    (File?, String?) result,
  ) {
    if (!completer.isCompleted) completer.complete(result);
  }
}

typedef FfmpegExecuteWithArgumentsAsync =
    Future<FFmpegSession> Function(
      List<String> commandArguments, [
      FFmpegSessionCompleteCallback? completeCallback,
      LogCallback? logCallback,
      StatisticsCallback? statisticsCallback,
    ]);

typedef TempDirectoryProvider = Future<Directory> Function();

class FfmpegWebmCommandBuildResult {
  const FfmpegWebmCommandBuildResult({
    required this.arguments,
    required this.filterComplex,
    this.error,
  });

  final List<String> arguments;
  final String filterComplex;
  final String? error;
}

class FfmpegWebmCommandBuilder {
  FfmpegWebmCommandBuilder({
    required MediaInspectionLoader inspectMedia,
    TempDirectoryProvider? tempDirectory,
  }) : _inspectMedia = inspectMedia,
       _tempDirectory = tempDirectory ?? getTemporaryDirectory;

  final MediaInspectionLoader _inspectMedia;
  final TempDirectoryProvider _tempDirectory;

  Future<FfmpegWebmCommandBuildResult> build({
    required VideoEditorComposition composition,
    required NativeExportConfig config,
    required FfmpegWebmExportProfile profile,
    required String outputPath,
    String? overlayPngPath,
  }) async {
    final totalDuration = composition.totalDuration;
    if (composition.segments.isEmpty || totalDuration <= Duration.zero) {
      return const FfmpegWebmCommandBuildResult(
        arguments: [],
        filterComplex: '',
        error: 'E_ARGS|No valid segments',
      );
    }

    final safeOutput = await _validateOutputPath(
      outputPath,
      tempDirectory: _tempDirectory,
    );
    if (safeOutput == null) {
      return const FfmpegWebmCommandBuildResult(
        arguments: [],
        filterComplex: '',
        error: 'E_PATH|Invalid output path',
      );
    }

    final safeSegments = <_SafeSegment>[];
    for (final segment in composition.segments) {
      final safePath = await _validateInputPath(
        segment.videoPath,
        allowedExtensions: _allowedVideoExtensions,
      );
      if (safePath == null || segment.duration <= Duration.zero) {
        return const FfmpegWebmCommandBuildResult(
          arguments: [],
          filterComplex: '',
          error: 'E_PATH|Invalid segment path',
        );
      }
      final media = await _inspectMedia(safePath);
      if (media == null ||
          media.error != null ||
          !media.fileExists ||
          media.videoTrackCount <= 0) {
        return const FfmpegWebmCommandBuildResult(
          arguments: [],
          filterComplex: '',
          error: 'E_NO_VIDEO_TRACK|Segment has no video track',
        );
      }
      safeSegments.add(
        _SafeSegment(
          segment: segment,
          path: safePath,
          hasAudio: media.hasAudioInRange(
            trimStartMs: segment.trimStart.inMilliseconds,
            trimEndMs: segment.trimEnd.inMilliseconds,
          ),
        ),
      );
    }

    final inputs = <String>[];
    for (final safe in safeSegments) {
      inputs.addAll([
        '-ss',
        _seconds(safe.segment.trimStart),
        '-t',
        _seconds(safe.segment.duration),
        '-i',
        safe.path,
      ]);
    }

    int nextInputIndex = safeSegments.length;
    int? overlayInputIndex;
    final normalizedOverlay = overlayPngPath?.trim();
    if (normalizedOverlay != null && normalizedOverlay.isNotEmpty) {
      final safeOverlay = await _validateInputPath(
        normalizedOverlay,
        allowedExtensions: _allowedOverlayExtensions,
      );
      if (safeOverlay == null) {
        return const FfmpegWebmCommandBuildResult(
          arguments: [],
          filterComplex: '',
          error: 'E_PATH|Invalid overlay path',
        );
      }
      overlayInputIndex = nextInputIndex++;
      inputs.addAll(['-i', safeOverlay]);
    }

    final extraAudioInputs = <_AudioInput>[];
    Future<bool> addAudioInput(
      String? rawPath, {
      required String label,
      required Duration start,
      required Duration duration,
      required bool muted,
    }) async {
      if (muted || rawPath == null || rawPath.trim().isEmpty) return true;
      if (duration <= Duration.zero) return true;
      final safePath = await _validateInputPath(
        rawPath,
        allowedExtensions: _allowedAudioExtensions,
      );
      if (safePath == null) return false;
      final media = await _inspectMedia(safePath);
      if (media == null ||
          media.error != null ||
          !media.fileExists ||
          !media.hasAudioTrack) {
        return false;
      }
      extraAudioInputs.add(
        _AudioInput(
          inputIndex: nextInputIndex++,
          label: label,
          start: start,
          duration: duration,
        ),
      );
      inputs.addAll(['-i', safePath]);
      return true;
    }

    if (!await addAudioInput(
      composition.musicPath,
      label: 'music',
      start: Duration.zero,
      duration: totalDuration,
      muted: composition.muteMusic,
    )) {
      return const FfmpegWebmCommandBuildResult(
        arguments: [],
        filterComplex: '',
        error: 'E_AUDIO|Invalid music track',
      );
    }
    if (!await addAudioInput(
      composition.voiceoverPath,
      label: 'voice',
      start: Duration.zero,
      duration: totalDuration,
      muted: composition.muteVoiceover,
    )) {
      return const FfmpegWebmCommandBuildResult(
        arguments: [],
        filterComplex: '',
        error: 'E_AUDIO|Invalid voiceover track',
      );
    }
    for (var i = 0; i < composition.audioTracks.length; i++) {
      final track = composition.audioTracks[i];
      final effectiveEnd = track.endTime > totalDuration
          ? totalDuration
          : track.endTime;
      final duration = effectiveEnd - track.startTime;
      if (!await addAudioInput(
        track.path,
        label: 'track$i',
        start: track.startTime,
        duration: duration,
        muted: track.muted,
      )) {
        return const FfmpegWebmCommandBuildResult(
          arguments: [],
          filterComplex: '',
          error: 'E_AUDIO|Invalid timeline audio track',
        );
      }
    }

    final filter = _buildFilterComplex(
      composition: composition,
      config: config,
      profile: profile,
      safeSegments: safeSegments,
      overlayInputIndex: overlayInputIndex,
      extraAudioInputs: extraAudioInputs,
      totalDuration: totalDuration,
    );

    final args = <String>[
      '-hide_banner',
      '-y',
      ...inputs,
      '-filter_complex',
      filter.filterComplex,
      '-map',
      '[vout]',
      if (filter.audioOutputLabel != null) ...[
        '-map',
        '[${filter.audioOutputLabel}]',
      ],
      '-c:v',
      'libvpx',
      '-b:v',
      profile.videoBitrate.toString(),
      '-maxrate',
      profile.videoBitrate.toString(),
      '-bufsize',
      (profile.videoBitrate * 2).toString(),
      '-deadline',
      'good',
      '-cpu-used',
      '4',
      '-row-mt',
      '1',
      '-threads',
      '0',
      '-r',
      profile.frameRate.toString(),
      '-pix_fmt',
      'yuv420p',
      if (filter.audioOutputLabel != null) ...[
        '-c:a',
        'libopus',
        '-b:a',
        profile.audioBitrate.toString(),
        '-ar',
        '48000',
        '-ac',
        '2',
      ] else
        '-an',
      '-shortest',
      safeOutput,
    ];

    return FfmpegWebmCommandBuildResult(
      arguments: args,
      filterComplex: filter.filterComplex,
    );
  }

  static _FilterBuildResult _buildFilterComplex({
    required VideoEditorComposition composition,
    required NativeExportConfig config,
    required FfmpegWebmExportProfile profile,
    required List<_SafeSegment> safeSegments,
    required int? overlayInputIndex,
    required List<_AudioInput> extraAudioInputs,
    required Duration totalDuration,
  }) {
    final filters = <String>[];
    final videoLabels = <String>[];
    final colorFilters = _videoColorFilters(
      filterId: composition.filterId,
      brightness: composition.brightness,
      contrast: composition.contrast,
    );
    for (var i = 0; i < safeSegments.length; i++) {
      final label = 'v$i';
      final segmentFilters = <String>[
        'setpts=PTS-STARTPTS',
        'scale=${profile.width}:${profile.height}:force_original_aspect_ratio=decrease',
        'pad=${profile.width}:${profile.height}:(ow-iw)/2:(oh-ih)/2:color=black',
        'setsar=1',
        'fps=${profile.frameRate}',
        ...colorFilters,
        'format=rgba',
      ];
      filters.add('[$i:v]${segmentFilters.join(',')}[$label]');
      videoLabels.add(label);
    }

    String baseVideoLabel;
    if (videoLabels.length == 1) {
      baseVideoLabel = videoLabels.single;
    } else {
      baseVideoLabel = 'vconcat';
      filters.add(
        '${videoLabels.map((label) => '[$label]').join()}concat=n=${videoLabels.length}:v=1:a=0[$baseVideoLabel]',
      );
    }

    String postOverlayLabel = baseVideoLabel;
    if (overlayInputIndex != null) {
      filters.add(
        '[$overlayInputIndex:v]scale=${profile.width}:${profile.height},format=rgba[ovr]',
      );
      postOverlayLabel = 'vpost';
      filters.add(
        '[$baseVideoLabel][ovr]overlay=0:0:format=auto[$postOverlayLabel]',
      );
    }
    filters.add('[$postOverlayLabel]format=yuv420p[vout]');

    final audioLabels = <String>[];
    if (!config.removeAudio && !composition.muteOriginal) {
      final segmentAudioLabels = <String>[];
      for (var i = 0; i < safeSegments.length; i++) {
        final safe = safeSegments[i];
        final label = 'aorig$i';
        if (safe.hasAudio) {
          filters.add(
            '[$i:a]atrim=0:${_seconds(safe.segment.duration)},asetpts=PTS-STARTPTS,aresample=48000,aformat=sample_fmts=fltp:sample_rates=48000:channel_layouts=stereo[$label]',
          );
        } else {
          filters.add(
            'anullsrc=channel_layout=stereo:sample_rate=48000,atrim=0:${_seconds(safe.segment.duration)},asetpts=PTS-STARTPTS[$label]',
          );
        }
        segmentAudioLabels.add(label);
      }
      if (segmentAudioLabels.length == 1) {
        audioLabels.add(segmentAudioLabels.single);
      } else {
        filters.add(
          '${segmentAudioLabels.map((label) => '[$label]').join()}concat=n=${segmentAudioLabels.length}:v=0:a=1[aorig]',
        );
        audioLabels.add('aorig');
      }
    }

    if (!config.removeAudio) {
      for (final input in extraAudioInputs) {
        final delayed = 'a${input.label}';
        final startMs = input.start.inMilliseconds.clamp(0, 1 << 31);
        filters.add(
          '[${input.inputIndex}:a]atrim=0:${_seconds(input.duration)},asetpts=PTS-STARTPTS,adelay=$startMs|$startMs,apad,atrim=0:${_seconds(totalDuration)},aresample=48000,aformat=sample_fmts=fltp:sample_rates=48000:channel_layouts=stereo[$delayed]',
        );
        audioLabels.add(delayed);
      }
    }

    String? audioOutputLabel;
    if (audioLabels.isNotEmpty) {
      if (audioLabels.length == 1) {
        audioOutputLabel = 'aout';
        filters.add(
          '[${audioLabels.single}]atrim=0:${_seconds(totalDuration)},asetpts=PTS-STARTPTS[$audioOutputLabel]',
        );
      } else {
        audioOutputLabel = 'aout';
        filters.add(
          '${audioLabels.map((label) => '[$label]').join()}amix=inputs=${audioLabels.length}:duration=longest:dropout_transition=0,atrim=0:${_seconds(totalDuration)},volume=1[$audioOutputLabel]',
        );
      }
    }

    return _FilterBuildResult(
      filterComplex: filters.join(';'),
      audioOutputLabel: audioOutputLabel,
    );
  }

  static List<String> _videoColorFilters({
    required String? filterId,
    required double brightness,
    required double contrast,
  }) {
    final filters = <String>[];
    switch (filterId) {
      case 'bw':
        filters.add('hue=s=0');
        break;
      case 'vivid':
        filters.add('eq=saturation=1.2');
        break;
      case 'warm':
        filters.add('colorbalance=rs=0.08:gs=0.02:bs=-0.06');
        break;
      case 'cool':
        filters.add('colorbalance=rs=-0.06:gs=0.02:bs=0.08');
        break;
      case 'vintage':
        filters.add(
          'colorchannelmixer=rr=0.9:rg=0.05:rb=0.05:gr=0.05:gg=0.9:gb=0.05:br=0.05:bg=0.05:bb=0.9',
        );
        break;
    }
    final safeBrightness = clampBrightness(brightness);
    final safeContrast = clampContrast(contrast);
    if (safeBrightness != 0 || safeContrast != 1) {
      filters.add(
        'eq=brightness=${safeBrightness.toStringAsFixed(3)}:contrast=${safeContrast.toStringAsFixed(3)}',
      );
    }
    return filters;
  }

  static Future<String?> _validateInputPath(
    String rawPath, {
    required Set<String> allowedExtensions,
  }) async {
    final normalized = _normalizeAbsolutePath(rawPath);
    if (normalized == null) return null;
    final ext = p.extension(normalized).toLowerCase();
    if (!allowedExtensions.contains(ext)) return null;
    if (_isBlockedPath(normalized)) return null;
    try {
      final file = File(normalized);
      if (!await file.exists()) return null;
      final stat = await file.stat();
      if (stat.type != FileSystemEntityType.file || stat.size <= 0) return null;
      return normalized;
    } catch (_) {
      return null;
    }
  }

  static Future<String?> _validateOutputPath(
    String rawPath, {
    required TempDirectoryProvider tempDirectory,
  }) async {
    final normalized = _normalizeAbsolutePath(rawPath);
    if (normalized == null) return null;
    if (p.extension(normalized).toLowerCase() != '.webm') return null;
    final tempDir = p.normalize((await tempDirectory()).absolute.path);
    if (!p.isWithin(tempDir, normalized) && normalized != tempDir) return null;
    try {
      await Directory(p.dirname(normalized)).create(recursive: true);
      return normalized;
    } catch (_) {
      return null;
    }
  }

  static String? _normalizeAbsolutePath(String rawPath) {
    final trimmed = rawPath.trim();
    if (trimmed.isEmpty || trimmed.contains('\u0000')) return null;
    if (!p.isAbsolute(trimmed)) return null;
    return p.normalize(trimmed);
  }

  static bool _isBlockedPath(String normalized) {
    const blocked = ['/proc', '/sys', '/dev'];
    return blocked.any(
      (prefix) => normalized == prefix || normalized.startsWith('$prefix/'),
    );
  }

  static String _seconds(Duration duration) =>
      (duration.inMicroseconds / Duration.microsecondsPerSecond)
          .toStringAsFixed(3);

  static const Set<String> _allowedVideoExtensions = <String>{
    '.mp4',
    '.mov',
    '.m4v',
    '.webm',
    '.mkv',
    '.3gp',
  };

  static const Set<String> _allowedAudioExtensions = <String>{
    '.mp3',
    '.m4a',
    '.aac',
    '.wav',
    '.ogg',
    '.opus',
    '.flac',
    '.caf',
    '.amr',
  };

  static const Set<String> _allowedOverlayExtensions = <String>{
    '.png',
    '.jpg',
    '.jpeg',
    '.webp',
  };
}

class _SafeSegment {
  const _SafeSegment({
    required this.segment,
    required this.path,
    required this.hasAudio,
  });

  final VideoSegment segment;
  final String path;
  final bool hasAudio;
}

class _AudioInput {
  const _AudioInput({
    required this.inputIndex,
    required this.label,
    required this.start,
    required this.duration,
  });

  final int inputIndex;
  final String label;
  final Duration start;
  final Duration duration;
}

class _FilterBuildResult {
  const _FilterBuildResult({
    required this.filterComplex,
    required this.audioOutputLabel,
  });

  final String filterComplex;
  final String? audioOutputLabel;
}
