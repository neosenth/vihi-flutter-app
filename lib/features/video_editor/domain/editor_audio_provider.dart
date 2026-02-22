/// A single track in the editor audio library (e.g. royalty-free music).
class EditorAudioTrack {
  const EditorAudioTrack({
    required this.id,
    required this.title,
    this.artist,
    this.duration,
    this.url,
    this.assetPath,
  });

  final String id;
  final String title;
  final String? artist;
  final String? duration;

  /// Remote URL; if set, host should download to a local path before passing to composition.
  final String? url;

  /// Local asset or file path.
  final String? assetPath;
}

/// Optional provider for in-editor music library. Passed via [VideoEditorConfig].
/// The app implements this to supply royalty-free tracks; editor only displays and calls back.
abstract class EditorAudioProvider {
  /// Returns the list of tracks available in the music library.
  Future<List<EditorAudioTrack>> getTracks();

  /// Optional: resolve a track to a local file path (e.g. download from [EditorAudioTrack.url]).
  /// If the track has [assetPath], return that or load from asset. Return null on failure.
  Future<String?> resolveTrackPath(EditorAudioTrack track) async {
    if (track.assetPath != null && track.assetPath!.isNotEmpty) {
      return track.assetPath;
    }
    return null;
  }
}
