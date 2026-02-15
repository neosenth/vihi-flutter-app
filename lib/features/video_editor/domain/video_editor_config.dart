import 'editor_audio_provider.dart';

/// Configuration for the video editor (max duration, allowed tools, optional initial video).
class VideoEditorConfig {
  final Duration? maxDuration;
  final Set<VideoEditorTool> allowedTools;
  final String? initialVideoPath;
  final String? initialMusicPath;
  final String? initialVoiceoverPath;

  /// When true, show the "Swipe up to edit" preview screen first instead of the editor directly.
  final bool showSwipeUpPreviewFirst;

  /// Optional provider for "Explore audio" music library. App supplies this.
  final EditorAudioProvider? audioProvider;

  const VideoEditorConfig({
    this.maxDuration,
    this.allowedTools = const {
      VideoEditorTool.edit,
      VideoEditorTool.text,
      VideoEditorTool.sticker,
      VideoEditorTool.voice,
      VideoEditorTool.reorder,
      VideoEditorTool.filters,
      VideoEditorTool.audio,
      VideoEditorTool.captions,
      VideoEditorTool.drawing,
      VideoEditorTool.adj,
    },
    this.initialVideoPath,
    this.initialMusicPath,
    this.initialVoiceoverPath,
    this.showSwipeUpPreviewFirst = false,
    this.audioProvider,
  });

  bool isToolAllowed(VideoEditorTool tool) => allowedTools.contains(tool);
}

enum VideoEditorTool {
  edit,
  text,
  sticker,
  voice,
  reorder,
  filters,
  audio,
  captions,
  drawing,
  adj,
  links,
}
