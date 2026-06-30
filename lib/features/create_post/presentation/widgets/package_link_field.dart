import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vihi_api/user/v1/user.pb.dart' as userv1;

import '../../../../core/theme/vihi_colors.dart';
import '../../../../shared/providers/auth_state_provider.dart';
import '../../../../shared/widgets/vihi_primitives.dart';
import '../../../catalog/presentation/providers/catalog_providers.dart';

/// Optional "link a service package" field on the post composer. Renders nothing
/// unless the author is a provider with active packages. Selecting a package
/// makes the Take shoppable — its in-player overlay deep-links to booking.
class PackageLinkField extends ConsumerWidget {
  const PackageLinkField({
    super.key,
    required this.selectedPackageId,
    required this.onChanged,
    this.enabled = true,
  });

  final String? selectedPackageId;
  final ValueChanged<String?> onChanged;
  final bool enabled;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final viewerId = ref.watch(authStateProvider).value?.user?.id.trim() ?? '';
    if (viewerId.isEmpty) return const SizedBox.shrink();
    return ref.watch(proStorefrontProvider(viewerId)).maybeWhen(
          data: (res) {
            final pkgs = [
              for (final p in res.packages)
                if (p.active) p,
            ];
            if (pkgs.isEmpty) return const SizedBox.shrink();
            userv1.ServicePackage? selected;
            for (final p in pkgs) {
              if (p.id == selectedPackageId) {
                selected = p;
                break;
              }
            }
            return _Field(
              selected: selected,
              enabled: enabled,
              onTap: enabled ? () => _openPicker(context, pkgs) : null,
              onClear: selected == null ? null : () => onChanged(null),
            );
          },
          orElse: () => const SizedBox.shrink(),
        );
  }

  Future<void> _openPicker(
    BuildContext context,
    List<userv1.ServicePackage> pkgs,
  ) async {
    final result = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) =>
          _PackagePickerSheet(packages: pkgs, selectedId: selectedPackageId),
    );
    if (result == null) return; // dismissed
    onChanged(result.isEmpty ? null : result); // '' sentinel = not shoppable
  }
}

class _Field extends StatelessWidget {
  const _Field({
    required this.selected,
    required this.enabled,
    required this.onTap,
    required this.onClear,
  });

  final userv1.ServicePackage? selected;
  final bool enabled;
  final VoidCallback? onTap;
  final VoidCallback? onClear;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final s = selected;
    return Opacity(
      opacity: enabled ? 1 : 0.5,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: colors.line),
          ),
          child: Row(
            children: [
              Icon(Icons.shopping_bag_outlined,
                  size: 20, color: colors.gold),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      s == null ? 'Link a service package' : s.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w700,
                        color: colors.text,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      s == null
                          ? 'Make this Take shoppable'
                          : '${s.durationMinutes} min · ${vihiFmtMinor(s.priceMinor.toInt())}',
                      style: TextStyle(
                        fontSize: 12.5,
                        color: colors.muted,
                      ),
                    ),
                  ],
                ),
              ),
              if (onClear != null)
                GestureDetector(
                  onTap: onClear,
                  child: Icon(Icons.close_rounded,
                      size: 18, color: colors.muted),
                )
              else
                Icon(Icons.chevron_right_rounded,
                    size: 20, color: colors.textTertiary),
            ],
          ),
        ),
      ),
    );
  }
}

class _PackagePickerSheet extends StatelessWidget {
  const _PackagePickerSheet({required this.packages, required this.selectedId});

  final List<userv1.ServicePackage> packages;
  final String? selectedId;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      padding: EdgeInsets.only(
        top: 10,
        bottom: 12 + MediaQuery.of(context).viewPadding.bottom,
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: colors.line,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Link a service package',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: colors.text,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 4),
            Flexible(
              child: ListView(
                shrinkWrap: true,
                children: [
                  for (final p in packages)
                    ListTile(
                      title: Text(
                        p.title,
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: colors.text,
                        ),
                      ),
                      subtitle: Text(
                        '${p.durationMinutes} min · ${vihiFmtMinor(p.priceMinor.toInt())}',
                        style: TextStyle(color: colors.muted),
                      ),
                      trailing: p.id == selectedId
                          ? Icon(Icons.check_circle_rounded,
                              color: colors.gold)
                          : null,
                      onTap: () => Navigator.of(context).pop(p.id),
                    ),
                  const Divider(height: 1),
                  ListTile(
                    leading: Icon(Icons.not_interested_rounded,
                        color: colors.muted),
                    title: Text(
                      'Not shoppable',
                      style: TextStyle(color: colors.text),
                    ),
                    trailing: selectedId == null
                        ? Icon(Icons.check_circle_rounded,
                            color: colors.gold)
                        : null,
                    onTap: () => Navigator.of(context).pop(''),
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
