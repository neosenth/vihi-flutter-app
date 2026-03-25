import 'package:flutter/foundation.dart';
import 'package:photo_manager/photo_manager.dart';
import 'package:vihi_api/video/v1/video.pb.dart' as videov1;

import 'post_metadata.dart';

enum PostFlowKind {
  normal,
  job;

  bool get isJob => this == PostFlowKind.job;

  static PostFlowKind fromIsJob(bool isJob) {
    return isJob ? PostFlowKind.job : PostFlowKind.normal;
  }
}

enum CreatePostEntryMode { newUpload, descriptionFirst, editExisting, submit }

@immutable
class AddPostRouteArgs {
  const AddPostRouteArgs({
    this.isPicker = false,
    this.flowKind = PostFlowKind.normal,
    this.allowMultiSelect = false,
    this.title,
    this.initialSelectedIds = const [],
  });

  final bool isPicker;
  final PostFlowKind flowKind;
  final bool allowMultiSelect;
  final String? title;
  final List<String> initialSelectedIds;

  bool get isTask => flowKind.isJob;
}

@immutable
class PostEditorRouteArgs {
  const PostEditorRouteArgs({required this.asset, required this.flowKind});

  final AssetEntity asset;
  final PostFlowKind flowKind;

  bool get isTask => flowKind.isJob;
}

@immutable
class PostThumbnailRouteArgs {
  const PostThumbnailRouteArgs({
    required this.asset,
    required this.flowKind,
    this.fromDescription = false,
  });

  final AssetEntity asset;
  final PostFlowKind flowKind;
  final bool fromDescription;

  bool get isTask => flowKind.isJob;
}

@immutable
class PostExportAndAnalysisRouteArgs {
  const PostExportAndAnalysisRouteArgs({
    required this.asset,
    required this.flowKind,
  });

  final AssetEntity asset;
  final PostFlowKind flowKind;

  bool get isTask => flowKind.isJob;
}

@immutable
class PostDescriptionRouteArgs {
  const PostDescriptionRouteArgs._({
    required this.flowKind,
    required this.entryMode,
    this.asset,
    this.video,
    this.metadata,
  });

  const PostDescriptionRouteArgs.descriptionFirst({
    required AssetEntity asset,
    required PostFlowKind flowKind,
  }) : this._(
         flowKind: flowKind,
         entryMode: CreatePostEntryMode.descriptionFirst,
         asset: asset,
       );

  const PostDescriptionRouteArgs.submit({
    required VideoEditMetadata metadata,
    required PostFlowKind flowKind,
  }) : this._(
         flowKind: flowKind,
         entryMode: CreatePostEntryMode.submit,
         metadata: metadata,
       );

  PostDescriptionRouteArgs.editExisting({
    required videov1.Video video,
    PostFlowKind? flowKind,
  }) : this._(
         flowKind: flowKind ?? PostFlowKind.fromIsJob(video.isJob),
         entryMode: CreatePostEntryMode.editExisting,
         video: video,
       );

  final PostFlowKind flowKind;
  final CreatePostEntryMode entryMode;
  final AssetEntity? asset;
  final videov1.Video? video;
  final VideoEditMetadata? metadata;

  bool get isTask => flowKind.isJob;
}
