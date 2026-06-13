import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vihi/core/services/app_update_adapters.dart';
import 'package:vihi/core/services/app_update_policy.dart';
import 'package:vihi/core/services/backend_app_update_policy_source.dart';

class _FakeAppConfigClient implements AppConfigClient {
  _FakeAppConfigClient(this.next);

  AppConfigResult? next;
  bool throwOnCall = false;
  int calls = 0;

  @override
  Future<AppConfigResult> getAppConfig({
    required String platform,
    required String version,
    required int buildNumber,
    required String packageName,
  }) async {
    calls += 1;
    if (throwOnCall || next == null) {
      throw StateError('offline');
    }
    return next!;
  }
}

class _FakePackageInfoAdapter implements AppPackageInfoAdapter {
  _FakePackageInfoAdapter(this.buildNumber);
  final String buildNumber;

  @override
  Future<AppPackageInfoData> load() async => AppPackageInfoData(
    version: '1.0.0',
    buildNumber: buildNumber,
    packageName: 'com.neosenth.vihi',
  );
}

class _MemoryCache implements AppUpdatePolicyCache {
  UpdatePolicyConfig? policy;
  int? stickyBuild;

  @override
  Future<UpdatePolicyConfig?> readPolicy() async => policy;
  @override
  Future<void> writePolicy(UpdatePolicyConfig config) async => policy = config;
  @override
  Future<int?> readStickyRequiredBuild() async => stickyBuild;
  @override
  Future<void> setStickyRequiredBuild(int build) async => stickyBuild = build;
  @override
  Future<void> clearStickyRequiredBuild() async => stickyBuild = null;
}

void main() {
  BackendAppUpdatePolicySource source({
    required AppConfigClient client,
    required _MemoryCache cache,
    String build = '15',
  }) => BackendAppUpdatePolicySource(
    client: client,
    packageInfo: _FakePackageInfoAdapter(build),
    cache: cache,
    platform: TargetPlatform.iOS,
  );

  test(
    'maps backend REQUIRED into the policy and persists a sticky build',
    () async {
      final client = _FakeAppConfigClient(
        const AppConfigResult(
          updateState: AppUpdateDirective.required,
          storeUrl: 'https://apps.apple.com/app/id1',
        ),
      );
      final cache = _MemoryCache();

      final config = await source(client: client, cache: cache).prime();

      expect(config.updateDirective, AppUpdateDirective.required);
      expect(config.storeUrl, 'https://apps.apple.com/app/id1');
      expect(cache.stickyBuild, 15);
      expect(cache.policy, isNotNull);
    },
  );

  test('keeps REQUIRED sticky when a later fetch fails offline', () async {
    final cache = _MemoryCache()..stickyBuild = 15;
    final client = _FakeAppConfigClient(null)..throwOnCall = true;

    // Offline + same build that was gated -> still REQUIRED despite no response.
    final config = await source(
      client: client,
      cache: cache,
      build: '15',
    ).prime();

    expect(config.updateDirective, AppUpdateDirective.required);
  });

  test('clears the sticky verdict once the user is on a newer build', () async {
    final cache = _MemoryCache()..stickyBuild = 15;
    final client = _FakeAppConfigClient(
      const AppConfigResult(updateState: AppUpdateDirective.none),
    );

    final config = await source(
      client: client,
      cache: cache,
      build: '20',
    ).prime();

    expect(config.updateDirective, AppUpdateDirective.none);
    expect(cache.stickyBuild, isNull);
  });

  test(
    'fails open: no sticky + offline keeps cached/default (no block)',
    () async {
      final cache = _MemoryCache();
      final client = _FakeAppConfigClient(null)..throwOnCall = true;

      final config = await source(client: client, cache: cache).prime();

      expect(config.updateDirective, AppUpdateDirective.none);
    },
  );
}
