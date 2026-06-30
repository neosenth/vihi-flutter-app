import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:photo_manager/photo_manager.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/theme/vihi_colors.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/skeletons.dart';
import '../../../../shared/widgets/vihi_empty_state.dart';
import '../../../../shared/widgets/vihi_pressable.dart';

/// Bottom sheet that lists all photo/video albums. On tap, pops with the
/// selected [AssetPathEntity]. Caller should then load that album in the picker.
class SelectAlbumBottomSheet extends StatefulWidget {
  const SelectAlbumBottomSheet({
    super.key,
    this.requestType = RequestType.common,
  });

  final RequestType requestType;

  /// Shows the bottom sheet and returns the selected album, or null if dismissed.
  static Future<AssetPathEntity?> show(
    BuildContext context, {
    RequestType requestType = RequestType.common,
  }) async {
    return showModalBottomSheet<AssetPathEntity?>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (context) => SelectAlbumBottomSheet(requestType: requestType),
    );
  }

  @override
  State<SelectAlbumBottomSheet> createState() => _SelectAlbumBottomSheetState();
}

class _SelectAlbumBottomSheetState extends State<SelectAlbumBottomSheet> {
  List<AssetPathEntity> _albums = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadAlbums();
  }

  Future<void> _loadAlbums() async {
    final sortNewestFirst = FilterOptionGroup(
      orders: [const OrderOption(type: OrderOptionType.createDate, asc: false)],
    );
    final List<AssetPathEntity> paths = await PhotoManager.getAssetPathList(
      type: widget.requestType,
      hasAll: true,
      filterOption: sortNewestFirst,
    );
    if (mounted) {
      setState(() {
        _albums = paths;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    return Material(
      color: Colors.transparent,
      child: Container(
        height: MediaQuery.of(context).size.height * 0.7,
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: const BorderRadius.vertical(
            top: Radius.circular(AppSpacing.radiusXl),
          ),
        ),
        child: Column(
          children: [
            Center(
              child: Container(
                margin: const EdgeInsets.only(top: 12),
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: colors.lineStrong,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.md,
                AppSpacing.md,
                AppSpacing.md,
                AppSpacing.sm,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    l10n.mediaPickerSelectAlbum,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: colors.textPrimary,
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Iconsax.close_circle_copy),
                    color: colors.textSecondary,
                  ),
                ],
              ),
            ),
            Expanded(
              child: _isLoading
                  ? const _AlbumListSkeleton()
                  : _albums.isEmpty
                  ? Center(
                      child: VihiEmptyState(
                        title: l10n.mediaPickerNoAlbumsFound,
                        message: l10n.mediaPickerNoAlbumsMessage,
                        icon: Iconsax.gallery_copy,
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.md,
                        0,
                        AppSpacing.md,
                        AppSpacing.xl,
                      ),
                      separatorBuilder: (_, _) =>
                          const SizedBox(height: AppSpacing.xs),
                      itemCount: _albums.length,
                      itemBuilder: (context, index) {
                        final album = _albums[index];
                        return _AlbumTile(
                          album: album,
                          onTap: () => Navigator.pop(context, album),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AlbumListSkeleton extends StatelessWidget {
  const _AlbumListSkeleton();

  @override
  Widget build(BuildContext context) {
    return VihiSkeletonGroup(
      child: ListView.separated(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.md,
          0,
          AppSpacing.md,
          AppSpacing.xl,
        ),
        separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.xs),
        itemCount: 8,
        itemBuilder: (context, index) {
          return const VihiSkeletonCard(
            padding: EdgeInsets.all(12),
            child: Row(
              children: [
                VihiSkeleton(
                  width: 54,
                  height: 54,
                  borderRadius: BorderRadius.all(
                    Radius.circular(AppSpacing.radiusSm),
                  ),
                ),
                SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      VihiSkeletonLine(widthFactor: 0.58, height: 15),
                      SizedBox(height: 8),
                      VihiSkeletonLine(widthFactor: 0.34, height: 12),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _AlbumTile extends StatelessWidget {
  const _AlbumTile({required this.album, required this.onTap});

  final AssetPathEntity album;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return VihiPressable(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
      padding: const EdgeInsets.symmetric(
        vertical: AppSpacing.sm,
        horizontal: AppSpacing.sm,
      ),
      child: Row(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
              color: colors.surface2,
            ),
            clipBehavior: Clip.antiAlias,
            child: FutureBuilder<Uint8List?>(
              future: album
                  .getAssetListPaged(page: 0, size: 1)
                  .then(
                    (assets) => assets.isNotEmpty
                        ? assets.first.thumbnailDataWithSize(
                            const ThumbnailSize.square(120),
                          )
                        : null,
                  ),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.done &&
                    snapshot.data != null) {
                  return Image.memory(snapshot.data!, fit: BoxFit.cover);
                }
                return Icon(
                  Iconsax.gallery_copy,
                  color: colors.iconSecondary,
                  size: 28,
                );
              },
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  album.name,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: colors.textPrimary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                FutureBuilder<int>(
                  future: album.assetCountAsync,
                  builder: (context, snapshot) {
                    final count = snapshot.data ?? 0;
                    return Text(
                      '$count',
                      style: TextStyle(
                        fontSize: 14,
                        color: colors.textSecondary,
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
          Icon(Icons.chevron_right, color: colors.iconSecondary, size: 20),
        ],
      ),
    );
  }
}
