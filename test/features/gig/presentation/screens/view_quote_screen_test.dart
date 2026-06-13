import 'package:connectrpc/connect.dart';
import 'package:fixnum/fixnum.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:vihi/core/network/media_token_provider.dart';
import 'package:vihi/core/router/app_routes.dart';
import 'package:vihi/core/router/chat_route_args.dart';
import 'package:vihi/features/gig/data/repositories/gig_repository.dart';
import 'package:vihi/features/gig/presentation/screens/view_quote_screen.dart';
import 'package:vihi/l10n/app_localizations.dart';
import 'package:vihi_api/gig/v1/gig.pb.dart' as gigv1;

class _NoopTransport implements Transport {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeGigRepository extends GigRepository {
  _FakeGigRepository(this.response) : super(_NoopTransport());

  final gigv1.GetQuoteDetailViewResponse response;

  @override
  Future<GigResult<gigv1.GetQuoteDetailViewResponse>> getQuoteDetailView(
    String quoteId,
  ) async {
    return GigResult.success(response);
  }
}

Widget _harness(gigv1.QuoteDetailView view) {
  final router = GoRouter(
    initialLocation: '/',
    routes: [
      GoRoute(
        path: '/',
        builder: (_, state) => ViewQuoteScreen(quoteId: view.quoteId),
      ),
      GoRoute(
        path: AppRoutes.chat,
        builder: (_, state) {
          final args = state.extra as ChatRouteArgs;
          return Scaffold(
            body: Center(
              child: Text(
                'chat:${args.conversationId ?? ''}:${args.otherUserId ?? ''}',
              ),
            ),
          );
        },
      ),
    ],
  );

  return ProviderScope(
    overrides: [
      gigRepositoryProvider.overrideWithValue(
        _FakeGigRepository(gigv1.GetQuoteDetailViewResponse(view: view)),
      ),
      mediaTokenProvider.overrideWith(_StaticMediaTokenNotifier.new),
    ],
    child: MaterialApp.router(
      routerConfig: router,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
    ),
  );
}

class _StaticMediaTokenNotifier extends MediaTokenNotifier {
  @override
  String? build() => null;
}

gigv1.QuoteDetailView _view(gigv1.QuoteDetailActionState actionState) {
  return gigv1.QuoteDetailView(
    quoteId: 'quote-1',
    gigId: 'gig-1',
    contentId: 'content-1',
    gigTitle: 'Sink Repair Job',
    urgency: gigv1.GigUrgency.GIG_URGENCY_URGENT,
    gigDescription: 'Kitchen sink pipe is leaking from the joint.',
    gigMediaUrl: 'https://cdn.example.com/gig.jpg',
    locationLabel: 'Green Park, New Delhi',
    createdAt: Int64(DateTime.now().millisecondsSinceEpoch ~/ 1000),
    quoteStatus: switch (actionState) {
      gigv1.QuoteDetailActionState.QUOTE_DETAIL_ACTION_STATE_PENDING =>
        gigv1.QuoteStatus.QUOTE_STATUS_PENDING,
      gigv1.QuoteDetailActionState.QUOTE_DETAIL_ACTION_STATE_MESSAGE =>
        gigv1.QuoteStatus.QUOTE_STATUS_ACCEPTED,
      gigv1.QuoteDetailActionState.QUOTE_DETAIL_ACTION_STATE_REJECTED =>
        gigv1.QuoteStatus.QUOTE_STATUS_REJECTED,
      gigv1.QuoteDetailActionState.QUOTE_DETAIL_ACTION_STATE_WITHDRAWN =>
        gigv1.QuoteStatus.QUOTE_STATUS_WITHDRAWN,
      gigv1.QuoteDetailActionState.QUOTE_DETAIL_ACTION_STATE_UNSPECIFIED =>
        gigv1.QuoteStatus.QUOTE_STATUS_UNSPECIFIED,
      _ => gigv1.QuoteStatus.QUOTE_STATUS_UNSPECIFIED,
    },
    actionState: actionState,
    quote: gigv1.Quote(
      id: 'quote-1',
      gigId: 'gig-1',
      quoterId: 'worker-1',
      amount: Int64(1200),
      currency: 'INR',
      pitch: 'I can fix this quickly.',
      status: switch (actionState) {
        gigv1.QuoteDetailActionState.QUOTE_DETAIL_ACTION_STATE_PENDING =>
          gigv1.QuoteStatus.QUOTE_STATUS_PENDING,
        gigv1.QuoteDetailActionState.QUOTE_DETAIL_ACTION_STATE_MESSAGE =>
          gigv1.QuoteStatus.QUOTE_STATUS_ACCEPTED,
        gigv1.QuoteDetailActionState.QUOTE_DETAIL_ACTION_STATE_REJECTED =>
          gigv1.QuoteStatus.QUOTE_STATUS_REJECTED,
        gigv1.QuoteDetailActionState.QUOTE_DETAIL_ACTION_STATE_WITHDRAWN =>
          gigv1.QuoteStatus.QUOTE_STATUS_WITHDRAWN,
        gigv1.QuoteDetailActionState.QUOTE_DETAIL_ACTION_STATE_UNSPECIFIED =>
          gigv1.QuoteStatus.QUOTE_STATUS_UNSPECIFIED,
        _ => gigv1.QuoteStatus.QUOTE_STATUS_UNSPECIFIED,
      },
    ),
    quoter: gigv1.UserSummary(
      userId: 'worker-1',
      username: 'rohit.sharma',
      displayName: 'Rohit Sharma',
      avatarUrl: '',
    ),
    quoterRatingSummary: gigv1.UserRatingSummary(
      userId: 'worker-1',
      avgRating: 4.8,
      totalRatings: 12,
      completedGigsAsPro: 12,
    ),
    badges: const [gigv1.QuoteBadge.QUOTE_BADGE_BEST_MATCH],
    conversationId: 'conversation-1',
  );
}

void main() {
  testWidgets('pending view quote shows reject and accept actions', (
    tester,
  ) async {
    await tester.pumpWidget(
      _harness(
        _view(gigv1.QuoteDetailActionState.QUOTE_DETAIL_ACTION_STATE_PENDING),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('View Quote'), findsOneWidget);
    expect(find.text('Reject'), findsOneWidget);
    expect(find.text('Accept'), findsOneWidget);
    expect(find.text('Message'), findsNothing);
  });

  testWidgets('accepted view quote shows message button and opens chat', (
    tester,
  ) async {
    await tester.pumpWidget(
      _harness(
        _view(gigv1.QuoteDetailActionState.QUOTE_DETAIL_ACTION_STATE_MESSAGE),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Message'), findsOneWidget);
    expect(find.text('Reject'), findsNothing);
    expect(find.text('Accept'), findsNothing);

    await tester.tap(find.text('Message'));
    await tester.pumpAndSettle();

    expect(find.text('chat:conversation-1:worker-1'), findsOneWidget);
  });

  testWidgets('rejected view quote shows terminal rejected state', (
    tester,
  ) async {
    await tester.pumpWidget(
      _harness(
        _view(gigv1.QuoteDetailActionState.QUOTE_DETAIL_ACTION_STATE_REJECTED),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Not selected'), findsWidgets);
    expect(find.text('Reject'), findsNothing);
    expect(find.text('Accept'), findsNothing);
    expect(find.text('Message'), findsNothing);
  });
}
