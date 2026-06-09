import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

enum NativeSelfieCaptureMode {
  parallelMlkit,
  precheckOnlyBackendValidation,
  unsupported,
}

extension NativeSelfieCaptureModeWire on NativeSelfieCaptureMode {
  String get wireValue {
    return switch (this) {
      NativeSelfieCaptureMode.parallelMlkit => 'parallel_mlkit',
      NativeSelfieCaptureMode.precheckOnlyBackendValidation =>
        'precheck_only_backend_validation',
      NativeSelfieCaptureMode.unsupported => 'unsupported',
    };
  }

  static NativeSelfieCaptureMode fromWire(String? value) {
    return switch (value) {
      'parallel_mlkit' => NativeSelfieCaptureMode.parallelMlkit,
      'precheck_only_backend_validation' =>
        NativeSelfieCaptureMode.precheckOnlyBackendValidation,
      _ => NativeSelfieCaptureMode.unsupported,
    };
  }
}

enum NativeSelfieCaptureEventType {
  capability,
  frameTelemetry,
  recordingStarted,
  recordingCompleted,
  recordingFailed,
  captureModeChanged,
  error,
}

class NativeSelfieCaptureCapability {
  const NativeSelfieCaptureCapability({
    required this.mode,
    required this.qualityProfile,
    required this.parallelMlkitSupported,
    required this.detectorProvider,
    this.fallbackReason,
  });

  final NativeSelfieCaptureMode mode;
  final String qualityProfile;
  final bool parallelMlkitSupported;
  final String detectorProvider;
  final String? fallbackReason;

  factory NativeSelfieCaptureCapability.fromMap(Map<Object?, Object?> map) {
    final mode = NativeSelfieCaptureModeWire.fromWire(map['mode'] as String?);
    return NativeSelfieCaptureCapability(
      mode: mode,
      qualityProfile: (map['qualityProfile'] as String?) ?? 'unknown',
      parallelMlkitSupported:
          (map['parallelMlkitSupported'] as bool?) ??
          mode == NativeSelfieCaptureMode.parallelMlkit,
      detectorProvider: (map['detectorProvider'] as String?) ?? 'unknown',
      fallbackReason: map['fallbackReason'] as String?,
    );
  }

  Map<String, Object?> toJson() {
    return <String, Object?>{
      'capture_mode': mode.wireValue,
      'capture_quality_profile': qualityProfile,
      'parallel_mlkit_supported': parallelMlkitSupported,
      'detector_provider': detectorProvider,
      'fallback_reason': fallbackReason,
    };
  }
}

class NativeSelfieFrameTelemetry {
  const NativeSelfieFrameTelemetry({
    required this.phase,
    required this.tMs,
    required this.faceCount,
    required this.faceWidthRatio,
    required this.centerOffsetX,
    required this.centerOffsetY,
    required this.yaw,
    required this.pitch,
    required this.roll,
    required this.detectorProvider,
    this.leftEyeOpenProbability,
    this.rightEyeOpenProbability,
  });

  final String phase;
  final int tMs;
  final int faceCount;
  final double faceWidthRatio;
  final double centerOffsetX;
  final double centerOffsetY;
  final double yaw;
  final double pitch;
  final double roll;
  final String detectorProvider;
  final double? leftEyeOpenProbability;
  final double? rightEyeOpenProbability;

  factory NativeSelfieFrameTelemetry.fromMap(Map<Object?, Object?> map) {
    return NativeSelfieFrameTelemetry(
      phase: (map['phase'] as String?) ?? 'precheck',
      tMs: _asInt(map['tMs']),
      faceCount: _asInt(map['faceCount']),
      faceWidthRatio: _asDouble(map['faceWidthRatio']),
      centerOffsetX: _asDouble(map['centerOffsetX']),
      centerOffsetY: _asDouble(map['centerOffsetY']),
      yaw: _asDouble(map['yaw']),
      pitch: _asDouble(map['pitch']),
      roll: _asDouble(map['roll']),
      detectorProvider: (map['detectorProvider'] as String?) ?? 'unknown',
      leftEyeOpenProbability: _asNullableDouble(map['leftEyeOpenProbability']),
      rightEyeOpenProbability: _asNullableDouble(
        map['rightEyeOpenProbability'],
      ),
    );
  }

