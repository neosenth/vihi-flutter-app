import 'dart:async';

import 'package:connectrpc/connect.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vihi/core/cache/sqlite_api_cache_service.dart';
import 'package:vihi/core/db/app_database.dart';
import 'package:vihi/core/storage/auth_storage.dart';
import 'package:vihi/features/profile/data/repositories/profile_repository.dart';
import 'package:vihi/features/profile/domain/entities/viewer_profile_data.dart';
import 'package:vihi/features/profile/presentation/providers/current_user_profile_provider.dart';
import 'package:vihi/features/profile/presentation/providers/viewer_profile_provider.dart';
import 'package:vihi/shared/providers/auth_state_provider.dart';
import 'package:vihi_api/user/v1/user.pb.dart';

class _StaticAuthNotifier extends AuthStateNotifier {
  @override
  Future<AuthState> build() async => AuthState(
    status: AuthStatus.authenticated,
    user: User(id: 'viewer-1', username: 'viewer'),
    onboardingCompleted: true,
  );
}

class _NoopTransport implements Transport {
  @override
  Future<StreamResponse<I, O>> stream<I extends Object, O extends Object>(
    Spec<I, O> spec,
    Stream<I> input, [
    CallOptions? options,
  ]) {
    throw UnimplementedError();
  }

  @override
  Future<UnaryResponse<I, O>> unary<I extends Object, O extends Object>(
    Spec<I, O> spec,
    I input, [
    CallOptions? options,
  ]) {
    throw UnimplementedError();
  }
}

class _FakeAuthStorage extends AuthStorage {
  _FakeAuthStorage() : super(const FlutterSecureStorage());
}

class _ControllableProfileRepository extends ProfileRepository {
  _ControllableProfileRepository()
    : super(_NoopTransport(), _FakeAuthStorage());

  final Completer<void> getMeStarted = Completer<void>();
  final Completer<ProfileResult<GetMeResponse>> getMeCompleter =
      Completer<ProfileResult<GetMeResponse>>();
  final Completer<void> getUserProfileStarted = Completer<void>();
  final Completer<ProfileResult<ViewerProfileData>> getUserProfileCompleter =
      Completer<ProfileResult<ViewerProfileData>>();

  @override
  Future<ProfileResult<GetMeResponse>> getMe() {
    if (!getMeStarted.isCompleted) {
      getMeStarted.complete();
    }
    return getMeCompleter.future;
  }

  @override
  Future<ProfileResult<ViewerProfileData>> getUserProfile(String userId) {
    if (!getUserProfileStarted.isCompleted) {
      getUserProfileStarted.complete();
    }
    return getUserProfileCompleter.future;
  }
}

ProviderContainer _buildContainer({
  required AppDatabase database,
  required _ControllableProfileRepository repository,
}) {
  return ProviderContainer(
    overrides: [
      appDatabaseProvider.overrideWithValue(database),
      sqliteApiCacheServiceProvider.overrideWithValue(
        SqliteApiCacheService(database: database),
      ),
      authStateProvider.overrideWith(_StaticAuthNotifier.new),
      profileRepositoryProvider.overrideWithValue(repository),
    ],
  );
}

Future<List<Object>> _captureAsyncErrors(Future<void> Function() body) async {
  final errors = <Object>[];
  await runZonedGuarded(body, (error, stack) {
    errors.add(error);
  });
  return errors;
}

Future<void> _flushAsyncWork() async {
  await Future<void>.delayed(Duration.zero);
  await Future<void>.delayed(Duration.zero);
  await Future<void>.delayed(const Duration(milliseconds: 10));
}

void main() {
  group('profile providers disposal safety', () {
    test(
      'currentUserProfileProvider ignores in-flight getMe completion after dispose',
      () async {
        final errors = await _captureAsyncErrors(() async {
          final database = AppDatabase.forTesting(NativeDatabase.memory());
          final repository = _ControllableProfileRepository();
          final container = _buildContainer(
            database: database,
            repository: repository,
          );

          container.listen(currentUserProfileProvider, (_, _) {});
          await repository.getMeStarted.future;

          container.dispose();

          repository.getMeCompleter.complete(
            ProfileResult.success(
              GetMeResponse(
                user: User(id: 'viewer-1', username: 'fresh_viewer'),
              ),
            ),
          );
          await _flushAsyncWork();

          await database.close();
        });

        expect(errors, isEmpty);
      },
    );

    test(
      'viewerProfileProvider ignores in-flight profile completion after container dispose',
      () async {
        final errors = await _captureAsyncErrors(() async {
          final database = AppDatabase.forTesting(NativeDatabase.memory());
          final repository = _ControllableProfileRepository();
          final container = _buildContainer(
            database: database,
            repository: repository,
          );

          container.listen(viewerProfileProvider('profile-1'), (_, _) {});
          await repository.getUserProfileStarted.future;

          container.dispose();

          repository.getUserProfileCompleter.complete(
            ProfileResult.success(
              const ViewerProfileData(
                userId: 'profile-1',
                username: 'profile_user',
                displayName: 'Profile User',
              ),
            ),
          );
          await _flushAsyncWork();

          await database.close();
        });

        expect(errors, isEmpty);
      },
    );
  });
}
