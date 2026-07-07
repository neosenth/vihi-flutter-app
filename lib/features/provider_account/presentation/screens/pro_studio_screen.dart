import 'package:flutter/material.dart';
import 'package:fixnum/fixnum.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:vihi_api/user/v1/user.pb.dart' as userv1;

import '../../../../app.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/vihi_colors.dart';
import '../../../../core/util/safe_url.dart';
import '../../../../shared/providers/auth_state_provider.dart';
import '../../../../shared/widgets/vihi_primitives.dart';
import '../../../create_post/presentation/widgets/create_post_dialog.dart';
import '../../../profile/presentation/providers/user_feed_contents_provider.dart';
import '../../../profile/presentation/providers/user_videos_list_provider.dart';
import '../../../profile/presentation/widgets/profile_videos_grid.dart';
import '../../data/repositories/provider_account_repository.dart';
import '../providers/pro_mode_providers.dart';
import '../widgets/take_upload_status_card.dart';

/// Pro Studio tab — the pro's content + commerce workshop: upload a Take (with
/// a live uploading → processing → live status card for the background upload),
/// their most recent Takes with a "See all" management screen, and full in-app
/// "Services & pricing" authoring (per-service pause toggle, price edit,
/// add-a-service from the standardized catalog).
class ProStudioScreen extends ConsumerWidget {
  const ProStudioScreen({super.key});

  /// Studio shows only the most recent Takes (2 rows); the full paginated
  /// portfolio lives behind "See all".
  static const int _recentTakesLimit = 6;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = context.appFontScheme;
    final colors = context.colors;
    final l10n = context.l10n;
    final myId = ref.watch(authStateProvider).value?.user?.id ?? '';
    final videosState = myId.isEmpty
        ? const UserVideosListState()
        : ref.watch(userVideosListProvider(myId));
    final videos = myId.isEmpty
        ? const []
        : ref.watch(userFeedContentsProvider(myId)).asData?.value ?? const [];
    final packages = ref.watch(myServicePackagesProvider);

