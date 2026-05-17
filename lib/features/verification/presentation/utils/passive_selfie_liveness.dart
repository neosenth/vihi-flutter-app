enum PassiveSelfieInstruction {
  positionFace,
  moveCloser,
  moveFarther,
  centerFace,
  lookStraight,
  holdStill,
  blinkOnce,
  recording,
}

const double _minFaceWidthRatio = 0.18;
const double _maxFaceWidthRatio = 0.84;
const double _maxCenterOffsetX = 0.38;
const double _maxCenterOffsetY = 0.44;
const double _maxHeadAngleDegrees = 22;
const double _recordingMinFaceWidthRatio = 0.10;
const double _recordingMaxFaceWidthRatio = 1.35;
const double _recordingMaxCenterOffset = 0.92;
const double _recordingMaxHeadAngleDegrees = 55;
const int _minLocalPassSamples = 18;
const int _minMotionEvidenceSamples = 12;
const double _minOneFaceRatio = 0.90;
const double _minAcceptableFrameRatio = 0.75;
const double _minSubtlePoseRangeDegrees = 2.0;
const double _maxSubtlePoseRangeDegrees = 28.0;
const double _minUsefulPoseDeltaDegrees = 0.15;
const double _maxSmoothPoseDeltaDegrees = 7.5;
const double _largePoseJumpDegrees = 16.0;
const double _minUsefulFaceBoxDelta = 0.003;
const double _maxSmoothFaceBoxDelta = 0.14;
const double _largeCenterJump = 0.32;
const double _largeFaceWidthJump = 0.22;
const double _minSmoothMotionScore = 0.20;
const int _maxFrameJumpCount = 1;

class PassiveSelfieFrameSample {
  const PassiveSelfieFrameSample({
    required this.tMs,
    required this.faceCount,
    required this.faceWidthRatio,
    required this.centerOffsetX,
    required this.centerOffsetY,
    required this.yaw,
    required this.pitch,
    required this.roll,
    this.leftEyeOpenProbability,
    this.rightEyeOpenProbability,
  });

  final int tMs;
  final int faceCount;
  final double faceWidthRatio;
  final double centerOffsetX;
  final double centerOffsetY;
  final double yaw;
  final double pitch;
  final double roll;
  final double? leftEyeOpenProbability;
  final double? rightEyeOpenProbability;

  bool get acceptable => PassiveSelfieLivenessPolicy.isAcceptable(this);

  Map<String, Object?> toJson(PassiveSelfieInstruction instruction) {
    return <String, Object?>{
      't_ms': tMs,
      'face_count': faceCount,
      'face_width_ratio': _round(faceWidthRatio),
      'center_offset_x': _round(centerOffsetX),
      'center_offset_y': _round(centerOffsetY),
      'yaw': _round(yaw),
      'pitch': _round(pitch),
      'roll': _round(roll),
      'left_eye_open_probability': leftEyeOpenProbability == null
          ? null
          : _round(leftEyeOpenProbability!),
      'right_eye_open_probability': rightEyeOpenProbability == null
          ? null
          : _round(rightEyeOpenProbability!),
      'acceptable': acceptable,
      'instruction': instruction.name,
    };
  }
}

class PassiveSelfieCaptureSummary {
  const PassiveSelfieCaptureSummary({
    required this.sampleCount,
    required this.oneFaceRatio,
    required this.acceptableFrameRatio,
    required this.blinkCount,
    required this.passiveMotionScore,
    required this.poseMotionScore,
    required this.smoothMotionScore,
    required this.faceBoxMotionScore,
    required this.frameJumpCount,
    required this.hasSubtleHeadMotion,
  });

  final int sampleCount;
  final double oneFaceRatio;
  final double acceptableFrameRatio;
  final int blinkCount;
  final double passiveMotionScore;
  final double poseMotionScore;
  final double smoothMotionScore;
  final double faceBoxMotionScore;
  final int frameJumpCount;
  final bool hasSubtleHeadMotion;

  bool get hasFrameJumps => frameJumpCount > _maxFrameJumpCount;

  bool get hasPassiveEvidence => blinkCount > 0 || hasSubtleHeadMotion;

  bool get tooStatic => !hasPassiveEvidence;

  bool get isLocalPass =>
      sampleCount >= _minLocalPassSamples &&
      oneFaceRatio >= _minOneFaceRatio &&
      acceptableFrameRatio >= _minAcceptableFrameRatio &&
      hasPassiveEvidence &&
      !hasFrameJumps;

