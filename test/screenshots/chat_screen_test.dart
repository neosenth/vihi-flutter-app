// Pivot-audit screenshot (best-effort): the 1:1 chat conversation screen.
// The chat screen is the most provider-entangled surface in the app; this
// renders it with a mock peer + mock message list by overriding the chat
// session notifier and peer resolver. The in-chat gig workflow ribbon needs
// populated ConversationWorkflowViews and is left empty here.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:visibility_detector/visibility_detector.dart';
import 'package:vihi_api/user/v1/user.pb.dart' as userpb;

import 'package:vihi/core/router/chat_route_args.dart';
import 'package:vihi/features/chat/domain/entities/chat_message.dart';
import 'package:vihi/features/chat/domain/entities/peer_profile.dart';
import 'package:vihi/features/chat/domain/presence_state.dart';
import 'package:vihi/features/chat/presentation/providers/presence_store.dart';
import 'package:vihi/features/chat/presentation/providers/chat_peer_resolver.dart';
import 'package:vihi/features/chat/presentation/providers/chat_session_notifier.dart';
import 'package:vihi/features/chat/presentation/screens/chat_screen.dart';
import 'package:vihi/shared/providers/auth_state_provider.dart';

import '_harness.dart';

class _FakeAuthNotifier extends AuthStateNotifier {
  _FakeAuthNotifier(this._userId);
  final String _userId;
  @override
  Future<AuthState> build() async => AuthState(
    status: AuthStatus.authenticated,
    user: userpb.User(id: _userId, username: 'me_user', firstName: 'Me'),
    username: 'me_user',
    displayName: 'Me',
    onboardingCompleted: true,
  );
}

void _stubConnectivity() {
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  const methodChannel = MethodChannel('dev.fluttercommunity.plus/connectivity');
  messenger.setMockMethodCallHandler(methodChannel, (call) async {
    if (call.method == 'check') return <String>['wifi'];
    return null;
  });
  messenger.setMockStreamHandler(
    const EventChannel('dev.fluttercommunity.plus/connectivity_status'),
    MockStreamHandler.inline(
      onListen: (args, sink) => sink.success(<String>['wifi']),
    ),
  );
}

ChatMessage _msg(String text, {required bool isMe, int minsAgo = 5}) =>
    ChatMessage(
      id: 'm_${text.hashCode}',
      text: text,
      isMe: isMe,
      time: DateTime.now().subtract(Duration(minutes: minsAgo)),
      readByMe: true,
    );

/// Stub chat session with an already-loaded message list (no network). All the
/// methods the screen invokes on open are no-ops so no streams / retry timers
/// start (which would leave timers pending at test teardown).
class _StubChatSessionNotifier extends ChatSessionNotifier {
  _StubChatSessionNotifier(super.familyKey);

  @override
  Future<void> ensureFreshSessionOnOpen() async {}

  @override
  Future<void> loadOlderMessages() async {}

  @override
  ChatSessionState build() => ChatSessionState(
    conversationIdFromArgs: 'conv1',
    resolvedConversationId: 'conv1',
    loadedFromApi: true,
    hasMoreOlder: false,
    workflowViewsLoaded: true,
    messages: [
      _msg('Hi! Saw your gig for the kitchen sink leak.', isMe: false, minsAgo: 40),
      _msg('Yes! When can you come take a look?', isMe: true, minsAgo: 38),
      _msg('I can come by this evening around 6pm. Parts included.', isMe: false, minsAgo: 35),
      _msg('Perfect, that works. See you then.', isMe: true, minsAgo: 33),
      _msg('Great, I will message when I am on the way.', isMe: false, minsAgo: 5),
    ],
  );
}

void main() {
  setUpAll(() async {
    await prepareTestEnv();
    _stubConnectivity();
    // Make VisibilityDetector fire synchronously so it doesn't leave a 500ms
    // debounce timer pending when the widget tree is torn down after capture.
    VisibilityDetectorController.instance.updateInterval = Duration.zero;
  });

  // 06 — chat conversation (mock peer + messages). Best-effort.
  testWidgets('06 chat', (tester) async {
    const args = ChatRouteArgs(
      conversationId: 'conv1',
      otherUserId: 'pro1',
      hintDisplayName: 'Ravi Plumbing Co.',
      gigId: 'g1',
    );
    final sessionKey = chatSessionFamilyKey(args);
    await captureScreen(
      tester,
      name: '06_chat',
      overrides: [
        authStateProvider.overrideWith(() => _FakeAuthNotifier('me')),
        chatSessionNotifierProvider(
          sessionKey,
        ).overrideWith(() => _StubChatSessionNotifier(sessionKey)),
        chatPeerResolverProvider(
          ChatPeerResolverKey.fromArgs(args),
        ).overrideWith(
          (ref) async => const PeerProfile(
            userId: 'pro1',
            displayName: 'Ravi Plumbing Co.',
          ),
        ),
        presenceForUserProvider('pro1').overrideWithValue(
          const PresenceUnknown(),
        ),
      ],
      child: const ChatScreen(args: args),
    );
  });
}