    return Scaffold(
      backgroundColor: colors.bg,
      body: SafeArea(
        bottom: false,
        child: RefreshIndicator(
          color: colors.gold,
          backgroundColor: colors.surface,
          onRefresh: () async {
            ref.invalidate(myServicePackagesProvider);
            if (myId.isNotEmpty) {
              await ref
                  .read(userVideosListProvider(myId).notifier)
                  .loadInitial();
            }
          },
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 130),
            children: [
              Text(
                l10n.proStudioTitle,
                style: TextStyle(
                  fontFamily: scheme.headingFontFamily,
                  fontFamilyFallback: scheme.fontFamilyFallback,
                  fontWeight: FontWeight.w600,
                  fontSize: 32,
                  color: colors.text,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                l10n.proStudioSubtitle,
                style: TextStyle(
                  fontFamily: scheme.bodyFontFamily,
                  fontFamilyFallback: scheme.fontFamilyFallback,
                  fontSize: 12.5,
                  color: colors.muted,
                ),
              ),
              const SizedBox(height: 16),
              _UploadBanner(onTap: () => CreatePostDialog.show(context)),
              const TakeUploadStatusCard(),
              const SizedBox(height: 24),
              _SectionHead(
                title: l10n.proStudioYourTakes,
                action: videosState.bestKnownTotalItems > 0
                    ? l10n.proStudioPostedCount(videosState.bestKnownTotalItems)
                    : null,
                onSeeAll: videos.isNotEmpty
                    ? () => context.push(AppRoutes.proTakes)
                    : null,
                seeAllLabel: l10n.proStudioSeeAll,
              ),
              const SizedBox(height: 10),
              if (videos.isEmpty)
                _EmptyCard(text: l10n.proStudioNoTakes)
              else ...[
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    mainAxisSpacing: 9,
                    crossAxisSpacing: 9,
                    childAspectRatio: 9 / 16,
                  ),
                  itemCount: videos.length > _recentTakesLimit
                      ? _recentTakesLimit
                      : videos.length,
                  itemBuilder: (context, i) {
                    final v = videos[i];
                    final thumb = v.thumbnailUrl;
                    return ProfileVideosGrid.buildVideoGridCell(
                      thumbnailUrl: thumb != null && thumb.isNotEmpty
                          ? SafeUrl.sanitizeNetworkUrl(thumb)
                          : null,
                      viewCountLabel:
                          ProfileVideosGrid.formatViewCount(v.viewCount),
                      onTap: () => context.push(
                        AppRoutes.userVideosWith(myId),
                        extra: {'initialIndex': i, 'username': ''},
                      ),
                    );
                  },
                ),
                if (videos.length > _recentTakesLimit ||
                    videosState.hasMore) ...[
                  const SizedBox(height: 12),
                  Center(
                    child: TextButton(
                      onPressed: () => context.push(AppRoutes.proTakes),
                      child: Text(
                        l10n.proStudioSeeAll,
                        style: TextStyle(color: colors.gold),
                      ),
                    ),
                  ),
                ],
              ],
              const SizedBox(height: 24),
              _SectionHead(title: l10n.proStudioServices),
              const SizedBox(height: 10),
              packages.when(
                loading: () => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 30),
                  child: Center(
                    child: CircularProgressIndicator(color: colors.gold),
                  ),
                ),
                error: (_, _) => _EmptyCard(text: l10n.proStudioServicesError),
                data: (pkgs) => pkgs.isEmpty
                    ? _EmptyCard(text: l10n.proStudioNoServices)
                    : Container(
                        decoration: BoxDecoration(
                          color: colors.surface,
                          borderRadius:
                              BorderRadius.circular(AppSpacing.radiusXl),
                          border: Border.all(color: colors.line, width: 1),
                        ),
                        child: Column(
                          children: [
                            for (var i = 0; i < pkgs.length; i++)
                              _ServiceRow(pkg: pkgs[i], first: i == 0),
                          ],
                        ),
                      ),
              ),
              const SizedBox(height: 12),
              _AddServiceButton(
                onTap: () => context.push(AppRoutes.proAddService),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _UploadBanner extends StatelessWidget {
  const _UploadBanner({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = context.appFontScheme;
    final colors = context.colors;
    final l10n = context.l10n;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 72,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [colors.gold, colors.gold.withValues(alpha: 0.6)],
          ),
          borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: colors.bg.withValues(alpha: 0.32),
                borderRadius: BorderRadius.circular(13),
              ),
              child: Icon(
                Iconsax.video_add_copy,
                size: 22,
                color: colors.onGold,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.proStudioUpload,
                    style: TextStyle(
                      fontFamily: scheme.headingFontFamily,
                      fontFamilyFallback: scheme.fontFamilyFallback,
                      fontWeight: FontWeight.w600,
                      fontSize: 18,
                      color: colors.onGold,
                    ),
                  ),
                  const SizedBox(height: 1),
                  Text(
                    l10n.proStudioUploadSub,
                    style: TextStyle(
                      fontFamily: scheme.bodyFontFamily,
                      fontFamilyFallback: scheme.fontFamilyFallback,
                      fontSize: 12,
                      color: colors.onGold.withValues(alpha: 0.85),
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
}

class _SectionHead extends StatelessWidget {
  const _SectionHead({
    required this.title,
    this.action,
    this.onSeeAll,
    this.seeAllLabel,
  });

  final String title;
  final String? action;

  /// When set, the trailing side becomes a tappable "See all" affordance
  /// (with [action] kept as a muted count beside it).
  final VoidCallback? onSeeAll;
  final String? seeAllLabel;

  @override
  Widget build(BuildContext context) {
    final scheme = context.appFontScheme;
    final colors = context.colors;
    final trailingStyle = TextStyle(
      fontFamily: scheme.bodyFontFamily,
      fontFamilyFallback: scheme.fontFamilyFallback,
      fontWeight: FontWeight.w600,
      fontSize: 12.5,
      color: colors.muted,
    );
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: TextStyle(
              fontFamily: scheme.headingFontFamily,
              fontFamilyFallback: scheme.fontFamilyFallback,
              fontWeight: FontWeight.w600,
              fontSize: 20,
              color: colors.text,
            ),
          ),
        ),
        if (onSeeAll != null && seeAllLabel != null)
          GestureDetector(
            onTap: onSeeAll,
            behavior: HitTestBehavior.opaque,
            child: Padding(
              // A generous tap target without shifting the visual row.
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (action != null) ...[
                    Text(action!, style: trailingStyle),
                    Text(' · ', style: trailingStyle),
                  ],
                  Text(
                    seeAllLabel!,
                    style: trailingStyle.copyWith(color: colors.gold),
                  ),
                  const SizedBox(width: 2),
                  Icon(
                    Icons.chevron_right_rounded,
                    size: 16,
                    color: colors.gold,
                  ),
                ],
              ),
            ),
          )
        else if (action != null)
          Text(action!, style: trailingStyle),
      ],
    );
  }
}

