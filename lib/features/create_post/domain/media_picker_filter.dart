import 'package:photo_manager/photo_manager.dart';

/// Represents the current source filter for the create-post media picker.
enum MediaPickerFilterType { recents, photos, videos, specificAlbum }

/// Immutable value for the media picker filter.
/// For [MediaPickerFilterType.specificAlbum], [path] must be non-null.
class MediaPickerFilter {
  const MediaPickerFilter({required this.type, this.path})
    : assert(
        type != MediaPickerFilterType.specificAlbum || path != null,
        'path must be set when type is specificAlbum',
      );

  final MediaPickerFilterType type;
  final AssetPathEntity? path;

  static const MediaPickerFilter recents = MediaPickerFilter(
    type: MediaPickerFilterType.recents,
  );
  static const MediaPickerFilter photos = MediaPickerFilter(
    type: MediaPickerFilterType.photos,
  );
  static const MediaPickerFilter videos = MediaPickerFilter(
    type: MediaPickerFilterType.videos,
  );

  static MediaPickerFilter album(AssetPathEntity path) {
    return MediaPickerFilter(
      type: MediaPickerFilterType.specificAlbum,
      path: path,
    );
  }

  String displayName(
    String recentsLabel,
    String photosLabel,
    String videosLabel,
    String allAlbumsLabel,
  ) {
    switch (type) {
      case MediaPickerFilterType.recents:
        return recentsLabel;
      case MediaPickerFilterType.photos:
        return photosLabel;
      case MediaPickerFilterType.videos:
        return videosLabel;
      case MediaPickerFilterType.specificAlbum:
        final name = path!.name;
        return name.length > 20 ? '${name.substring(0, 18)}...' : name;
    }
  }
}
