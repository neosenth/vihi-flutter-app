import 'package:flutter_test/flutter_test.dart';
import 'package:vihi/core/cache/app_media_cache_manager.dart';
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
    expect(
      getCaptionForSegments(segments, const Duration(seconds: 10)),
      '',
    );
  });
}
