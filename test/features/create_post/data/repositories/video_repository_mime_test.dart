import 'package:flutter_test/flutter_test.dart';
import 'package:vihi/features/create_post/data/repositories/video_repository.dart';

void main() {
  test('maps upload video filenames to supported content types', () {
    expect(videoUploadContentTypeForFilename('post.mp4'), 'video/mp4');
    expect(videoUploadContentTypeForFilename('post.m4v'), 'video/x-m4v');
    expect(videoUploadContentTypeForFilename('post.mov'), 'video/quicktime');
    expect(videoUploadContentTypeForFilename('post.webm'), 'video/webm');
    expect(videoUploadContentTypeForFilename('post.mkv'), 'video/x-matroska');
  });

  test('recognizes MP4 ftyp and WebM EBML headers', () {
    expect(
      looksLikeDeclaredVideoContainer([
        0,
        0,
        0,
        24,
        0x66,
        0x74,
        0x79,
        0x70,
      ], 'video/mp4'),
      isTrue,
    );
    expect(
      looksLikeDeclaredVideoContainer([
        0x1a,
        0x45,
        0xdf,
        0xa3,
        0x93,
        0x42,
      ], 'video/webm'),
      isTrue,
    );
    expect(
      looksLikeDeclaredVideoContainer([0, 1, 2, 3], 'video/webm'),
      isFalse,
    );
  });
}
