import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vihi/features/video_editor/data/video_export_native.dart';
import 'package:vihi/features/video_editor/domain/audio_track.dart';
import 'package:vihi/features/video_editor/domain/video_editor_composition.dart';
import 'package:vihi/features/video_editor/domain/video_segment.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const MethodChannel channel = MethodChannel('com.neosenth.vihi/video_export');
  const MethodChannel pathProviderChannel = MethodChannel(
    'plugins.flutter.io/path_provider',
  );

  final List<MethodCall> log = <MethodCall>[];

  setUp(() {
    log.clear();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (MethodCall methodCall) async {
          log.add(methodCall);
          if (methodCall.method == 'export') {
            return {'started': true, 'sessionId': 'test-session-id'};
          }
          return null;
        });

    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(pathProviderChannel, (
          MethodCall methodCall,
        ) async {
          if (methodCall.method == 'getTemporaryDirectory') {
            return '/tmp';
          }
          return null;
        });
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(pathProviderChannel, null);
  });

  test('VideoExportNative.export passes audioTracks to platform channel', () async {
    final audioTrack1 = AudioTrack(
      id: 'a1',
      path: '/path/to/music.mp3',
      label: 'Music',
      startTime: Duration(seconds: 0),
      endTime: Duration(seconds: 10),
      muted: false,
    );
    final audioTrack2 = AudioTrack(
      id: 'a2',
      path: '/path/to/sfx.mp3',
      label: 'SFX',
      startTime: Duration(seconds: 5),
      endTime: Duration(seconds: 7),
      muted: true, // Should be passed as muted=true
    );

    final composition = VideoEditorComposition(
      segments: [
        VideoSegment(
          id: 's1',
          videoPath: '/path/to/video.mp4',
          trimEnd: Duration(seconds: 10),
        ),
      ],
      audioTracks: [audioTrack1, audioTrack2],
    );

    // We don't await the result fully because it waits for progress/completion, which won't happen in this mock setup easily
    // unless we simulate event channel. But we just want to check the 'export' method call arguments.
    // However, VideoExportNative.export awaits the result.
    // The mock returns {'started': true...}, so it should proceed to wait for progress.
    // Since we don't send progress, it might hang or timeout?
    // Actually, VideoExportNative.export returns a (File?, String?) tuple.
    // It listens to event channel 'com.neosenth.vihi/video_export_progress'.
    // We should mock that too if we want it to complete, or just check the log after the call starts?
    // But `export` is async.
    // Let's just check if the call was made. We can't await `export` because it waits for completion.
    // We can run it un-awaited? or better, mock the event channel to send success immediately.

    // For now, let's just trigger it and check logs.
    Future<void> runExport() async {
      await VideoExportNative.export(composition);
    }

    // Fire and forget, but give it a bit of time to make the channel call
    runExport();
    await Future.delayed(Duration(milliseconds: 100));

    expect(log, hasLength(1));
    final call = log.first;
    expect(call.method, 'export');
    final args = call.arguments as Map;

    expect(args['audioTracks'], isNotNull);
    final tracks = args['audioTracks'] as List;
    expect(tracks, hasLength(2));

    expect(tracks[0]['path'], '/path/to/music.mp3');
    expect(tracks[0]['startMs'], 0);
    expect(tracks[0]['endMs'], 10000);
    expect(tracks[0]['muted'], false);

    expect(tracks[1]['path'], '/path/to/sfx.mp3');
    expect(tracks[1]['startMs'], 5000);
    expect(tracks[1]['endMs'], 7000);
    expect(tracks[1]['muted'], true);
  });
}