  Map<String, Object?> toJson() {
    return <String, Object?>{
      'sample_count': sampleCount,
      'one_face_ratio': _round(oneFaceRatio),
      'acceptable_frame_ratio': _round(acceptableFrameRatio),
      'blink_count': blinkCount,
      'passive_motion_score': _round(passiveMotionScore),
      'pose_motion_score': _round(poseMotionScore),
      'smooth_motion_score': _round(smoothMotionScore),
      'face_box_motion_score': _round(faceBoxMotionScore),
      'frame_jump_count': frameJumpCount,
      'has_frame_jumps': hasFrameJumps,
      'has_subtle_head_motion': hasSubtleHeadMotion,
      'has_passive_evidence': hasPassiveEvidence,
      'too_static': tooStatic,
      'local_pass': isLocalPass,
    };
  }
}

class PassiveSelfieLivenessPolicy {
  const PassiveSelfieLivenessPolicy._();

  static PassiveSelfieInstruction instructionFor(
    PassiveSelfieFrameSample? sample, {
    required bool needsBlink,
    required bool isRecording,
  }) {
    if (isRecording) {
      return needsBlink
          ? PassiveSelfieInstruction.blinkOnce
          : PassiveSelfieInstruction.recording;
    }
    if (sample == null || sample.faceCount == 0) {
      return PassiveSelfieInstruction.positionFace;
    }
    if (sample.faceCount > 1) {
      return PassiveSelfieInstruction.positionFace;
    }
    if (sample.faceWidthRatio < _minFaceWidthRatio) {
      return PassiveSelfieInstruction.moveCloser;
    }
    if (sample.faceWidthRatio > _maxFaceWidthRatio) {
      return PassiveSelfieInstruction.moveFarther;
    }
    if (sample.centerOffsetX.abs() > _maxCenterOffsetX ||
        sample.centerOffsetY.abs() > _maxCenterOffsetY) {
      return PassiveSelfieInstruction.centerFace;
    }
    if (sample.yaw.abs() > _maxHeadAngleDegrees ||
        sample.pitch.abs() > _maxHeadAngleDegrees ||
        sample.roll.abs() > _maxHeadAngleDegrees) {
      return PassiveSelfieInstruction.lookStraight;
    }
    return PassiveSelfieInstruction.holdStill;
  }

  static bool isAcceptable(PassiveSelfieFrameSample sample) {
    return sample.faceCount == 1 &&
        sample.faceWidthRatio >= _minFaceWidthRatio &&
        sample.faceWidthRatio <= _maxFaceWidthRatio &&
        sample.centerOffsetX.abs() <= _maxCenterOffsetX &&
        sample.centerOffsetY.abs() <= _maxCenterOffsetY &&
        sample.yaw.abs() <= _maxHeadAngleDegrees &&
        sample.pitch.abs() <= _maxHeadAngleDegrees &&
        sample.roll.abs() <= _maxHeadAngleDegrees;
  }

  static bool isUsableDuringRecording(PassiveSelfieFrameSample sample) {
    return sample.faceCount == 1 &&
        sample.faceWidthRatio >= _recordingMinFaceWidthRatio &&
        sample.faceWidthRatio <= _recordingMaxFaceWidthRatio &&
        sample.centerOffsetX.abs() <= _recordingMaxCenterOffset &&
        sample.centerOffsetY.abs() <= _recordingMaxCenterOffset &&
        sample.yaw.abs() <= _recordingMaxHeadAngleDegrees &&
        sample.pitch.abs() <= _recordingMaxHeadAngleDegrees &&
        sample.roll.abs() <= _recordingMaxHeadAngleDegrees;
  }

