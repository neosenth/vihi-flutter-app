import 'dart:async';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:path_provider/path_provider.dart';
import 'package:photo_manager/photo_manager.dart';
import 'package:pro_image_editor/pro_image_editor.dart';
import 'package:pro_video_editor/pro_video_editor.dart' as pve;
import 'package:video_player/video_player.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/router/app_router.dart';

import '../../domain/entities/post_metadata.dart';
import '../widgets/music_library_widgets.dart';
import '../widgets/video_editor_widgets.dart';
import '../providers/video_export_provider.dart';
import '../providers/create_post_draft_provider.dart';

class EditPostScreen extends ConsumerStatefulWidget {
  final AssetEntity asset;
  final bool isTask;

  const EditPostScreen({super.key, required this.asset, this.isTask = false});

  @override
  ConsumerState<EditPostScreen> createState() => _EditPostScreenState();
}

class _EditPostScreenState extends ConsumerState<EditPostScreen> {
  final GlobalKey<ProImageEditorState> _editorKey =
      GlobalKey<ProImageEditorState>();
  String _taskId = '';
  bool _suppressClosePopOnce = false;
  bool _nextPressed = false;
  bool _allowExitPop = false;
  bool _discardFlowActive = false;

  // Video State
  final List<VideoSegmentData> _segments = [];
  File? _file;
  VideoPlayerController? _videoController;
  ProVideoController? _proVideoController;
  late pve.EditorVideo _video;
  pve.VideoMetadata? _videoMetadata;
  List<ImageProvider>? _thumbnails;
  int _activeSegmentIndex = 0;
  String? _customAudioPath;

  // Editor Configs
  late ProImageEditorConfigs _configs;
  final _updateClipsNotifier = ValueNotifier(false);
  bool _isLoading = true;

  // Trimmer State
  double _startValue = 0.0;
  double _endValue = 0.0;
  double _totalDuration = 0.0;

  final bool _isMuted = false;
  bool _isTransitioning = false;
  final List<TextTrackData> _textTracks = [];
  // Custom audio path is stored for export only (no preview playback)

