import 'package:fixnum/fixnum.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:vihi_api/user/v1/user.pb.dart' as userv1;

import '../../../../app.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../../core/theme/vihi_colors.dart';
import '../../../../shared/widgets/vihi_image.dart';
import '../../../../shared/widgets/vihi_primitives.dart';
import '../../data/repositories/provider_account_repository.dart';
import '../providers/pro_mode_providers.dart';

/// The Studio "Add a service" 2-step flow (design: pick from the standardized
/// catalog → set your own price / duration / perks / description). The server
/// re-validates the price against the catalog item's min/max caps.
class AddServiceFlowScreen extends ConsumerStatefulWidget {
  const AddServiceFlowScreen({super.key});

  @override
  ConsumerState<AddServiceFlowScreen> createState() =>
      _AddServiceFlowScreenState();
}

class _AddServiceFlowScreenState extends ConsumerState<AddServiceFlowScreen> {
  AddServiceEntry? _picked; // null = step 1 (catalog picker)

  // Step-2 state, seeded from the picked catalog item.
  final _price = TextEditingController();
  final _description = TextEditingController();
  int _durationMinutes = 60;
  final Set<String> _perks = {};
  bool _busy = false;
  String? _error;

  static const _durations = [30, 45, 60, 75, 90, 120];

  @override
  void dispose() {
    _price.dispose();
    _description.dispose();
    super.dispose();
  }

  void _choose(AddServiceEntry entry) {
    setState(() {
      _picked = entry;
      _error = null;
      final suggested = entry.item.suggestedPriceMinor.toInt();
      _price.text = suggested > 0 ? (suggested ~/ 100).toString() : '';
      final d = entry.item.defaultDurationMinutes;
      _durationMinutes = d > 0 ? d : 60;
      _perks
        ..clear()
        ..addAll(entry.item.perks);
      _description.clear();
    });
  }

  int? get _priceMinor {
    final rupees = int.tryParse(_price.text.trim());
    if (rupees == null || rupees <= 0) return null;
    return rupees * 100;
  }

  /// Client-side cap check mirroring the server's validation, so the pro gets
  /// instant feedback instead of a round-trip error.
  String? _capError() {
    final item = _picked?.item;
    final priceMinor = _priceMinor;
    if (item == null || priceMinor == null) return null;
    final min = item.minPriceMinor.toInt();
    final max = item.maxPriceMinor.toInt();
    if ((min > 0 && priceMinor < min) || (max > 0 && priceMinor > max)) {
      return context.l10n.proAddServicePriceCap(
        vihiFmtMinor(min),
        max > 0 ? vihiFmtMinor(max) : '∞',
      );
    }
    return null;
  }

  Future<void> _submit() async {
    final entry = _picked;
    final priceMinor = _priceMinor;
    if (entry == null || priceMinor == null || _capError() != null) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    final r = await ref
        .read(providerAccountRepositoryProvider)
        .upsertServicePackage(
          userv1.ServicePackage(
            categoryId: entry.category.id,
            subcategoryId: entry.subcategory.id,
            title: entry.item.name,
            description: _description.text.trim(),
            priceMinor: Int64(priceMinor),
            currency: 'INR',
            durationMinutes: _durationMinutes,
            perks: _perks.toList(),
            active: true,
            catalogItemId: entry.item.id,
          ),
        );
    if (!mounted) return;
    setState(() => _busy = false);
    if (!r.isSuccess) {
      setState(() => _error = r.error ?? context.l10n.proAddServiceFailed);
      return;
    }
    ref.invalidate(myServicePackagesProvider);
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final picked = _picked;
    return Scaffold(
      backgroundColor: colors.bg,
      body: SafeArea(
        child: picked == null ? _buildPicker() : _buildForm(picked),
      ),
    );
  }

  // ---- Step 1: catalog picker ----------------------------------------------

