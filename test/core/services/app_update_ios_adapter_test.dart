import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:in_app_update/in_app_update.dart';
import 'package:vihi/core/services/app_update_adapters.dart';

import '../../helpers/fake_app_update.dart';

String _lookupBody({required String version, String? trackViewUrl}) {
  return jsonEncode(<String, Object?>{
    'resultCount': 1,
    'results': <Map<String, Object?>>[
      <String, Object?>{
        'version': version,
        'trackViewUrl': ?trackViewUrl,
      },
    ],
  });
}

IosAppStoreUpdateAdapter _adapter(
  MockClient client, {
  String installedVersion = '1.0.15',
}) {
  return IosAppStoreUpdateAdapter(
    httpClient: client,
    packageInfo: FakePackageInfoAdapter(version: installedVersion),
    countryCode: '', // deterministic URL: skip the country query param
  );
}

void main() {
  test('reports an update when the App Store version is newer', () async {
    final client = MockClient((request) async {
      expect(request.url.host, 'itunes.apple.com');
      expect(request.url.queryParameters['bundleId'], 'com.neosenth.vihi');
      return http.Response(
        _lookupBody(
          version: '1.0.20',
          trackViewUrl: 'https://apps.apple.com/app/id6450000000',
        ),
        200,
      );
    });

    final result = await _adapter(client).checkForUpdate();

    expect(result.updateAvailability, UpdateAvailability.updateAvailable);
    expect(result.storeUrl, 'https://apps.apple.com/app/id6450000000');
    expect(result.packageName, 'com.neosenth.vihi');
  });

  test('reports no update when the installed version matches', () async {
    final client = MockClient(
      (request) async => http.Response(_lookupBody(version: '1.0.15'), 200),
    );

    final result = await _adapter(client).checkForUpdate();

    expect(result.updateAvailability, UpdateAvailability.updateNotAvailable);
  });

  test('treats higher dotted segments correctly (1.0.10 > 1.0.9)', () async {
    final client = MockClient(
      (request) async => http.Response(_lookupBody(version: '1.0.10'), 200),
    );

    final result = await _adapter(
      client,
      installedVersion: '1.0.9',
    ).checkForUpdate();

    expect(result.updateAvailability, UpdateAvailability.updateAvailable);
  });

  test('fails open (no update) on a non-200 response', () async {
    final client = MockClient((request) async => http.Response('nope', 503));

    final result = await _adapter(client).checkForUpdate();

    expect(result.updateAvailability, UpdateAvailability.updateNotAvailable);
  });

  test('fails open when the bundle id is not found in the storefront', () async {
    final client = MockClient(
      (request) async => http.Response(
        jsonEncode(<String, Object?>{'resultCount': 0, 'results': <Object?>[]}),
        200,
      ),
    );

    final result = await _adapter(client).checkForUpdate();

    expect(result.updateAvailability, UpdateAvailability.updateNotAvailable);
  });
}
