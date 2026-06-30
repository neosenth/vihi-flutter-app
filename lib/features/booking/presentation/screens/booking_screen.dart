import 'dart:math' as math;

import 'package:fixnum/fixnum.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:vihi_api/booking/v1/booking.pb.dart' as bookingv1;
import 'package:vihi_api/user/v1/user.pb.dart' as userv1;

import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/vihi_colors.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/vihi_primitives.dart';
import '../../../catalog/presentation/providers/catalog_providers.dart';
import '../../domain/booking_draft.dart';
import '../providers/booking_providers.dart';

class _SlotChoice {
  const _SlotChoice(this.label, this.start);
  final String label;
  final Int64 start;
}

class _DayChoice {
  const _DayChoice(this.weekday, this.dayNum, this.slots);
  final String weekday;
  final String dayNum;
  final List<_SlotChoice> slots;
}

/// Booking flow step 1: add-ons + day/slot + address. Builds a [BookingDraft]
/// and hands off to the summary. Never touches chat.
class BookingScreen extends ConsumerStatefulWidget {
  const BookingScreen({
    super.key,
    required this.providerId,
    required this.packageId,
  });

  final String providerId;
  final String packageId;

  @override
  ConsumerState<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends ConsumerState<BookingScreen> {
  final Set<String> _addons = {};
  int _dayIndex = 0;
  int _slotIndex = 1;
  String? _addressId;

  static const List<(int, int)> _fallbackTimes = [
    (9, 0), (10, 30), (12, 0), (14, 0), (16, 30), (18, 0), (19, 30),
  ];

  List<_DayChoice> _buildDays(List<bookingv1.DayAvailability> avail) {
    final now = DateTime.now();
    if (avail.isNotEmpty) {
      final out = <_DayChoice>[];
      for (final d in avail.where((d) => d.open && d.slots.isNotEmpty)) {
        final date = DateTime.tryParse(d.date) ?? now;
        out.add(
          _DayChoice(
            out.isEmpty && _isSameDay(date, now)
                ? 'Today'
                : DateFormat.E().format(date),
            DateFormat.d().format(date),
            d.slots
                .map(
                  (s) => _SlotChoice(
                    DateFormat.jm().format(
                      DateTime.fromMillisecondsSinceEpoch(s.start.toInt()),
                    ),
                    s.start,
                  ),
                )
                .toList(),
          ),
        );
      }
      if (out.isNotEmpty) return out;
    }
    // Fallback: next 6 days × static slot times (backend availability absent).
    return List.generate(6, (i) {
      final date = DateTime(now.year, now.month, now.day + i);
      return _DayChoice(
        i == 0 ? 'Today' : DateFormat.E().format(date),
        DateFormat.d().format(date),
        _fallbackTimes.map((t) {
          final dt = DateTime(date.year, date.month, date.day, t.$1, t.$2);
          return _SlotChoice(
            DateFormat.jm().format(dt),
            Int64(dt.millisecondsSinceEpoch),
          );
        }).toList(),
      );
    });
  }

  bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  void toggleAddon(String id) => setState(() {
    if (!_addons.add(id)) _addons.remove(id);
  });

  void selectDay(int i) => setState(() {
    _dayIndex = i;
    _slotIndex = 0;
  });

  void selectSlot(int i) => setState(() => _slotIndex = i);

  void selectAddress(String id) => setState(() => _addressId = id);

  @override
  Widget build(BuildContext context) {
    final storefront = ref.watch(proStorefrontProvider(widget.providerId));
    return Scaffold(
      body: storefront.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => const VihiPlaceholder(
          icon: Icons.error_outline_rounded,
          title: 'Could not start booking',
          message: 'Pull back and try again.',
        ),
        data: (res) {
          final pkg = res.packages.firstWhere(
            (p) => p.id == widget.packageId,
            orElse: () =>
                res.packages.isNotEmpty ? res.packages.first : userv1.ServicePackage(),
          );
          return _Body(
            providerId: widget.providerId,
            pro: res.provider,
            pkg: pkg,
            state: this,
          );
        },
      ),
    );
  }
}

class _Body extends ConsumerWidget {
  const _Body({
    required this.providerId,
    required this.pro,
    required this.pkg,
    required this.state,
  });

