import 'package:flutter_test/flutter_test.dart';
import 'package:vihi/features/video_editor/data/native_export_config.dart';

void main() {
  test('ai preview export explicitly keeps 1x speed and audio', () {
    const config = NativeExportConfig.aiPreview();

    expect(config.speedMultiplier, 1.0);
    expect(config.removeAudio, isFalse);
    expect(config.outputWidth, 480);
    expect(config.outputHeight, 854);
    expect(config.bitrate, 220000);
    expect(config.frameRate, 1);

    final args = config.toChannelArgs();
    expect(args['configSpeedMultiplier'], 1.0);
    expect(args['configRemoveAudio'], isFalse);
    expect(args['configOutputWidth'], 480);
    expect(args['configOutputHeight'], 854);
    expect(args['configBitrate'], 220000);
    expect(args['configFrameRate'], 1);
  });

  test('ai preview normalization forces natural speed and keeps audio', () {
    const accidentalFastConfig = NativeExportConfig(
      outputWidth: 480,
      outputHeight: 854,
      bitrate: 220000,
      frameRate: 1,
      speedMultiplier: 2.0,
      removeAudio: true,
    );

    final config = accidentalFastConfig.normalizedForAiPreview();

    expect(config.speedMultiplier, 1.0);
    expect(config.removeAudio, isFalse);

    final args = config.toChannelArgs();
    expect(args['configSpeedMultiplier'], 1.0);
    expect(args['configRemoveAudio'], isFalse);
  });
}