/// One service row: title + "from ₹X" + pause toggle. Tapping the row opens
/// the price-edit sheet (full authoring: edit price / remove).
class _ServiceRow extends ConsumerStatefulWidget {
  const _ServiceRow({required this.pkg, required this.first});

  final userv1.ServicePackage pkg;
  final bool first;

  @override
  ConsumerState<_ServiceRow> createState() => _ServiceRowState();
}

class _ServiceRowState extends ConsumerState<_ServiceRow> {
  bool? _pending;

  Future<void> _toggle(bool value) async {
    setState(() => _pending = value);
    final updated = userv1.ServicePackage()
      ..mergeFromMessage(widget.pkg)
      ..active = value;
    final r = await ref
        .read(providerAccountRepositoryProvider)
        .upsertServicePackage(updated);
    if (!mounted) return;
    setState(() => _pending = null);
    if (!r.isSuccess) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.proStudioServiceUpdateFailed)),
      );
      return;
    }
    ref.invalidate(myServicePackagesProvider);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = context.appFontScheme;
    final colors = context.colors;
    final l10n = context.l10n;
    final pkg = widget.pkg;
    final on = _pending ?? pkg.active;
    return InkWell(
      onTap: () => showVihiSheet<void>(
        context: context,
        title: l10n.proEditServiceTitle(pkg.title),
        builder: (_) => _EditServiceSheet(pkg: pkg),
      ),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          border: widget.first
              ? null
              : Border(top: BorderSide(color: colors.line, width: 1)),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    pkg.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: scheme.bodyFontFamily,
                      fontFamilyFallback: scheme.fontFamilyFallback,
                      fontWeight: FontWeight.w600,
                      fontSize: 14.5,
                      color: on ? colors.text : colors.muted,
                    ),
                  ),
                  const SizedBox(height: 1),
                  Text(
                    l10n.proStudioFromPrice(
                      vihiFmtMinor(pkg.priceMinor.toInt()),
                    ),
                    style: TextStyle(
                      fontFamily: scheme.bodyFontFamily,
                      fontFamilyFallback: scheme.fontFamilyFallback,
                      fontSize: 12.5,
                      color: colors.muted,
                    ),
                  ),
                ],
              ),
            ),
            Switch(
              value: on,
              onChanged: _pending != null ? null : _toggle,
              activeTrackColor: colors.gold,
              activeThumbColor: colors.onGold,
            ),
          ],
        ),
      ),
    );
  }
}

/// Price edit + remove, for an existing package. Server re-validates the price
/// against the catalog item's caps and returns a readable error on violation.
class _EditServiceSheet extends ConsumerStatefulWidget {
  const _EditServiceSheet({required this.pkg});

  final userv1.ServicePackage pkg;

  @override
  ConsumerState<_EditServiceSheet> createState() => _EditServiceSheetState();
}

