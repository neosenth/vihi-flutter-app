import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';

import 'package:vihi/features/video_editor/domain/editor_audio_provider.dart';

import '../domain/entities/post_metadata.dart';

/// [EditorAudioProvider] implementation for create-post using [RoyaltyFreeMusic].
class CreatePostEditorAudioProvider implements EditorAudioProvider {
  CreatePostEditorAudioProvider({List<RoyaltyFreeMusic>? library})
      : _library = library ?? libraryMusic;

  static const List<RoyaltyFreeMusic> libraryMusic = [
    RoyaltyFreeMusic(
      title: 'Upbeat Corporate',
      artist: 'Pve Studio',
      url: 'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-1.mp3',
      duration: '03:45',
    ),
    RoyaltyFreeMusic(
      title: 'Lo-Fi Hip Hop',
      artist: 'Chill Vibes',
      url: 'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-2.mp3',
      duration: '02:15',
    ),
    RoyaltyFreeMusic(
      title: 'Energetic Vlog',
      artist: 'Vlog Music',
      url: 'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-3.mp3',
      duration: '01:58',
    ),
    RoyaltyFreeMusic(
      title: 'Acoustic Soft',
      artist: 'Guitar Solo',
      url: 'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-8.mp3',
      duration: '04:12',
    ),
    RoyaltyFreeMusic(
      title: 'Cinematic Epic',
      artist: 'Composer X',
      url: 'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-10.mp3',
      duration: '05:30',
    ),
    RoyaltyFreeMusic(
      title: 'Mellow Piano',
      artist: 'Serene Keys',
      url: 'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-16.mp3',
      duration: '04:45',
    ),
  ];

  final List<RoyaltyFreeMusic> _library;

  @override
  Future<List<EditorAudioTrack>> getTracks() async {
    return _library
        .asMap()
        .entries
        .map(
          (e) => EditorAudioTrack(
            id: e.key.toString(),
            title: e.value.title,
            artist: e.value.artist,
            duration: e.value.duration,
            url: e.value.url,
          ),
        )
        .toList();
  }

  @override
  Future<String?> resolveTrackPath(EditorAudioTrack track) async {
    if (track.assetPath != null && track.assetPath!.isNotEmpty) {
      return track.assetPath;
    }
    if (track.url == null || track.url!.isEmpty) return null;
    try {
      final dir = await getTemporaryDirectory();
      final fileName = track.url!.split('/').last;
      if (fileName.isEmpty) return null;
      final localFile = File('${dir.path}/audio_$fileName');
      if (await localFile.exists()) return localFile.path;
      final response = await http.get(Uri.parse(track.url!));
      if (response.statusCode != 200) return null;
      await localFile.writeAsBytes(response.bodyBytes);
      return localFile.path;
    } catch (_) {
      return null;
    }
  }
}
