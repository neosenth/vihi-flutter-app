import 'dart:async';

import 'package:connectrpc/connect.dart';
import 'package:fake_async/fake_async.dart';
import 'package:fixnum/fixnum.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vihi/features/chat/data/repositories/chat_repository.dart';
import 'package:vihi/features/chat/presentation/chat_stream_connection.dart';
import 'package:vihi_api/chat/v1/chat.pb.dart' as chatv1;

class _NoopTransport implements Transport {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeChatRepository extends ChatRepository {
  _FakeChatRepository() : super(_NoopTransport());

  final List<StreamController<chatv1.ChatEvent>> _attemptControllers =
      <StreamController<chatv1.ChatEvent>>[];
  final List<chatv1.ChatEvent> requests = <chatv1.ChatEvent>[];
  final List<AbortSignal?> signals = <AbortSignal?>[];
  final List<Object> cancelReasons = <Object>[];
  StreamSubscription<chatv1.ChatEvent>? _inputSubscription;
  int openCalls = 0;

  @override
  Stream<chatv1.ChatEvent> openMessageStream(
    Stream<chatv1.ChatEvent> request, {
    AbortSignal? signal,
  }) {
    openCalls++;
    final controller = StreamController<chatv1.ChatEvent>.broadcast(sync: true);
    _attemptControllers.add(controller);
    signals.add(signal);
    _inputSubscription?.cancel();
    _inputSubscription = request.listen((event) {
      requests.add(event);
      if (event.hasPing()) {
        controller.add(
          chatv1.ChatEvent(
            pong: chatv1.Pong(
              clientTimeMs: event.ping.clientTimeMs,
              serverTimeMs: Int64(DateTime.now().millisecondsSinceEpoch),
            ),
          ),
        );
      }
    });
    signal?.future.then((reason) {
      cancelReasons.add(reason);
      unawaited(_inputSubscription?.cancel());
      if (!controller.isClosed) {
        controller.addError(reason);
        unawaited(controller.close());
      }
    });
    return controller.stream;
  }

  void failCurrent([Object error = 'stream failure']) {
    if (_attemptControllers.isEmpty) return;
    _attemptControllers.last.addError(error);
  }

  Future<void> dispose() async {
    await _inputSubscription?.cancel();
    for (final controller in _attemptControllers) {
      if (!controller.isClosed) {
        unawaited(controller.close());
      }
    }
  }
}

void main() {
  test(
    'idle healthy stream establishes from initial ping and does not timeout',
    () {
      fakeAsync((async) {
        final repo = _FakeChatRepository();
        final connection = ChatStreamConnection(
          currentUserId: 'viewer',
          onMessageReceived: (_, _, _, _, _) {},
        );
        addTearDown(() async {
          connection.dispose();
          await repo.dispose();
        });

        connection.start(repo);
        async.flushMicrotasks();

        expect(repo.openCalls, 1);
        expect(repo.requests, hasLength(1));
        expect(repo.requests.single.hasPing(), isTrue);
        expect(
          connection.connectionState.value,
          ChatStreamConnectionState.connected,
        );

        async.elapse(const Duration(seconds: 21));
        async.flushMicrotasks();

        expect(repo.openCalls, 1);
        expect(
          connection.connectionState.value,
          ChatStreamConnectionState.connected,
        );
      });
    },
  );

  test('reconnects after forced stream failure', () {
    fakeAsync((async) {
      final repo = _FakeChatRepository();
      final connection = ChatStreamConnection(
        currentUserId: 'viewer',
        onMessageReceived: (_, _, _, _, _) {},
      );
      addTearDown(() async {
        connection.dispose();
        await repo.dispose();
      });

      connection.start(repo);
      async.flushMicrotasks();
      expect(repo.openCalls, 1);

      repo.failCurrent();
      async.flushMicrotasks();
      expect(
        connection.connectionState.value,
        ChatStreamConnectionState.reconnecting,
      );

      async.elapse(const Duration(milliseconds: 1500));
      async.flushMicrotasks();

      expect(repo.openCalls, 2);
      expect(repo.requests.where((event) => event.hasPing()), hasLength(2));
      expect(
        connection.connectionState.value,
        ChatStreamConnectionState.connected,
      );
    });
  });

  test('start and resume are idempotent', () async {
    final repo = _FakeChatRepository();
    final connection = ChatStreamConnection(
      currentUserId: 'viewer',
      onMessageReceived: (_, _, _, _, _) {},
    );
    addTearDown(() async {
      connection.dispose();
      await repo.dispose();
    });

    connection.start(repo);
    connection.start(repo);
    await Future<void>.delayed(Duration.zero);
    expect(repo.openCalls, 1);

    connection.pause();
    await Future<void>.delayed(Duration.zero);

    connection.resume();
    connection.resume();
    await Future<void>.delayed(Duration.zero);
    expect(repo.openCalls, 2);
  });

  test('pause cancels the active attempt and reconnects only after resume', () {
    fakeAsync((async) {
      final repo = _FakeChatRepository();
      final connection = ChatStreamConnection(
        currentUserId: 'viewer',
        onMessageReceived: (_, _, _, _, _) {},
      );
      addTearDown(() async {
        connection.dispose();
        await repo.dispose();
      });

      connection.start(repo);
      async.flushMicrotasks();

      expect(repo.openCalls, 1);
      expect(repo.signals.single, isNotNull);
      expect(
        connection.connectionState.value,
        ChatStreamConnectionState.connected,
      );

      connection.pause();
      async.flushMicrotasks();

      expect(repo.cancelReasons, hasLength(1));
      expect(
        connection.connectionState.value,
        ChatStreamConnectionState.disconnected,
      );

      async.elapse(const Duration(milliseconds: 1500));
      async.flushMicrotasks();
      expect(repo.openCalls, 1);

      connection.resume();
      async.flushMicrotasks();

      expect(repo.openCalls, 2);
      expect(repo.requests.where((event) => event.hasPing()), hasLength(2));
      expect(
        connection.connectionState.value,
        ChatStreamConnectionState.connected,
      );
    });
  });
}