  Widget _buildPicker() {
    final l10n = context.l10n;
    final catalog = ref.watch(addServiceCatalogProvider);
    final taken = {
      for (final p
          in ref.watch(myServicePackagesProvider).asData?.value ??
              const <userv1.ServicePackage>[])
        if (p.catalogItemId.isNotEmpty) p.catalogItemId,
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _StepHeader(
          step: 1,
          title: l10n.proAddServiceTitle,
          onBack: () => context.pop(),
        ),
        Expanded(
          child: catalog.when(
            loading: () => Center(
              child: CircularProgressIndicator(color: context.colors.gold),
            ),
            error: (_, _) => VihiPlaceholder(
              icon: Icons.error_outline_rounded,
              title: l10n.proAddServiceLoadFailedTitle,
              message: l10n.proAddServiceLoadFailedMessage,
            ),
            data: (groups) {
              final visible = <String, List<AddServiceEntry>>{
                for (final e in groups.entries)
                  e.key: [
                    for (final entry in e.value)
                      if (!taken.contains(entry.item.id)) entry,
                  ],
              }..removeWhere((_, v) => v.isEmpty);
              if (visible.isEmpty) {
                return VihiPlaceholder(
                  icon: Icons.check_circle_outline_rounded,
                  title: l10n.proAddServiceAllAddedTitle,
                  message: l10n.proAddServiceAllAddedMessage,
                );
              }
              return ListView(
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 40),
                children: [
                  for (final group in visible.entries) ...[
                    _GroupLabel(text: group.key),
                    Container(
                      margin: const EdgeInsets.only(bottom: 18),
                      decoration: BoxDecoration(
                        color: context.colors.surface,
                        borderRadius:
                            BorderRadius.circular(AppSpacing.radiusLg),
                        border:
                            Border.all(color: context.colors.line, width: 1),
                      ),
                      child: Column(
                        children: [
                          for (var i = 0; i < group.value.length; i++)
                            _CatalogRow(
                              entry: group.value[i],
                              first: i == 0,
                              onTap: () => _choose(group.value[i]),
                            ),
                        ],
                      ),
                    ),
                  ],
                ],
              );
            },
          ),
        ),
      ],
    );
  }

  // ---- Step 2: price / duration / perks / description -----------------------

  Widget _buildForm(AddServiceEntry entry) {
    final scheme = context.appFontScheme;
    final colors = context.colors;
    final l10n = context.l10n;
    final capError = _capError();
    final priceMinor = _priceMinor;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _StepHeader(
          step: 2,
          title: entry.item.name,
          onBack: () => setState(() => _picked = null),
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
            children: [
              _GroupLabel(text: l10n.proAddServiceYourPrice),
              Container(
                height: 60,
                padding: const EdgeInsets.symmetric(horizontal: 18),
                decoration: BoxDecoration(
                  color: colors.surface,
                  borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
                  border: Border.all(
                    color: capError == null ? colors.line : colors.error,
                    width: 1,
                  ),
                ),
                child: Row(
                  children: [
                    Text(
                      '₹',
                      style: TextStyle(
                        fontFamily: scheme.headingFontFamily,
                        fontFamilyFallback: scheme.fontFamilyFallback,
                        fontWeight: FontWeight.w600,
                        fontSize: 24,
                        color: colors.muted,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: TextField(
                        controller: _price,
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        onChanged: (_) => setState(() {}),
                        style: TextStyle(
                          fontFamily: scheme.headingFontFamily,
                          fontFamilyFallback: scheme.fontFamilyFallback,
                          fontWeight: FontWeight.w600,
                          fontSize: 24,
                          color: colors.text,
                        ),
                        decoration: const InputDecoration(
                          border: InputBorder.none,
                          counterText: '',
                        ),
                      ),
                    ),
                    if (entry.item.suggestedPriceMinor.toInt() > 0)
                      Text(
                        l10n.proAddServiceAvg(
                          vihiFmtMinor(
                            entry.item.suggestedPriceMinor.toInt(),
                          ),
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
              if (capError != null) ...[
                const SizedBox(height: 8),
                Text(
                  capError,
                  style: TextStyle(
                    fontFamily: scheme.bodyFontFamily,
                    fontFamilyFallback: scheme.fontFamilyFallback,
                    fontSize: 12.5,
                    color: colors.error,
                  ),
                ),
              ],
              const SizedBox(height: 22),
              _GroupLabel(text: l10n.proAddServiceDuration),
              Wrap(
                spacing: 9,
                runSpacing: 9,
                children: [
                  for (final d in {..._durations, _durationMinutes}.toList()
                    ..sort())
                    VihiChip(
                      label: l10n.proAddServiceMinutes(d),
                      active: _durationMinutes == d,
                      onTap: () => setState(() => _durationMinutes = d),
                    ),
                ],
              ),
              if (entry.item.perks.isNotEmpty) ...[
                const SizedBox(height: 22),
                _GroupLabel(text: l10n.proAddServiceIncluded),
                for (final perk in entry.item.perks)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 9),
                    child: _PerkTile(
                      label: perk,
                      selected: _perks.contains(perk),
                      onTap: () => setState(() {
                        _perks.contains(perk)
                            ? _perks.remove(perk)
                            : _perks.add(perk);
                      }),
                    ),
                  ),
              ],
              const SizedBox(height: 14),
              _GroupLabel(text: l10n.proAddServiceDescription),
              TextField(
                controller: _description,
                maxLines: 3,
                maxLength: 300,
                style: TextStyle(
                  fontFamily: scheme.bodyFontFamily,
                  fontFamilyFallback: scheme.fontFamilyFallback,
                  fontSize: 14,
                  height: 1.5,
                  color: colors.text,
                ),
                decoration: InputDecoration(
                  hintText: l10n.proAddServiceDescriptionHint,
                  counterText: '',
                  filled: true,
                  fillColor: colors.surface,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
                    borderSide: BorderSide(color: colors.line),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
                    borderSide: BorderSide(color: colors.line),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
                    borderSide: BorderSide(color: colors.gold),
                  ),
                ),
              ),
              if (_error != null) ...[
                const SizedBox(height: 10),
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
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 16),
          child: VihiPillButton(
            label: l10n.proAddServiceCta(
              entry.item.name,
              vihiFmtMinor(priceMinor ?? 0),
            ),
            full: true,
            size: VihiPillButtonSize.lg,
            loading: _busy,
            onPressed:
                (priceMinor == null || capError != null || _busy)
                    ? null
                    : _submit,
          ),
        ),
      ],
    );
  }
}

class _StepHeader extends StatelessWidget {
  const _StepHeader({
    required this.step,
    required this.title,
    required this.onBack,
  });

  final int step;
  final String title;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final scheme = context.appFontScheme;
    final colors = context.colors;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
      child: Row(
        children: [
          GestureDetector(
            onTap: onBack,
            child: Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: colors.surface2,
              ),
              child: Icon(
                Icons.arrow_back_rounded,
                size: 20,
                color: colors.text,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.l10n.proAddServiceStep(step),
                  style: TextStyle(
                    fontFamily: scheme.bodyFontFamily,
                    fontFamilyFallback: scheme.fontFamilyFallback,
                    fontWeight: FontWeight.w700,
                    fontSize: 11.5,
                    letterSpacing: 1,
                    color: colors.gold,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: scheme.headingFontFamily,
                    fontFamilyFallback: scheme.fontFamilyFallback,
                    fontWeight: FontWeight.w600,
                    fontSize: 24,
                    height: 1.05,
                    color: colors.text,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _GroupLabel extends StatelessWidget {
  const _GroupLabel({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final scheme = context.appFontScheme;
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 10),
      child: Text(
        text.toUpperCase(),
        style: TextStyle(
          fontFamily: scheme.bodyFontFamily,
          fontFamilyFallback: scheme.fontFamilyFallback,
          fontWeight: FontWeight.w700,
          fontSize: 12,
          letterSpacing: 1,
          color: context.colors.muted,
        ),
      ),
    );
  }
}

class _CatalogRow extends StatelessWidget {
  const _CatalogRow({
    required this.entry,
    required this.first,
    required this.onTap,
  });

  final AddServiceEntry entry;
  final bool first;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = context.appFontScheme;
    final colors = context.colors;
    final item = entry.item;
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          border: first
              ? null
              : Border(top: BorderSide(color: colors.line, width: 1)),
        ),
        child: Row(
          children: [
            Container(
              width: 46,
              height: 46,
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                color: colors.surface2,
                borderRadius: BorderRadius.circular(12),
              ),
              child: item.imageUrl.isNotEmpty
                  ? VihiImage(url: item.imageUrl, fit: BoxFit.cover)
                  : Icon(
                      Icons.auto_awesome_rounded,
                      size: 18,
                      color: colors.muted,
                    ),
            ),
            const SizedBox(width: 13),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: scheme.bodyFontFamily,
                      fontFamilyFallback: scheme.fontFamilyFallback,
                      fontWeight: FontWeight.w600,
                      fontSize: 14.5,
                      color: colors.text,
                    ),
                  ),
                  const SizedBox(height: 1),
                  Text(
                    context.l10n.proAddServiceTypical(
                      vihiFmtMinor(item.suggestedPriceMinor.toInt()),
                      item.defaultDurationMinutes,
                    ),
                    style: TextStyle(
                      fontFamily: scheme.bodyFontFamily,
                      fontFamilyFallback: scheme.fontFamilyFallback,
                      fontSize: 12,
                      color: colors.muted,
                    ),
                  ),
                ],
              ),
            ),
            Icon(Icons.add_rounded, size: 20, color: colors.gold),
          ],
        ),
      ),
    );
  }
}

class _PerkTile extends StatelessWidget {
  const _PerkTile({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = context.appFontScheme;
    final colors = context.colors;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          border: Border.all(
            color: selected ? colors.gold : colors.line,
            width: selected ? 1.6 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                color: selected ? colors.gold : Colors.transparent,
                borderRadius: BorderRadius.circular(7),
                border: selected
                    ? null
                    : Border.all(color: colors.lineStrong, width: 2),
              ),
              child: selected
                  ? Icon(Icons.check_rounded, size: 14, color: colors.onGold)
                  : null,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontFamily: scheme.bodyFontFamily,
                  fontFamilyFallback: scheme.fontFamilyFallback,
                  fontWeight: FontWeight.w500,
                  fontSize: 14,
                  color: colors.text,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
