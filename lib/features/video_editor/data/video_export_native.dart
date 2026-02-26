import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart' show debugPrint, kDebugMode, kIsWeb;
import 'package:flutter/services.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../domain/video_editor_composition.dart';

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
const String _kAudioTracks = 'audioTracks'; // New key for multi-audio
const String _kErrorCode = 'code';
const String _kErrorMessage = 'message';
const String _kExportProfile = 'exportProfile';
const String _kFilterId = 'filterId';
const String _kFilterMatrix = 'filterMatrix';
const String _kClientExportId = 'clientExportId';
const String _kClientAttemptIndex = 'clientAttemptIndex';

enum ExportQualityProfile {
  ultra, // 1080p target
  balanced, // 720p target
  safe, // 540p target
}

/// Native-only video export. No FFmpeg. Uses platform channel to Android/iOS.
/// On Web or when channel is unavailable, returns null.
class VideoExportNative {
  static const _methodChannel = MethodChannel(_kVideoExportChannel);
  static const _eventChannel = EventChannel(_kVideoExportProgressChannel);

  /// Max wall-clock time for a single export attempt (long videos).
  static const Duration _exportTimeout = Duration(minutes: 10);

  /// Retry up to 2 times (3 attempts total) for transient failures.
  static const int _maxRetries = 2;
  static const String _kPreferredProfileKey = 'video_export.preferred_profile';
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

