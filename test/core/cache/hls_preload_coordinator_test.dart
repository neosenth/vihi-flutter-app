import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:vihi/core/cache/hls_preload_coordinator.dart';

Future<void> _waitUntil(bool Function() condition) async {
  for (var i = 0; i < 100; i++) {
    if (condition()) return;
    await Future<void>.delayed(const Duration(milliseconds: 10));
  }
  fail('timed out waiting for preload coordinator to drain');
}

void main() {
  test('current video warmup fetches the startup ladder in order', () async {
    final requests = <String>[];
    final client = MockClient((request) async {
      requests.add(request.url.toString());
      final path = request.url.path;
      if (path.endsWith('/master.m3u8')) {
        return http.Response(
          [
            '#EXTM3U',
            '#EXT-X-STREAM-INF:BANDWIDTH=2000000',
            'hi.m3u8',
            '#EXT-X-STREAM-INF:BANDWIDTH=500000',
            'low.m3u8',
          ].join('\n'),
          200,
          headers: {'content-type': 'application/vnd.apple.mpegurl'},
        );
      }
      if (path.endsWith('/low.m3u8')) {
        return http.Response(
          [
            '#EXTM3U',
            '#EXTINF:4.0,',
            'seg-1.ts',
            '#EXTINF:4.0,',
            'seg-2.ts',
          ].join('\n'),
          200,
          headers: {'content-type': 'application/vnd.apple.mpegurl'},
        );
      }
      if (path.endsWith('seg-1.ts') || path.endsWith('seg-2.ts')) {
        return http.Response('', 200);
      }
      return http.Response('not found', 404);
    });
    addTearDown(client.close);

    final coordinator = HlsPreloadCoordinator(
      client: client,
      resolvePlaybackUrl: (raw) => raw,
      isUnmeteredNetworkOverride: () async => true,
    );

    await coordinator.enqueueCurrentVideo(
      'https://media.vihi.neosenth.com/master.m3u8',
      unmetered: true,
    );
    await _waitUntil(() => requests.length == 4);

    expect(requests, <String>[
      'https://media.vihi.neosenth.com/master.m3u8',
      'https://media.vihi.neosenth.com/low.m3u8',
      'https://media.vihi.neosenth.com/seg-1.ts',
      'https://media.vihi.neosenth.com/seg-2.ts',
    ]);
    expect(coordinator.stats.resolveOk, 1);
    expect(coordinator.stats.masterManifestFetchOk, 1);
    expect(coordinator.stats.variantManifestFetchOk, 1);
    expect(coordinator.stats.startupSegmentFetchOk, 1);
    expect(coordinator.stats.secondSegmentFetchOk, 1);
  });

  test(
    'neighbor video warmup stops after the variant manifest on mobile',
    () async {
      final requests = <String>[];
      final client = MockClient((request) async {
        requests.add(request.url.toString());
        final path = request.url.path;
        if (path.endsWith('/master.m3u8')) {
          return http.Response(
            [
              '#EXTM3U',
              '#EXT-X-STREAM-INF:BANDWIDTH=2000000',
              'hi.m3u8',
              '#EXT-X-STREAM-INF:BANDWIDTH=500000',
              'low.m3u8',
            ].join('\n'),
            200,
            headers: {'content-type': 'application/vnd.apple.mpegurl'},
          );
        }
        if (path.endsWith('/low.m3u8')) {
          return http.Response('#EXTM3U\n#EXTINF:4.0,\nseg-1.ts', 200);
        }
        return http.Response('not found', 404);
      });
      addTearDown(client.close);

      final coordinator = HlsPreloadCoordinator(
        client: client,
        resolvePlaybackUrl: (raw) => raw,
        isUnmeteredNetworkOverride: () async => false,
      );

      await coordinator.enqueueNeighborVideo(
        'https://media.vihi.neosenth.com/master.m3u8',
        unmetered: false,
      );
      await _waitUntil(() => requests.length == 2);

      expect(requests, <String>[
        'https://media.vihi.neosenth.com/master.m3u8',
        'https://media.vihi.neosenth.com/low.m3u8',
      ]);
      expect(coordinator.stats.masterManifestFetchOk, 1);
      expect(coordinator.stats.variantManifestFetchOk, 1);
      expect(coordinator.stats.segmentFetchOk, 0);
    },
  );

  test(
    'proxy resolution miss is counted and does not issue requests',
    () async {
      final requests = <String>[];
      final client = MockClient((request) async {
        requests.add(request.url.toString());
        return http.Response('unexpected', 200);
      });
      addTearDown(client.close);

      final coordinator = HlsPreloadCoordinator(
        client: client,
        resolvePlaybackUrl: (_) => null,
        isUnmeteredNetworkOverride: () async => false,
      );

      await coordinator.enqueueCurrentVideo(
        'https://media.vihi.neosenth.com/master.m3u8',
        unmetered: false,
      );
      await _waitUntil(() => coordinator.stats.resolveFail == 1);

      expect(requests, isEmpty);
      expect(coordinator.stats.resolveFail, 1);
      expect(coordinator.stats.skippedInvalid, 1);
    },
  );

  test(
    'reset clears preload dedupe history so the same URL can warm again',
    () async {
      final requests = <String>[];
      final client = MockClient((request) async {
        requests.add(request.url.toString());
        return http.Response('#EXTM3U', 200);
      });
      addTearDown(client.close);

      final coordinator = HlsPreloadCoordinator(
        client: client,
        resolvePlaybackUrl: (raw) => raw,
        isUnmeteredNetworkOverride: () async => false,
      );

      const url = 'https://media.vihi.neosenth.com/master.m3u8';

      await coordinator.enqueueNeighborVideo(url, unmetered: false);
      await _waitUntil(() => requests.length == 1);

      await coordinator.reset(cancelInFlight: true);
      await coordinator.enqueueNeighborVideo(url, unmetered: false);
      await _waitUntil(() => requests.length == 2);

      expect(requests, <String>[url, url]);
      expect(coordinator.stats.manifestFetchOk, 1);
      expect(coordinator.stats.resolveOk, 1);
    },
  );
}