class _EditServiceSheetState extends ConsumerState<_EditServiceSheet> {
  late final TextEditingController _price = TextEditingController(
    text: (widget.pkg.priceMinor.toInt() ~/ 100).toString(),
  );
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _price.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final rupees = int.tryParse(_price.text.trim());
    if (rupees == null || rupees <= 0) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    final updated = userv1.ServicePackage()
      ..mergeFromMessage(widget.pkg)
      ..priceMinor = Int64(rupees * 100);
    final r = await ref
        .read(providerAccountRepositoryProvider)
        .upsertServicePackage(updated);
    if (!mounted) return;
    setState(() => _busy = false);
    if (!r.isSuccess) {
      setState(() => _error = r.error);
      return;
    }
    ref.invalidate(myServicePackagesProvider);
    Navigator.of(context).pop();
  }

  Future<void> _remove() async {
    final l10n = context.l10n;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(l10n.proEditServiceDeleteConfirmTitle(widget.pkg.title)),
        content: Text(l10n.proEditServiceDeleteConfirmBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(c).pop(false),
            child: Text(l10n.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(c).pop(true),
            child: Text(l10n.proEditServiceDelete),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    setState(() => _busy = true);
    final r = await ref
        .read(providerAccountRepositoryProvider)
        .deleteServicePackage(widget.pkg.id);
    if (!mounted) return;
    setState(() => _busy = false);
    if (!r.isSuccess) {
      setState(() => _error = r.error);
      return;
    }
    ref.invalidate(myServicePackagesProvider);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = context.appFontScheme;
    final colors = context.colors;
    final l10n = context.l10n;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.proAddServiceYourPrice,
          style: TextStyle(
            fontFamily: scheme.bodyFontFamily,
            fontFamilyFallback: scheme.fontFamilyFallback,
            fontWeight: FontWeight.w700,
            fontSize: 12,
            letterSpacing: 1,
            color: colors.muted,
          ),
        ),
        const SizedBox(height: 10),
        _RupeeField(controller: _price),
        if (_error != null) ...[
          const SizedBox(height: 8),
          Text(
            _error!,
            style: TextStyle(
              fontFamily: scheme.bodyFontFamily,
              fontFamilyFallback: scheme.fontFamilyFallback,
              fontSize: 12.5,
              color: colors.error,
            ),
          ),
        ],
        const SizedBox(height: 16),
        VihiPillButton(
          label: l10n.proEditServiceSave,
          full: true,
          size: VihiPillButtonSize.lg,
          onPressed: _busy ? null : _save,
        ),
        const SizedBox(height: 8),
        VihiPillButton(
          label: l10n.proEditServiceDelete,
          full: true,
          variant: VihiPillButtonVariant.ghost,
          onPressed: _busy ? null : _remove,
        ),
        const SizedBox(height: 8),
      ],
    );
  }
}

/// Underlined ₹ amount field shared by the edit sheet (the add flow has its own
/// larger variant).
class _RupeeField extends StatelessWidget {
  const _RupeeField({required this.controller});

  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    final scheme = context.appFontScheme;
    final colors = context.colors;
    return Container(
      height: 56,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: colors.surface2,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        border: Border.all(color: colors.line, width: 1),
      ),
      child: Row(
        children: [
          Text(
            '₹',
            style: TextStyle(
              fontFamily: scheme.headingFontFamily,
              fontFamilyFallback: scheme.fontFamilyFallback,
              fontWeight: FontWeight.w600,
              fontSize: 22,
              color: colors.muted,
            ),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: TextField(
              controller: controller,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              style: TextStyle(
                fontFamily: scheme.headingFontFamily,
                fontFamilyFallback: scheme.fontFamilyFallback,
                fontWeight: FontWeight.w600,
                fontSize: 22,
                color: colors.text,
              ),
              decoration: const InputDecoration(
                border: InputBorder.none,
                counterText: '',
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AddServiceButton extends StatelessWidget {
  const _AddServiceButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = context.appFontScheme;
    final colors = context.colors;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 50,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
          border: Border.all(
            color: colors.gold.withValues(alpha: 0.65),
            width: 1.4,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.add_rounded, size: 19, color: colors.gold),
            const SizedBox(width: 7),
            Text(
              context.l10n.proStudioAddService,
              style: TextStyle(
                fontFamily: scheme.bodyFontFamily,
                fontFamilyFallback: scheme.fontFamilyFallback,
                fontWeight: FontWeight.w600,
                fontSize: 14.5,
                color: colors.gold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyCard extends StatelessWidget {
  const _EmptyCard({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final scheme = context.appFontScheme;
    final colors = context.colors;
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
        border: Border.all(color: colors.line, width: 1),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontFamily: scheme.bodyFontFamily,
          fontFamilyFallback: scheme.fontFamilyFallback,
          fontSize: 13,
          height: 1.45,
          color: colors.muted,
        ),
      ),
    );
  }
}