  final String providerId;
  final userv1.PublicUser pro;
  final userv1.ServicePackage pkg;
  final _BookingScreenState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = context.appFontScheme;
    final colors = context.colors;
    final l10n = AppLocalizations.of(context)!;
    final proName = publicUserName(pro);
    final today = DateTime.now();
    final fmtDate = DateFormat('yyyy-MM-dd');
    final avail = ref.watch(
      proAvailabilityProvider((
        providerId: providerId,
        packageId: pkg.id,
        dateFrom: fmtDate.format(today),
        dateTo: fmtDate.format(today.add(const Duration(days: 6))),
      )),
    );
    final days = state._buildDays(avail.asData?.value ?? const []);
    final dayIndex = state._dayIndex.clamp(0, days.isEmpty ? 0 : days.length - 1);
    final slots = days.isEmpty ? const <_SlotChoice>[] : days[dayIndex].slots;
    final slotIndex = state._slotIndex.clamp(0, slots.isEmpty ? 0 : slots.length - 1);

    final addonChoices =
        kBookingAddons.where((a) => state._addons.contains(a.id)).toList();
    final addonsTotal = addonChoices.fold(0, (s, a) => s + a.priceMinor);
    final subtotal = pkg.priceMinor.toInt() + addonsTotal;

    final addresses = ref.watch(clientAddressesProvider).asData?.value ?? const [];
    final selectedAddr = state._addressId;
    final selectedAddrObj = addresses.where((a) => a.id == selectedAddr).firstOrNull;
    // Serviceability gate (locked decision #6): a geocoded address outside any
    // served area blocks booking. Fail-open while loading or when the address
    // has no coords; the backend re-checks authoritatively on CreateBooking.
    final hasCoords = selectedAddrObj != null &&
        (selectedAddrObj.lat != 0 || selectedAddrObj.lng != 0);
    final svc = hasCoords
        ? ref
              .watch(serviceabilityProvider((
                lat: selectedAddrObj.lat,
                lng: selectedAddrObj.lng,
              )))
              .asData
              ?.value
        : null;
    final outOfArea = svc != null && !svc.serviced;
    // Per-provider radius gate (hard constraint): even inside the served city,
    // the address must fall within THIS pro's own service-area circle. Computed
    // client-side from the storefront's service_area; CreateBooking re-checks
    // authoritatively (passes provider_id to CheckBookingAddress).
    final proArea =
        pro.hasProviderProfile() && pro.providerProfile.hasServiceArea()
            ? pro.providerProfile.serviceArea
            : null;
    final outOfProRange = hasCoords &&
        proArea != null &&
        proArea.radiusKm > 0 &&
        (proArea.centerLat != 0 || proArea.centerLng != 0) &&
        _haversineKm(
              selectedAddrObj.lat,
              selectedAddrObj.lng,
              proArea.centerLat,
              proArea.centerLng,
            ) >
            proArea.radiusKm;

    void review() {
      final slot = slots.isEmpty ? null : slots[slotIndex];
      final addr = addresses.where((a) => a.id == selectedAddr).firstOrNull;
      final draft = BookingDraft(
        providerId: providerId,
        providerName: proName,
        providerAvatarUrl: pro.avatarUrl,
        packageId: pkg.id,
        subcategoryId: pkg.subcategoryId,
        serviceTitle: pkg.title,
        servicePriceMinor: pkg.priceMinor.toInt(),
        durationMinutes: pkg.durationMinutes,
        scheduledStart: slot?.start ?? Int64(0),
        slotLabel: days.isEmpty
            ? ''
            : '${days[dayIndex].weekday} ${days[dayIndex].dayNum} · ${slot?.label ?? ''}',
        addons: addonChoices,
        addressId: addr?.id ?? '',
        addressLabel: addr?.label ?? '',
        addressLine: addr == null ? '' : '${addr.line1}, ${addr.area}'.trim(),
      );
      context.push(AppRoutes.bookingSummary, extra: draft);
    }

    final canReview = slots.isNotEmpty &&
        selectedAddr != null &&
        !outOfArea &&
        !outOfProRange;

