import 'package:flutter_test/flutter_test.dart';
import 'package:vihi/features/verification/presentation/utils/passive_selfie_liveness.dart';

void main() {
  group('PassiveSelfieLivenessPolicy', () {
    test('asks user to position when no face is visible', () {
      final instruction = PassiveSelfieLivenessPolicy.instructionFor(
        const PassiveSelfieFrameSample(
          tMs: 0,
          faceCount: 0,
          faceWidthRatio: 0,
          centerOffsetX: 0,
          centerOffsetY: 0,
          yaw: 0,
          pitch: 0,
          roll: 0,
        ),
        needsBlink: false,
        isRecording: false,
      );

      expect(instruction, PassiveSelfieInstruction.positionFace);
    });

    test('detects too close and too far framing', () {
      expect(
        PassiveSelfieLivenessPolicy.instructionFor(
          _sample(faceWidthRatio: 0.80),
          needsBlink: false,
          isRecording: false,
        ),
        PassiveSelfieInstruction.moveFarther,
      );
      expect(
        PassiveSelfieLivenessPolicy.instructionFor(
          _sample(faceWidthRatio: 0.18),
          needsBlink: false,
          isRecording: false,
        ),
        PassiveSelfieInstruction.moveCloser,
      );
    });

    test('summarizes blink and passive motion as a local pass', () {
      final samples = <PassiveSelfieFrameSample>[
        _sample(tMs: 0, leftEye: 0.9, rightEye: 0.9, yaw: -1),
        _sample(tMs: 180, leftEye: 0.2, rightEye: 0.2, yaw: 1),
        _sample(tMs: 360, leftEye: 0.92, rightEye: 0.91, yaw: 2),
        _sample(tMs: 540, leftEye: 0.9, rightEye: 0.9, yaw: 3),
        _sample(tMs: 720, leftEye: 0.88, rightEye: 0.87, yaw: 4),
        _sample(tMs: 900, leftEye: 0.9, rightEye: 0.88, yaw: 5),
        _sample(tMs: 1080, leftEye: 0.91, rightEye: 0.89, yaw: 6),
        _sample(tMs: 1260, leftEye: 0.9, rightEye: 0.9, yaw: 7),
      ];

      final summary = PassiveSelfieLivenessPolicy.summarize(samples);

      expect(summary.blinkCount, 1);
      expect(summary.oneFaceRatio, 1);
      expect(summary.acceptableFrameRatio, 1);
      expect(summary.isLocalPass, isTrue);
    });

    test('fails local pass when multiple faces dominate', () {
      final samples = List.generate(
        8,
        (index) => _sample(tMs: index * 180, faceCount: index < 6 ? 2 : 1),
      );

      final summary = PassiveSelfieLivenessPolicy.summarize(samples);

      expect(summary.oneFaceRatio, lessThan(0.75));
      expect(summary.isLocalPass, isFalse);
    });
  });
}

PassiveSelfieFrameSample _sample({
  int tMs = 0,
  int faceCount = 1,
  double faceWidthRatio = 0.42,
  double centerOffsetX = 0,
  double centerOffsetY = 0,
  double yaw = 0,
  double pitch = 0,
  double roll = 0,
  double? leftEye,
  double? rightEye,
}) {
  return PassiveSelfieFrameSample(
    tMs: tMs,
    faceCount: faceCount,
    faceWidthRatio: faceWidthRatio,
    centerOffsetX: centerOffsetX,
    centerOffsetY: centerOffsetY,
    yaw: yaw,
    pitch: pitch,
    roll: roll,
    leftEyeOpenProbability: leftEye,
    rightEyeOpenProbability: rightEye,
  );
}
