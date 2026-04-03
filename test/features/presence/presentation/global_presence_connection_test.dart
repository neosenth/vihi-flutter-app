import 'dart:async';

import 'package:fixnum/fixnum.dart';
import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vihi/features/presence/data/repositories/presence_repository.dart';
import 'package:vihi/features/presence/presentation/global_presence_connection.dart';
import 'package:vihi_api/user/v1/user.pb.dart' as userv1;

class _FakePresenceRepository implements PresenceRepository {
  final StreamController<userv1.PresenceEvent> _events =
      StreamController<userv1.PresenceEvent>.broadcast(sync: true);
  final List<userv1.PresenceCommand> commands = <userv1.PresenceCommand>[];
  StreamSubscription<userv1.PresenceCommand>? _inputSubscription;
  int presenceStreamCalls = 0;

  void emit(userv1.PresenceEvent event) {
    _events.add(event);
  }

  @override
  Future<PresenceResult<userv1.ActivityStatusSettings>>
  getActivityStatusSettings() {
    throw UnimplementedError();
  }

  @override
  Stream<userv1.PresenceEvent> presenceStream(
    Stream<userv1.PresenceCommand> input,
  ) {
    presenceStreamCalls++;
    _inputSubscription?.cancel();
    _inputSubscription = input.listen(commands.add);
    return _events.stream;
  }

  @override
  Future<PresenceResult<userv1.ActivityStatusSettings>>
  updateActivityStatusSettings({required bool showActivityStatus}) {
    throw UnimplementedError();
  }

  Future<void> dispose() async {
    await _inputSubscription?.cancel();
    await _events.close();
  }
}

void main() {
  test(
    'starts lazily, bootstraps once, diffs watch changes, and idles closed',
    () {
      fakeAsync((async) {
        final repo = _FakePresenceRepository();
        final snapshots = <List<userv1.PresenceEntry>>[];
        final deltas =
            <({List<userv1.PresenceEntry> upserts, List<String> removed})>[];
        final reconnects = <String>[];

        final connection = GlobalPresenceConnection(
          currentUserId: 'viewer',
          onSnapshotReceived: snapshots.add,
          onDeltaReceived: (upserts, removed) {
            deltas.add((upserts: upserts, removed: removed));
          },
          onReconnectStarted: () => reconnects.add('reconnect'),
        );
        addTearDown(() async {
          connection.dispose();
          await repo.dispose();
        });

        connection.start(repo);
        async.flushMicrotasks();
        expect(repo.presenceStreamCalls, 0);
        expect(
          connection.connectionState.value,
          GlobalPresenceConnectionState.disconnected,
        );

        connection.replaceWatchSet({'user-1'});
        async.flushMicrotasks();
        expect(repo.presenceStreamCalls, 1);
        expect(repo.commands, hasLength(1));
        expect(
          repo.commands.single.whichCommand(),
          userv1.PresenceCommand_Command.ping,
        );

        repo.emit(
          userv1.PresenceEvent(
            ready: userv1.Ready(sessionId: 'session-1', serverTimeMs: Int64(1)),
          ),
        );
        async.flushMicrotasks();
        expect(repo.commands, hasLength(2));
        expect(
          repo.commands.last.whichCommand(),
          userv1.PresenceCommand_Command.watchReplace,
        );
        expect(repo.commands.last.watchReplace.userIds, ['user-1']);
        expect(
          connection.connectionState.value,
          GlobalPresenceConnectionState.connected,
        );

        repo.emit(
          userv1.PresenceEvent(
            snapshot: userv1.PresenceSnapshot(
              entries: [
                userv1.PresenceEntry(
                  userId: 'user-1',
                  state: userv1.PresenceState.PRESENCE_STATE_ONLINE,
                ),
              ],
            ),
          ),
        );
        async.flushMicrotasks();
        expect(snapshots, hasLength(1));

        connection.replaceWatchSet({'user-1', 'user-2'});
        async.elapse(const Duration(milliseconds: 160));
        async.flushMicrotasks();
        expect(repo.commands, hasLength(3));
        expect(
          repo.commands.last.whichCommand(),
          userv1.PresenceCommand_Command.watchAdd,
        );
        expect(repo.commands.last.watchAdd.userIds, ['user-2']);

        connection.replaceWatchSet({'user-2'});
        async.elapse(const Duration(milliseconds: 160));
        async.flushMicrotasks();
        expect(repo.commands, hasLength(4));
        expect(
          repo.commands.last.whichCommand(),
          userv1.PresenceCommand_Command.watchRemove,
        );
        expect(repo.commands.last.watchRemove.userIds, ['user-1']);

        repo.emit(
          userv1.PresenceEvent(
            delta: userv1.PresenceDelta(
              upserts: [
                userv1.PresenceEntry(
                  userId: 'user-2',
                  state: userv1.PresenceState.PRESENCE_STATE_OFFLINE,
                ),
              ],
              removedUserIds: ['user-1'],
            ),
          ),
        );
        async.flushMicrotasks();
        expect(deltas, hasLength(1));
        expect(deltas.single.removed, ['user-1']);

        connection.replaceWatchSet(const <String>{});
        async.elapse(const Duration(milliseconds: 160));
        async.flushMicrotasks();
        expect(repo.commands, hasLength(5));
        expect(
          repo.commands.last.whichCommand(),
          userv1.PresenceCommand_Command.watchRemove,
        );
        expect(repo.commands.last.watchRemove.userIds, ['user-2']);
        expect(
          connection.connectionState.value,
          GlobalPresenceConnectionState.connected,
        );

        async.elapse(const Duration(seconds: 10));
        async.flushMicrotasks();
        expect(
          connection.connectionState.value,
          GlobalPresenceConnectionState.disconnected,
        );
        expect(reconnects, isEmpty);
      });
    },
  );
}
