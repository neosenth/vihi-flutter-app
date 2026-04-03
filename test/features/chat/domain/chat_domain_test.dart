import 'package:flutter_test/flutter_test.dart';
import 'package:vihi/features/chat/domain/chat_user_display.dart';
import 'package:vihi/features/chat/domain/chat_participant_helpers.dart';
import 'package:vihi/features/chat/domain/entities/peer_profile.dart';
import 'package:vihi/features/chat/domain/presence_state.dart';
import 'package:vihi_api/chat/v1/chat.pb.dart' as chatpb;

void main() {
  group('chatUserDisplayName', () {
    test('returns full name when firstName and lastName are set', () {
      expect(
        chatUserDisplayName(
          userId: 'uid1',
          firstName: 'John',
          lastName: 'Doe',
          username: 'johndoe',
        ),
        'John Doe',
      );
    });

    test('returns firstName only when lastName is empty', () {
      expect(
        chatUserDisplayName(
          userId: 'uid1',
          firstName: 'John',
          lastName: '',
          username: 'johndoe',
        ),
        'John',
      );
    });

    test('returns username when no name is set', () {
      expect(
        chatUserDisplayName(
          userId: 'uid1',
          firstName: '',
          lastName: '',
          username: 'johndoe',
        ),
        'johndoe',
      );
    });

    test('returns truncated userId when name and username are both empty', () {
      const uid = 'abcdefghijklmnopqrstuvwx';
      expect(
        chatUserDisplayName(
          userId: uid,
          firstName: '',
          lastName: '',
          username: '',
        ),
        '${uid.substring(0, 8)}…',
      );
    });

    test('returns userId verbatim when it is <= 12 chars', () {
      const uid = 'short123';
      expect(chatUserDisplayName(userId: uid), uid);
    });

    test('returns l10n fallback when all fields are empty', () {
      expect(
        chatUserDisplayName(
          userId: '',
          firstName: '',
          lastName: '',
          username: '',
          l10nFallback: () => 'Unknown',
        ),
        'Unknown',
      );
    });

    test(
      'returns hardcoded fallback when l10nFallback is null and userId is empty',
      () {
        expect(
          chatUserDisplayName(
            userId: '',
            firstName: '',
            lastName: '',
            username: '',
          ),
          'Unknown',
        );
      },
    );

    test('trims whitespace from all fields', () {
      expect(
        chatUserDisplayName(
          userId: 'uid1',
          firstName: '  Alice  ',
          lastName: '  Smith  ',
          username: '  alice  ',
        ),
        'Alice Smith',
      );
    });

    test('priority: firstName+lastName wins over username', () {
      expect(
        chatUserDisplayName(
          userId: 'uid1',
          firstName: 'Alice',
          lastName: 'Smith',
          username: 'alice_username',
        ),
        'Alice Smith',
      );
    });

    test('priority: username wins over userId', () {
      expect(
        chatUserDisplayName(
          userId: 'uid-very-long-id',
          firstName: '',
          lastName: '',
          username: 'my_username',
        ),
        'my_username',
      );
    });
  });

  group('otherParticipantForDirectChat', () {
    chatpb.Participant makeParticipant(String userId) {
      return chatpb.Participant()..userId = userId;
    }

    test('returns the other participant in a 2-person chat', () {
      final me = makeParticipant('me-uid');
      final other = makeParticipant('other-uid');
      final result = otherParticipantForDirectChat('me-uid', [me, other]);
      expect(result, isNotNull);
      expect(result!.userId, 'other-uid');
    });

    test('returns null when list is empty', () {
      expect(otherParticipantForDirectChat('me-uid', []), isNull);
    });

    test('returns null when only self is in the list', () {
      final me = makeParticipant('me-uid');
      expect(otherParticipantForDirectChat('me-uid', [me]), isNull);
    });

    test('returns null when all participants have empty userId', () {
      final empty1 = chatpb.Participant()..userId = '';
      final empty2 = chatpb.Participant()..userId = '';
      expect(otherParticipantForDirectChat('me-uid', [empty1, empty2]), isNull);
    });

    test('skips participants with empty userId', () {
      final empty = chatpb.Participant()..userId = '';
      final other = makeParticipant('other-uid');
      final result = otherParticipantForDirectChat('me-uid', [empty, other]);
      expect(result?.userId, 'other-uid');
    });

    test('returns first non-self participant in a group', () {
      final me = makeParticipant('me-uid');
      final p1 = makeParticipant('user-1');
      final p2 = makeParticipant('user-2');
      final result = otherParticipantForDirectChat('me-uid', [me, p1, p2]);
      expect(result?.userId, 'user-1');
    });
  });

  group('PeerProfile', () {
    test('equality works correctly', () {
      const a = PeerProfile(
        userId: 'u1',
        displayName: 'Alice',
        avatarUrl: 'url',
      );
      const b = PeerProfile(
        userId: 'u1',
        displayName: 'Alice',
        avatarUrl: 'url',
      );
      expect(a, equals(b));
    });

    test('inequality when fields differ', () {
      const a = PeerProfile(userId: 'u1', displayName: 'Alice');
      const b = PeerProfile(userId: 'u2', displayName: 'Alice');
      expect(a, isNot(equals(b)));
    });

    test('avatarUrl defaults to null', () {
      const p = PeerProfile(userId: 'u1', displayName: 'Alice');
      expect(p.avatarUrl, isNull);
    });
  });

  group('PresenceState', () {
    test('PresenceOnline equality', () {
      expect(const PresenceOnline(), equals(const PresenceOnline()));
    });

    test('PresenceUnknown equality', () {
      expect(const PresenceUnknown(), equals(const PresenceUnknown()));
    });

    test('PresenceLastSeen equality by DateTime', () {
      final dt = DateTime(2024, 1, 1, 12, 0);
      expect(PresenceLastSeen(dt), equals(PresenceLastSeen(dt)));
    });

    test('PresenceLastSeen inequality for different DateTime', () {
      final dt1 = DateTime(2024, 1, 1, 12, 0);
      final dt2 = DateTime(2024, 1, 1, 13, 0);
      expect(PresenceLastSeen(dt1), isNot(equals(PresenceLastSeen(dt2))));
    });

    test('sealed class exhaustive switch compiles', () {
      // Exhaustiveness test — if a new subclass is added without updating the
      // switch, this test will fail to compile.
      PresenceState state = const PresenceUnknown();
      final label = switch (state) {
        PresenceOnline() => 'online',
        PresenceLastSeen() => 'last_seen',
        PresenceUnknown() => 'unknown',
      };
      expect(label, 'unknown');
    });
  });
}
