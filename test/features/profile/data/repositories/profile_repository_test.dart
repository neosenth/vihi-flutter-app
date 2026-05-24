import 'package:connectrpc/connect.dart';
import 'package:fixnum/fixnum.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vihi/core/storage/auth_storage.dart';
import 'package:vihi/features/profile/data/repositories/profile_repository.dart';
import 'package:vihi_api/common/v1/pagination.pb.dart' as common;
import 'package:vihi_api/feed/v1/feed.pb.dart' as feedv1;
import 'package:vihi_api/gig/v1/gig.pb.dart' as gigv1;
import 'package:vihi_api/interaction/v1/interaction.pb.dart' as iv1;
import 'package:vihi_api/notification/v1/notification.pb.dart' as notif;
import 'package:vihi_api/user/v1/user.pb.dart' as userv1;

void main() {
  group('ProfileRepository notification preferences', () {
    test('maps GetPreferences response into app model', () async {
      final transport = _FakeTransport()
        ..registerUnary(
          '/notification.v1.NotificationService/GetPreferences',
          (message) => notif.GetPreferencesResponse(
            preferences: notif.NotificationPreferences(
              pauseAll: true,
              newGigPostings: false,
              quoteStatusUpdates: true,
              messages: false,
              comments: true,
              mentions: false,
              marketing: true,
              newsletter: true,
              likes: false,
              follows: true,
              replies: false,
              videoUpdates: true,
            ),
          ),
        );

      final repository = ProfileRepository(transport, _FakeAuthStorage());

      final result = await repository.getNotificationPreferences();

      expect(result.isSuccess, isTrue);
      expect(result.data, isNotNull);
      expect(result.data!.pauseAll, isTrue);
      expect(result.data!.newGigPostings, isFalse);
      expect(result.data!.quoteStatusUpdates, isTrue);
      expect(result.data!.directMessages, isFalse);
      expect(result.data!.comments, isTrue);
      expect(result.data!.mentions, isFalse);
      expect(result.data!.personalizedOffers, isTrue);
      expect(result.data!.newsletter, isTrue);
      expect(result.data!.likes, isFalse);
      expect(result.data!.follows, isTrue);
      expect(result.data!.replies, isFalse);
      expect(result.data!.videoUpdates, isTrue);
    });

    test('merges hidden server fields when updating preferences', () async {
      final transport = _FakeTransport();
      final current = notif.NotificationPreferences(
        likes: true,
        comments: true,
        follows: false,
        mentions: true,
        replies: false,
        messages: true,
        videoUpdates: false,
        marketing: false,
        quietHoursStart: '22:00',
        quietHoursEnd: '07:00',
        locale: 'hi-IN',
        pauseAll: false,
        newGigPostings: true,
        quoteStatusUpdates: true,
        newsletter: false,
      );

      transport
        ..registerUnary(
          '/notification.v1.NotificationService/GetPreferences',
          (message) => notif.GetPreferencesResponse(preferences: current),
        )
        ..registerUnary(
          '/notification.v1.NotificationService/UpdatePreferences',
          (message) {
            final request = message as notif.UpdatePreferencesRequest;
            return notif.UpdatePreferencesResponse(
              preferences: request.preferences,
            );
          },
        );

      final repository = ProfileRepository(transport, _FakeAuthStorage());

      final result = await repository.updateNotificationPreferences(
        const NotificationPreferences(
          pauseAll: true,
          newGigPostings: false,
          quoteStatusUpdates: false,
          directMessages: false,
          comments: true,
          mentions: true,
          personalizedOffers: true,
          newsletter: true,
          likes: true,
          follows: false,
          replies: false,
          videoUpdates: false,
        ),
      );

      expect(result.isSuccess, isTrue);

      final request = transport.lastRequestFor<notif.UpdatePreferencesRequest>(
        '/notification.v1.NotificationService/UpdatePreferences',
      );
      expect(request, isNotNull);
      expect(request!.preferences.quietHoursStart, '22:00');
      expect(request.preferences.quietHoursEnd, '07:00');
      expect(request.preferences.locale, 'hi-IN');
      expect(request.preferences.pauseAll, isTrue);
      expect(request.preferences.newGigPostings, isFalse);
      expect(request.preferences.quoteStatusUpdates, isFalse);
      expect(request.preferences.messages, isFalse);
      expect(request.preferences.marketing, isTrue);
      expect(request.preferences.newsletter, isTrue);
      expect(request.preferences.likes, isTrue);
      expect(request.preferences.follows, isFalse);
      expect(request.preferences.videoUpdates, isFalse);
    });
  });

  group('ProfileRepository reportUser', () {
    test('passes proto report reason through to interaction rpc', () async {
      final transport = _FakeTransport()
        ..registerUnary(
          '/interaction.v1.InteractionService/ReportUser',
          (message) => iv1.ReportUserResponse(success: true, reportId: 'r-1'),
        );

      final repository = ProfileRepository(transport, _FakeAuthStorage());

      final result = await repository.reportUser(
        'reported-user-1',
        reason: iv1.UserReportReason.USER_REPORT_REASON_FAKE,
        details: 'pretending to be someone else',
      );

      expect(result.isSuccess, isTrue);

      final request = transport.lastRequestFor<iv1.ReportUserRequest>(
        '/interaction.v1.InteractionService/ReportUser',
      );
      expect(request, isNotNull);
      expect(request!.userId, 'reported-user-1');
      expect(request.reason, iv1.UserReportReason.USER_REPORT_REASON_FAKE);
      expect(request.details, 'pretending to be someone else');
    });

    test('maps suspicious reason one-to-one for report user', () async {
      final transport = _FakeTransport()
        ..registerUnary(
          '/interaction.v1.InteractionService/ReportUser',
          (message) => iv1.ReportUserResponse(success: true, reportId: 'r-2'),
        );

      final repository = ProfileRepository(transport, _FakeAuthStorage());

      final result = await repository.reportUser(
        'reported-user-2',
        reason: iv1.UserReportReason.USER_REPORT_REASON_SUSPICIOUS,
      );

      expect(result.isSuccess, isTrue);

      final request = transport.lastRequestFor<iv1.ReportUserRequest>(
        '/interaction.v1.InteractionService/ReportUser',
      );
      expect(request, isNotNull);
      expect(
        request!.reason,
        iv1.UserReportReason.USER_REPORT_REASON_SUSPICIOUS,
      );
      expect(request.details, isEmpty);
    });

    test('surfaces connect errors from report user rpc', () async {
      final transport = _FakeTransport()
        ..registerUnary(
          '/interaction.v1.InteractionService/ReportUser',
          (message) =>
              throw ConnectException(Code.invalidArgument, 'backend said no'),
        );

      final repository = ProfileRepository(transport, _FakeAuthStorage());

      final result = await repository.reportUser(
        'reported-user-3',
        reason: iv1.UserReportReason.USER_REPORT_REASON_OTHER,
        details: 'details',
      );

      expect(result.isSuccess, isFalse);
      expect(result.error, 'backend said no');
    });
  });

  group('ProfileRepository getBlockStatus', () {
    test('maps directional public block status fields', () async {
      final transport = _FakeTransport()
        ..registerUnary(
          '/user.v1.UserService/GetBlockStatus',
          (message) => userv1.GetBlockStatusResponse(
            blocked: true,
            requesterBlockedTarget: true,
            targetBlockedRequester: false,
          ),
        );

      final repository = ProfileRepository(transport, _FakeAuthStorage());

      final result = await repository.getBlockStatus('target-user-1');

      expect(result.isSuccess, isTrue);
      expect(result.data, isNotNull);
      expect(result.data!.blocked, isTrue);
      expect(result.data!.requesterBlockedTarget, isTrue);
      expect(result.data!.targetBlockedRequester, isFalse);

      final request = transport.lastRequestFor<userv1.GetBlockStatusRequest>(
        '/user.v1.UserService/GetBlockStatus',
      );
      expect(request, isNotNull);
      expect(request!.requesterId, 'user-1');
      expect(request.targetUserId, 'target-user-1');
    });
  });

  group('ProfileRepository gig summaries', () {
    test('getUserProfile maps creator feed total into posts count', () async {
      final transport = _FakeTransport()
        ..registerUnary(
          '/user.v1.UserService/GetUser',
          (message) => userv1.GetUserResponse(
            user: userv1.PublicUser(
              id: 'user-1',
              username: 'worker1',
              followerCount: Int64(42),
            ),
          ),
        )
        ..registerUnary(
          '/feed.v1.FeedService/GetCreatorFeed',
          (message) => feedv1.GetCreatorFeedResponse(
            pagination: common.PaginationResponse(totalItems: Int64(7)),
          ),
        )
        ..registerUnary(
          '/gig.v1.GigService/GetUserRatingSummary',
          (message) => gigv1.GetUserRatingSummaryResponse(
            summary: gigv1.UserRatingSummary(),
          ),
        )
        ..registerUnary(
          '/gig.v1.GigService/GetUserGigSummary',
          (message) =>
              gigv1.GetUserGigSummaryResponse(summary: gigv1.UserGigSummary()),
        );

      final repository = ProfileRepository(transport, _FakeAuthStorage());
      final result = await repository.getUserProfile('user-1');

      expect(result.isSuccess, isTrue);
      expect(result.data?.postsCount, '7');

      final request = transport.lastRequestFor<feedv1.GetCreatorFeedRequest>(
        '/feed.v1.FeedService/GetCreatorFeed',
      );
      expect(request, isNotNull);
      expect(request!.creatorId, 'user-1');
      expect(request.pagination.page, 1);
      expect(request.pagination.pageSize, 1);
    });

    test('maps get user gig summary response', () async {
      final transport = _FakeTransport()
        ..registerUnary(
          '/gig.v1.GigService/GetUserGigSummary',
          (message) => gigv1.GetUserGigSummaryResponse(
            summary: gigv1.UserGigSummary(
              userId: 'user-1',
              postedGigsCount: 7,
              completedGigsAsProCount: 4,
              gigsCount: 11,
            ),
          ),
        );

      final repository = ProfileRepository(transport, _FakeAuthStorage());
      final result = await repository.getUserGigSummary('user-1');

      expect(result.isSuccess, isTrue);
      expect(result.data, isNotNull);
      expect(result.data!.postedGigsCount, 7);
      expect(result.data!.completedGigsAsProCount, 4);
      expect(result.data!.gigsCount, 11);
    });

    test(
      'getUserProfile falls back to zeroed gig stats when summary RPCs fail',
      () async {
        final transport = _FakeTransport()
          ..registerUnary(
            '/user.v1.UserService/GetUser',
            (message) => userv1.GetUserResponse(
              user: userv1.PublicUser(
                id: 'user-1',
                username: 'worker1',
                firstName: 'Worker',
                lastName: 'One',
                followerCount: Int64(42),
                isFollowing: true,
              ),
            ),
          )
          ..registerUnary(
            '/gig.v1.GigService/GetUserRatingSummary',
            (message) => throw ConnectException(
              Code.unavailable,
              'rating service unavailable',
            ),
          )
          ..registerUnary(
            '/gig.v1.GigService/GetUserGigSummary',
            (message) => throw ConnectException(
              Code.unavailable,
              'gig summary unavailable',
            ),
          );

        final repository = ProfileRepository(transport, _FakeAuthStorage());
        final result = await repository.getUserProfile('user-1');

        expect(result.isSuccess, isTrue);
        expect(result.data, isNotNull);
        expect(result.data!.username, 'worker1');
        expect(result.data!.displayName, 'Worker One');
        expect(result.data!.followersCount, '42');
        expect(result.data!.rating, '0.0');
        expect(result.data!.gigsCount, '0');
        expect(result.data!.totalRatings, '0');
        expect(result.data!.isFollowing, isTrue);
      },
    );
  });

  group('ProfileRepository feed discovery settings', () {
    test('maps get feed discovery settings response into app model', () async {
      final transport = _FakeTransport()
        ..registerUnary(
          '/user.v1.UserService/GetFeedDiscoverySettings',
          (message) => userv1.GetFeedDiscoverySettingsResponse(
            settings: userv1.FeedDiscoverySettings(
              showOnlyNearbyGigs: true,
              gigRadiusKm: 125,
            ),
          ),
        );

      final repository = ProfileRepository(transport, _FakeAuthStorage());

      final result = await repository.getFeedDiscoverySettings();

      expect(result.isSuccess, isTrue);
      expect(result.data, isNotNull);
      expect(result.data!.showOnlyNearbyGigs, isTrue);
      expect(result.data!.gigRadiusKm, 125);
    });

    test('sends full replacement settings update payload', () async {
      final transport = _FakeTransport()
        ..registerUnary(
          '/user.v1.UserService/UpdateFeedDiscoverySettings',
          (message) => userv1.UpdateFeedDiscoverySettingsResponse(
            settings:
                (message as userv1.UpdateFeedDiscoverySettingsRequest).settings,
          ),
        );

      final repository = ProfileRepository(transport, _FakeAuthStorage());

      final result = await repository.updateFeedDiscoverySettings(
        showOnlyNearbyGigs: false,
        gigRadiusKm: 175,
      );

      expect(result.isSuccess, isTrue);
      expect(result.data, isNotNull);
      expect(result.data!.showOnlyNearbyGigs, isFalse);
      expect(result.data!.gigRadiusKm, 175);

      final request = transport
          .lastRequestFor<userv1.UpdateFeedDiscoverySettingsRequest>(
            '/user.v1.UserService/UpdateFeedDiscoverySettings',
          );
      expect(request, isNotNull);
      expect(request!.settings.showOnlyNearbyGigs, isFalse);
      expect(request.settings.gigRadiusKm, 175);
    });
  });

  group('ProfileRepository support ticket', () {
    test('submits support ticket without attachments', () async {
      final transport = _FakeTransport()
        ..registerUnary(
          '/user.v1.UserService/CreateSupportTicket',
          (message) => userv1.CreateSupportTicketResponse(
            ticketId: 'ticket-1',
            success: true,
            createdAt: Int64(123456),
          ),
        );

      final repository = ProfileRepository(transport, _FakeAuthStorage());

      final result = await repository.submitSupportTicket(
        title: 'Unable to upload video',
        description: 'Upload stops before completing',
        attachmentPaths: const [],
        appVersion: 'v1.2.3+45',
        platform: 'android',
        locale: 'en-IN',
        entryPoint: 'contact_support_report_problem',
      );

      expect(result.isSuccess, isTrue);
      expect(result.data?.ticketId, 'ticket-1');

      final request = transport
          .lastRequestFor<userv1.CreateSupportTicketRequest>(
            '/user.v1.UserService/CreateSupportTicket',
          );
      expect(request, isNotNull);
      expect(request!.title, 'Unable to upload video');
      expect(request.description, 'Upload stops before completing');
      expect(request.attachments, isEmpty);
      expect(request.appVersion, 'v1.2.3+45');
      expect(request.platform, 'android');
      expect(request.locale, 'en-IN');
      expect(request.entryPoint, 'contact_support_report_problem');
    });

    test('surfaces backend error when support ticket create fails', () async {
      final transport = _FakeTransport()
        ..registerUnary(
          '/user.v1.UserService/CreateSupportTicket',
          (message) =>
              throw ConnectException(Code.invalidArgument, 'title is required'),
        );

      final repository = ProfileRepository(transport, _FakeAuthStorage());

      final result = await repository.submitSupportTicket(
        title: 'Unable to upload video',
        description: 'Details',
        attachmentPaths: const [],
      );

      expect(result.isSuccess, isFalse);
      expect(result.error, 'title is required');
    });

    test('fails locally before upload when title is blank', () async {
      final transport = _FakeTransport();
      final repository = ProfileRepository(transport, _FakeAuthStorage());

      final result = await repository.submitSupportTicket(
        title: '   ',
        description: 'Details',
        attachmentPaths: const [],
      );

      expect(result.isSuccess, isFalse);
      expect(result.error, 'Issue title is required');
      expect(
        transport.lastRequestFor<userv1.CreateSupportTicketRequest>(
          '/user.v1.UserService/CreateSupportTicket',
        ),
        isNull,
      );
    });

    test('fails locally when attachment count exceeds limit', () async {
      final transport = _FakeTransport();
      final repository = ProfileRepository(transport, _FakeAuthStorage());

      final result = await repository.submitSupportTicket(
        title: 'Unable to upload video',
        description: 'Details',
        attachmentPaths: const ['a.jpg', 'b.jpg', 'c.jpg', 'd.jpg'],
      );

      expect(result.isSuccess, isFalse);
      expect(result.error, 'Up to 3 attachments are allowed');
    });
  });
}

