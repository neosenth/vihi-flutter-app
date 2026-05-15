import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart' show debugPrint, kDebugMode, kIsWeb;
import 'package:flutter/services.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../../core/db/app_database.dart';
import '../../../core/util/path_sandbox.dart';
import '../domain/color_pipeline.dart';
import '../domain/video_editor_composition.dart';
import 'native_export_config.dart';

/// Platform channel names for native video export (Android MediaCodec, iOS AVAssetReader/Writer).
const String _kVideoExportChannel = 'com.neosenth.vihi/video_export';
const String _kVideoExportProgressChannel =
    'com.neosenth.vihi/video_export_progress';

/// Keys for export argument and result maps.
const String _kVideoPath = 'videoPath';
const String _kTrimStartMs = 'trimStartMs';
const String _kTrimEndMs = 'trimEndMs';
const String _kSegments = 'segments';
const String _kOverlayPath = 'overlayPath';
const String _kBrightness = 'brightness';
const String _kContrast = 'contrast';
const String _kMusicPath = 'musicPath';
const String _kVoicePath = 'voicePath';
const String _kMuteOriginal = 'muteOriginal';
const String _kMuteMusic = 'muteMusic';
const String _kMuteVoiceover = 'muteVoiceover';
const String _kOutputPath = 'outputPath';
const String _kTimeMs = 'timeMs';
const String _kPath = 'path';
const String _kError = 'error';
const String _kStarted = 'started';
const String _kSessionId = 'sessionId';
const String _kProgress = 'progress';
const String _kCancelled = 'cancelled';
const String _kAudioTracks = 'audioTracks';
const String _kErrorCode = 'code';
const String _kErrorMessage = 'message';
const String _kFilterId = 'filterId';
const String _kFilterMatrix = 'filterMatrix';
const String _kClientExportId = 'clientExportId';
const String _kClientAttemptIndex = 'clientAttemptIndex';
const String _kForegroundPhase = 'foregroundPhase';

/// Native-only video export. No FFmpeg. Uses platform channel to Android/iOS.
/// On Web or when channel is unavailable, returns null.
class VideoExportNative {
  static const _methodChannel = MethodChannel(_kVideoExportChannel);
  static const _eventChannel = EventChannel(_kVideoExportProgressChannel);

  /// Max wall-clock time for a single export attempt (long videos).
  static const Duration _exportTimeout = Duration(minutes: 10);

  /// Retry up to 2 times (3 attempts total) for transient failures.
  static const int _maxRetries = 2;
  static const String _kFailureClusterPrefix = 'video_export.failure_cluster.';

