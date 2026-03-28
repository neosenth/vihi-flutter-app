import 'package:connectrpc/connect.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vihi/core/storage/auth_storage.dart';
import 'package:vihi/features/profile/data/repositories/profile_repository.dart';
import 'package:vihi/features/profile/presentation/screens/app_notifications_screen.dart';
import 'package:vihi/l10n/app_localizations.dart';

void main() {
  testWidgets('renders expanded notification toggles and persists pause all', (
    tester,
  ) async {
    final repository = _FakeProfileRepository(
      initialPreferences: const NotificationPreferences(
        pauseAll: false,
        newGigPostings: true,
        quoteStatusUpdates: true,
        directMessages: true,
        comments: true,
        mentions: true,
        personalizedOffers: false,
        newsletter: false,
        likes: true,
        follows: false,
        replies: true,
        videoUpdates: true,
      ),
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          profileRepositoryProvider.overrideWith((ref) => repository),
        ],
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const AppNotificationsScreen(),
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('Likes'), findsOneWidget);
    expect(find.text('Follows'), findsOneWidget);
    expect(find.text('Replies'), findsOneWidget);
    expect(find.text('Video Updates'), findsOneWidget);
    expect(
      find.text(
        'These settings affect push notifications only. In-app alerts and chat banners will still appear.',
      ),
      findsOneWidget,
    );

    await tester.tap(find.byType(Switch).first);
    await tester.pumpAndSettle();

    expect(repository.savedPreferences, isNotEmpty);
    expect(repository.savedPreferences.last.pauseAll, isTrue);
  });
}

class _FakeProfileRepository extends ProfileRepository {
  _FakeProfileRepository({required NotificationPreferences initialPreferences})
    : _currentPreferences = initialPreferences,
      super(_NoopTransport(), _FakeAuthStorage());

  NotificationPreferences _currentPreferences;
  final List<NotificationPreferences> savedPreferences = [];

  @override
  Future<ProfileResult<NotificationPreferences>>
  getNotificationPreferences() async {
    return ProfileResult.success(_currentPreferences);
  }

  @override
  Future<ProfileResult<void>> updateNotificationPreferences(
    NotificationPreferences preferences,
  ) async {
    _currentPreferences = preferences;
    savedPreferences.add(preferences);
    return ProfileResult.success(null);
  }
}

class _NoopTransport implements Transport {
  @override
  Future<UnaryResponse<I, O>> unary<I extends Object, O extends Object>(
    Spec<I, O> spec,
    I input, [
    CallOptions? options,
  ]) {
    throw UnimplementedError();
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

class _FakeAuthStorage extends AuthStorage {
  _FakeAuthStorage() : super(const FlutterSecureStorage());

  @override
  Future<String?> getUserId() async => 'user-1';
}
