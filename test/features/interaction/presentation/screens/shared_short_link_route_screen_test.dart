import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:vihi/core/router/app_routes.dart';
import 'package:vihi/features/interaction/data/repositories/share_link_repository.dart';
import 'package:vihi/features/interaction/presentation/screens/shared_short_link_route_screen.dart';

class _FakeShareLinkRepository extends ShareLinkRepository {
  _FakeShareLinkRepository() : super(baseUrl: 'https://vihi.neosenth.com');

  ResolveShortLinkResult? nextResolved;

  @override
  Future<ResolveShortLinkResult?> resolveShortLink(String shortCode) async {
    return nextResolved;
  }
}

void main() {
  testWidgets('shared short link route resolves into shared video route', (
    tester,
  ) async {
    final repository = _FakeShareLinkRepository()
      ..nextResolved = const ResolveShortLinkResult(
        shortCode: 'abc123',
        targetType: 'content',
        redirectUrl:
            'https://vihi.neosenth.com/v/394875f7-34ff-4aeb-bbdd-c6145c0ee808',
        appPath: '/v/394875f7-34ff-4aeb-bbdd-c6145c0ee808',
        contentId: '394875f7-34ff-4aeb-bbdd-c6145c0ee808',
      );

    final router = GoRouter(
      initialLocation: '/s/abc123',
      routes: [
        GoRoute(
          path: AppRoutes.sharedShortLinkPath,
          builder: (context, state) => SharedShortLinkRouteScreen(
            shortCode: state.pathParameters['shortCode'] ?? '',
          ),
        ),
        GoRoute(
          path: AppRoutes.videoSharePath,
          builder: (context, state) => Text(
            'Video:${state.pathParameters['contentId']}',
            textDirection: TextDirection.ltr,
          ),
        ),
        GoRoute(
          path: AppRoutes.sharedProfilePath,
          builder: (context, state) => Text(
            'Profile:${state.pathParameters['username']}',
            textDirection: TextDirection.ltr,
          ),
        ),
      ],
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          shareLinkRepositoryProvider.overrideWith((ref) => repository),
        ],
        child: MaterialApp.router(routerConfig: router),
      ),
    );

    await tester.pumpAndSettle();

    expect(
      find.text('Video:394875f7-34ff-4aeb-bbdd-c6145c0ee808'),
      findsOneWidget,
    );
  });
}