  /// Maps native/platform error messages to user-safe, actionable strings.
  static String mapExportError(String? nativeError) {
    if (nativeError == null || nativeError.isEmpty) {
      return 'Export failed. Please try again.';
    }
    final code = _extractErrorCode(nativeError);
    if (code != null) {
      switch (code) {
        case 'E_NOT_FOUND':
          return 'Video file not found.';
        case 'E_ARGS':
          return 'Export request is invalid. Please try again.';
        case 'E_PATH':
          return 'Export path is invalid on this device. Please try again.';
        case 'E_NO_VIDEO_TRACK':
        case 'E_NO_MIME':
          return 'This video has no playable video track.';
        case 'E_INVALID_TRIM':
          return 'Selected clip range is invalid. Adjust the trim and try again.';
        case 'E_READER':
        case 'E_READER_START':
          return 'One of the selected clips cannot be read. Try replacing that clip.';
        case 'E_WRITER_INPUT':
          return 'Export setup failed on this device. Please try again.';
        case 'E_AUDIO':
        case 'E_AUDIO_APPEND':
          return 'Audio processing failed during export. Try muting one audio source.';
        case 'E_STALL':
          return 'Export got stuck on one clip. Try trimming that clip slightly and export again.';
        case 'E_NO_FRAMES':
          return 'One selected clip has no decodable frames in the chosen trim range.';
        case 'E_CODEC':
        case 'E_CODEC_UNSUPPORTED':
          return 'Export is not supported on this device. Try another video or device.';
        case 'E_MEMORY':
          return 'Video is too long or complex. Try shortening the clip.';
        case 'E_TIMEOUT':
          return 'Export took too long. Try a shorter clip.';
        case 'E_CANCELLED':
          return 'Export was cancelled.';
        case 'E_MULTI_SEGMENT':
          return 'Export with multiple clips is not available yet on this build.';
      }
    }
    final lower = nativeError.toLowerCase();
    if (lower.contains('not found') || lower.contains('no such file')) {
      return 'Video file not found.';
    }
    if (lower.contains('no video track') || lower.contains('no mime')) {
      return 'This video has no playable video track.';
    }
    if (lower.contains('invalid trim') || lower.contains('no valid segments')) {
      return 'Selected clip range is invalid. Adjust the trim and try again.';
    }
    if (lower.contains('failed reading segment') ||
        lower.contains('could not start asset reader')) {
      return 'One of the selected clips cannot be read. Try replacing that clip.';
    }
    if (lower.contains('writer input')) {
      return 'Export setup failed on this device. Please try again.';
    }
    if (lower.contains('append audio sample')) {
      return 'Audio processing failed during export. Try muting one audio source.';
    }
    if (lower.contains('failed to produce audio track')) {
      return 'Could not produce audio for this export. Check mute settings or source audio.';
    }
    if (lower.contains('segment decode stalled')) {
      return 'Export got stuck on one clip. Try trimming that clip slightly and export again.';
    }
    if (lower.contains('no decodable frames')) {
      return 'One selected clip has no decodable frames in the chosen trim range.';
    }
    if (lower.contains('codec') ||
        lower.contains('encoder') ||
        lower.contains('unsupported')) {
      return 'Export is not supported on this device. Try another video or device.';
    }
    if (lower.contains('out of memory') ||
        lower.contains('oom') ||
        lower.contains('memory')) {
      return 'Video is too long or complex. Try shortening the clip.';
    }
    if (lower.contains('timeout') || lower.contains('timed out')) {
      return 'Export took too long. Try a shorter clip.';
    }
    if (lower.contains('cancelled') || lower.contains('canceled')) {
      return 'Export was cancelled.';
    }
    if (lower.contains('multi-segment') ||
        lower.contains('multiple segments')) {
      return 'Export with multiple clips is not available yet on this build.';
    }
    return 'Export failed. Please try again.';
  }

  static String? _extractErrorCode(String nativeError) {
    final idx = nativeError.indexOf('|');
    if (idx <= 0) return null;
    final code = nativeError.substring(0, idx).trim();
    return code.isEmpty ? null : code;
  }

  /// Whether the native error suggests a retry (possibly with lower config)
  /// might succeed. Used for resolution fallback at call time.
  static bool isRetriableError(String? nativeError) {
    if (nativeError == null || nativeError.isEmpty) return false;
    return _isRetriableError(nativeError);
  }

  static bool _isRetriableError(String nativeError) {
    final code = _extractErrorCode(nativeError);
    if (code != null) {
      if (code == 'E_AUDIO') {
        final lower = nativeError.toLowerCase();
        if (lower.contains('mixed_encode_failed') ||
            lower.contains('mixed_resample_failed') ||
            lower.contains('no_decoded_pcm') ||
            lower.contains('passthrough_failed')) {
          return true;
        }
      }
      return code == 'E_CODEC' ||
          code == 'E_RESOURCE' ||
          code == 'E_TIMEOUT' ||
          code == 'E_STALL' ||
          code == 'E_MEMORY' ||
          code == 'E_WRITER_INPUT' ||
          code == 'E_READER_START' ||
          code == 'E_EXCEPTION';
    }
    final lower = nativeError.toLowerCase();
    return lower.contains('codec') ||
        lower.contains('resource') ||
        lower.contains('try again') ||
        lower.contains('timeout') ||
        lower.contains('temporarily');
  }

  static Future<void> _recordFailureCluster(
    Map<String, dynamic> telemetry,
  ) async {
    try {
      if (telemetry['type'] != 'telemetry' ||
          telemetry['stage'] != 'export' ||
          telemetry['status'] != 'error') {
        return;
      }
      final code = telemetry['code']?.toString();
      if (code == null || code.isEmpty) return;
      final manufacturer =
          telemetry['manufacturer']?.toString().toLowerCase() ?? 'unknown';
      final model = telemetry['model']?.toString().toLowerCase() ?? 'unknown';
      final sdk = telemetry['sdkInt']?.toString() ?? '0';
      final profile = telemetry['profile']?.toString().toLowerCase() ?? 'na';
      final strategy =
          telemetry['strategyId']?.toString().toLowerCase() ?? 'na';
      final subcode =
          telemetry['errorSubcode']?.toString().toLowerCase() ?? 'unknown';
      final clusterKey =
          '$manufacturer|$model|sdk$sdk|$profile|$strategy|$code|$subcode';
      final key = '$_kFailureClusterPrefix$clusterKey';
      final row = await appDatabaseSingleton.preferencesDao.getEntry(key);
      final next = (row?.intValue ?? 0) + 1;
      await appDatabaseSingleton.preferencesDao.setInt(key, next);
      if (kDebugMode) {
        debugPrint('VideoExport cluster: $clusterKey count=$next');
      }
    } catch (_) {
      // Never block export flow on telemetry persistence failures.
    }
  }

