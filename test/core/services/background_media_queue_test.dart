import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vihi/core/services/background_media_queue.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const methodChannel = MethodChannel('com.neosenth.vihi/media_processing');

  setUpAll(() async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(methodChannel, (_) async => null);
  });

  tearDownAll(() async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(methodChannel, null);
  });

  setUp(() async {
    await BackgroundMediaQueue.instance.reset(cancelActive: true);
  });

  tearDown(() async {
    await BackgroundMediaQueue.instance.reset(cancelActive: true);
  });

  test('reset cancels active and queued tasks', () async {
    final processingCompleter = Completer<ProcessingResult>();

    final activeTask = await BackgroundMediaQueue.instance.enqueueProcessing(
      execute: (_) => processingCompleter.future,
    );
    final queuedTask = await BackgroundMediaQueue.instance.enqueueProcessing(
      execute: (_) async => const ProcessingResult(outputPath: '/tmp/queued'),
    );

    final activeFuture = BackgroundMediaQueue.instance.awaitTask(activeTask.id);
    final queuedFuture = BackgroundMediaQueue.instance.awaitTask(queuedTask.id);

    await Future<void>.delayed(Duration.zero);
    await BackgroundMediaQueue.instance.reset(cancelActive: true);

    final cancelledActive = await activeFuture;
    final cancelledQueued = await queuedFuture;

    expect(cancelledActive.status, MediaTaskStatus.cancelled);
    expect(cancelledQueued.status, MediaTaskStatus.cancelled);

    processingCompleter.complete(
      const ProcessingResult(outputPath: '/tmp/out'),
    );
    await Future<void>.delayed(Duration.zero);
  });
}