    return Stack(
      children: [
        ListView(
          padding: const EdgeInsets.only(bottom: 130),
          children: [
            SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
                child: Row(
                  children: [
                    _BackButton(),
                    const SizedBox(width: 12),
                    Text(
                      'Your booking',
                      style: TextStyle(
                        fontFamily: scheme.headingFontFamily,
                        fontFamilyFallback: scheme.fontFamilyFallback,
                        fontWeight: FontWeight.w600,
                        fontSize: 26,
                        color: colors.text,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            // pro + service card
            Container(
              margin: const EdgeInsets.fromLTRB(20, 18, 20, 0),
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: colors.surface,
                borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
                border: Border.all(color: colors.line, width: 1),
              ),
              child: Row(
                children: [
                  VihiProAvatar(name: proName, imageUrl: pro.avatarUrl, size: 50),
                  const SizedBox(width: 13),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          pkg.title,
                          style: TextStyle(
                            fontFamily: scheme.bodyFontFamily,
                            fontFamilyFallback: scheme.fontFamilyFallback,
                            fontWeight: FontWeight.w700,
                            fontSize: 15,
                            color: colors.text,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'with $proName · ${pkg.durationMinutes} min',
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
                  Text(
                    vihiFmtMinor(pkg.priceMinor.toInt()),
                    style: TextStyle(
                      fontFamily: scheme.headingFontFamily,
                      fontFamilyFallback: scheme.fontFamilyFallback,
                      fontWeight: FontWeight.w600,
                      fontSize: 19,
                      color: colors.text,
                    ),
                  ),
                ],
              ),
            ),
            // add-ons
            const Padding(
              padding: EdgeInsets.fromLTRB(20, 24, 20, 14),
              child: VihiSectionHead(title: 'Add a little extra'),
            ),
            ...kBookingAddons.map(
              (a) => Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
                child: _AddonRow(
                  addon: a,
                  selected: state._addons.contains(a.id),
                  onTap: () => state.toggleAddon(a.id),
                ),
              ),
            ),
            // day + slot
            const Padding(
              padding: EdgeInsets.fromLTRB(20, 14, 20, 14),
              child: VihiSectionHead(title: 'When works for you?'),
            ),
            SizedBox(
              height: 70,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                itemCount: days.length,
                separatorBuilder: (_, _) => const SizedBox(width: 9),
                itemBuilder: (_, i) => _DayCell(
                  day: days[i],
                  active: i == dayIndex,
                  onTap: () => state.selectDay(i),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
              child: Wrap(
                spacing: 9,
                runSpacing: 9,
                children: [
                  for (var i = 0; i < slots.length; i++)
                    VihiChip(
                      label: slots[i].label,
                      active: i == slotIndex,
                      onTap: () => state.selectSlot(i),
                    ),
                ],
              ),
            ),
            // address
            const Padding(
              padding: EdgeInsets.fromLTRB(20, 24, 20, 14),
              child: VihiSectionHead(title: 'Where?'),
            ),
            if (addresses.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: InkWell(
                  borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
                  onTap: () => context.push(AppRoutes.addressEdit),
                  child: _AddAddressHint(),
                ),
              )
            else ...[
              ...addresses.map(
                (a) => Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
                  child: _AddressRow(
                    address: a,
                    selected: a.id == selectedAddr,
                    onTap: () => state.selectAddress(a.id),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 2, 20, 0),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton.icon(
                    onPressed: () => context.push(AppRoutes.addressEdit),
                    icon: Icon(Icons.add_rounded, size: 18, color: colors.gold),
                    label: Text(l10n.addAnotherAddress, style: TextStyle(color: colors.gold)),
                  ),
                ),
              ),
            ],
            if (outOfArea || outOfProRange)
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 2, 20, 0),
                child: _OutOfAreaBanner(
                  message: outOfProRange
                      ? "This pro doesn't cover this address"
                      : (svc?.message ?? ''),
                ),
              ),
          ],
        ),
        _BottomBar(
          child: VihiPillButton(
            label: 'Review · ${vihiFmtMinor(subtotal)}',
            full: true,
            size: VihiPillButtonSize.lg,
            icon: Icons.arrow_forward_rounded,
            onPressed: canReview ? review : null,
          ),
        ),
      ],
    );
  }
}

class _BackButton extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Material(
      color: colors.surface2,
      shape: const CircleBorder(),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.pop(),
        child: SizedBox(
          width: 42,
          height: 42,
          child: Center(
            child: Icon(Icons.arrow_back_rounded, size: 20, color: colors.text),
          ),
        ),
      ),
    );
  }
}

class _AddonRow extends StatelessWidget {
  const _AddonRow({required this.addon, required this.selected, required this.onTap});

