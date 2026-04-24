import 'package:flutter_test/flutter_test.dart';
import 'package:vihi/features/feed/domain/feed_content.dart';
import 'package:vihi/features/video_player/presentation/providers/video_captions_provider.dart';

void main() {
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
}