  Map<String, Object?> toJson({String? instruction}) {
    return <String, Object?>{
      'phase': phase,
      't_ms': tMs,
      'face_count': faceCount,
      'face_width_ratio': _round(faceWidthRatio),
      'center_offset_x': _round(centerOffsetX),
      'center_offset_y': _round(centerOffsetY),
      'yaw': _round(yaw),
      'pitch': _round(pitch),
      'roll': _round(roll),
      'detector_provider': detectorProvider,
      'left_eye_open_probability': leftEyeOpenProbability == null
          ? null
          : _round(leftEyeOpenProbability!),
      'right_eye_open_probability': rightEyeOpenProbability == null
          ? null
          : _round(rightEyeOpenProbability!),
      ...?instruction == null
          ? null
          : <String, Object?>{'instruction': instruction},
    };
  }
}

class NativeSelfieRecordingResult {
  const NativeSelfieRecordingResult({
    required this.videoPath,
    required this.stillPath,
    required this.startedAtUnix,
    required this.completedAtUnix,
    required this.capability,
  });

  final String videoPath;
  final String stillPath;
  final int startedAtUnix;
  final int completedAtUnix;
  final NativeSelfieCaptureCapability capability;

  factory NativeSelfieRecordingResult.fromMap(Map<Object?, Object?> map) {
    return NativeSelfieRecordingResult(
      videoPath: (map['videoPath'] as String?) ?? '',
      stillPath: (map['stillPath'] as String?) ?? '',
      startedAtUnix: _asInt(map['startedAtUnix']),
      completedAtUnix: _asInt(map['completedAtUnix']),
      capability: NativeSelfieCaptureCapability.fromMap(map),
    );
  }
}

class NativeSelfieCaptureEvent {
  const NativeSelfieCaptureEvent({
    required this.type,
    this.capability,
    this.telemetry,
    this.recordingResult,
    this.message,
  });

  final NativeSelfieCaptureEventType type;
  final NativeSelfieCaptureCapability? capability;
  final NativeSelfieFrameTelemetry? telemetry;
  final NativeSelfieRecordingResult? recordingResult;
  final String? message;

  factory NativeSelfieCaptureEvent.fromMap(Map<Object?, Object?> map) {
    final type = map['type'] as String?;
    return switch (type) {
      'capability' => NativeSelfieCaptureEvent(
        type: NativeSelfieCaptureEventType.capability,
        capability: NativeSelfieCaptureCapability.fromMap(map),
      ),
      'frameTelemetry' => NativeSelfieCaptureEvent(
        type: NativeSelfieCaptureEventType.frameTelemetry,
        telemetry: NativeSelfieFrameTelemetry.fromMap(map),
      ),
      'recordingStarted' => const NativeSelfieCaptureEvent(
        type: NativeSelfieCaptureEventType.recordingStarted,
      ),
      'recordingCompleted' => NativeSelfieCaptureEvent(
        type: NativeSelfieCaptureEventType.recordingCompleted,
        recordingResult: NativeSelfieRecordingResult.fromMap(map),
      ),
      'recordingFailed' => NativeSelfieCaptureEvent(
        type: NativeSelfieCaptureEventType.recordingFailed,
        message: map['message'] as String?,
      ),
      'captureModeChanged' => NativeSelfieCaptureEvent(
        type: NativeSelfieCaptureEventType.captureModeChanged,
        capability: NativeSelfieCaptureCapability.fromMap(map),
      ),
      _ => NativeSelfieCaptureEvent(
        type: NativeSelfieCaptureEventType.error,
        message: map['message'] as String?,
      ),
    };
  }
}

class NativeSelfieCaptureController {
  NativeSelfieCaptureController();

  static const String viewType = 'com.neosenth.vihi/selfie_capture_preview';
  static const MethodChannel _methodChannel = MethodChannel(
    'com.neosenth.vihi/selfie_capture',
  );
  static const EventChannel _eventChannel = EventChannel(
    'com.neosenth.vihi/selfie_capture_events',
  );

  int? _viewId;
  Completer<void> _readyCompleter = Completer<void>();

  bool get isReady => _viewId != null;

  Future<void> get ready {
    if (isReady) return Future<void>.value();
    return _readyCompleter.future;
  }

  Stream<NativeSelfieCaptureEvent> get events {
    return _eventChannel
        .receiveBroadcastStream()
        .where((event) {
          if (event is! Map) return false;
          final viewId = _viewId;
          if (viewId == null) return false;
          return event['viewId'] == viewId;
        })
        .map((event) {
          return NativeSelfieCaptureEvent.fromMap(
            Map<Object?, Object?>.from(event as Map),
          );
        });
  }