class _FakeTransport implements Transport {
  final Map<String, Object Function(Object message)> _unaryHandlers = {};
  final List<_UnaryCall> _calls = [];

  void registerUnary(
    String procedure,
    Object Function(Object message) handler,
  ) {
    _unaryHandlers[procedure] = handler;
  }

  T? lastRequestFor<T>(String procedure) {
    for (final call in _calls.reversed) {
      if (call.procedure == procedure) {
        return call.message as T;
      }
    }
    return null;
  }

  @override
  Future<UnaryResponse<I, O>> unary<I extends Object, O extends Object>(
    Spec<I, O> spec,
    I input, [
    CallOptions? options,
  ]) async {
    _calls.add(_UnaryCall(spec.procedure, input));
    final handler = _unaryHandlers[spec.procedure];
    if (handler == null) {
      throw StateError('No unary handler registered for ${spec.procedure}');
    }
    final output = handler(input) as O;
    return UnaryResponse<I, O>(spec, Headers(), output, Headers());
  }

  @override
  Future<StreamResponse<I, O>> stream<I extends Object, O extends Object>(
    Spec<I, O> spec,
    Stream<I> input, [
    CallOptions? options,
  ]) {
    throw UnimplementedError();
  }
}

class _UnaryCall {
  const _UnaryCall(this.procedure, this.message);

  final String procedure;
  final Object message;
}

class _FakeAuthStorage extends AuthStorage {
  _FakeAuthStorage() : super(const FlutterSecureStorage());

  @override
  Future<String?> getUserId() async => 'user-1';
}