  @override
  void initState() {
    super.initState();
    // Ensure we don't leak a previous export state when starting a new post.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ref.read(videoExportProvider.notifier).reset();
      ref
          .read(createPostDraftProvider.notifier)
          .ensureDraft(asset: widget.asset, isTask: widget.isTask);
    });
    _initVideo();
    // Add a periodic sync for state changes that might not trigger rebuilds
    Timer.periodic(const Duration(milliseconds: 500), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      _syncEditorState();
    });
  }

  Future<void> _initVideo() async {
    // If _file is already set (from adding clip or initial load), use it.
    if (_file == null) {
      final file = await widget.asset.file;
      if (file == null) return;
      _file = file;
    }

    _video = pve.EditorVideo.file(_file!);
    _videoMetadata = await pve.ProVideoEditor.instance.getMetadata(_video);

    // Initial segment setup if list is empty
    if (_segments.isEmpty) {
      _segments.add(
        VideoSegmentData(
          file: _file!,
          id: 'initial',
          startTime: Duration.zero,
          endTime: _videoMetadata!.duration,
          totalDuration: _videoMetadata!.duration,
        ),
      );
    }

    _activeSegmentIndex = 0;
    await _initActiveSegment();

    if (mounted) {
      setState(() {
        _totalDuration = _calculatedTotalDuration;

        // On FIRST load reset global trimmers
        if (_startValue == 0.0 && _endValue == 0.0) {
          _startValue = 0.0;
          _endValue = _totalDuration;
        }
      });
      for (var s in _segments) {
        _generateThumbnailsForSegment(s);
      }
      _generateCompositionThumbnails();
    }

    _configureEditor();

    if (mounted) {
      setState(() {
        _isLoading = false;
        _taskId = '';
      });
    }
  }

  Future<bool> _confirmDiscardDialog() async {
    final res = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.grey[900],
        title: const Text(
          'Discard edits?',
          style: TextStyle(color: Colors.white),
        ),
        content: const Text(
          'If you leave now, your edits, export progress, and selected cover will be discarded.',
          style: TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Stay'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: TextButton.styleFrom(foregroundColor: Colors.redAccent),
            child: const Text('Discard'),
          ),
        ],
      ),
    );
    return res == true;
  }

  Future<void> _discardAndLeaveFlow() async {
    if (_discardFlowActive) return;
    _discardFlowActive = true;
    final discard = await _confirmDiscardDialog();
    if (!discard) {
      _discardFlowActive = false;
      return;
    }

    await ref
        .read(createPostDraftProvider.notifier)
        .discardDraftAndCleanupEverything();

    if (!mounted) return;
    setState(() => _allowExitPop = true);
    Navigator.of(context).pop();
  }

  Widget _withExitGuard(Widget child) {
    // Same method as shell back: PopScope so back asks for confirmation, then
    // cleanup on exit (discardDraftAndCleanupEverything + pop).
    const overlay = SystemUiOverlayStyle(
      statusBarColor: Colors.black,
      statusBarIconBrightness: Brightness.light,
      statusBarBrightness: Brightness.dark, // iOS
      systemNavigationBarColor: Colors.black,
      systemNavigationBarIconBrightness: Brightness.light,
    );

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: overlay,
      child: PopScope(
        canPop: _allowExitPop,
        onPopInvokedWithResult: (didPop, result) {
          if (didPop) return;
          unawaited(_discardAndLeaveFlow());
        },
        child: child,
      ),
    );
  }

  void _configureEditor() {
    _configs = ProImageEditorConfigs(
      theme: ThemeData(
        scaffoldBackgroundColor: Colors.black,
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.primary,
          brightness: Brightness.dark,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.black,
          foregroundColor: Colors.white,
          elevation: 0,
          systemOverlayStyle: SystemUiOverlayStyle.light,
        ),
      ),
      dialogConfigs: DialogConfigs(
        widgets: DialogWidgets(
          // Important: we export in background (our own provider) and navigate
          // immediately. Showing the editor's internal loading dialog would
          // block navigation and appear stuck at 0%.
          loadingDialog: (message, configs) => const SizedBox.shrink(),
        ),
      ),
      mainEditor: MainEditorConfigs(
        widgets: MainEditorWidgets(
          bottomBar: _buildCustomBottomBar,
          appBar: (editor, rebuildStream) => ReactiveAppbar(
            stream: rebuildStream,
            builder: (_) => AppBar(
              automaticallyImplyLeading: false,
              backgroundColor: Colors.black,
              elevation: 0,
              leading: IconButton(
                onPressed: _discardAndLeaveFlow,
                icon: const Icon(
                  Iconsax.arrow_left_2_copy,
                  color: Colors.white,
                ),
                tooltip: 'Back',
              ),
              actions: [
                IconButton(
                  onPressed: () {
                    if (_nextPressed) return;
                    setState(() => _nextPressed = true);
                    // doneEditing will close the editor; suppress our route-pop once,
                    // because we'll navigate to the next screen in onComplete.
                    _suppressClosePopOnce = true;
                    editor.doneEditing();
                  },
                  icon: const Icon(
                    Iconsax.arrow_right_copy,
                    color: Colors.white,
                  ),
                  tooltip: 'Next',
                ),
                const SizedBox(width: 8),
              ],
            ),
          ),
        ),
        tools: const [
          SubEditorMode.paint,
          SubEditorMode.text,
          SubEditorMode.cropRotate,
          SubEditorMode.tune,
          SubEditorMode.filter,
          SubEditorMode.blur,
          SubEditorMode.emoji,
          SubEditorMode.sticker,
        ],
      ),
      textEditor: const TextEditorConfigs(initFontSize: 24.0),
      designMode: ImageEditorDesignMode.material,
      cropRotateEditor: CropRotateEditorConfigs(
        initAspectRatio: 9 / 16,
        aspectRatios: const [AspectRatioItem(text: '9:16', value: 9 / 16)],
        tools: const [
          CropRotateTool.rotate,
          CropRotateTool.flip,
          CropRotateTool.reset,
        ],
      ),
      videoEditor: const VideoEditorConfigs(
        initialMuted: false,
        initialPlay: true,
        isAudioSupported: true,
      ),
    );
  }

  List<double> _activeFilter = [];

  static const List<RoyaltyFreeMusic> _libraryMusic = [
    RoyaltyFreeMusic(
      title: "Upbeat Corporate",
      artist: "Pve Studio",
      url: "https://www.soundhelix.com/examples/mp3/SoundHelix-Song-1.mp3",
      duration: "03:45",
    ),
    RoyaltyFreeMusic(
      title: "Lo-Fi Hip Hop",
      artist: "Chill Vibes",
      url: "https://www.soundhelix.com/examples/mp3/SoundHelix-Song-2.mp3",
      duration: "02:15",
    ),
    RoyaltyFreeMusic(
      title: "Energetic Vlog",
      artist: "Vlog Music",
      url: "https://www.soundhelix.com/examples/mp3/SoundHelix-Song-3.mp3",
      duration: "01:58",
    ),
    RoyaltyFreeMusic(
      title: "Acoustic Soft",
      artist: "Guitar Solo",
      url: "https://www.soundhelix.com/examples/mp3/SoundHelix-Song-8.mp3",
      duration: "04:12",
    ),
    RoyaltyFreeMusic(
      title: "Cinematic Epic",
      artist: "Composer X",
      url: "https://www.soundhelix.com/examples/mp3/SoundHelix-Song-10.mp3",
      duration: "05:30",
    ),
    RoyaltyFreeMusic(
      title: "Mellow Piano",
      artist: "Serene Keys",
      url: "https://www.soundhelix.com/examples/mp3/SoundHelix-Song-16.mp3",
      duration: "04:45",
    ),
  ];

  void _pickAudio() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return Material(
          color: Colors.transparent,
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade300,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    "Add Audio",
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 24),
                  AudioOptionTile(
                    title: "Royalty Free Music",
                    subtitle: "Browse our built-in library",
                    icon: Iconsax.music_square_copy,
                    color: AppColors.primary,
                    onTap: () {
                      Navigator.pop(context);
                      _showMusicLibrary();
                    },
                  ),
                  const SizedBox(height: 16),
                  AudioOptionTile(
                    title: "Your Music",
                    subtitle: "Pick from your device",
                    icon: Iconsax.document_upload_copy,
                    color: Colors.blue,
                    onTap: () async {
                      Navigator.pop(context);
                      FilePickerResult? result = await FilePicker.platform
                          .pickFiles(type: FileType.audio);
                      if (result != null && result.files.single.path != null) {
                        setState(() {
                          _customAudioPath = result.files.single.path;
                        });
                        // Audio will be mixed during export only
                        debugPrint('Custom audio selected: $_customAudioPath');
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                'Audio Added: ${result.files.single.name}',
                              ),
                            ),
                          );
                        }
                      }
                    },
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  void _showMusicLibrary() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return MusicLibraryBottomSheet(
          libraryMusic: _libraryMusic,
          onMusicSelected: _useLibraryMusic,
        );
      },
    );
  }

  void _useLibraryMusic(RoyaltyFreeMusic music) async {
    Navigator.pop(context);
    setState(() => _isLoading = true);

    try {
      final docDir = await getApplicationDocumentsDirectory();
      final fileName = music.url.split('/').last;
      final localFile = File('${docDir.path}/$fileName');

      if (!await localFile.exists()) {
        final client = HttpClient();
        try {
          final request = await client.getUrl(Uri.parse(music.url));
          final response = await request.close();
          final bytes = await consolidateHttpClientResponseBytes(response);
          await localFile.writeAsBytes(bytes);
        } finally {
          client.close(force: true);
        }
      }

      if (mounted) {
        setState(() {
          _customAudioPath = localFile.path;
          _isLoading = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Library Music Applied: ${music.title}')),
        );
      }
    } catch (e) {
      debugPrint("Music download failed: $e");
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to download music. Try again.')),
        );
      }
    }
  }

  double get _calculatedTotalDuration =>
      _segments.fold(0.0, (sum, s) => sum + s.durationSeconds);

  Future<void> _initActiveSegment() async {
    if (_segments.isEmpty) return;
    final segment = _segments[_activeSegmentIndex];

    // Release old and remove listeners to prevent double triggers
    if (_videoController != null) {
      _videoController!.removeListener(_onVideoControllerUpdate);
      await _videoController!.dispose();
      _videoController = null;
    }

    _videoController = VideoPlayerController.file(segment.file);
    await _videoController!.initialize();
    _videoController!.addListener(_onVideoControllerUpdate);
    // We don't mute the video even if custom audio is selected,
    // because custom audio won't play during preview.
    _videoController!.setVolume(_isMuted ? 0.0 : 1.0);

    // Ensure we start at the segment's trimmed start time
    await _videoController!.seekTo(segment.startTime);

    // Sync metadata for the active part
    _video = pve.EditorVideo.file(segment.file);
    _videoMetadata = await pve.ProVideoEditor.instance.getMetadata(_video);

    // Recreate Pro controller to update the internal video player widget
    if (_proVideoController != null) {
      _proVideoController = ProVideoController(
        videoPlayer: _buildVideoPlayer(),
        initialResolution: _reelPreviewResolution,
        videoDuration: Duration(milliseconds: (_totalDuration * 1000).toInt()),
        fileSize: _videoMetadata!.fileSize,
        thumbnails: _thumbnails,
      );
    }

    if (mounted) setState(() {});
  }

  void _removeSegment(int index) async {
    if (_segments.length <= 1) return;
    setState(() {
      _segments.removeAt(index);
      if (_activeSegmentIndex >= _segments.length) {
        _activeSegmentIndex = _segments.length - 1;
      }
      _totalDuration = _calculatedTotalDuration;
      _endValue = _totalDuration;
      _isLoading = true;
    });

    await _initActiveSegment();
    await _generateCompositionThumbnails();

    setState(() => _isLoading = false);

    if (mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Segment removed')));
    }
  }

  void _addClip() async {
    try {
      final AssetEntity? result = await context.push<AssetEntity>(
        AppRoutes.addPost,
        extra: true,
      );

      if (result != null) {
        if (!mounted) return;
        final File? newClipFile = await result.file;
        if (newClipFile == null) return;

        setState(() => _isLoading = true);

        final newMeta = await pve.ProVideoEditor.instance.getMetadata(
          pve.EditorVideo.file(newClipFile),
        );

        setState(() {
          _segments.add(
            VideoSegmentData(
              file: newClipFile,
              id: 'segment_${DateTime.now().millisecondsSinceEpoch}',
              startTime: Duration.zero,
              endTime: newMeta.duration,
              totalDuration: newMeta.duration,
            ),
          );
          _totalDuration = _calculatedTotalDuration;
          _endValue = _totalDuration;
          _isLoading = false;
        });

        // Background generation
        _generateThumbnailsForSegment(_segments.last);
        _generateCompositionThumbnails();

        if (mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(const SnackBar(content: Text('Segment added!')));
        }
      }
    } catch (e) {
      debugPrint('Add clip failed: $e');
      setState(() => _isLoading = false);
    }
  }

  ReactiveWidget _buildCustomBottomBar(
    ProImageEditorState editor,
    Stream<void> rebuildStream,
    Key key,
  ) {
    return ReactiveWidget(
      stream: rebuildStream,
      builder: (_) => Container(
        key: key,
        color: Colors.black,
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 20),
        child: SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              VideoControlBar(
                controller: _videoController,
                totalDuration: _totalDuration,
                editor: editor,
              ),
              const SizedBox(height: 8),
              _buildAddAudioBar(),
              LayoutBuilder(
                builder: (context, constraints) {
                  return Row(
                    children: [
                      // Fixed "Add" Button
                      GestureDetector(
                        onTap: _addClip,
                        child: Container(
                          width: 60,
                          height: 80,
                          decoration: BoxDecoration(
                            color: Colors.white12,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: Colors.white12),
                          ),
                          child: const Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Iconsax.add_copy,
                                color: Colors.white,
                                size: 28,
                              ),
                              Text(
                                "Add",
                                style: TextStyle(
                                  color: Colors.white70,
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      // The Actual Trimmer
                      Expanded(
                        child: SizedBox(
                          height: 80,
                          child: _TrimmerSlider(
                            segments: _segments,
                            selectedIndex: _activeSegmentIndex,
                            trackWidth: constraints.maxWidth - 68,
                            onSegmentSelected: (index) {
                              setState(() {
                                _activeSegmentIndex = index;
                              });
                              _initActiveSegment();
                            },
                            onTrimChanged: (index, start, end) {
                              setState(() {
                                final seg = _segments[index];
                                seg.startTime = Duration(
                                  milliseconds: (start * 1000).toInt(),
                                );
                                seg.endTime = Duration(
                                  milliseconds: (end * 1000).toInt(),
                                );
                                _totalDuration = _calculatedTotalDuration;
                              });

                              if (index == _activeSegmentIndex) {
                                _proVideoController?.setTrimSpan(
                                  TrimDurationSpan(
                                    start: _segments[index].startTime,
                                    end: _segments[index].endTime,
                                  ),
                                );
                              }
                              // Regenerate thumbnails for changed segment
                              _generateCompositionThumbnails();
                            },
                            onAddClip: _addClip,
                            onRemoveSegment: _removeSegment,
                            filterMatrix: _activeFilter,
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
              const SizedBox(height: 16),
              EditorToolsBar(
                editor: editor,
                onPickAudio: _pickAudio,
                onAddClip: _addClip,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAddAudioBar() {
    if (_customAudioPath != null) {
      final fileName = _customAudioPath!.split('/').last;
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
        color: AppColors.primary.withValues(alpha: 0.1),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Iconsax.musicnote_copy,
              size: 16,
              color: AppColors.primary,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                fileName,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w500,
                  fontSize: 14,
                ),
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(width: 8),
            GestureDetector(
              onTap: () {
                setState(() {
                  _customAudioPath = null;
                });
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Audio removed'),
                    duration: Duration(seconds: 1),
                  ),
                );
              },
              child: const Icon(
                Iconsax.close_circle_copy,
                size: 20,
                color: Colors.white54,
              ),
            ),
          ],
        ),
      );
    }

    return GestureDetector(
      onTap: _pickAudio,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 8),
        color: AppColors.primary.withValues(alpha: 0.1),
        alignment: Alignment.center,
        child: const Text(
          "+ Add Audio",
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w500,
            fontSize: 14,
          ),
        ),
      ),
    );
  }

  Future<void> _generateThumbnailsForSegment(VideoSegmentData segment) async {
    // Generate 5 thumbnails for a professional strip look
    if (segment.thumbnails != null && segment.thumbnails!.length >= 4) return;
    try {
      final totalMs = segment.totalDuration.inMilliseconds;
      final timestamps = List.generate(5, (i) {
        return Duration(milliseconds: (totalMs * (i + 0.1) / 5.5).toInt());
      });
      final thumbs = await pve.ProVideoEditor.instance.getThumbnails(
        pve.ThumbnailConfigs(
          video: pve.EditorVideo.file(segment.file),
          outputSize: const Size(100, 100),
          timestamps: timestamps,
        ),
      );
      segment.thumbnails = thumbs.map(MemoryImage.new).toList();
    } catch (e) {
      debugPrint("Failed to generate segment thumbnails: $e");
    }
  }

  Future<void> _generateCompositionThumbnails() async {
    if (_segments.isEmpty) return;

    const totalTarget = 7;
    List<ImageProvider> composition = [];

    for (int i = 0; i < totalTarget; i++) {
      final virtualTime = (_totalDuration / totalTarget) * (i + 0.5);

      double cumulative = 0;
      VideoSegmentData? targetSegment;
      double segmentRelativeTime = 0;

      for (var s in _segments) {
        if (virtualTime >= cumulative &&
            virtualTime <= cumulative + s.durationSeconds) {
          targetSegment = s;
          segmentRelativeTime = virtualTime - cumulative;
          break;
        }
        cumulative += s.durationSeconds;
      }

      targetSegment ??= _segments.last;

      try {
        final thumb = await pve.ProVideoEditor.instance.getThumbnails(
          pve.ThumbnailConfigs(
            video: pve.EditorVideo.file(targetSegment.file),
            outputSize: const Size(100, 100),
            timestamps: [
              Duration(milliseconds: (segmentRelativeTime * 1000).toInt()),
            ],
          ),
        );
        if (thumb.isNotEmpty) {
          composition.add(MemoryImage(thumb.first));
        }
      } catch (e) {
        if (targetSegment.thumbnails != null &&
            targetSegment.thumbnails!.isNotEmpty) {
          composition.add(targetSegment.thumbnails!.first);
        }
      }
    }

    _thumbnails = composition;
    if (_proVideoController != null) {
      _proVideoController!.thumbnails = _thumbnails;
    }
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _videoController?.dispose();
    _updateClipsNotifier.dispose();
    // Ensure export state is cleared on any exit (e.g. back without confirm, or after confirm).
    ref.read(videoExportProvider.notifier).reset();
    super.dispose();
  }

  /// 9:16 resolution so the editor allocates a portrait preview slot; we draw the real video fitted inside.
  static const Size _reelPreviewResolution = Size(1080, 1920);

  void _initializeProController() {
    if (_proVideoController != null) return;
    if (_videoController == null || _videoMetadata == null) return;

    _proVideoController = ProVideoController(
      videoPlayer: _buildVideoPlayer(),
      initialResolution: _reelPreviewResolution,
      videoDuration: _videoMetadata!.duration,
      fileSize: _videoMetadata!.fileSize,
      thumbnails: _thumbnails,
    );
  }

  Widget _buildVideoPlayer() {
    return ValueListenableBuilder(
      valueListenable: _updateClipsNotifier,
      builder: (context, isLoading, child) {
        if (isLoading ||
            _isTransitioning ||
            _videoController == null ||
            !_videoController!.value.isInitialized) {
          return const Center(
            child: CircularProgressIndicator(color: AppColors.primary),
          );
        }

        // Sync text and filter state during playback
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _syncEditorState();
        });

        // Always 9:16 canvas: black background with video fitted (contain).
        // Fill the slot the editor gives us (it may be sized by video aspect), then center
        // the largest 9:16 rect so the preview uses all available space.
        final size = _videoController!.value.size;
        final ar = _videoController!.value.aspectRatio;
        final w = size.width > 0 && size.height > 0
            ? size.width
            : (ar > 0 ? 1000.0 : 1.0);
        final h = size.width > 0 && size.height > 0
            ? size.height
            : (ar > 0 ? 1000.0 / ar : 1.0);
        const ratio = 9 / 16;
        return LayoutBuilder(
          builder: (context, constraints) {
            double maxW = constraints.maxWidth;
            double maxH = constraints.maxHeight;
            if (!maxW.isFinite || maxW <= 0 || !maxH.isFinite || maxH <= 0) {
              final media = MediaQuery.sizeOf(context);
              if (!maxW.isFinite || maxW <= 0) maxW = media.width;
              if (!maxH.isFinite || maxH <= 0) maxH = media.height;
            }
            if (maxW <= 0) maxW = 360;
            if (maxH <= 0) maxH = 640;
            double canvasW;
            double canvasH;
            if (maxW / maxH >= ratio) {
              canvasH = maxH;
              canvasW = maxH * ratio;
            } else {
              canvasW = maxW;
              canvasH = maxW / ratio;
            }
            // Claim full slot so we get maximum space; center the 9:16 canvas inside.
            return SizedBox(
              width: maxW,
              height: maxH,
              child: Center(
                child: SizedBox(
                  width: canvasW,
                  height: canvasH,
                  child: Container(
                    color: Colors.black,
                    child: FittedBox(
                      fit: BoxFit.contain,
                      child: SizedBox(
                        width: w,
                        height: h,
                        child: VideoPlayer(_videoController!),
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  /// Generates a single preview thumbnail from the edited source (trim midpoint)
  /// so the description screen can show a fresh cover. Called each time we go to description.
  Future<void> _generatePreviewThumbnailForDescription() async {
    if (_segments.isEmpty) return;
    try {
      final segment = _segments.first;
      final midpointSeconds = ((_startValue + _endValue) / 2).clamp(
        0.0,
        segment.totalDuration.inSeconds.toDouble(),
      );
      final timestamp = Duration(
        milliseconds: (midpointSeconds * 1000).toInt(),
      );
      final thumbs = await pve.ProVideoEditor.instance.getThumbnails(
        pve.ThumbnailConfigs(
          video: pve.EditorVideo.file(segment.file),
          outputSize: const Size(180, 320),
          timestamps: [timestamp],
        ),
      );
      if (thumbs.isEmpty || !mounted) return;
      final dir = await getTemporaryDirectory();
      final path =
          '${dir.path}/preview_thumb_${DateTime.now().millisecondsSinceEpoch}.png';
      final file = File(path);
      await file.writeAsBytes(thumbs.first);
      if (!mounted) return;
      ref.read(createPostDraftProvider.notifier).setPreviewThumbnailFile(file);
    } catch (e) {
      debugPrint('Preview thumbnail generation failed: $e');
    }
  }

  Future<void> _generateVideo(CompleteParameters parameters) async {
    final sourceFile = await widget.asset.file;
    if (sourceFile == null) return;
    if (_videoMetadata == null) return;

    // Use video file resolution (and rotation) so export crop matches editor preview.
    var srcW = _videoMetadata!.resolution.width.round();
    var srcH = _videoMetadata!.resolution.height.round();
    if (_videoMetadata!.rotation % 180 == 90) {
      final t = srcW;
      srcW = srcH;
      srcH = t;
    }

    // Generate a new preview cover for the description page (fresh each time, e.g. after back from editor).
    await _generatePreviewThumbnailForDescription();
    if (!mounted) return;

    // Start export in background and navigate.
    unawaited(
      ref
          .read(videoExportProvider.notifier)
          .startExport(
            segments: List.of(_segments),
            parameters: parameters,
            startValueSeconds: _startValue,
            endValueSeconds: _endValue,
            sourceWidth: srcW,
            sourceHeight: srcH,
            customAudioPath: _customAudioPath,
          ),
    );

    if (!mounted) return;
    // Push to Description first (flow: Edit → Description → Cover → Submit).
    unawaited(
      context
          .push(
            AppRoutes.newJobPost,
            extra: {'asset': widget.asset, 'isTask': widget.isTask},
          )
          .then((_) {
            if (!mounted) return;
            setState(() => _nextPressed = false);
          }),
    );
  }

  @override
  Widget build(BuildContext context) {
    // 1. Full Screen Export Loader (Reserved for heavy rendering)
    if (_isLoading && _taskId.isNotEmpty) {
      return _withExitGuard(
        Scaffold(
          backgroundColor: Colors.black,
          body: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text(
                  'Processing Video...',
                  style: TextStyle(color: Colors.white, fontSize: 18),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: 200,
                  child: StreamBuilder<pve.ProgressModel>(
                    stream: pve.ProVideoEditor.instance.progressStreamById(
                      _taskId,
                    ),
                    builder: (context, snapshot) {
                      final progress = snapshot.data?.progress ?? 0;
                      return Column(
                        children: [
                          LinearProgressIndicator(
                            value: progress,
                            color: AppColors.primary,
                            backgroundColor: Colors.white24,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            '${(progress * 100).toInt()}%',
                            style: const TextStyle(color: Colors.white70),
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    // 2. Initial Loader (Only if not initialized at all)
    if (_videoController == null || _videoMetadata == null) {
      return _withExitGuard(
        const Scaffold(
          backgroundColor: Colors.black,
          body: Center(
            child: CircularProgressIndicator(color: AppColors.primary),
          ),
        ),
      );
    }

    // Lazy init controller
    _initializeProController();

    return _withExitGuard(
      Scaffold(
        backgroundColor: Colors.black,
        resizeToAvoidBottomInset: false,
        body: Stack(
          children: [
            Theme(
              data: Theme.of(context).copyWith(),
              child: ShaderMask(
                shaderCallback: (rect) {
                  return const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Colors.black, Colors.white],
                    stops: [0.15, 0.2], // Everything above top 15% is hidden
                  ).createShader(rect);
                },
                blendMode: BlendMode.dstIn,
                child: ProImageEditor.video(
                  _proVideoController!,
                  key: _editorKey,
                  configs: _configs.copyWith(
                    videoEditor: VideoEditorConfigs(
                      initialMuted: false,
                      initialPlay: true,
                      isAudioSupported: true,
                      controlsPosition: VideoEditorControlPosition.bottom,
                      widgets: VideoEditorWidgets(
                        playButton: (_) => const SizedBox.shrink(),
                        muteButton: (_) => const SizedBox.shrink(),
                        trimBar: const SizedBox.shrink(),
                        trimDurationInfo: (_) => const SizedBox.shrink(),
                        infoBanner: (_) => const SizedBox.shrink(),
                      ),
                    ),
                  ),
                  callbacks: ProImageEditorCallbacks(
                    onCompleteWithParameters: _generateVideo,
                    onCloseEditor: (dynamic _) {
                      if (_suppressClosePopOnce) {
                        _suppressClosePopOnce = false;
                        return;
                      }
                      // Treat as an attempt to exit the editor.
                      unawaited(_discardAndLeaveFlow());
                    },
                    mainEditorCallbacks: MainEditorCallbacks(
                      onUpdateUI: _syncEditorState,
                    ),
                    videoEditorCallbacks: VideoEditorCallbacks(
                      onPlay: () {
                        _videoController?.play();
                      },
                      onPause: () {
                        _videoController?.pause();
                      },
                      onTrimSpanUpdate: (span) {
                        if (_videoController != null &&
                            _videoController!.value.isPlaying) {
                          _videoController!.pause();
                        }
                        _videoController?.seekTo(span.start);
                      },
                      onTrimSpanEnd: (span) async {
                        if (_activeSegmentIndex < _segments.length) {
                          setState(() {
                            final segment = _segments[_activeSegmentIndex];
                            segment.startTime = span.start;
                            segment.endTime = span.end;
                            _totalDuration = _calculatedTotalDuration;
                            if (_endValue > _totalDuration) {
                              _endValue = _totalDuration;
                            }
                          });
                          _generateCompositionThumbnails();
                        }
                      },
                    ),
                  ),
                ),
              ),
            ),

            // Subtle Overlay Loader for internal tasks (Add Clip, etc.)
            if (_isLoading)
              Container(
                color: Colors.black45,
                child: const Center(
                  child: CircularProgressIndicator(color: AppColors.primary),
                ),
              ),
          ],
        ),
      ),
    );
  }

  void _syncEditorState() {
    final state = _editorKey.currentState;
    if (state == null) return;

    try {
      final editorState = state as dynamic;
      final rawMatrix = editorState.stateManager.activeFilters;

      List<double> flatMatrix = [];
      if (rawMatrix is List) {
        for (var row in rawMatrix) {
          if (row is List) {
            for (var val in row) {
              if (val is num) flatMatrix.add(val.toDouble());
            }
          }
        }
      }

      // Flutter expects 4x5 matrix (20 values).
      // If we get 5x5 (25 values), take first 20.
      if (flatMatrix.length > 20) {
        flatMatrix = flatMatrix.sublist(0, 20);
      }

      if (flatMatrix.length == 20) {
        if (_activeFilter.isEmpty || !listEquals(_activeFilter, flatMatrix)) {
          if (mounted) setState(() => _activeFilter = flatMatrix);
        }
      } else if (_activeFilter.isNotEmpty) {
        // Identity or invalid, clear
        if (mounted) setState(() => _activeFilter = []);
      }

      // Sync Text Layers
      final activeLayers = editorState.stateManager.activeLayers;
      bool tracksChanged = false;

      // Add new layers
      for (var layer in activeLayers) {
        if (layer is TextLayer) {
          final existing = _textTracks.any((t) => t.id == layer.id);
          if (!existing) {
            _textTracks.add(
              TextTrackData(
                id: layer.id,
                startTime: _startValue,
                endTime: _endValue,
                text: layer.text,
                color: Colors
                    .primaries[_textTracks.length % Colors.primaries.length]
                    .shade300,
              ),
            );
            tracksChanged = true;
          } else {
            // Update text if changed in editor
            final track = _textTracks.firstWhere((t) => t.id == layer.id);
            final actualText = layer.text.isEmpty
                ? (layer.meta?['orig_txt'] ?? "")
                : layer.text;
            if (track.text != actualText && actualText.isNotEmpty) {
              track.text = actualText;
              tracksChanged = true;
            }
          }
        }
      }

      // Remove deleted layers
      _textTracks.removeWhere((track) {
        final stillExists = activeLayers.any((l) => l.id == track.id);
        if (!stillExists) tracksChanged = true;
        return !stillExists;
      });

      if (tracksChanged && mounted) setState(() {});
    } catch (e) {
      // ignore
    }
  }

  void _onVideoControllerUpdate() {
    if (_videoController == null || !mounted || _isTransitioning) return;

    final value = _videoController!.value;
    final segment = _segments[_activeSegmentIndex];

    // Calculate global virtual position
    double cumulative = 0;
    for (int i = 0; i < _activeSegmentIndex; i++) {
      cumulative += _segments[i].durationSeconds;
    }
    final currentPosSec = cumulative + (value.position.inMilliseconds / 1000.0);

    // 1. Check if segment ended (either reached trimmed end or natural end of file)
    bool segmentEnded = value.position >= segment.endTime;
    if (!segmentEnded &&
        !value.isPlaying &&
        value.position >= value.duration - const Duration(milliseconds: 100)) {
      segmentEnded = true;
    }

    if (segmentEnded && !_isTransitioning) {
      final bool wasPlaying =
          value.isPlaying ||
          value.position >= value.duration - const Duration(milliseconds: 200);

      _isTransitioning = true;
      if (_activeSegmentIndex < _segments.length - 1) {
        // Move to next segment
        setState(() => _activeSegmentIndex++);
        _initActiveSegment().then((_) {
          _isTransitioning = false;
          if (wasPlaying) {
            _videoController?.play();
          }
        });
        return;
      } else {
        // End of composition - Loop back to start
        setState(() => _activeSegmentIndex = 0);
        _initActiveSegment().then((_) {
          _isTransitioning = false;
          if (wasPlaying) {
            _videoController?.play();
          }
        });
        return;
      }
    }

    // 2. Handle Master Trim Bounds
    if (value.isPlaying) {
      final endMs = (_endValue * 1000).toInt();
      if ((currentPosSec * 1000).toInt() >= endMs) {
        // Loop back to start of trim
        _seekToVirtualTime(_startValue);
      }
    } else {
      // Logic when paused (if needed)
    }

    // Sync ProVideoController for the global timeline
    _proVideoController?.playTimeNotifier.value = Duration(
      milliseconds: (currentPosSec * 1000).toInt(),
    );

    // Sync Text Layer Visibility
    _updateLayerVisibility(currentPosSec);
  }

  Future<void> _seekToVirtualTime(double time) async {
    double cumulative = 0;
    int targetIndex = 0;
    double segmentRelativeTime = 0;

    for (int i = 0; i < _segments.length; i++) {
      final d = _segments[i].durationSeconds;
      if (time >= cumulative && time <= cumulative + d) {
        targetIndex = i;
        segmentRelativeTime = time - cumulative;
        break;
      }
      cumulative += d;
    }

    if (targetIndex != _activeSegmentIndex) {
      setState(() => _activeSegmentIndex = targetIndex);
      await _initActiveSegment();
    }

    if (_videoController != null) {
      // Check if initialized and not disposed
      // Note: 'value' access might throw if disposed, so we wrap in try-catch
      try {
        if (_videoController!.value.isInitialized) {
          await _videoController!.seekTo(
            Duration(milliseconds: (segmentRelativeTime * 1000).toInt()),
          );
        }
      } catch (e) {
        debugPrint(
          "Safely ignored seek error (controller likely disposed): $e",
        );
      }
    }
  }

  void _updateLayerVisibility(double currentPosSec) {
    if (_editorKey.currentState == null) return;

    final stateManager = _editorKey.currentState!.stateManager;
    bool needsUpdate = false;

    final selectedLayerId = stateManager.activeLayers.isNotEmpty
        ? (_editorKey.currentState as dynamic)
              .layerInteractionManager
              .selectedLayerId
        : null;

    for (var layer in stateManager.activeLayers) {
      if (layer is TextLayer) {
        if (layer.id == selectedLayerId) continue;

        final track = _textTracks.cast<TextTrackData?>().firstWhere(
          (t) => t?.id == layer.id,
          orElse: () => null,
        );
        if (track == null) continue;

        bool textInRange =
            currentPosSec >= track.startTime && currentPosSec <= track.endTime;

        // Workaround: Toggle text content to handle visibility
        if (!textInRange && layer.text.isNotEmpty) {
          layer.meta ??= {};
          if (layer.meta!['orig_txt'] == null ||
              layer.meta!['orig_txt'].toString().isEmpty) {
            layer.meta!['orig_txt'] = layer.text;
          }
          layer.text = '';
          needsUpdate = true;
        } else if (textInRange &&
            layer.text.isEmpty &&
            layer.meta?['orig_txt'] != null) {
          final recordedText = layer.meta!['orig_txt'].toString();
          if (recordedText.isNotEmpty) {
            layer.text = recordedText;
            needsUpdate = true;
          }
        }
      }
    }

    if (needsUpdate) {
      // Force the editor to rebuild with the new layer state
      try {
        (_editorKey.currentState as dynamic).setState(() {});
      } catch (e) {
        // Fallback or ignore
      }
    }
  }
}

class _TrimmerSlider extends StatefulWidget {
  final List<VideoSegmentData> segments;
  final int selectedIndex;
  final double trackWidth;
  final List<double> filterMatrix;
  final ValueChanged<int> onSegmentSelected;
  final Function(int, double, double)
  onTrimChanged; // index, localStart, localEnd
  final VoidCallback onAddClip;

  final ValueChanged<int>? onRemoveSegment;

  const _TrimmerSlider({
    required this.segments,
    required this.selectedIndex,
    required this.trackWidth,
    required this.onSegmentSelected,
    required this.onTrimChanged,
    required this.onAddClip,
    this.onRemoveSegment,
    this.filterMatrix = const [],
  });

  @override
  State<_TrimmerSlider> createState() => _TrimmerSliderState();
}

class _TrimmerSliderState extends State<_TrimmerSlider> {
  static const double gap = 4.0;

  @override
  Widget build(BuildContext context) {
    if (widget.segments.isEmpty) return const SizedBox.shrink();

    // Use full untrimmed duration as the reference to keep scale constant
    final totalFullDuration = widget.segments.fold(
      0.0,
      (s, e) => s + (e.totalDuration.inMilliseconds / 1000.0),
    );

    final totalCompDuration = widget.segments.fold(
      0.0,
      (s, e) => s + e.durationSeconds,
    );

    // Use a more compact scale to avoid excessive scrolling
    final trackScale =
        (widget.trackWidth / (totalFullDuration > 0 ? totalFullDuration : 1.0))
            .clamp(2.0, 500.0);
    final totalWidth =
        (totalCompDuration * trackScale) +
        (widget.segments.length * gap) +
        50.0;

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: SizedBox(
        width: totalWidth,
        height: double.infinity,
        child: Stack(
          clipBehavior: Clip.none,
          children: _buildChildren(trackScale, totalCompDuration),
        ),
      ),
    );
  }

  List<Widget> _buildChildren(double trackScale, double totalCompDuration) {
    double currentX = 0;
    List<Widget> children = [];

    for (int i = 0; i < widget.segments.length; i++) {
      final seg = widget.segments[i];
      final segWidth = seg.durationSeconds * trackScale;
      final bool isSelected = widget.selectedIndex == i;

      children.add(
        Positioned(
          left: currentX,
          width: segWidth,
          top: 0,
          bottom: 0,
          child: GestureDetector(
            onTap: () => widget.onSegmentSelected(i),
            child: Container(
              decoration: BoxDecoration(
                border: Border.all(
                  color: isSelected ? AppColors.primary : Colors.white12,
                  width: isSelected ? 3 : 1,
                ),
                borderRadius: BorderRadius.circular(8),
                color: Colors.black,
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: (seg.thumbnails == null || seg.thumbnails!.isEmpty)
                    ? const Center(
                        child: SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: AppColors.primary,
                          ),
                        ),
                      )
                    : LayoutBuilder(
                        builder: (context, constraints) {
                          final fullDuration =
                              seg.totalDuration.inMilliseconds / 1000.0;
                          if (fullDuration <= 0.1) {
                            return Container(color: Colors.black);
                          }

                          final fullWidth = fullDuration * trackScale;
                          final offset =
                              -(seg.startTime.inMilliseconds /
                                  1000.0 *
                                  trackScale);

                          return Stack(
                            fit: StackFit.expand,
                            children: [
                              Positioned(
                                left: offset,
                                width: fullWidth,
                                top: 0,
                                bottom: 0,
                                child: Row(
                                  children: seg.thumbnails!.map((img) {
                                    return SizedBox(
                                      width: fullWidth / seg.thumbnails!.length,
                                      height: double.infinity,
                                      child: widget.filterMatrix.length == 20
                                          ? ColorFiltered(
                                              colorFilter: ColorFilter.matrix(
                                                widget.filterMatrix,
                                              ),
                                              child: Image(
                                                image: img,
                                                fit: BoxFit.cover,
                                                gaplessPlayback: true,
                                              ),
                                            )
                                          : Image(
                                              image: img,
                                              fit: BoxFit.cover,
                                              gaplessPlayback: true,
                                            ),
                                    );
                                  }).toList(),
                                ),
                              ),
                            ],
                          );
                        },
                      ),
              ),
            ),
          ),
        ),
      );

      // Close button for selected segment
      if (isSelected && widget.onRemoveSegment != null) {
        children.add(
          Positioned(
            top: -6,
            left: currentX + segWidth - 10,
            child: GestureDetector(
              onTap: () => widget.onRemoveSegment!(i),
              child: Container(
                padding: const EdgeInsets.all(2),
                decoration: const BoxDecoration(
                  color: Colors.red,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Iconsax.close_circle_copy,
                  size: 12,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        );
      }

      // Handles for selected segment
      if (isSelected) {
        // Start Handle
        children.add(
          Positioned(
            left: currentX - 20,
            top: 0,
            bottom: 0,
            width: 40,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onHorizontalDragUpdate: (details) {
                final dx = details.delta.dx;
                final dt = dx / trackScale;
                var newStart = (seg.startTime.inMilliseconds / 1000.0) + dt;
                if (newStart < 0) newStart = 0;
                if (newStart > (seg.endTime.inMilliseconds / 1000.0) - 0.2) {
                  newStart = (seg.endTime.inMilliseconds / 1000.0) - 0.2;
                }
                widget.onTrimChanged(
                  i,
                  newStart,
                  (seg.endTime.inMilliseconds / 1000.0),
                );
              },
              child: Center(
                child: Container(
                  width: 14,
                  height: 14,
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(color: Colors.black26, blurRadius: 4),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
        // End Handle
        children.add(
          Positioned(
            left: currentX + segWidth - 20,
            top: 0,
            bottom: 0,
            width: 40,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onHorizontalDragUpdate: (details) {
                final dx = details.delta.dx;
                final dt = dx / trackScale;
                var newEnd = (seg.endTime.inMilliseconds / 1000.0) + dt;
                if (newEnd > (seg.totalDuration.inMilliseconds / 1000.0)) {
                  newEnd = (seg.totalDuration.inMilliseconds / 1000.0);
                }
                if (newEnd < (seg.startTime.inMilliseconds / 1000.0) + 0.2) {
                  newEnd = (seg.startTime.inMilliseconds / 1000.0) + 0.2;
                }
                widget.onTrimChanged(
                  i,
                  (seg.startTime.inMilliseconds / 1000.0),
                  newEnd,
                );
              },
              child: Center(
                child: Container(
                  width: 14,
                  height: 14,
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(color: Colors.black26, blurRadius: 4),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      }

      currentX += segWidth + gap;
    }

    // Add Clip Plus
    children.add(
      Positioned(
        left: currentX - gap + 4,
        top: 0,
        bottom: 0,
        child: Center(
          child: GestureDetector(
            onTap: widget.onAddClip,
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: const BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Iconsax.add_copy,
                size: 16,
                color: Colors.black,
              ),
            ),
          ),
        ),
      ),
    );

    return children;
  }
}
