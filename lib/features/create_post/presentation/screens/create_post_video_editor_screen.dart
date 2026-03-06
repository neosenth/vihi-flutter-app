import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:photo_manager/photo_manager.dart';

import '../../../../core/router/app_router.dart';
import '../../../ai_post_analysis/presentation/providers/ai_post_analysis_provider.dart';
import '../../data/create_post_audio_provider.dart';
import '../../../video_editor/domain/video_editor_callbacks.dart';
import '../../../video_editor/domain/video_editor_composition.dart';
import '../../../video_editor/domain/video_editor_config.dart';
import '../../../video_editor/presentation/screens/video_editor_screen.dart';
import '../../../video_editor/presentation/utils/composition_thumbnails.dart';
import '../providers/create_post_draft_provider.dart';
import '../providers/video_export_provider.dart';

/// Wraps the custom [VideoEditorScreen] for the create-post flow.
/// Replaces [EditPostScreen]: user edits with the new editor, exports to MP4, then goes to description.
class CreatePostVideoEditorScreen extends ConsumerStatefulWidget {
  final AssetEntity asset;
  final bool isTask;

  const CreatePostVideoEditorScreen({
    super.key,
    required this.asset,
    this.isTask = false,
  });

  @override
  ConsumerState<CreatePostVideoEditorScreen> createState() =>
      _CreatePostVideoEditorScreenState();
}

class _CreatePostVideoEditorScreenState
    extends ConsumerState<CreatePostVideoEditorScreen> {
  String? _videoPath;
  bool _loading = true;
  String? _error;
  bool _didRequestExportNavigation = false;
  bool _cancelInProgress = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _init());
  }

  Future<void> _init() async {
    ref.read(videoExportProvider.notifier).reset();
    ref.read(aiPostAnalysisProvider.notifier).reset();
    ref
        .read(createPostDraftProvider.notifier)
        .ensureDraft(asset: widget.asset, isTask: widget.isTask);

    final file = await widget.asset.file;
    if (!mounted) return;
    if (file == null) {
      setState(() {
        _loading = false;
        _error = 'Could not load video file';
      });
      return;
    }
    final path = file.path;
    if (path.isEmpty) {
      setState(() {
        _loading = false;
        _error = 'Could not get video path';
      });
      return;
    }
    if (!File(path).existsSync()) {
      setState(() {
        _loading = false;
        _error = 'Video file not found';
      });
      return;
    }
    setState(() {
      _videoPath = path;
      _loading = false;
    });
  }

  void _onExport(File file) {
    if (!file.existsSync()) return;
    ref.read(videoExportProvider.notifier).setProcessedFile(file);
  }

  Future<void> _onExportRequested(VideoEditorComposition composition) async {
    if (_didRequestExportNavigation) return;
    _didRequestExportNavigation = true;
    try {
      final thumbnails = await getThumbnailsFromComposition(
        context,
        composition,
        count: 6,
        isMounted: () => mounted,
      );
      if (!mounted) return;
      if (thumbnails.isNotEmpty) {
        ref
            .read(createPostDraftProvider.notifier)
            .setCompositionThumbnails(thumbnails);
      }
      ref.read(aiPostAnalysisProvider.notifier).markWaitingForExport();
      context.push(
        AppRoutes.exportAndAnalysisProgress,
        extra: {'asset': widget.asset, 'isTask': widget.isTask},
      );
    } catch (_) {
      _didRequestExportNavigation = false;
    }
  }

  void _onCancel() async {
    if (_cancelInProgress) return;
    _cancelInProgress = true;
    await ref
        .read(createPostDraftProvider.notifier)
        .discardDraftAndCleanupEverything();
    ref.read(aiPostAnalysisProvider.notifier).cancel();
    if (!mounted) return;
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(
        backgroundColor: Colors.black,
        body: Center(child: CircularProgressIndicator(color: Colors.white)),
      );
    }
    if (_error != null || _videoPath == null) {
      return Scaffold(
        backgroundColor: Colors.black,
        appBar: AppBar(
          backgroundColor: Colors.black,
          leading: IconButton(
            icon: const Icon(Icons.close, color: Colors.white),
            onPressed: () => context.pop(),
          ),
        ),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text(
              _error ?? 'No video',
              style: const TextStyle(color: Colors.white70),
              textAlign: TextAlign.center,
            ),
          ),
        ),
      );
    }

    final config = VideoEditorConfig(
      initialVideoPath: _videoPath,
      initialAssetId: widget.asset.id,
      showSwipeUpPreviewFirst: true,
      audioProvider: CreatePostEditorAudioProvider(),
      allowedTools: const {
        VideoEditorTool.edit,
        VideoEditorTool.addClip,
        VideoEditorTool.text,
        VideoEditorTool.sticker,
        VideoEditorTool.reorder,
        VideoEditorTool.filters,
        VideoEditorTool.audio,
        VideoEditorTool.drawing,
        VideoEditorTool.adj,
      },
    );
    final callbacks = VideoEditorCallbacksImpl(
      onExport: _onExport,
      onCancel: _onCancel,
      onExportRequested: _onExportRequested,
      onExportStarted: () =>
          ref.read(videoExportProvider.notifier).setExportStarted(),
      onExportSessionStarted: (sessionToken) => ref
          .read(videoExportProvider.notifier)
          .setExportSessionToken(sessionToken),
      onExportProgress: (progress) =>
          ref.read(videoExportProvider.notifier).setExportProgress(progress),
      onExportFailed: (error) =>
          ref.read(videoExportProvider.notifier).setExportFailed(error),
      onSkipToNext: (composition) {
        if (!mounted) return;
        Navigator.of(context).pop();
        final primary = composition.primarySegment;
        if (primary != null) {
          ref
              .read(videoExportProvider.notifier)
              .setProcessedFile(File(primary.videoPath));
        }
        context.push(
          AppRoutes.exportAndAnalysisProgress,
          extra: {'asset': widget.asset, 'isTask': widget.isTask},
        );
      },
    );

    return VideoEditorScreen(config: config, callbacks: callbacks);
  }
}