  static Future<void> _recordNonFatalExportTelemetry(
    Map<String, dynamic> telemetry,
  ) async {
    try {
      if (telemetry['type'] != 'telemetry' ||
          telemetry['stage'] != 'export' ||
          telemetry['status'] != 'error') {
        return;
      }
      final reason = telemetry['reason']?.toString() ?? 'unknown';
      final code = telemetry['code']?.toString() ?? 'E_UNKNOWN';
      final strategy = telemetry['strategyId']?.toString() ?? 'na';
      await FirebaseCrashlytics.instance.recordError(
        StateError(
          'Video export failed: $code strategy=$strategy reason=$reason',
        ),
        StackTrace.current,
        reason: 'video_export_nonfatal',
        information: [
          'manufacturer=${telemetry['manufacturer']}',
          'model=${telemetry['model']}',
          'sdkInt=${telemetry['sdkInt']}',
          'profile=${telemetry['profile']}',
          'strategyId=$strategy',
          'errorSubcode=${telemetry['errorSubcode']}',
          'exportSessionId=${telemetry['exportSessionId']}',
          'clientExportId=${telemetry['clientExportId']}',
          'clientAttemptIndex=${telemetry['clientAttemptIndex']}',
        ],
      );
    } catch (_) {
      // Ignore when Crashlytics is unavailable in test/local environments.
    }
  }

  static String? _normalizeNativeError(dynamic err) {
    if (err == null) return null;
    if (err is String) return err;
    if (err is Map) {
      final map = Map<String, dynamic>.from(err);
      final code = map[_kErrorCode]?.toString();
      final message = map[_kErrorMessage]?.toString();
      if (code != null && code.isNotEmpty) {
        if (message != null && message.isNotEmpty) return '$code|$message';
        return code;
      }
      if (message != null && message.isNotEmpty) return message;
    }
    return err.toString();
  }

  static Future<List<String>> _allowedMediaInputRoots() async {
    final roots = <String>{};
    try {
      roots.add((await getTemporaryDirectory()).path);
    } catch (_) {}
    try {
      roots.add((await getApplicationDocumentsDirectory()).path);
    } catch (_) {}
    try {
      roots.add((await getApplicationSupportDirectory()).path);
    } catch (_) {}
    try {
      roots.add((await getApplicationCacheDirectory()).path);
    } catch (_) {}
    return roots.where((r) => r.isNotEmpty).toList(growable: false);
  }

