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
    final clientExportId = DateTime.now().microsecondsSinceEpoch.toRadixString(
      36,
    );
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
      final row = await appDatabaseSingleton.preferencesDao.getEntry(
        _kPreferredProfileKey,
      );
      final raw = row?.stringValue;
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
      await appDatabaseSingleton.preferencesDao.setString(
        _kPreferredProfileKey,
        profile.name,
      );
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

      // EXTRA WORKAROUND for special characters in native export
      final nativeSafePath = await _getSafeMediaInputPath(safeSegmentPath);

      safeSegments.add(<String, dynamic>{
        _kVideoPath: nativeSafePath,
        _kTrimStartMs: segmentMap[_kTrimStartMs],
        _kTrimEndMs: segmentMap[_kTrimEndMs],
      });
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
      _kSegments: safeSegments,
      _kVideoPath: safeVideoPath,
      _kTrimStartMs: trimStartMs,
      _kTrimEndMs: trimEndMs,
      _kOutputPath: outputPath,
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
      _kExportProfile: profile.name,
      _kClientExportId: clientExportId,
      _kClientAttemptIndex: clientAttemptIndex,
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
          'vol': 1.0, // Future: per-track volume
        });
      }
      args[_kAudioTracks] = safeAudioTracks;
    }
    // Fallback/Legacy: pass music/voice separately if needed, though new native code will prefer audioTracks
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

  /// Workaround for native URI parsing bugs (e.g. # or ? in filename).
  /// Returns a path to a temporary safe copy if needed.
  static Future<String> _getSafeMediaInputPath(String path) async {
    if (!path.contains('#') && !path.contains('?')) return path;
    try {
      final dir = await getTemporaryDirectory();
      final safeName =
          'native_safe_${path.hashCode.toUnsigned(32).toRadixString(16)}${p.extension(path)}';
      final safePath = p.join(dir.path, safeName);

      final safeLink = Link(safePath);
      if (!await safeLink.exists()) {
        debugPrint(
          'VideoExportNative: Creating instant safe link for native code: $safePath',
        );
        await safeLink.create(path);
      }
      return safePath;
    } catch (e) {
      debugPrint(
        'VideoExportNative: Safe link failed ($e), falling back to copy...',
      );
      // Fallback to copy only if link fails
      final dir = await getTemporaryDirectory();
      final safeName =
          'native_safe_copy_${path.hashCode.toUnsigned(32).toRadixString(16)}${p.extension(path)}';
      final safePath = p.join(dir.path, safeName);
      final safeFile = File(safePath);
      if (!await safeFile.exists()) {
        await File(path).copy(safePath);
      }
      return safePath;
    }
  }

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
    String? filterId,
    double brightness = 0,
    double contrast = 1.0,
    required String outputPath,
  }) async {
    if (kIsWeb) return null;
    try {
      final safeVideoPath = await _getSafeMediaInputPath(videoPath);
      final args = <String, dynamic>{
        _kVideoPath: safeVideoPath,
        _kTimeMs: timeMs,
        _kOutputPath: outputPath,
        _kBrightness: clampBrightness(brightness),
        _kContrast: clampContrast(contrast),
        _kFilterId: filterId,
        _kFilterMatrix: buildCanonicalColorMatrix(
          filterId: filterId,
          brightness: brightness,
          contrast: contrast,
        ),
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
      final pResult = map[_kPath] as String?;
      return pResult != null && pResult.isNotEmpty ? File(pResult) : null;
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

    // Use helper for path sanitization
    final safeVideoPath = await _getSafeMediaInputPath(videoPath);

    try {
      final hasColorAdjustments =
          (filterId != null && filterId != 'none') ||
          brightness != 0 ||
          (contrast != 0 && contrast != 1);
      final args = <String, dynamic>{
        _kVideoPath: safeVideoPath,
        _kOutputPath: outputPath,
        'timeMs': timeMs,
        'quality': quality,
        'maxHeight': maxHeight,
        'maxWidth': maxWidth,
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
      debugPrint(
        'VideoExportNative: extractThumbnail at $timeMs ms for $safeVideoPath',
      );
      final result = await _methodChannel.invokeMethod<Map<dynamic, dynamic>>(
        'extractThumbnail',
        args,
      );

      if (result == null) {
        debugPrint('VideoExportNative: extractThumbnail returned null result');
        return null;
      }
      final map = Map<String, dynamic>.from(result);
      if (map[_kError] != null) {
        debugPrint(
          'VideoExportNative: extractThumbnail native error: ${map[_kError]}',
        );
        return null;
      }
      return map[_kPath] as String?;
    } catch (e) {
      debugPrint('VideoExportNative.extractThumbnail error: $e');
      return null;
    }
  }
}
