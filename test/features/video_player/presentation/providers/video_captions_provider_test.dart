import 'package:flutter_test/flutter_test.dart';
import 'package:vihi/features/feed/domain/feed_content.dart';
import 'package:vihi/features/video_player/presentation/providers/video_captions_provider.dart';

void main() {
  test('auto caption selection prefers app locale track', () {
    final state = VideoCaptionsState();
    const tracks = [
      VideoCaptionTrack(locale: 'en', url: 'https://cdn.example.com/en.vtt'),
      VideoCaptionTrack(locale: 'hi', url: 'https://cdn.example.com/hi.vtt'),
    ];

    expect(state.effectiveSelectedLocale('hi-IN', tracks), 'hi');
  });

  test('auto caption selection falls back to source then first track', () {
    final state = VideoCaptionsState();
    const tracks = [
      VideoCaptionTrack(locale: 'ta', url: 'https://cdn.example.com/ta.vtt'),
      VideoCaptionTrack(
        locale: 'en',
        url: 'https://cdn.example.com/en.vtt',
        isSource: true,
      ),
    ];

    expect(state.effectiveSelectedLocale('ml', tracks), 'en');
    expect(state.effectiveSelectedLocale('en', const []), '');
  });

  test('manual caption selection is preserved when available', () {
    final state = VideoCaptionsState(selectedLocale: 'ta');
    const tracks = [
      VideoCaptionTrack(locale: 'en', url: 'https://cdn.example.com/en.vtt'),
      VideoCaptionTrack(locale: 'ta', url: 'https://cdn.example.com/ta.vtt'),
    ];

    expect(state.effectiveSelectedLocale('en', tracks), 'ta');
  });

  test('manual caption selection prefers exact locale variant', () {
    final state = VideoCaptionsState(selectedLocale: 'en-gb');
    const tracks = [
      VideoCaptionTrack(
        locale: 'en-US',
        url: 'https://cdn.example.com/en-us.vtt',
      ),
      VideoCaptionTrack(
        locale: 'en-GB',
        url: 'https://cdn.example.com/en-gb.vtt',
      ),
    ];

    expect(state.effectiveSelectedLocale('hi', tracks), 'en-GB');
  });
}