  static const Set<String> _kAllowedVideoExtensions = <String>{
    '.mp4',
    '.mov',
    '.m4v',
    '.webm',
    '.mkv',
    '.3gp',
  };
  static const Set<String> _kAllowedAudioExtensions = <String>{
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
  static const Set<String> _kAllowedOverlayExtensions = <String>{
    '.png',
    '.jpg',
    '.jpeg',
    '.webp',
  };
  static const Set<String> _kAllowedThumbnailExtensions = <String>{
    '.jpg',
    '.jpeg',
  };
  static const List<String> _kBlockedExternalPrefixes = <String>[
    '/proc',
    '/sys',
    '/dev',
  ];

  static Future<String?> _validateMediaInputPath(
    String rawPath, {
    required List<String> allowedRoots,
    required Set<String> allowedExtensions,
  }) async {
    final trimmed = rawPath.trim();
    if (trimmed.isEmpty || trimmed.contains('\u0000')) return null;
    if (!p.isAbsolute(trimmed)) return null;
    final normalized = p.normalize(trimmed);
    final ext = p.extension(normalized).toLowerCase();
    if (!allowedExtensions.contains(ext)) return null;

    final inSandbox = pathIfUnderAnyRoot(normalized, allowedRoots);
    if (inSandbox != null) return normalized;

    for (final blockedPrefix in _kBlockedExternalPrefixes) {
      if (normalized == blockedPrefix ||
          normalized.startsWith('$blockedPrefix/')) {
        return null;
      }
    }

    try {
      final file = File(normalized);
      if (!await file.exists()) return null;
      final stat = await file.stat();
      if (stat.type != FileSystemEntityType.file) return null;
      final raf = await file.open(mode: FileMode.read);
      await raf.close();
      return normalized;
    } catch (_) {
      return null;
    }
  }

  static Future<String?> _validateMediaOutputPath(
    String rawPath, {
    required List<String> allowedRoots,
    required Set<String> allowedExtensions,
  }) async {
    final trimmed = rawPath.trim();
    if (trimmed.isEmpty || trimmed.contains('\u0000')) return null;
    if (!p.isAbsolute(trimmed)) return null;
    final normalized = p.normalize(trimmed);
    final ext = p.extension(normalized).toLowerCase();
    if (!allowedExtensions.contains(ext)) return null;
    if (pathIfUnderAnyRoot(normalized, allowedRoots) == null) return null;

    try {
      await Directory(p.dirname(normalized)).create(recursive: true);
      return normalized;
    } catch (_) {
      return null;
    }
  }

  /// Exports [composition] to a video file using [NativeExportConfig] for
  /// full control over resolution, bitrate, fps, speed multiplier, and audio.
  ///
  /// Returns `(File?, String?)` — file on success, native error string on failure.
  /// [foregroundPhase] controls the Android notification text: 'ai_preview_export' for
  /// AI analysis prep, 'exporting' for final post video.
  static Future<(File?, String?)> exportWithConfig(
    VideoEditorComposition composition, {
    required NativeExportConfig config,
    String? overlayPngPath,
    String foregroundPhase = 'exporting',
    void Function(Object sessionId)? onSessionStarted,
    void Function(double progress)? onProgress,
  }) async {
    if (kIsWeb) return (null, null);
    if (composition.segments.isEmpty) return (null, null);

    final effectiveConfig = foregroundPhase == 'ai_preview_export'
        ? config.normalizedForAiPreview()
        : config;

    final serializedSegments = composition.segments
        .map(
          (s) => <String, dynamic>{
            _kVideoPath: s.videoPath,
            _kTrimStartMs: s.trimStart.inMilliseconds,
            _kTrimEndMs: s.trimEnd.inMilliseconds,
          },
        )
        .toList(growable: false);
    final first = composition.primarySegment!;
    final trimStartMs = first.trimStart.inMilliseconds;
    final trimEndMs = first.trimEnd.inMilliseconds;
    final totalDurationMs = serializedSegments.fold<int>(0, (sum, s) {
      final start = s[_kTrimStartMs] as int;
      final end = s[_kTrimEndMs] as int;
      return sum + (end > start ? end - start : 0);
    });
    if (totalDurationMs <= 0) return (null, null);

    final clientExportId = DateTime.now().microsecondsSinceEpoch.toRadixString(
      36,
    );
    String? lastNativeError;

    for (var attempt = 0; attempt <= _maxRetries; attempt++) {
      if (kDebugMode && attempt > 0) {
        debugPrint(
          'VideoExportWithConfig: retry attempt ${attempt + 1}/${_maxRetries + 1} '
          'config=$effectiveConfig',
        );
      }
      final result = await _runConfigExportAttempt(
        composition: composition,
        serializedSegments: serializedSegments,
        config: effectiveConfig,
        overlayPngPath: overlayPngPath,
        foregroundPhase: foregroundPhase,
        trimStartMs: trimStartMs,
        trimEndMs: trimEndMs,
        totalDurationMs: totalDurationMs,
        clientExportId: clientExportId,
        clientAttemptIndex: attempt,
        onSessionStarted: onSessionStarted,
        onProgress: onProgress,
        nativeErrorOut: (String? e) => lastNativeError = e,
      );
      if (result != null) {
        if (kDebugMode) {
          final size = await result.length();
          debugPrint(
            'VideoExportWithConfig end OK config=$effectiveConfig '
            'segments=${serializedSegments.length} durationMs=$totalDurationMs sizeBytes=$size',
          );
        }
        return (result, null);
      }
      if (attempt < _maxRetries &&
          (lastNativeError == null || _isRetriableError(lastNativeError!))) {
        continue;
      }
      break;
    }
    if (kDebugMode) {
      debugPrint(
        'VideoExportWithConfig end ERROR config=$effectiveConfig error=$lastNativeError',
      );
    }
    return (null, lastNativeError);
  }

  static Future<File?> _runConfigExportAttempt({
    required VideoEditorComposition composition,
    required List<Map<String, dynamic>> serializedSegments,
    required NativeExportConfig config,
    String? overlayPngPath,
    String foregroundPhase = 'exporting',
    required int trimStartMs,
    required int trimEndMs,
    required int totalDurationMs,
    required String clientExportId,
    required int clientAttemptIndex,
    void Function(Object sessionId)? onSessionStarted,
    void Function(double progress)? onProgress,
    void Function(String?)? nativeErrorOut,
  }) async {
    final segment = composition.primarySegment;
    if (segment == null) {
      nativeErrorOut?.call('No segments available');
      return null;
    }
    final videoPath = segment.videoPath;
    if (videoPath.isEmpty) return null;

    final allowedInputRoots = await _allowedMediaInputRoots();
    if (allowedInputRoots.isEmpty) {
      nativeErrorOut?.call('E_PATH|Media input roots unavailable');
      return null;
    }
    Future<String?> sanitizePath(
      String path,
      String label, {
      required Set<String> allowedExt,
    }) async {
      final safe = await _validateMediaInputPath(
        path,
        allowedRoots: allowedInputRoots,
        allowedExtensions: allowedExt,
      );
      if (safe == null) {
        nativeErrorOut?.call('E_PATH|Invalid $label path');
        return null;
      }
      return safe;
    }

    final safeVideoPath = await sanitizePath(
      videoPath,
      'video',
      allowedExt: _kAllowedVideoExtensions,
    );
    if (safeVideoPath == null) return null;
    final safeSegments = <Map<String, dynamic>>[];
    for (final segmentMap in serializedSegments) {
      final rawSegmentPath = (segmentMap[_kVideoPath] as String?) ?? '';
      final safeSegmentPath = await sanitizePath(
        rawSegmentPath,
        'segment video',
        allowedExt: _kAllowedVideoExtensions,
      );
      if (safeSegmentPath == null) return null;
      safeSegments.add(<String, dynamic>{
        _kVideoPath: safeSegmentPath,
        _kTrimStartMs: segmentMap[_kTrimStartMs],
        _kTrimEndMs: segmentMap[_kTrimEndMs],
      });
    }

    Directory dir;
    try {
      dir = await getTemporaryDirectory();
    } catch (e) {
      nativeErrorOut?.call('Temporary directory unavailable: $e');
      return null;
    }
    final outputPath =
        '${dir.path}/video_editor_export_${DateTime.now().millisecondsSinceEpoch}.mp4';

    final args = <String, dynamic>{
      _kSegments: safeSegments,
      _kVideoPath: safeVideoPath,
      _kTrimStartMs: trimStartMs,
      _kTrimEndMs: trimEndMs,
      _kOutputPath: outputPath,
      _kForegroundPhase: foregroundPhase,
      _kBrightness: clampBrightness(composition.brightness),
      _kContrast: clampContrast(composition.contrast),
      _kFilterId: composition.filterId,
      _kFilterMatrix: buildCanonicalColorMatrix(
        filterId: composition.filterId,
        brightness: composition.brightness,
        contrast: composition.contrast,
      ),
      _kMuteOriginal: composition.muteOriginal,
      _kMuteMusic: composition.muteMusic,
      _kMuteVoiceover: composition.muteVoiceover,
      _kClientExportId: clientExportId,
      _kClientAttemptIndex: clientAttemptIndex,
      ...config.toChannelArgs(),
    };
    if (overlayPngPath != null && overlayPngPath.isNotEmpty) {
      final safeOverlayPath = await sanitizePath(
        overlayPngPath,
        'overlay',
        allowedExt: _kAllowedOverlayExtensions,
      );
      if (safeOverlayPath == null) return null;
      args[_kOverlayPath] = safeOverlayPath;
    }
    if (composition.audioTracks.isNotEmpty) {
      final safeAudioTracks = <Map<String, dynamic>>[];
      for (final track in composition.audioTracks) {
        final safeTrackPath = await sanitizePath(
          track.path,
          'audio track',
          allowedExt: _kAllowedAudioExtensions,
        );
        if (safeTrackPath == null) return null;
        safeAudioTracks.add(<String, dynamic>{
          'path': safeTrackPath,
          'startMs': track.startTime.inMilliseconds,
          'endMs': track.endTime.inMilliseconds,
          'muted': track.muted,
          'vol': 1.0,
        });
      }
      args[_kAudioTracks] = safeAudioTracks;
    }
    if (composition.musicPath != null && composition.musicPath!.isNotEmpty) {
      final safeMusicPath = await sanitizePath(
        composition.musicPath!,
        'music',
        allowedExt: _kAllowedAudioExtensions,
      );
      if (safeMusicPath == null) return null;
      args[_kMusicPath] = safeMusicPath;
    }
    if (composition.voiceoverPath != null &&
        composition.voiceoverPath!.isNotEmpty) {
      final safeVoicePath = await sanitizePath(
        composition.voiceoverPath!,
        'voice',
        allowedExt: _kAllowedAudioExtensions,
      );
      if (safeVoicePath == null) return null;
      args[_kVoicePath] = safeVoicePath;
    }

    final startTime = DateTime.now();
    if (kDebugMode) {
      debugPrint(
        'VideoExportWithConfig: start config=$config durationMs=$totalDurationMs '
        'segments=${serializedSegments.length}',
      );
    }

    final completer = Completer<File?>();
    StreamSubscription<dynamic>? progressSub;

    void complete(File? file, [String? error]) {
      if (!completer.isCompleted) {
        if (error != null) nativeErrorOut?.call(error);
        progressSub?.cancel();
        completer.complete(file);
      }
    }

    progressSub = _eventChannel.receiveBroadcastStream().listen(
      (dynamic event) {
        if (event is! Map) return;
        final map = Map<String, dynamic>.from(event);
        if (map['type'] == 'telemetry') {
          unawaited(_recordFailureCluster(map));
          unawaited(_recordNonFatalExportTelemetry(map));
          if (kDebugMode) {
            final stage = map['stage'];
            final status = map['status'];
            final code = map['code'];
            final profile = map['profile'];
            debugPrint(
              'VideoExportWithConfig telemetry: stage=$stage status=$status code=$code profile=$profile',
            );
          }
          return;
        }
        if (map[_kPath] != null) {
          final p = map[_kPath] as String?;
          if (kDebugMode) {
            final elapsed = DateTime.now().difference(startTime).inMilliseconds;
            debugPrint('VideoExportWithConfig: done in ${elapsed}ms');
          }
          complete(p != null && p.isNotEmpty ? File(p) : null);
        } else if (map[_kError] != null) {
          final err = _normalizeNativeError(map[_kError]);
          if (kDebugMode) debugPrint('VideoExportWithConfig: error $err');
          complete(null, err);
        } else if (map[_kCancelled] == true) {
          if (kDebugMode) debugPrint('VideoExportWithConfig: cancelled');
          complete(null, 'E_CANCELLED|cancelled');
        } else if (map[_kProgress] != null) {
          final v = map[_kProgress];
          if (v is num) {
            onProgress?.call(v.toDouble().clamp(0.0, 1.0));
          }
        }
      },
      onError: (_) => complete(null),
      onDone: () {
        if (!completer.isCompleted) complete(null);
      },
      cancelOnError: true,
    );

    try {
      final result = await _methodChannel.invokeMethod<Map<dynamic, dynamic>>(
        'export',
        args,
      );
      final map = result != null ? Map<String, dynamic>.from(result) : null;
      if (map == null) {
        complete(null);
        return completer.future;
      }
      if (map[_kPath] != null) {
        final p = map[_kPath] as String?;
        complete(p != null && p.isNotEmpty ? File(p) : null);
        return completer.future;
      }
      if (map[_kError] != null) {
        final err = _normalizeNativeError(map[_kError]);
        if (kDebugMode) debugPrint('VideoExportWithConfig: error $err');
        complete(null, err);
        return completer.future;
      }
      if (map[_kStarted] == true && map[_kSessionId] != null) {
        onSessionStarted?.call(map[_kSessionId]!);
        return completer.future.timeout(
          _exportTimeout,
          onTimeout: () {
            progressSub?.cancel();
            nativeErrorOut?.call('Export timed out');
            return null;
          },
        );
      }
      complete(null);
    } on PlatformException catch (e) {
      complete(null, e.message);
    } catch (_) {
      complete(null);
    }
    return completer.future;
  }

  /// Deletes export temp files (video_editor_export_*.mp4) in the app temp directory
  /// that are older than [maxAge]. Call periodically to avoid disk buildup (e.g. on app start).
  static Future<int> clearStaleExportTempFiles({
    Duration maxAge = const Duration(hours: 1),
  }) async {
    if (kIsWeb) return 0;
    try {
      final dir = await getTemporaryDirectory();
      final files = dir.listSync().whereType<File>().where((f) {
        final name = f.uri.pathSegments.last;
        return name.startsWith('video_editor_export_') && name.endsWith('.mp4');
      });
      final cutoff = DateTime.now().subtract(maxAge);
      var deleted = 0;
      for (final f in files) {
        if (f.lastModifiedSync().isBefore(cutoff)) {
          try {
            await f.delete();
            deleted++;
          } catch (_) {}
        }
      }
      return deleted;
    } catch (_) {
      return 0;
    }
  }

  /// Cancels an in-progress export. [sessionId] is the token from [onSessionStarted].
  static Future<void> cancelExport(Object sessionId) async {
    if (kIsWeb) return;
    try {
      await _methodChannel.invokeMethod('cancelExport', {
        'sessionId': sessionId,
      });
    } on PlatformException catch (_) {
      // Ignore
    } catch (_) {}
  }

  /// Reads the source video duration through the same native channel used for
  /// export. This keeps compression callers from depending on editor packages
  /// just to build a valid full-length segment.
  static Future<int?> getVideoDurationMs(String videoPath) async {
    if (kIsWeb) return null;
    final allowedInputRoots = await _allowedMediaInputRoots();
    if (allowedInputRoots.isEmpty) return null;
    final safeVideoPath = await _validateMediaInputPath(
      videoPath,
      allowedRoots: allowedInputRoots,
      allowedExtensions: _kAllowedVideoExtensions,
    );
    if (safeVideoPath == null) return null;

    try {
      final result = await _methodChannel.invokeMethod<Map<dynamic, dynamic>>(
        'getVideoDuration',
        <String, dynamic>{_kVideoPath: safeVideoPath},
      );
      if (result == null) return null;
      final map = Map<String, dynamic>.from(result);
      if (map[_kError] != null) return null;
      final duration = map['durationMs'];
      if (duration is num && duration > 0) return duration.round();
      return null;
    } catch (_) {
      return null;
    }
  }

  /// Extracts a single frame at [timeMs] (milliseconds) and writes a JPEG to [outputPath].
  /// Same pipeline as export (scale+pad 1080×1920, optional overlay, brightness/contrast).
  /// Returns the output file on success, null on failure or unsupported platform.
  static Future<File?> extractFrameAtTime({
    required String videoPath,
    required int timeMs,
    String? overlayPath,
    String? filterId,
    double brightness = 0,
    double contrast = 1.0,
    required String outputPath,
  }) async {
    if (kIsWeb) return null;
    try {
      final allowedRoots = await _allowedMediaInputRoots();
      final safeVideoPath = await _validateMediaInputPath(
        videoPath,
        allowedRoots: allowedRoots,
        allowedExtensions: _kAllowedVideoExtensions,
      );
      final safeOutputPath = await _validateMediaOutputPath(
        outputPath,
        allowedRoots: allowedRoots,
        allowedExtensions: _kAllowedThumbnailExtensions,
      );
      if (safeVideoPath == null || safeOutputPath == null) return null;

      String? safeOverlayPath;
      if (overlayPath != null && overlayPath.isNotEmpty) {
        safeOverlayPath = await _validateMediaInputPath(
          overlayPath,
          allowedRoots: allowedRoots,
          allowedExtensions: _kAllowedOverlayExtensions,
        );
        if (safeOverlayPath == null) return null;
      }

      final args = <String, dynamic>{
        _kVideoPath: safeVideoPath,
        _kTimeMs: timeMs,
        _kOutputPath: safeOutputPath,
        _kBrightness: clampBrightness(brightness),
        _kContrast: clampContrast(contrast),
        _kFilterId: filterId,
        _kFilterMatrix: buildCanonicalColorMatrix(
          filterId: filterId,
          brightness: brightness,
          contrast: contrast,
        ),
      };
      if (safeOverlayPath != null) {
        args[_kOverlayPath] = safeOverlayPath;
      }
      final result = await _methodChannel.invokeMethod<Map<dynamic, dynamic>>(
        'extractFrameAtTime',
        args,
      );
      final map = result != null ? Map<String, dynamic>.from(result) : null;
      if (map == null || map[_kError] != null) return null;
      final p = map[_kPath] as String?;
      return p != null && p.isNotEmpty ? File(p) : null;
    } on PlatformException catch (_) {
      return null;
    } catch (_) {
      return null;
    }
  }

  /// Extracts a lightweight thumbnail at [timeMs] (milliseconds) and writes a JPEG to [outputPath].
  /// Optimized for speed and variable dimensions.
  /// Returns the output file path on success, null on failure.
  static Future<String?> extractThumbnail({
    required String videoPath,
    required String outputPath,
    required int timeMs,
    String? filterId,
    double brightness = 0,
    double contrast = 1.0,
    int quality = 75,
    int maxHeight = 0,
    int maxWidth = 0,
  }) async {
    if (kIsWeb) return null;
    try {
      final allowedRoots = await _allowedMediaInputRoots();
      final safeVideoPath = await _validateMediaInputPath(
        videoPath,
        allowedRoots: allowedRoots,
        allowedExtensions: _kAllowedVideoExtensions,
      );
      final safeOutputPath = await _validateMediaOutputPath(
        outputPath,
        allowedRoots: allowedRoots,
        allowedExtensions: _kAllowedThumbnailExtensions,
      );
      if (safeVideoPath == null || safeOutputPath == null) return null;

      final hasColorAdjustments =
          (filterId != null && filterId != 'none') ||
          brightness != 0 ||
          (contrast != 0 && contrast != 1);
      final args = <String, dynamic>{
        _kVideoPath: safeVideoPath,
        _kOutputPath: safeOutputPath,
        'timeMs': timeMs,
        'quality': quality.clamp(1, 100).toInt(),
        'maxHeight': maxHeight > 0 ? maxHeight : 0,
        'maxWidth': maxWidth > 0 ? maxWidth : 0,
      };
      if (hasColorAdjustments) {
        args[_kBrightness] = clampBrightness(brightness);
        args[_kContrast] = clampContrast(contrast);
        args[_kFilterId] = filterId;
        args[_kFilterMatrix] = buildCanonicalColorMatrix(
          filterId: filterId,
          brightness: brightness,
          contrast: contrast,
        );
      }
      final result = await _methodChannel.invokeMethod<Map<dynamic, dynamic>>(
        'extractThumbnail',
        args,
      );
      if (result == null) return null;
      final map = Map<String, dynamic>.from(result);
      if (map[_kError] != null) return null;
      return map[_kPath] as String?;
    } catch (_) {
      return null;
    }
  }

  /// Batch-extract lightweight thumbnails using a single native retriever open.
  ///
  /// Each request in [requests] is a map with keys:
  ///   - `outputPath` (String, required)
  ///   - `timeMs` (int, required)
  ///   - `quality` (int, default 75)
  ///   - `maxWidth` (int, default 0 = source width)
  ///   - `maxHeight` (int, default 0 = source height)
  ///
  /// Returns the list of output paths that were successfully written.
  /// This is significantly faster than calling [extractThumbnail] in a loop.
  static Future<List<String>> batchExtractThumbnails({
    required String videoPath,
    required List<Map<String, dynamic>> requests,
  }) async {
    if (kIsWeb || requests.isEmpty) return [];
    try {
      final allowedRoots = await _allowedMediaInputRoots();
      final safeVideoPath = await _validateMediaInputPath(
        videoPath,
        allowedRoots: allowedRoots,
        allowedExtensions: _kAllowedVideoExtensions,
      );
      if (safeVideoPath == null) return [];

      final safeRequests = <Map<String, dynamic>>[];
      for (final request in requests) {
        final rawOutputPath = request['outputPath']?.toString() ?? '';
        final safeOutputPath = await _validateMediaOutputPath(
          rawOutputPath,
          allowedRoots: allowedRoots,
          allowedExtensions: _kAllowedThumbnailExtensions,
        );
        if (safeOutputPath == null) continue;
        final timeMs = request['timeMs'];
        final quality = request['quality'];
        final maxWidth = request['maxWidth'];
        final maxHeight = request['maxHeight'];
        safeRequests.add(<String, dynamic>{
          'outputPath': safeOutputPath,
          'timeMs': timeMs is num ? timeMs.round() : 0,
          'quality': quality is num ? quality.clamp(1, 100).round() : 75,
          'maxWidth': maxWidth is num && maxWidth > 0 ? maxWidth.round() : 0,
          'maxHeight': maxHeight is num && maxHeight > 0
              ? maxHeight.round()
              : 0,
        });
      }
      if (safeRequests.isEmpty) return [];

      final result = await _methodChannel.invokeMethod<Map<dynamic, dynamic>>(
        'batchExtractThumbnails',
        <String, dynamic>{_kVideoPath: safeVideoPath, 'requests': safeRequests},
      );
      if (result == null) return [];
      final map = Map<String, dynamic>.from(result);
      if (map[_kError] != null) return [];
      final paths = map['paths'];
      if (paths is List) {
        return paths.cast<String>().toList();
      }
      return [];
    } catch (_) {
      return [];
    }
  }
}
