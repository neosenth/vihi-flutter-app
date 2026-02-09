import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:photo_manager/photo_manager.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/router/app_router.dart';

class AddPostScreen extends StatefulWidget {
  final bool isPicker;
  final bool isTask;
  const AddPostScreen({super.key, this.isPicker = false, this.isTask = false});

  @override
  State<AddPostScreen> createState() => _AddPostScreenState();
}

class _AddPostScreenState extends State<AddPostScreen> {
  List<AssetPathEntity> _albums = [];
  List<AssetEntity> _mediaList = [];
  AssetPathEntity? _selectedAlbum;
  AssetEntity? _selectedMedia;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchAssets();
  }

  Future<void> _fetchAssets() async {
    // We assume permissions are already granted by the caller (CreatePostDialog)
    // But PhotoManager has its own check.
    final PermissionState ps = await PhotoManager.requestPermissionExtend();
    if (ps.isAuth) {
      // Fetch albums
      // type: RequestType.common includes Image and Video
      final List<AssetPathEntity> albums = await PhotoManager.getAssetPathList(
        type: widget.isPicker ? RequestType.video : RequestType.common,
      );

      if (albums.isNotEmpty) {
        setState(() {
          _albums = albums;
          // Default to the first album (usually "Recent")
          _selectedAlbum = albums.first;
        });
        await _loadMediaForAlbum(albums.first);
      } else {
        setState(() {
          _isLoading = false;
        });
      }
    } else {
      // Handle permission denied logic if necessary, though previously handled
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _loadMediaForAlbum(AssetPathEntity album) async {
    // Load first 500 assets for now
    final List<AssetEntity> media = await album.getAssetListPaged(
      page: 0,
      size: 500,
    );
    setState(() {
      _mediaList = media;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Iconsax.arrow_left_copy, color: Colors.black),
          onPressed: () => context.pop(),
        ),
        title: const Text(
          'Add to Post',
          style: TextStyle(
            color: Colors.black,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                children: [
                  if (_albums.isNotEmpty)
                    DropdownButton<AssetPathEntity>(
                      value: _selectedAlbum,
                      icon: const Icon(Iconsax.arrow_down_copy),
                      underline: const SizedBox(),
                      style: const TextStyle(
                        color: Colors.black,
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                      onChanged: (AssetPathEntity? newValue) {
                        if (newValue != null && newValue != _selectedAlbum) {
                          setState(() {
                            _selectedAlbum = newValue;
                            _isLoading = true;
                          });
                          _loadMediaForAlbum(newValue);
                        }
                      },
                      items: _albums.map<DropdownMenuItem<AssetPathEntity>>((
                        AssetPathEntity album,
                      ) {
                        return DropdownMenuItem<AssetPathEntity>(
                          value: album,
                          child: Text(
                            album.name.length > 20
                                ? '${album.name.substring(0, 18)}...'
                                : album.name,
                          ),
                        );
                      }).toList(),
                    ),
                  const Spacer(),
                ],
              ),
            ),
            Expanded(
              child: Stack(
                children: [
                  _isLoading
                      ? const Center(child: CircularProgressIndicator())
                      : GridView.builder(
                          padding: const EdgeInsets.fromLTRB(
                            2,
                            2,
                            2,
                            80,
                          ), // Add bottom padding for FAB
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 3,
                                crossAxisSpacing: 2,
                                mainAxisSpacing: 2,
                                childAspectRatio: 1.0,
                              ),
                          itemCount: _mediaList.length + 1,
                          itemBuilder: (context, index) {
                            if (index == 0) {
                              return _buildCameraItem();
                            }
                            final mediaIndex = index - 1;
                            return _buildMediaItem(mediaIndex);
                          },
                        ),
                  Positioned(
                    bottom: 32,
                    right: 16,
                    child: SizedBox(
                      width: 120,
                      height: 50,
                      child: ElevatedButton(
                        onPressed: _selectedMedia != null
                            ? () async {
                                if (mounted) {
                                  if (widget.isPicker) {
                                    context.pop(_selectedMedia);
                                  } else {
                                    await context.push(
                                      AppRoutes.editPost,
                                      extra: {
                                        'asset': _selectedMedia,
                                        'isTask': widget.isTask,
                                      },
                                    );
                                  }
                                }
                              }
                            : null,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          disabledBackgroundColor: Colors.grey.shade300,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(25),
                          ),
                        ),
                        child: Text(
                          widget.isPicker ? 'Add' : 'Next',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCameraItem() {
    return InkWell(
      onTap: () async {
        final ImagePicker picker = ImagePicker();
        final XFile? video = await picker.pickVideo(source: ImageSource.camera);
        if (video != null) {
          // Handle captured video
        }
      },
      child: Container(
        color: Colors.grey.shade100,
        child: Center(
          child: Container(
            width: 40,
            height: 40,
            decoration: const BoxDecoration(
              color: AppColors.primary,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Iconsax.camera_copy,
              color: Colors.white,
              size: 20,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMediaItem(int index) {
    final asset = _mediaList[index];
    final isSelected = _selectedMedia == asset;

    return GestureDetector(
      onTap: () {
        setState(() {
          // Deselect if currently selected, otherwise select
          _selectedMedia = isSelected ? null : asset;
        });
      },
      child: Stack(
        fit: StackFit.expand,
        children: [
          AssetEntityImage(
            asset,
            isOriginal: false, // Use thumbnail
            thumbnailSize: const ThumbnailSize.square(200),
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) {
              return Container(
                color: Colors.grey.shade300,
                child: const Icon(Iconsax.danger_copy),
              );
            },
          ),

          // Video indicator
          if (asset.type == AssetType.video)
            Positioned(
              bottom: 5,
              right: 5,
              child: Row(
                children: [
                  const Icon(Iconsax.video_copy, size: 12, color: Colors.white),
                  const SizedBox(width: 2),
                  Text(
                    _formatDuration(asset.duration),
                    style: const TextStyle(color: Colors.white, fontSize: 10),
                  ),
                ],
              ),
            ),

          if (isSelected) Container(color: Colors.black.withValues(alpha: 0.3)),

          Positioned(
            top: 8,
            right: 8,
            child: Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: AppColors.primary,
                  width: 2,
                ), // Changed to primary as requested
                color: isSelected ? AppColors.primary : Colors.transparent,
              ),
              child: isSelected
                  ? const Icon(
                      Iconsax.tick_circle_copy,
                      size: 16,
                      color: Colors.white,
                    )
                  : null,
            ),
          ),
        ],
      ),
    );
  }

  String _formatDuration(int seconds) {
    final Duration duration = Duration(seconds: seconds);
    final int min = duration.inMinutes;
    final int sec = duration.inSeconds % 60;
    return '${min.toString().padLeft(2, '0')}:${sec.toString().padLeft(2, '0')}';
  }
}

// Widget to display AssetEntity
class AssetEntityImage extends StatelessWidget {
  final AssetEntity asset;
  final bool isOriginal;
  final ThumbnailSize? thumbnailSize;
  final BoxFit fit;
  final Widget Function(BuildContext, Object, StackTrace?)? errorBuilder;

  const AssetEntityImage(
    this.asset, {
    super.key,
    this.isOriginal = false,
    this.thumbnailSize,
    this.fit = BoxFit.cover,
    this.errorBuilder,
  });

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Uint8List?>(
      future: asset.thumbnailDataWithSize(
        thumbnailSize ?? const ThumbnailSize.square(200),
      ),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.done &&
            snapshot.data != null) {
          return Image.memory(
            snapshot.data!,
            fit: fit,
            errorBuilder:
                errorBuilder ??
                (context, error, stackTrace) => const SizedBox(),
          );
        }
        return Container(color: Colors.grey.shade200);
      },
    );
  }
}
