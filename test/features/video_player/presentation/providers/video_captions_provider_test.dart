import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vihi/core/cache/app_media_cache_manager.dart';
import 'package:vihi/core/db/app_database.dart';
import 'package:vihi/features/feed/domain/feed_content.dart';
import 'package:vihi/features/video_player/presentation/providers/video_captions_provider.dart';

void main() {
  setUp(() {
    MediaTokenAccessor.currentToken = null;
  });

  test('auto caption selection prefers app locale track', () {
    final state = VideoCaptionsState();
    const tracks = [
      VideoCaptionTrack(locale: 'en-IN', url: 'https://cdn.example.com/en.vtt'),
      VideoCaptionTrack(locale: 'hi-IN', url: 'https://cdn.example.com/hi.vtt'),
    ];

    expect(state.effectiveSelectedLocale('hi-IN', tracks), 'hi-IN');
  });

  test('auto caption selection falls back to source then first track', () {
    final state = VideoCaptionsState();
    const tracks = [
      VideoCaptionTrack(locale: 'ta-IN', url: 'https://cdn.example.com/ta.vtt'),
      VideoCaptionTrack(
        locale: 'en-IN',
        url: 'https://cdn.example.com/en.vtt',
        isSource: true,
      ),
    ];

    expect(state.effectiveSelectedLocale('ml-IN', tracks), 'en-IN');
    expect(state.effectiveSelectedLocale('en-IN', const []), '');
  });

  test('manual caption selection is preserved when available', () {
    final state = VideoCaptionsState(selectedLocale: 'ta-IN');
    const tracks = [
      VideoCaptionTrack(locale: 'en-IN', url: 'https://cdn.example.com/en.vtt'),
      VideoCaptionTrack(locale: 'ta-IN', url: 'https://cdn.example.com/ta.vtt'),
    ];

    expect(state.effectiveSelectedLocale('en-IN', tracks), 'ta-IN');
  });

  test('manual caption selection canonicalizes legacy language input', () {
    final state = VideoCaptionsState(selectedLocale: 'hi');
    const tracks = [
      VideoCaptionTrack(locale: 'en-IN', url: 'https://cdn.example.com/en.vtt'),
      VideoCaptionTrack(locale: 'hi-IN', url: 'https://cdn.example.com/hi.vtt'),
    ];

    expect(state.selectedLocale, 'hi-IN');
    expect(state.effectiveSelectedLocale('ta-IN', tracks), 'hi-IN');
  });

  test(
    'caption font size loads from and persists to Drift preferences',
    () async {
      final database = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(database.close);
      await database.preferencesDao.setInt(captionFontSizePreferenceKey, 22);

      final container = ProviderContainer(
        overrides: [appDatabaseProvider.overrideWithValue(database)],
      );
      addTearDown(container.dispose);

      expect(
        container.read(videoCaptionsProvider).fontSize,
        defaultCaptionFontSize,
      );
      await Future<void>.delayed(Duration.zero);
      await Future<void>.delayed(Duration.zero);

      expect(container.read(videoCaptionsProvider).fontSize, 22);

      container.read(videoCaptionsProvider.notifier).setFontSize(26);
      await Future<void>.delayed(Duration.zero);

      final entry = await database.preferencesDao.getEntry(
        captionFontSizePreferenceKey,
      );
      expect(entry?.intValue, 26);
    },
  );

  test('caption font size is clamped to supported range', () {
    expect(VideoCaptionsState(fontSize: 999).fontSize, maxCaptionFontSize);
    expect(VideoCaptionsState(fontSize: -1).fontSize, minCaptionFontSize);
    expect(VideoCaptionsState(fontSize: 21).fontSize, 22);
    expect(
      VideoCaptionsState(fontSize: double.nan).fontSize,
      defaultCaptionFontSize,
    );
  });

  test('caption font size maps to user friendly labels', () {
    expect(captionFontSizeOptionFor(14).label, 'Small');
    expect(captionFontSizeOptionFor(16).label, 'Default');
    expect(captionFontSizeOptionFor(18).label, 'Medium');
    expect(captionFontSizeOptionFor(22).label, 'Large');
    expect(captionFontSizeOptionFor(26).label, 'Extra Large');
  });

  test('caption preload selector chooses viewer locale track', () {
    final state = VideoCaptionsState();
    const tracks = [
      VideoCaptionTrack(locale: 'en-IN', url: 'https://cdn.example.com/en.vtt'),
      VideoCaptionTrack(locale: 'mr-IN', url: 'https://cdn.example.com/mr.vtt'),
    ];

    final track = selectCaptionTrackForPreload(
      captionsState: state,
      appLocale: 'mr-IN',
      tracks: tracks,
    );

    expect(track?.locale, 'mr-IN');
  });

  test('caption preload selector respects disabled captions', () {
    final state = VideoCaptionsState(isEnabled: false);
    const tracks = [
      VideoCaptionTrack(locale: 'en-IN', url: 'https://cdn.example.com/en.vtt'),
    ];

    final track = selectCaptionTrackForPreload(
      captionsState: state,
      appLocale: 'en-IN',
      tracks: tracks,
    );

    expect(track, isNull);
  });

  test('caption VTT requests attach media token for CDN URLs', () {
    MediaTokenAccessor.currentToken = 'media-token-123';

    final headers = captionTrackRequestHeaders(
      Uri.parse('https://media.dev.vihi.neosenth.com/videos/v/captions/en.vtt'),
    );

    expect(headers, {'Cookie': 'vihi_media_token=media-token-123'});
  });

  test('caption VTT requests do not attach media token for non-CDN URLs', () {
    MediaTokenAccessor.currentToken = 'media-token-123';

    final headers = captionTrackRequestHeaders(
      Uri.parse('https://example.com/captions/en.vtt'),
    );

    expect(headers, isNull);
  });

  test('parses generated WebVTT caption files', () {
    final segments = parseWebVtt('''
WEBVTT

00:00:00.000 --> 00:00:04.000
My laptop is very slow.

00:00:04.000 --> 00:00:08.000
I need someone to fix it.
''');

    expect(segments, hasLength(2));
    expect(segments.first.start, 0);
    expect(segments.first.end, 4);
    expect(segments.last.start, 4);
    expect(segments.last.end, 8);
    expect(
      getCaptionForSegments(segments, const Duration(seconds: 2)),
      'My laptop is very slow.',
    );
    expect(
      getCaptionForSegments(segments, const Duration(seconds: 6)),
      'I need someone to fix it.',
    );
    expect(getCaptionForSegments(segments, const Duration(seconds: 10)), '');
  });
}
