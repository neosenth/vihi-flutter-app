import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:vihi_api/user/v1/user.pb.dart' as userv1;

import '../../../../core/constants/app_typography.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/vihi_colors.dart';
import '../../../../shared/widgets/vihi_primitives.dart';
import '../../../catalog/presentation/providers/catalog_providers.dart';
import 'add_to_cart_button.dart';

/// A lightweight "book this" sheet shown when a viewer taps the shoppable pill
/// on a Take. Hydrates the linked package from the creator's storefront (which
/// the player has typically already cached) and lets the viewer add it to the
/// cart with a slot, or jump to the pro's service screen.
Future<void> showPackageBookingSheet(
  BuildContext context, {
  required String providerId,
  required String packageId,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => _PackageBookingSheet(
      providerId: providerId,
      packageId: packageId,
    ),
  );
}

class _PackageBookingSheet extends ConsumerWidget {
  const _PackageBookingSheet({
    required this.providerId,
    required this.packageId,
  });

  final String providerId;
  final String packageId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = context.appFontScheme;
    final colors = context.colors;
    final async = ref.watch(proStorefrontProvider(providerId));
    return Container(
      decoration: BoxDecoration(
        color: colors.bg,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: EdgeInsets.fromLTRB(
        20,
        10,
        20,
        20 + MediaQuery.of(context).viewPadding.bottom,
      ),
      child: SafeArea(
        top: false,
        child: async.when(
          loading: () => const Padding(
            padding: EdgeInsets.symmetric(vertical: 40),
            child: Center(child: CircularProgressIndicator()),
          ),
          error: (_, _) => const Padding(
            padding: EdgeInsets.symmetric(vertical: 32),
            child: VihiPlaceholder(
              icon: Icons.error_outline_rounded,
              title: 'Could not load this service',
              message: 'Try again from the pro\'s profile.',
            ),
          ),
          data: (res) {
            final pro = res.provider;
            final name = publicUserName(pro);
            userv1.ServicePackage? pkg;
            for (final p in res.packages) {
              if (p.id == packageId) {
                pkg = p;
                break;
              }
            }
            return Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: colors.line,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    VihiProAvatar(name: name, imageUrl: pro.avatarUrl, size: 44),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            name,
                            style: TextStyle(
                              fontFamily: scheme.bodyFontFamily,
                              fontFamilyFallback: scheme.fontFamilyFallback,
                              fontSize: 13,
                              color: colors.muted,
                            ),
                          ),
                          if (pkg != null)
                            Text(
                              pkg.title,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontFamily: scheme.headingFontFamily,
                                fontFamilyFallback: scheme.fontFamilyFallback,
                                fontWeight: FontWeight.w600,
                                fontSize: 20,
                                color: colors.text,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
                if (pkg == null) ...[
                  const SizedBox(height: 20),
                  const VihiPlaceholder(
                    icon: Icons.design_services_rounded,
                    title: 'Service unavailable',
                    message: 'This package is no longer offered.',
                  ),
                ] else ...[
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Icon(Icons.schedule_rounded,
                          size: 15, color: colors.muted),
                      const SizedBox(width: 5),
                      Text(
                        '${pkg.durationMinutes} min',
                        style: TextStyle(
                          fontFamily: scheme.bodyFontFamily,
                          fontFamilyFallback: scheme.fontFamilyFallback,
                          fontSize: 13.5,
                          color: colors.muted,
                        ),
                      ),
                      const Spacer(),
                      Text(
                        vihiFmtMinor(pkg.priceMinor.toInt()),
                        style: TextStyle(
                          fontFamily: scheme.headingFontFamily,
                          fontFamilyFallback: scheme.fontFamilyFallback,
                          fontWeight: FontWeight.w600,
                          fontSize: 22,
                          color: colors.text,
                        ),
                      ),
                      const SizedBox(width: 12),
                      AddToCartButton(
                        providerId: providerId,
                        providerName: name,
                        providerAvatarUrl: pro.avatarUrl,
                        package: pkg,
                        unavailable:
                            !pro.providerProfile.acceptingBookings,
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  VihiPillButton(
                    label: 'View ${name.split(' ').first}',
                    full: true,
                    variant: VihiPillButtonVariant.outline,
                    icon: Icons.storefront_outlined,
                    onPressed: () {
                      Navigator.of(context).pop();
                      context.push(
                        AppRoutes.proServiceWith(providerId, pkg!.subcategoryId),
                      );
                    },
                  ),
                ],
              ],
            );
          },
        ),
      ),
    );
  }
}
