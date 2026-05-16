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
  });

  final int sampleCount;
  final double oneFaceRatio;
  final double acceptableFrameRatio;
  final int blinkCount;
  final double passiveMotionScore;

  bool get hasPassiveEvidence => blinkCount > 0 || passiveMotionScore >= 0.05;

  bool get isLocalPass =>
      sampleCount >= 8 &&
      oneFaceRatio >= 0.75 &&
      acceptableFrameRatio >= 0.60 &&
      hasPassiveEvidence;

  Map<String, Object?> toJson() {
    return <String, Object?>{
      'sample_count': sampleCount,
      'one_face_ratio': _round(oneFaceRatio),
      'acceptable_frame_ratio': _round(acceptableFrameRatio),
      'blink_count': blinkCount,
      'passive_motion_score': _round(passiveMotionScore),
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
    if (sample.faceWidthRatio < 0.22) {
      return PassiveSelfieInstruction.moveCloser;
    }
    if (sample.faceWidthRatio > 0.72) {
      return PassiveSelfieInstruction.moveFarther;
    }
    if (sample.centerOffsetX.abs() > 0.25 ||
        sample.centerOffsetY.abs() > 0.32) {
      return PassiveSelfieInstruction.centerFace;
    }
    if (sample.yaw.abs() > 18 ||
        sample.pitch.abs() > 18 ||
        sample.roll.abs() > 18) {
      return PassiveSelfieInstruction.lookStraight;
    }
    return PassiveSelfieInstruction.holdStill;
  }

  static bool isAcceptable(PassiveSelfieFrameSample sample) {
    return sample.faceCount == 1 &&
        sample.faceWidthRatio >= 0.22 &&
        sample.faceWidthRatio <= 0.72 &&
        sample.centerOffsetX.abs() <= 0.25 &&
        sample.centerOffsetY.abs() <= 0.32 &&
        sample.yaw.abs() <= 18 &&
        sample.pitch.abs() <= 18 &&
        sample.roll.abs() <= 18;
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
      );
    }

    var oneFaceCount = 0;
    var acceptableCount = 0;
    var minYaw = samples.first.yaw;
    var maxYaw = samples.first.yaw;
    var minPitch = samples.first.pitch;
    var maxPitch = samples.first.pitch;
    var minRoll = samples.first.roll;
    var maxRoll = samples.first.roll;

    for (final sample in samples) {
      if (sample.faceCount == 1) oneFaceCount++;
      if (sample.acceptable) acceptableCount++;
      minYaw = sample.yaw < minYaw ? sample.yaw : minYaw;
      maxYaw = sample.yaw > maxYaw ? sample.yaw : maxYaw;
      minPitch = sample.pitch < minPitch ? sample.pitch : minPitch;
      maxPitch = sample.pitch > maxPitch ? sample.pitch : maxPitch;
      minRoll = sample.roll < minRoll ? sample.roll : minRoll;
      maxRoll = sample.roll > maxRoll ? sample.roll : maxRoll;
    }

    final motionDegrees =
        (maxYaw - minYaw).abs() +
        (maxPitch - minPitch).abs() +
        (maxRoll - minRoll).abs();
    return PassiveSelfieCaptureSummary(
      sampleCount: samples.length,
      oneFaceRatio: oneFaceCount / samples.length,
      acceptableFrameRatio: acceptableCount / samples.length,
      blinkCount: _countBlinks(samples),
      passiveMotionScore: (motionDegrees / 30).clamp(0.0, 1.0),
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
