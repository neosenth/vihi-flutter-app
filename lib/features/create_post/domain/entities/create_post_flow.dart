import 'package:flutter/foundation.dart';
import 'package:photo_manager/photo_manager.dart';
import 'package:vihi_api/content/v1/content.pb.dart' as contentv1;

import 'post_metadata.dart';

enum PostFlowKind {
  normal,
  gig;

  bool get isGig => this == PostFlowKind.gig;

  static PostFlowKind fromIsGig(bool isGig) {
    return isGig ? PostFlowKind.gig : PostFlowKind.normal;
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

  bool get isTask => flowKind.isGig;
}

@immutable
class PostEditorRouteArgs {
  const PostEditorRouteArgs({required this.asset, required this.flowKind});

  final AssetEntity asset;
  final PostFlowKind flowKind;

  bool get isTask => flowKind.isGig;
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

  bool get isTask => flowKind.isGig;
}

@immutable
class PostExportAndAnalysisRouteArgs {
  const PostExportAndAnalysisRouteArgs({
    required this.asset,
    required this.flowKind,
  });

  final AssetEntity asset;
  final PostFlowKind flowKind;

  bool get isTask => flowKind.isGig;
}

@immutable
class PostDescriptionRouteArgs {
  const PostDescriptionRouteArgs._({
    required this.flowKind,
    required this.entryMode,
    this.asset,
    this.content,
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
    required contentv1.Content content,
    PostFlowKind? flowKind,
  }) : this._(
         flowKind:
             flowKind ??
             PostFlowKind.fromIsGig(
               content.contentType ==
                   contentv1.ContentType.CONTENT_TYPE_GIG_POST,
             ),
         entryMode: CreatePostEntryMode.editExisting,
         content: content,
       );

  final PostFlowKind flowKind;
  final CreatePostEntryMode entryMode;
  final AssetEntity? asset;
  final contentv1.Content? content;
  final VideoEditMetadata? metadata;

  bool get isTask => flowKind.isGig;
}

@immutable
class PostEditResult {
  const PostEditResult({required this.contentId, this.updated = true});

  final String contentId;
  final bool updated;
}