  static PassiveSelfieCaptureSummary summarize(
    List<PassiveSelfieFrameSample> samples,
  ) {
    if (samples.isEmpty) {
      return const PassiveSelfieCaptureSummary(
        sampleCount: 0,
        oneFaceRatio: 0,
        acceptableFrameRatio: 0,
        blinkCount: 0,
        passiveMotionScore: 0,
        poseMotionScore: 0,
        smoothMotionScore: 0,
        faceBoxMotionScore: 0,
        frameJumpCount: 0,
        hasSubtleHeadMotion: false,
      );
    }

    var oneFaceCount = 0;
    var acceptableCount = 0;
    final usableSamples = <PassiveSelfieFrameSample>[];

    for (final sample in samples) {
      if (sample.faceCount == 1) oneFaceCount++;
      if (sample.acceptable) {
        acceptableCount++;
        usableSamples.add(sample);
      }
    }

    var poseRangeDegrees = 0.0;
    var smoothPoseMotion = 0.0;
    var faceBoxMotion = 0.0;
    var frameJumpCount = 0;
    if (usableSamples.isNotEmpty) {
      var minYaw = usableSamples.first.yaw;
      var maxYaw = usableSamples.first.yaw;
      var minPitch = usableSamples.first.pitch;
      var maxPitch = usableSamples.first.pitch;
      var minRoll = usableSamples.first.roll;
      var maxRoll = usableSamples.first.roll;

      for (final sample in usableSamples) {
        minYaw = sample.yaw < minYaw ? sample.yaw : minYaw;
        maxYaw = sample.yaw > maxYaw ? sample.yaw : maxYaw;
        minPitch = sample.pitch < minPitch ? sample.pitch : minPitch;
        maxPitch = sample.pitch > maxPitch ? sample.pitch : maxPitch;
        minRoll = sample.roll < minRoll ? sample.roll : minRoll;
        maxRoll = sample.roll > maxRoll ? sample.roll : maxRoll;
      }

      poseRangeDegrees =
          (maxYaw - minYaw).abs() +
          (maxPitch - minPitch).abs() +
          (maxRoll - minRoll).abs();

      for (var i = 1; i < usableSamples.length; i++) {
        final previous = usableSamples[i - 1];
        final current = usableSamples[i];
        final poseDelta =
            (current.yaw - previous.yaw).abs() +
            (current.pitch - previous.pitch).abs() +
            (current.roll - previous.roll).abs();
        final centerDelta =
            (current.centerOffsetX - previous.centerOffsetX).abs() +
            (current.centerOffsetY - previous.centerOffsetY).abs();
        final faceWidthDelta =
            (current.faceWidthRatio - previous.faceWidthRatio).abs();

        if (poseDelta > _largePoseJumpDegrees ||
            centerDelta > _largeCenterJump ||
            faceWidthDelta > _largeFaceWidthJump) {
          frameJumpCount++;
        }
        if (poseDelta >= _minUsefulPoseDeltaDegrees &&
            poseDelta <= _maxSmoothPoseDeltaDegrees) {
          smoothPoseMotion += poseDelta;
        }
        if (centerDelta >= _minUsefulFaceBoxDelta &&
            centerDelta <= _maxSmoothFaceBoxDelta) {
          faceBoxMotion += centerDelta;
        }
      }
    }

    final poseMotionScore = (poseRangeDegrees / 12).clamp(0.0, 1.0);
    final smoothMotionScore = (smoothPoseMotion / 8).clamp(0.0, 1.0);
    final faceBoxMotionScore = (faceBoxMotion / 0.18).clamp(0.0, 1.0);
    final hasSubtleHeadMotion =
        usableSamples.length >= _minMotionEvidenceSamples &&
        poseRangeDegrees >= _minSubtlePoseRangeDegrees &&
        poseRangeDegrees <= _maxSubtlePoseRangeDegrees &&
        smoothMotionScore >= _minSmoothMotionScore &&
        frameJumpCount <= _maxFrameJumpCount;

    return PassiveSelfieCaptureSummary(
      sampleCount: samples.length,
      oneFaceRatio: oneFaceCount / samples.length,
      acceptableFrameRatio: acceptableCount / samples.length,
      blinkCount: _countBlinks(samples),
      passiveMotionScore: _max3(
        poseMotionScore,
        smoothMotionScore,
        faceBoxMotionScore * 0.4,
      ),
      poseMotionScore: poseMotionScore,
      smoothMotionScore: smoothMotionScore,
      faceBoxMotionScore: faceBoxMotionScore,
      frameJumpCount: frameJumpCount,
      hasSubtleHeadMotion: hasSubtleHeadMotion,
    );
  }

  static int _countBlinks(List<PassiveSelfieFrameSample> samples) {
    var count = 0;
    var sawOpen = false;
    var sawClosedAfterOpen = false;
    for (final sample in samples) {
      final left = sample.leftEyeOpenProbability;
      final right = sample.rightEyeOpenProbability;
      if (left == null || right == null) continue;
      final average = (left + right) / 2;
      final open = average >= 0.65;
      final closed = average <= 0.35;
      if (open && sawClosedAfterOpen) {
        count++;
        sawClosedAfterOpen = false;
      }
      if (open) sawOpen = true;
      if (sawOpen && closed) sawClosedAfterOpen = true;
    }
    return count;
  }
}

double _round(double value) => double.parse(value.toStringAsFixed(4));

double _max3(double a, double b, double c) {
  final ab = a > b ? a : b;
  return ab > c ? ab : c;
}
