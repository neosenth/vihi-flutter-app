import 'package:connectrpc/connect.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vihi/core/storage/auth_storage.dart';
import 'package:vihi/core/theme/app_theme.dart';
import 'package:vihi/features/profile/data/repositories/profile_repository.dart';
import 'package:vihi/features/profile/presentation/providers/current_user_profile_provider.dart';
import 'package:vihi/features/profile/presentation/screens/edit_profile_screen.dart';
import 'package:vihi/l10n/app_localizations.dart';
import 'package:vihi_api/user/v1/user.pb.dart';

void main() {
  testWidgets('EditProfileScreen suppresses under-18 date of birth saves', (
    tester,
  ) async {
    final repository = _FakeProfileRepository();
    final underageUser = User(
      id: 'user-1',
      username: 'demo_user',
      firstName: 'Demo',
      lastName: 'User',
      dateOfBirth: '2020-01-01',
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          profileRepositoryProvider.overrideWithValue(repository),
          currentUserProfileProvider.overrideWith(
            (ref) => Stream<User?>.value(underageUser),
          ),
        ],
        child: MaterialApp(
          theme: AppTheme.lightTheme(const Locale('en', 'IN')),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const EditProfileScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('You must be at least 18 to use ViHi.'), findsOneWidget);

    await tester.tap(find.widgetWithText(ElevatedButton, 'Save'));
    await tester.pumpAndSettle();

    expect(repository.updateCalls, 0);
    expect(find.text('You must be at least 18 to use ViHi.'), findsWidgets);
  });
}

class _FakeProfileRepository extends ProfileRepository {
  _FakeProfileRepository() : super(_NoopTransport(), _FakeAuthStorage());

  int updateCalls = 0;

  @override
  Future<ProfileResult<UpdateUserResponse>> updateUser(
    UpdateUserRequest request,
  ) async {
    updateCalls++;
    return ProfileResult.success(
      UpdateUserResponse(user: User(id: request.id)),
    );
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