  final BookingAddonChoice addon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = context.appFontScheme;
    final colors = context.colors;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 13),
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
          border: Border.all(
            color: selected ? colors.gold : colors.line,
            width: selected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            _CheckBox(selected: selected),
            const SizedBox(width: 13),
            Expanded(
              child: Text(
                addon.name,
                style: TextStyle(
                  fontFamily: scheme.bodyFontFamily,
                  fontFamilyFallback: scheme.fontFamilyFallback,
                  fontWeight: FontWeight.w600,
                  fontSize: 14.5,
                  color: colors.text,
                ),
              ),
            ),
            Text(
              '+${vihiFmtMinor(addon.priceMinor)}',
              style: TextStyle(
                fontFamily: scheme.bodyFontFamily,
                fontFamilyFallback: scheme.fontFamilyFallback,
                fontWeight: FontWeight.w700,
                fontSize: 14,
                color: colors.text,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CheckBox extends StatelessWidget {
  const _CheckBox({required this.selected});
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      width: 24,
      height: 24,
      decoration: BoxDecoration(
        color: selected ? colors.gold : Colors.transparent,
        borderRadius: BorderRadius.circular(8),
        border: selected ? null : Border.all(color: colors.lineStrong, width: 2),
      ),
      child: selected
          ? Icon(Icons.check_rounded, size: 15, color: colors.onGold)
          : null,
    );
  }
}

class _DayCell extends StatelessWidget {
  const _DayCell({required this.day, required this.active, required this.onTap});

  final _DayChoice day;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = context.appFontScheme;
    final colors = context.colors;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 58,
        decoration: BoxDecoration(
          color: active ? colors.gold : colors.surface,
          borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
          border: active ? null : Border.all(color: colors.line, width: 1),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              day.weekday,
              style: TextStyle(
                fontFamily: scheme.bodyFontFamily,
                fontFamilyFallback: scheme.fontFamilyFallback,
                fontWeight: FontWeight.w600,
                fontSize: 11.5,
                color: active ? colors.onGold : colors.muted,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              day.dayNum,
              style: TextStyle(
                fontFamily: scheme.headingFontFamily,
                fontFamilyFallback: scheme.fontFamilyFallback,
                fontWeight: FontWeight.w600,
                fontSize: 21,
                color: active ? colors.onGold : colors.text,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AddressRow extends StatelessWidget {
  const _AddressRow({required this.address, required this.selected, required this.onTap});

  final userv1.ClientAddress address;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = context.appFontScheme;
    final colors = context.colors;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 14),
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
          border: Border.all(
            color: selected ? colors.gold : colors.line,
            width: selected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(
              Icons.location_on_outlined,
              size: 20,
              color: selected ? colors.gold : colors.muted,
            ),
            const SizedBox(width: 13),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    address.label,
                    style: TextStyle(
                      fontFamily: scheme.bodyFontFamily,
                      fontFamilyFallback: scheme.fontFamilyFallback,
                      fontWeight: FontWeight.w700,
                      fontSize: 14.5,
                      color: colors.text,
                    ),
                  ),
                  const SizedBox(height: 1),
                  Text(
                    '${address.line1}, ${address.area}'.trim(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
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
            if (selected)
              Icon(Icons.check_rounded, size: 18, color: colors.gold),
          ],
        ),
      ),
    );
  }
}

class _AddAddressHint extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final scheme = context.appFontScheme;
    final colors = context.colors;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        border: Border.all(color: colors.line, width: 1),
      ),
      child: Row(
        children: [
          Icon(Icons.add_location_alt_outlined, size: 20, color: colors.gold),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'Add an address to continue',
              style: TextStyle(
                fontFamily: scheme.bodyFontFamily,
                fontFamilyFallback: scheme.fontFamilyFallback,
                fontWeight: FontWeight.w600,
                fontSize: 14,
                color: colors.text,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Great-circle distance (km) — mirrors the server's haversine for the
/// client-side provider-radius gate.
double _haversineKm(double lat1, double lng1, double lat2, double lng2) {
  const earthRadiusKm = 6371.0;
  final dLat = (lat2 - lat1) * math.pi / 180;
  final dLng = (lng2 - lng1) * math.pi / 180;
  final a = math.sin(dLat / 2) * math.sin(dLat / 2) +
      math.cos(lat1 * math.pi / 180) *
          math.cos(lat2 * math.pi / 180) *
          math.sin(dLng / 2) *
          math.sin(dLng / 2);
  return earthRadiusKm * 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
}

class _OutOfAreaBanner extends StatelessWidget {
  const _OutOfAreaBanner({required this.message});
  final String message;

  @override
  Widget build(BuildContext context) {
    final scheme = context.appFontScheme;
    final colors = context.colors;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 13),
      decoration: BoxDecoration(
        color: colors.error.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        border: Border.all(color: colors.error.withValues(alpha: 0.4), width: 1),
      ),
      child: Row(
        children: [
          Icon(Icons.location_off_outlined, size: 20, color: colors.error),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              message.isNotEmpty ? message : "We're not in your area yet",
              style: TextStyle(
                fontFamily: scheme.bodyFontFamily,
                fontFamilyFallback: scheme.fontFamilyFallback,
                fontWeight: FontWeight.w600,
                fontSize: 13.5,
                color: colors.text,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BottomBar extends StatelessWidget {
  const _BottomBar({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Positioned(
      left: 0,
      right: 0,
      bottom: 0,
      child: Container(
        padding: const EdgeInsets.fromLTRB(20, 22, 20, 30),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.bottomCenter,
            end: Alignment.topCenter,
            colors: [colors.bg, colors.bg.withValues(alpha: 0)],
            stops: const [0.65, 1.0],
          ),
        ),
        child: child,
      ),
    );
  }
}
