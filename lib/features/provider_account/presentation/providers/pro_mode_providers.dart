import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vihi_api/booking/v1/booking.pb.dart' as bookingv1;
import 'package:vihi_api/user/v1/user.pb.dart' as userv1;

import '../../../booking/data/repositories/booking_repository.dart';
import '../../../booking/presentation/providers/booking_providers.dart';
import '../../../catalog/data/repositories/catalog_repository.dart';
import '../../data/repositories/provider_account_repository.dart';

/// The pro shell's active tab. A provider (not local shell state) so Today's
/// "N pending" action can jump to the Jobs tab, and deep surfaces can send the
/// pro to a specific tab later.
class ProShellIndexNotifier extends Notifier<int> {
  @override
  int build() => 0;

  void set(int index) => state = index;
}

final proShellIndexProvider = NotifierProvider<ProShellIndexNotifier, int>(
  ProShellIndexNotifier.new,
);

/// ProShell tab position of the Studio tab (must match ProShell's page order:
/// Today / Jobs / Studio / Earnings / Profile).
const int proShellStudioTabIndex = 2;

/// New (confirmed, not-yet-started) jobs — the Jobs tab badge and Today's
/// "New bookings" section. Zero while loading/errored so the badge never lies.
final pendingRequestsCountProvider = Provider.autoDispose<int>((ref) {
  return ref
          .watch(
            myJobsProvider(bookingv1.JobListFilter.JOB_LIST_FILTER_REQUESTS),
          )
          .asData
          ?.value
          .length ??
      0;
});

/// The signed-in pro's earnings aggregate (booking-service GetMyEarnings):
/// today / rolling-week / month-to-date totals, the 7-day chart series and the
/// first page of per-job transactions.
final myEarningsProvider =
    FutureProvider.autoDispose<bookingv1.GetMyEarningsResponse>((ref) async {
      final r = await ref.read(bookingRepositoryProvider).getMyEarnings();
      if (!r.isSuccess) {
        throw Exception(r.error ?? 'Failed to load earnings');
      }
      return r.data ?? bookingv1.GetMyEarningsResponse();
    });

/// The pro's own service packages (active + paused) — Studio's services list.
final myServicePackagesProvider =
    FutureProvider.autoDispose<List<userv1.ServicePackage>>((ref) async {
      final r = await ref
          .read(providerAccountRepositoryProvider)
          .listMyServicePackages();
      if (!r.isSuccess) {
        throw Exception(r.error ?? 'Failed to load services');
      }
      return r.data ?? const [];
    });

/// One pickable standardized service in the add-a-service catalog: the catalog
/// item plus the subcategory + parent category it belongs to (both needed to
/// author the resulting ServicePackage).
class AddServiceEntry {
  const AddServiceEntry({
    required this.category,
    required this.subcategory,
    required this.item,
  });

  final bookingv1.ServiceCategory category;
  final bookingv1.ServiceCategory subcategory;
  final bookingv1.CatalogItem item;
}

/// The add-a-service picker's grouped catalog: every active standardized
/// catalog item, grouped by parent category (Hair / Salon / Spa / Makeup).
/// Fans out one ListCatalogItems per subcategory (the catalog is small).
final addServiceCatalogProvider =
    FutureProvider.autoDispose<Map<String, List<AddServiceEntry>>>((ref) async {
      final repo = ref.read(catalogRepositoryProvider);
      final catsR = await repo.listCategories();
      if (!catsR.isSuccess) {
        throw Exception(catsR.error ?? 'Failed to load categories');
      }
      final cats = (catsR.data ?? const <bookingv1.ServiceCategory>[])
          .where((c) => c.active)
          .toList();
      final parents = {
        for (final c in cats)
          if (c.parentId.isEmpty) c.id: c,
      };
      final children = cats.where(
        (c) => c.parentId.isNotEmpty && parents.containsKey(c.parentId),
      );
      final entries = await Future.wait([
        for (final sub in children)
          repo.listCatalogItems(sub.id).then(
                (r) => [
                  for (final item in r.data ?? const <bookingv1.CatalogItem>[])
                    if (item.active)
                      AddServiceEntry(
                        category: parents[sub.parentId]!,
                        subcategory: sub,
                        item: item,
                      ),
                ],
              ),
      ]);
      // Group by parent category name, keeping the catalog's category order.
      final grouped = <String, List<AddServiceEntry>>{};
      final parentOrder = parents.values.toList()
        ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
      for (final p in parentOrder) {
        grouped[p.name] = [];
      }
      for (final list in entries) {
        for (final e in list) {
          grouped[e.category.name]!.add(e);
        }
      }
      grouped.removeWhere((_, v) => v.isEmpty);
      return grouped;
    });

/// The pro's weekly working hours (7 entries, weekday 0 = Sunday).
final myWorkingHoursProvider =
    FutureProvider.autoDispose<bookingv1.WorkingHours>((ref) async {
      final r = await ref.read(bookingRepositoryProvider).getMyWorkingHours();
      if (!r.isSuccess) {
        throw Exception(r.error ?? 'Failed to load working hours');
      }
      return r.data ?? bookingv1.WorkingHours();
    });
