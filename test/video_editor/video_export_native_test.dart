import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vihi/core/db/app_database.dart';
import 'package:vihi/features/video_editor/data/video_export_native.dart';
import 'package:vihi/features/video_editor/domain/audio_track.dart';
import 'package:vihi/features/video_editor/domain/video_editor_composition.dart';
import 'package:vihi/features/video_editor/domain/video_segment.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const MethodChannel channel = MethodChannel('com.neosenth.vihi/video_export');
  const String progressChannel = 'com.neosenth.vihi/video_export_progress';
  const MethodChannel pathProviderChannel = MethodChannel(
    'plugins.flutter.io/path_provider',
  );
  const StandardMethodCodec eventCodec = StandardMethodCodec();

  final List<MethodCall> log = <MethodCall>[];
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

  VideoEditorComposition buildComposition({
    String videoPath = '/tmp/video.mp4',
    List<AudioTrack> audioTracks = const [],
    String? musicPath,
    String? voicePath,
    String? filterId,
  }) {
    return VideoEditorComposition(
      segments: [
        VideoSegment(
          id: 's1',
          videoPath: videoPath,
          trimEnd: Duration(seconds: 10),
        ),
      ],
      audioTracks: audioTracks,
      musicPath: musicPath,
      voiceoverPath: voicePath,
      filterId: filterId,
    );
  }

  void installProgressEmitter(List<Map<String, dynamic>> events) {
    messenger.setMockMessageHandler(progressChannel, (ByteData? message) async {
      final call = eventCodec.decodeMethodCall(message);
      if (call.method == 'listen') {
        Future<void>.microtask(() async {
          for (final event in events) {
            await messenger.handlePlatformMessage(
              progressChannel,
              eventCodec.encodeSuccessEnvelope(event),
              (_) {},
            );
          }
        });
      }
      return eventCodec.encodeSuccessEnvelope(null);
    });
  }

  setUp(() async {
    log.clear();
    File('/tmp/video.mp4').writeAsBytesSync(const [0x00, 0x01], flush: true);
    File('/tmp/music.mp3').writeAsBytesSync(const [0x00, 0x01], flush: true);
    File('/tmp/sfx.mp3').writeAsBytesSync(const [0x00, 0x01], flush: true);
    File('/tmp/out.mp4').writeAsBytesSync(const [0x00, 0x01], flush: true);
    File('/tmp/final.mp4').writeAsBytesSync(const [0x00, 0x01], flush: true);
    File('/tmp/done.mp4').writeAsBytesSync(const [0x00, 0x01], flush: true);
    messenger.setMockMethodCallHandler(channel, (MethodCall methodCall) async {
      log.add(methodCall);
      if (methodCall.method == 'export') {
        return {'started': true, 'sessionId': 'test-session-id'};
      }
      return null;
    });

    messenger.setMockMessageHandler(progressChannel, (ByteData? message) async {
      final call = eventCodec.decodeMethodCall(message);
      if (call.method == 'listen') {
        Future<void>.microtask(() async {
          await messenger.handlePlatformMessage(
            progressChannel,
            eventCodec.encodeSuccessEnvelope({'path': '/tmp/out.mp4'}),
            (_) {},
          );
        });
      }
      return eventCodec.encodeSuccessEnvelope(null);
    });

    messenger.setMockMethodCallHandler(pathProviderChannel, (
      MethodCall methodCall,
    ) async {
      if (methodCall.method == 'getTemporaryDirectory' ||
          methodCall.method == 'getApplicationDocumentsDirectory' ||
          methodCall.method == 'getApplicationSupportDirectory' ||
          methodCall.method == 'getApplicationCacheDirectory') {
        return '/tmp';
      }
      return null;
    });
    await appDatabaseSingleton.preferencesDao.clearAll();
  });

  tearDown(() {
    messenger.setMockMethodCallHandler(channel, null);
    messenger.setMockMethodCallHandler(pathProviderChannel, null);
    messenger.setMockMessageHandler(progressChannel, null);
  });

  test(
    'VideoExportNative.export passes audioTracks to platform channel',
    () async {
      final audioTrack1 = AudioTrack(
        id: 'a1',
        path: '/tmp/music.mp3',
        label: 'Music',
        startTime: Duration(seconds: 0),
        endTime: Duration(seconds: 10),
        muted: false,
      );
      final audioTrack2 = AudioTrack(
        id: 'a2',
        path: '/tmp/sfx.mp3',
        label: 'SFX',
        startTime: Duration(seconds: 5),
        endTime: Duration(seconds: 7),
        muted: true, // Should be passed as muted=true
      );

      final composition = buildComposition(
        audioTracks: [audioTrack1, audioTrack2],
      );
      await VideoExportNative.export(composition);

      expect(log, hasLength(1));
      final call = log.first;
      expect(call.method, 'export');
      final args = call.arguments as Map;

      expect(args['audioTracks'], isNotNull);
      final tracks = args['audioTracks'] as List;
      expect(tracks, hasLength(2));

      expect(tracks[0]['path'], '/tmp/music.mp3');
      expect(tracks[0]['startMs'], 0);
      expect(tracks[0]['endMs'], 10000);
      expect(tracks[0]['muted'], false);

      expect(tracks[1]['path'], '/tmp/sfx.mp3');
      expect(tracks[1]['startMs'], 5000);
      expect(tracks[1]['endMs'], 7000);
      expect(tracks[1]['muted'], true);
    },
  );

  test('mapExportError keeps structured code contract', () {
    const expectedByCode = <String, String>{
      'E_NOT_FOUND|x': 'Video file not found.',
      'E_ARGS|x': 'Export request is invalid. Please try again.',
      'E_PATH|x': 'Export path is invalid on this device. Please try again.',
      'E_NO_VIDEO_TRACK|x': 'This video has no playable video track.',
      'E_NO_MIME|x': 'This video has no playable video track.',
      'E_INVALID_TRIM|x':
          'Selected clip range is invalid. Adjust the trim and try again.',
      'E_READER|x':
          'One of the selected clips cannot be read. Try replacing that clip.',
      'E_READER_START|x':
          'One of the selected clips cannot be read. Try replacing that clip.',
      'E_WRITER_INPUT|x':
          'Export setup failed on this device. Please try again.',
      'E_AUDIO|x':
          'Audio processing failed during export. Try muting one audio source.',
      'E_AUDIO_APPEND|x':
          'Audio processing failed during export. Try muting one audio source.',
      'E_STALL|x':
          'Export got stuck on one clip. Try trimming that clip slightly and export again.',
      'E_NO_FRAMES|x':
          'One selected clip has no decodable frames in the chosen trim range.',
      'E_CODEC|x':
          'Export is not supported on this device. Try another video or device.',
      'E_CODEC_UNSUPPORTED|x':
          'Export is not supported on this device. Try another video or device.',
      'E_MEMORY|x': 'Video is too long or complex. Try shortening the clip.',
      'E_TIMEOUT|x': 'Export took too long. Try a shorter clip.',
      'E_CANCELLED|x': 'Export was cancelled.',
      'E_MULTI_SEGMENT|x':
          'Export with multiple clips is not available yet on this build.',
    };
    expectedByCode.forEach((native, expected) {
      expect(VideoExportNative.mapExportError(native), expected);
    });
  });

  test('export keeps request contract keys for native plugin', () async {
    await VideoExportNative.export(buildComposition());

    expect(log, isNotEmpty);
    final call = log.first;
    final args = call.arguments as Map;
    expect(args.containsKey('videoPath'), isTrue);
    expect(args.containsKey('trimStartMs'), isTrue);
    expect(args.containsKey('trimEndMs'), isTrue);
    expect(args.containsKey('segments'), isTrue);
    expect(args.containsKey('outputPath'), isTrue);
    expect(args.containsKey('exportProfile'), isTrue);
    expect(args.containsKey('filterId'), isTrue);
    expect(args.containsKey('clientExportId'), isTrue);
    expect(args.containsKey('clientAttemptIndex'), isTrue);
  });

  test('export passes selected filter id to native plugin', () async {
    await VideoExportNative.export(buildComposition(filterId: 'vintage'));
    expect(log, isNotEmpty);
    final args = log.first.arguments as Map;
    expect(args['filterId'], 'vintage');
    final matrix = args['filterMatrix'] as List?;
    expect(matrix, isNotNull);
    expect(matrix?.length, 20);
  });

  test(
    'export retries with profile cascade and stores preferred profile',
    () async {
      final responses = <Map<String, dynamic>>[
        {
          'error': {'code': 'E_CODEC', 'message': 'first'},
        },
        {
          'error': {'code': 'E_CODEC', 'message': 'second'},
        },
        {'path': '/tmp/final.mp4'},
      ];
      messenger.setMockMethodCallHandler(channel, (
        MethodCall methodCall,
      ) async {
        log.add(methodCall);
        if (methodCall.method != 'export') return null;
        return responses.removeAt(0);
      });
      final (file, err) = await VideoExportNative.export(buildComposition());
      expect(err, isNull);
      expect(file, isNotNull);
      expect(log.length, 3);
      final profiles = log
          .map((c) => (c.arguments as Map)['exportProfile'])
          .toList(growable: false);
      expect(profiles, ['ultra', 'balanced', 'safe']);
      final attemptIndexes = log
          .map((c) => (c.arguments as Map)['clientAttemptIndex'])
          .toList(growable: false);
      expect(attemptIndexes, [0, 1, 2]);
      final firstExportId = (log.first.arguments as Map)['clientExportId'];
      expect(firstExportId, isNotNull);
      expect(firstExportId.toString().isNotEmpty, isTrue);
      expect(
        log.every(
          (c) => (c.arguments as Map)['clientExportId'] == firstExportId,
        ),
        isTrue,
      );

      final row = await appDatabaseSingleton.preferencesDao.getEntry(
        'video_export.preferred_profile',
      );
      expect(row?.stringValue, 'safe');
    },
  );

  test(
    'export normalizes map error payload and stops on non-retriable error',
    () async {
      messenger.setMockMethodCallHandler(channel, (
        MethodCall methodCall,
      ) async {
        log.add(methodCall);
        if (methodCall.method == 'export') {
          return {
            'error': {'code': 'E_PATH', 'message': 'bad output'},
          };
        }
        return null;
      });
      final (file, err) = await VideoExportNative.export(buildComposition());
      expect(file, isNull);
      expect(err, 'E_PATH|bad output');
      expect(log.length, 1);
    },
  );

  test('event channel progress and session callback contract', () async {
    final seenProgress = <double>[];
    Object? sessionId;
    messenger.setMockMethodCallHandler(channel, (MethodCall methodCall) async {
      log.add(methodCall);
      if (methodCall.method == 'export') {
        return {'started': true, 'sessionId': 'abc-123'};
      }
      return null;
    });
    installProgressEmitter(<Map<String, dynamic>>[
      {
        'type': 'telemetry',
        'stage': 'export',
        'status': 'start',
        'engine': 'media3',
      },
      {'progress': 0.4},
      {'progress': 1.2},
      {'path': '/tmp/done.mp4'},
    ]);
    final (file, err) = await VideoExportNative.export(
      buildComposition(),
      onSessionStarted: (id) => sessionId = id,
      onProgress: seenProgress.add,
    );
    expect(err, isNull);
    expect(file?.path, '/tmp/done.mp4');
    expect(sessionId, 'abc-123');
    expect(seenProgress, [0.4, 1.0]); // clamped
  });

  test('event channel cancelled returns null without error', () async {
    messenger.setMockMethodCallHandler(channel, (MethodCall methodCall) async {
      log.add(methodCall);
      if (methodCall.method == 'export') {
        return {'started': true, 'sessionId': 'cancel-me'};
      }
      return null;
    });
    installProgressEmitter(<Map<String, dynamic>>[
      {'cancelled': true},
    ]);
    final (file, err) = await VideoExportNative.export(buildComposition());
    expect(file, isNull);
    expect(err, 'E_CANCELLED|cancelled');
    expect(log.length, 1);
  });

  test('telemetry export errors are clustered in shared preferences', () async {
    messenger.setMockMethodCallHandler(channel, (MethodCall methodCall) async {
      if (methodCall.method == 'export') {
        return {'started': true, 'sessionId': 'cluster-session'};
      }
      return null;
    });
    installProgressEmitter(<Map<String, dynamic>>[
      {
        'type': 'telemetry',
        'stage': 'export',
        'status': 'error',
        'code': 'E_CODEC',
        'errorSubcode': 'decoder_init_failed',
        'manufacturer': 'Nothing',
        'model': 'A059',
        'sdkInt': 36,
        'profile': 'safe',
        'strategyId': 'safe-compat',
      },
      {'cancelled': true},
    ]);
    await VideoExportNative.export(buildComposition());
    await Future<void>.delayed(const Duration(milliseconds: 20));

    final key = [
      'video_export.failure_cluster.',
      'nothing|a059|sdk36|safe|safe-compat|E_CODEC|decoder_init_failed',
    ].join();
    final row = await appDatabaseSingleton.preferencesDao.getEntry(key);
    expect(row?.intValue, 1);
  });

  test('export rejects out-of-sandbox primary video path', () async {
    final (file, err) = await VideoExportNative.export(
      buildComposition(videoPath: '/etc/passwd'),
    );
    expect(file, isNull);
    expect(err, startsWith('E_PATH|'));
    expect(log, isEmpty);
  });

  test('export rejects out-of-sandbox audio track path', () async {
    final badTrack = AudioTrack(
      id: 'a-bad',
      path: '/etc/hosts',
      label: 'Bad',
      startTime: Duration.zero,
      endTime: const Duration(seconds: 2),
      muted: false,
    );
    final (file, err) = await VideoExportNative.export(
      buildComposition(audioTracks: [badTrack]),
    );
    expect(file, isNull);
    expect(err, startsWith('E_PATH|'));
    expect(log, isEmpty);
  });

  test('export rejects out-of-sandbox overlay path', () async {
    final (file, err) = await VideoExportNative.export(
      buildComposition(),
      overlayPngPath: '/etc/overlay.png',
    );
    expect(file, isNull);
    expect(err, startsWith('E_PATH|'));
    expect(log, isEmpty);
  });

  test(
    'export allows readable external gallery-like path without copying',
    () async {
      messenger.setMockMethodCallHandler(pathProviderChannel, (
        MethodCall methodCall,
      ) async {
        if (methodCall.method == 'getTemporaryDirectory' ||
            methodCall.method == 'getApplicationDocumentsDirectory' ||
            methodCall.method == 'getApplicationSupportDirectory' ||
            methodCall.method == 'getApplicationCacheDirectory') {
          return '/app_sandbox';
        }
        return null;
      });

      final (file, err) = await VideoExportNative.export(
        buildComposition(videoPath: '/tmp/video.mp4'),
      );
      expect(err, isNull);
      expect(file, isNotNull);
      expect(log, hasLength(1));
      final args = log.first.arguments as Map;
      expect(args['videoPath'], '/tmp/video.mp4');
    },
  );
}