  /// Exports [composition] to a video file using native APIs.
  /// [overlayPngPath] is the rasterized overlay (null if no layers).
  /// [onSessionStarted] is called with an opaque session token for cancellation.
  /// [onProgress] is called with 0..1 during encode (from EventChannel).
  /// Returns (file, null) on success or (null, nativeError) on failure.
  /// Applies timeout, bounded retries for transient failures. Use [mapExportError] for user-facing messages.
  static Future<(File?, String?)> export(
    VideoEditorComposition composition, {
    String? overlayPngPath,
    void Function(Object sessionId)? onSessionStarted,
    void Function(double progress)? onProgress,
  }) async {
    if (kIsWeb) return (null, null);

    if (composition.segments.isEmpty) return (null, null);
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

    final preferredProfile = await _loadPreferredProfile();
    final clientExportId =
        DateTime.now().microsecondsSinceEpoch.toRadixString(36);
    final attemptProfiles = _profilesForStart(
      preferredProfile,
    ).take(_maxRetries + 1).toList(growable: false);

    String? lastNativeError;
    for (var attempt = 0; attempt < attemptProfiles.length; attempt++) {
      final profile = attemptProfiles[attempt];
      if (kDebugMode && attempt > 0) {
        debugPrint(
          'VideoExport: retry attempt ${attempt + 1}/${attemptProfiles.length} '
          'profile=${profile.name} preferred=${preferredProfile.name}',
        );
      }
      final result = await _runExportAttempt(
        composition: composition,
        serializedSegments: serializedSegments,
        profile: profile,
        overlayPngPath: overlayPngPath,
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
            'VideoExport end OK profile=${profile.name} preferredBefore=${preferredProfile.name} '
            'segments=${serializedSegments.length} durationMs=$totalDurationMs sizeBytes=$size path=${result.path}',
          );
        }
        if (profile != preferredProfile) {
          await _storePreferredProfile(profile);
        }
        return (result, null);
      }
      if (attempt < attemptProfiles.length - 1 &&
          (lastNativeError == null || _isRetriableError(lastNativeError!))) {
        continue;
      }
      break;
    }
    if (kDebugMode) {
      debugPrint(
        'VideoExport end ERROR preferredStart=${preferredProfile.name} '
        'attempts=${attemptProfiles.map((p) => p.name).join(",")} error=$lastNativeError',
      );
    }
    return (null, lastNativeError);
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

  static List<ExportQualityProfile> _profilesForStart(
    ExportQualityProfile start,
  ) {
    switch (start) {
      case ExportQualityProfile.safe:
        return const [ExportQualityProfile.safe];
      case ExportQualityProfile.balanced:
        return const [ExportQualityProfile.balanced, ExportQualityProfile.safe];
      case ExportQualityProfile.ultra:
        return const [
          ExportQualityProfile.ultra,
          ExportQualityProfile.balanced,
          ExportQualityProfile.safe,
        ];
    }
  }

  static Future<ExportQualityProfile> _loadPreferredProfile() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_kPreferredProfileKey);
      return ExportQualityProfile.values.firstWhere(
        (p) => p.name == raw,
        orElse: () => ExportQualityProfile.ultra,
      );
    } catch (_) {
      return ExportQualityProfile.ultra;
    }
  }

  static Future<void> _storePreferredProfile(
    ExportQualityProfile profile,
  ) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_kPreferredProfileKey, profile.name);
    } catch (_) {
      // Ignore persistence failures; export flow should continue.
    }
  }

  static Future<File?> _runExportAttempt({
    required VideoEditorComposition composition,
    required List<Map<String, dynamic>> serializedSegments,
    required ExportQualityProfile profile,
    String? overlayPngPath,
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
    if (videoPath.isEmpty) {
      return null;
    }
    final startTime = DateTime.now();
    if (kDebugMode) {
      final platform = Platform.isAndroid
          ? 'android'
          : (Platform.isIOS ? 'ios' : 'unknown');
      final uniqueSources = serializedSegments
          .map((s) => s[_kVideoPath] as String)
          .toSet()
          .length;
      debugPrint(
        'VideoExport: start platform=$platform durationMs=$totalDurationMs '
        'segments=${serializedSegments.length} sources=$uniqueSources',
      );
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
      _kSegments: serializedSegments,
      _kVideoPath: videoPath,
      _kTrimStartMs: trimStartMs,
      _kTrimEndMs: trimEndMs,
      _kOutputPath: outputPath,
      _kBrightness: composition.brightness,
      _kContrast: composition.contrast == 0 ? 1.0 : composition.contrast,
      _kFilterId: composition.filterId,
      _kFilterMatrix: _filterMatrixFromId(composition.filterId),
      _kMuteOriginal: composition.muteOriginal,
      _kMuteMusic: composition.muteMusic,
      _kMuteVoiceover: composition.muteVoiceover,
      _kExportProfile: profile.name,
      _kClientExportId: clientExportId,
      _kClientAttemptIndex: clientAttemptIndex,
    };
    if (overlayPngPath != null && overlayPngPath.isNotEmpty) {
      args[_kOverlayPath] = overlayPngPath;
    }
    if (composition.audioTracks.isNotEmpty) {
      args[_kAudioTracks] = composition.audioTracks
          .map(
            (t) => <String, dynamic>{
              'path': t.path,
              'startMs': t.startTime.inMilliseconds,
              'endMs': t.endTime.inMilliseconds,
              'muted': t.muted,
              'vol': 1.0, // Future: per-track volume
            },
          )
          .toList(growable: false);
    }
    // Fallback/Legacy: pass music/voice separately if needed, though new native code will prefer audioTracks
    if (composition.musicPath != null && composition.musicPath!.isNotEmpty) {
      args[_kMusicPath] = composition.musicPath;
    }
    if (composition.voiceoverPath != null &&
        composition.voiceoverPath!.isNotEmpty) {
      args[_kVoicePath] = composition.voiceoverPath;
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

    double? lastLoggedProgress;
    void logProgress(double p) {
      if (!kDebugMode) return;
      if ((p >= 0.25 &&
              (lastLoggedProgress == null || lastLoggedProgress! < 0.25)) ||
          (p >= 0.5 &&
              (lastLoggedProgress == null || lastLoggedProgress! < 0.5)) ||
          (p >= 1.0 &&
              (lastLoggedProgress == null || lastLoggedProgress! < 1.0))) {
        lastLoggedProgress = p;
        debugPrint('VideoExport: progress ${(p * 100).round()}%');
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
              'VideoExport telemetry: stage=$stage status=$status code=$code profile=$profile payload=$map',
            );
          }
          return;
        }
        if (map[_kPath] != null) {
          final p = map[_kPath] as String?;
          if (kDebugMode) {
            final elapsed = DateTime.now().difference(startTime).inMilliseconds;
            debugPrint('VideoExport: done in ${elapsed}ms');
          }
          complete(p != null && p.isNotEmpty ? File(p) : null);
        } else if (map[_kError] != null) {
          final err = _normalizeNativeError(map[_kError]);
          if (kDebugMode) debugPrint('VideoExport: error $err');
          complete(null, err);
        } else if (map[_kCancelled] == true) {
          if (kDebugMode) debugPrint('VideoExport: cancelled');
          complete(null, 'E_CANCELLED|cancelled');
        } else if (map[_kProgress] != null) {
          final v = map[_kProgress];
          if (v is num) {
            final progress = v.toDouble().clamp(0.0, 1.0);
            logProgress(progress);
            onProgress?.call(progress);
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
        if (kDebugMode) debugPrint('VideoExport: error $err');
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

  static Future<void> _recordFailureCluster(Map<String, dynamic> telemetry) async {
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
      final strategy = telemetry['strategyId']?.toString().toLowerCase() ?? 'na';
      final subcode =
          telemetry['errorSubcode']?.toString().toLowerCase() ?? 'unknown';
      final clusterKey =
          '$manufacturer|$model|sdk$sdk|$profile|$strategy|$code|$subcode';
      final prefs = await SharedPreferences.getInstance();
      final key = '$_kFailureClusterPrefix$clusterKey';
      final next = (prefs.getInt(key) ?? 0) + 1;
      await prefs.setInt(key, next);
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
        StateError('Video export failed: $code strategy=$strategy reason=$reason'),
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

  static List<double>? _filterMatrixFromId(String? filterId) {
    if (filterId == null || filterId == 'none') return null;
    switch (filterId) {
      case 'vintage':
        return const <double>[
          0.9,
          0.05,
          0.05,
          0,
          20,
          0.05,
          0.9,
          0.05,
          0,
          20,
          0.05,
          0.05,
          0.9,
          0,
          20,
          0,
          0,
          0,
          1,
          0,
        ];
      case 'bw':
        return const <double>[
          0.2126,
          0.7152,
          0.0722,
          0,
          0,
          0.2126,
          0.7152,
          0.0722,
          0,
          0,
          0.2126,
          0.7152,
          0.0722,
          0,
          0,
          0,
          0,
          0,
          1,
          0,
        ];
      case 'vivid':
        return const <double>[
          1.2,
          0,
          0,
          0,
          0,
          0,
          1.2,
          0,
          0,
          0,
          0,
          0,
          1.2,
          0,
          0,
          0,
          0,
          0,
          1,
          0,
        ];
      case 'warm':
        return const <double>[
          1.1,
          0.05,
          0,
          0,
          0,
          0.05,
          1.0,
          0,
          0,
          0,
          0,
          0,
          0.9,
          0,
          0,
          0,
          0,
          0,
          1,
          0,
        ];
      case 'cool':
        return const <double>[
          0.9,
          0,
          0.05,
          0,
          0,
          0,
          1.0,
          0.05,
          0,
          0,
          0.05,
          0.05,
          1.1,
          0,
          0,
          0,
          0,
          0,
          1,
          0,
        ];
      default:
        return null;
    }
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

  /// Extracts a single frame at [timeMs] (milliseconds) and writes a JPEG to [outputPath].
  /// Same pipeline as export (scale+pad 1080×1920, optional overlay, brightness/contrast).
  /// Returns the output file on success, null on failure or unsupported platform.
  static Future<File?> extractFrameAtTime({
    required String videoPath,
    required int timeMs,
    String? overlayPath,
    double brightness = 0,
    double contrast = 1.0,
    required String outputPath,
  }) async {
    if (kIsWeb) return null;
    try {
      final args = <String, dynamic>{
        _kVideoPath: videoPath,
        _kTimeMs: timeMs,
        _kOutputPath: outputPath,
        _kBrightness: brightness,
        _kContrast: contrast,
      };
      if (overlayPath != null && overlayPath.isNotEmpty) {
        args[_kOverlayPath] = overlayPath;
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
    int quality = 75,
    int maxHeight = 0,
    int maxWidth = 0,
  }) async {
    if (kIsWeb) return null;
    try {
      final args = <String, dynamic>{
        _kVideoPath: videoPath,
        _kOutputPath: outputPath,
        'timeMs': timeMs,
        'quality': quality,
        'maxHeight': maxHeight,
        'maxWidth': maxWidth,
      };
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
}
