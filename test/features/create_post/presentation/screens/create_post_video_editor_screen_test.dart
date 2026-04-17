import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:photo_manager/photo_manager.dart';
import 'package:vihi/core/router/app_routes.dart';
import 'package:vihi/features/create_post/domain/entities/create_post_flow.dart';
import 'package:vihi/features/create_post/presentation/screens/create_post_video_editor_screen.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const photoManagerChannel = MethodChannel('com.fluttercandies/photo_manager');

  setUp(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(photoManagerChannel, (call) async {
          if (call.method == 'getFullFile') return null;
          return null;
        });
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(photoManagerChannel, null);
  });

  testWidgets('error close falls back to feed when editor route cannot pop', (
    tester,
  ) async {
    final asset = AssetEntity(
      id: 'missing-video',
      typeInt: AssetType.video.index,
      width: 1080,
      height: 1920,
      duration: 10,
    );

    final router = GoRouter(
      initialLocation: AppRoutes.editPost,
      routes: [
        GoRoute(
          path: AppRoutes.editPost,
          builder: (context, state) => CreatePostVideoEditorScreen(
            args: PostEditorRouteArgs(
              asset: asset,
              flowKind: PostFlowKind.normal,
            ),
          ),
        ),
        GoRoute(
          path: AppRoutes.feed,
          builder: (context, state) =>
              const Scaffold(body: Text('Feed fallback')),
        ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(
      ProviderScope(child: MaterialApp.router(routerConfig: router)),
    );
    await tester.pumpAndSettle();

    expect(find.text('Could not load video file'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.close));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('Feed fallback'), findsOneWidget);
  });
}
