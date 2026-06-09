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
          _sample(faceWidthRatio: 0.90),
          needsBlink: false,
          isRecording: false,
        ),
        PassiveSelfieInstruction.moveFarther,
      );
      expect(
        PassiveSelfieLivenessPolicy.instructionFor(
          _sample(faceWidthRatio: 0.14),
          needsBlink: false,
          isRecording: false,
        ),
        PassiveSelfieInstruction.moveCloser,
      );
    });

    test('accepts normal arm length framing with relaxed center tolerance', () {
      final sample = _sample(
        faceWidthRatio: 0.80,
        centerOffsetX: 0.30,
        centerOffsetY: -0.34,
        yaw: 20,
      );

      expect(
        PassiveSelfieLivenessPolicy.instructionFor(
          sample,
          needsBlink: false,
          isRecording: false,
        ),
        PassiveSelfieInstruction.holdStill,
      );
      expect(PassiveSelfieLivenessPolicy.isAcceptable(sample), isTrue);
    });

    test('keeps recording usable for close but visible faces', () {
      final sample = _sample(
        faceWidthRatio: 1.05,
        centerOffsetX: 0.18,
        centerOffsetY: 0.16,
        yaw: 28,
        pitch: -24,
      );

      expect(PassiveSelfieLivenessPolicy.isAcceptable(sample), isFalse);
      expect(
        PassiveSelfieLivenessPolicy.isUsableDuringRecording(sample),
        isTrue,
      );
    });

    test('accepts simple native face frames without pose or eye data', () {
      final sample = _sample(
        faceWidthRatio: 0.44,
        centerOffsetX: -0.08,
        centerOffsetY: 0.05,
      );

      expect(
        PassiveSelfieLivenessPolicy.instructionFor(
          sample,
          needsBlink: false,
          isRecording: false,
        ),
        PassiveSelfieInstruction.holdStill,
      );
      expect(PassiveSelfieLivenessPolicy.isAcceptable(sample), isTrue);
    });

    test('recording usability rejects true face loss and severe framing', () {
      expect(
        PassiveSelfieLivenessPolicy.isUsableDuringRecording(
          _sample(faceCount: 0, faceWidthRatio: 0),
        ),
        isFalse,
      );
      expect(
        PassiveSelfieLivenessPolicy.isUsableDuringRecording(
          _sample(faceCount: 2),
        ),
        isFalse,
      );
      expect(
        PassiveSelfieLivenessPolicy.isUsableDuringRecording(
          _sample(centerOffsetX: 1.10),
        ),
        isFalse,
      );
    });

    test('summarizes subtle head motion as passive local pass evidence', () {
      final samples = _smoothHeadMotionSamples();

      final summary = PassiveSelfieLivenessPolicy.summarize(samples);

      expect(summary.oneFaceRatio, 1);
      expect(summary.acceptableFrameRatio, 1);
      expect(summary.hasSubtleHeadMotion, isTrue);
      expect(summary.hasPassiveEvidence, isTrue);
      expect(summary.hasFrameJumps, isFalse);
      expect(summary.isLocalPass, isTrue);
    });

    test('summarizes blink fallback as passive local pass evidence', () {
      final samples = List.generate(24, (index) {
        final blinking = index == 10 || index == 11;
        return _sample(
          tMs: index * 180,
          leftEye: blinking ? 0.2 : 0.9,
          rightEye: blinking ? 0.2 : 0.9,
        );
      });

      final summary = PassiveSelfieLivenessPolicy.summarize(samples);

      expect(summary.blinkCount, 1);
      expect(summary.hasSubtleHeadMotion, isFalse);
      expect(summary.hasPassiveEvidence, isTrue);
      expect(summary.tooStatic, isFalse);
      expect(summary.isLocalPass, isTrue);
    });

    test('rejects clear face frames without passive evidence', () {
      final samples = List.generate(
        24,
        (index) => _sample(tMs: index * 180, leftEye: 0.9, rightEye: 0.9),
      );

      final summary = PassiveSelfieLivenessPolicy.summarize(samples);

      expect(summary.hasPassiveEvidence, isFalse);
      expect(summary.tooStatic, isTrue);
      expect(summary.isLocalPass, isFalse);
    });

    test('rejects sudden pose jumps even with enough total motion', () {
      final samples = List.generate(24, (index) {
        final yaw = switch (index) {
          < 8 => 0.0,
          < 16 => 18.0,
          _ => 0.0,
        };
        return _sample(tMs: index * 180, yaw: yaw);
      });

      final summary = PassiveSelfieLivenessPolicy.summarize(samples);

      expect(summary.frameJumpCount, greaterThan(1));
      expect(summary.hasFrameJumps, isTrue);
      expect(summary.isLocalPass, isFalse);
    });

    test('fails local pass when multiple faces dominate', () {
      final samples = List.generate(
        24,
        (index) => _sample(tMs: index * 180, faceCount: index < 4 ? 2 : 1),
      );

      final summary = PassiveSelfieLivenessPolicy.summarize(samples);

      expect(summary.oneFaceRatio, lessThan(0.90));
      expect(summary.isLocalPass, isFalse);
    });

    test('fails local pass with too few samples', () {
      final samples = _smoothHeadMotionSamples(count: 12);

      final summary = PassiveSelfieLivenessPolicy.summarize(samples);

      expect(summary.hasPassiveEvidence, isTrue);
      expect(summary.sampleCount, lessThan(18));
      expect(summary.isLocalPass, isFalse);
    });
  });
}

List<PassiveSelfieFrameSample> _smoothHeadMotionSamples({int count = 24}) {
  return List.generate(count, (index) {
    return _sample(
      tMs: index * 180,
      yaw: -2.4 + index * 0.22,
      pitch: 0.6 + index * 0.03,
      roll: -0.4 + index * 0.02,
      centerOffsetX: -0.02 + index * 0.001,
      centerOffsetY: 0.02 - index * 0.001,
      leftEye: 0.9,
      rightEye: 0.9,
    );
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