  void attachView(int viewId) {
    _viewId = viewId;
    if (!_readyCompleter.isCompleted) {
      _readyCompleter.complete();
    }
  }

  void detachView(int viewId) {
    if (_viewId != viewId) return;
    _viewId = null;
    if (_readyCompleter.isCompleted) {
      _readyCompleter = Completer<void>();
    }
  }

  Future<NativeSelfieCaptureCapability> initialize() async {
    await ready;
    final result = await _invoke('initialize');
    return NativeSelfieCaptureCapability.fromMap(result);
  }

  Future<void> startPreview() => _invokeVoid('startPreview');

  Future<void> startPrecheck() => _invokeVoid('startPrecheck');

  Future<void> startRecording({required int durationSeconds}) {
    return _invokeVoid('startRecording', <String, Object?>{
      'durationSeconds': durationSeconds,
    });
  }

  Future<void> stopRecording() async {
    final viewId = _viewId;
    if (viewId == null) return;
    try {
      await _invokeVoid('stopRecording');
    } on PlatformException catch (error) {
      if (error.code != 'SELFIE_VIEW_MISSING') rethrow;
      detachView(viewId);
    }
  }

  Future<void> dispose() async {
    final viewId = _viewId;
    if (viewId == null) return;
    try {
      await _invokeVoid('dispose');
    } on PlatformException catch (error) {
      if (error.code != 'SELFIE_VIEW_MISSING') rethrow;
    } finally {
      detachView(viewId);
    }
  }

  Future<Map<Object?, Object?>> _invoke(
    String method, [
    Map<String, Object?> args = const <String, Object?>{},
  ]) async {
    final viewId = _viewId;
    if (viewId == null) {
      throw StateError('Native selfie preview is not ready yet.');
    }
    try {
      final result = await _methodChannel.invokeMapMethod<Object?, Object?>(
        method,
        <String, Object?>{'viewId': viewId, ...args},
      );
      return result ?? <Object?, Object?>{};
    } on PlatformException catch (error) {
      if (error.code == 'SELFIE_VIEW_MISSING') {
        detachView(viewId);
      }
      rethrow;
    }
  }

  Future<void> _invokeVoid(
    String method, [
    Map<String, Object?> args = const <String, Object?>{},
  ]) async {
    await _invoke(method, args);
  }
}

class NativeSelfieCapturePreview extends StatefulWidget {
  const NativeSelfieCapturePreview({super.key, required this.controller});

  final NativeSelfieCaptureController controller;

  @override
  State<NativeSelfieCapturePreview> createState() =>
      _NativeSelfieCapturePreviewState();
}

class _NativeSelfieCapturePreviewState
    extends State<NativeSelfieCapturePreview> {
  int? _attachedViewId;

  @override
  void didUpdateWidget(covariant NativeSelfieCapturePreview oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller == widget.controller) return;
    final viewId = _attachedViewId;
    if (viewId != null) {
      oldWidget.controller.detachView(viewId);
      widget.controller.attachView(viewId);
    }
  }

  @override
  void dispose() {
    final viewId = _attachedViewId;
    if (viewId != null) {
      widget.controller.detachView(viewId);
    }
    super.dispose();
  }

  void _handlePlatformViewCreated(int viewId) {
    _attachedViewId = viewId;
    widget.controller.attachView(viewId);
  }

  @override
  Widget build(BuildContext context) {
    if (kIsWeb) return const SizedBox.shrink();
    if (Platform.isAndroid) {
      return AndroidView(
        viewType: NativeSelfieCaptureController.viewType,
        creationParamsCodec: const StandardMessageCodec(),
        onPlatformViewCreated: _handlePlatformViewCreated,
      );
    }
    if (Platform.isIOS) {
      return UiKitView(
        viewType: NativeSelfieCaptureController.viewType,
        creationParamsCodec: const StandardMessageCodec(),
        onPlatformViewCreated: _handlePlatformViewCreated,
      );
    }
    return const SizedBox.shrink();
  }
}

int _asInt(Object? value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  return 0;
}

double _asDouble(Object? value) {
  if (value is num) return value.toDouble();
  return 0;
}

double? _asNullableDouble(Object? value) {
  if (value is num) return value.toDouble();
  return null;
}

double _round(double value) => double.parse(value.toStringAsFixed(4));
