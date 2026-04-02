import 'dart:async';

import 'package:connectrpc/connect.dart';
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

  final StreamController<chatv1.ChatEvent> _events =
      StreamController<chatv1.ChatEvent>.broadcast(sync: true);
  StreamSubscription<chatv1.ChatEvent>? _inputSubscription;
  int openCalls = 0;

  @override
  Stream<chatv1.ChatEvent> openMessageStream(Stream<chatv1.ChatEvent> request) {
    openCalls++;
    _inputSubscription?.cancel();
    _inputSubscription = request.listen((_) {});
    return _events.stream;
  }

  Future<void> dispose() async {
    await _inputSubscription?.cancel();
    await _events.close();
  }
}

void main() {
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
}
