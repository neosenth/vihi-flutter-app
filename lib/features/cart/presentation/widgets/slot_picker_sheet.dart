import 'package:fixnum/fixnum.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:vihi_api/booking/v1/booking.pb.dart' as bookingv1;

import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../../core/theme/vihi_colors.dart';
import '../../../../shared/widgets/vihi_primitives.dart';
import '../../../booking/presentation/providers/booking_providers.dart';
import '../../application/cart_controller.dart';

/// The slot the user picked for a service unit.
class SlotSelection {
  const SlotSelection(this.start, this.label);
  final Int64 start;
  final String label;
}

/// Opens the slot picker as a modal bottom sheet and resolves to the chosen
/// [SlotSelection] (or null if dismissed). Availability is truthful — booked
/// times are already removed server-side (`GetProAvailability`).
Future<SlotSelection?> showSlotPickerSheet(
  BuildContext context, {
  required String providerId,
  required String packageId,
  required String packageTitle,
}) {
  return showModalBottomSheet<SlotSelection>(
    context: context,
    isScrollControlled: true,
    backgroundColor: context.colors.bg,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(
        top: Radius.circular(AppSpacing.radiusXl),
      ),
    ),
    builder: (_) => _SlotPickerSheet(
      providerId: providerId,
      packageId: packageId,
      packageTitle: packageTitle,
    ),
  );
}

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

class _SlotPickerSheet extends ConsumerStatefulWidget {
  const _SlotPickerSheet({
    required this.providerId,
    required this.packageId,
    required this.packageTitle,
  });

  final String providerId;
  final String packageId;
  final String packageTitle;

  @override
  ConsumerState<_SlotPickerSheet> createState() => _SlotPickerSheetState();
}

class _SlotPickerSheetState extends ConsumerState<_SlotPickerSheet> {
  int _dayIndex = 0;
  int _slotIndex = 0;

  bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  List<_DayChoice> _buildDays(List<bookingv1.DayAvailability> avail) {
    final now = DateTime.now();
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
    return out;
  }

  @override
  Widget build(BuildContext context) {
    final scheme = context.appFontScheme;
    final colors = context.colors;
    final today = DateTime.now();
    final fmtDate = DateFormat('yyyy-MM-dd');
    final availAsync = ref.watch(
      proAvailabilityProvider((
        providerId: widget.providerId,
        packageId: widget.packageId,
        dateFrom: fmtDate.format(today),
        dateTo: fmtDate.format(today.add(const Duration(days: 6))),
      )),
    );
    final days = _buildDays(availAsync.asData?.value ?? const []);
    final dayIndex = _dayIndex.clamp(0, days.isEmpty ? 0 : days.length - 1);
    final slots = days.isEmpty ? const <_SlotChoice>[] : days[dayIndex].slots;

    // Slots this pro is already committed to in the cart can't be picked again
    // (a pro does one service at a time). Booked slots are already removed
    // server-side; these are the in-cart-but-not-yet-checked-out collisions.
    final takenStarts = <int>{
      for (final item in ref.watch(cartProvider))
        if (item.providerId == widget.providerId) item.scheduledStart.toInt(),
    };
    bool isTaken(_SlotChoice s) => takenStarts.contains(s.start.toInt());

    // Default the selection to a free slot — never land on a disabled one.
    var slotIndex = _slotIndex.clamp(0, slots.isEmpty ? 0 : slots.length - 1);
    if (slots.isNotEmpty && isTaken(slots[slotIndex])) {
      slotIndex = slots.indexWhere((s) => !isTaken(s)); // -1 when all taken
    }

    // Cap the sheet at 85% of the screen and let the slots scroll inside, so a
    // pro with many open slots never overflows the sheet (top or bottom).
    final maxHeight = MediaQuery.of(context).size.height * 0.85;

    return SafeArea(
      top: false,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: maxHeight),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: colors.lineStrong,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Choose a slot',
                style: TextStyle(
                  fontFamily: scheme.headingFontFamily,
                  fontFamilyFallback: scheme.fontFamilyFallback,
                  fontWeight: FontWeight.w600,
                  fontSize: 22,
                  color: colors.text,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                widget.packageTitle,
                style: TextStyle(
                  fontFamily: scheme.bodyFontFamily,
                  fontFamilyFallback: scheme.fontFamilyFallback,
                  fontSize: 13.5,
                  color: colors.muted,
                ),
              ),
              const SizedBox(height: 18),
              if (availAsync.isLoading && days.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 40),
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (days.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 24),
                  child: VihiPlaceholder(
                    icon: Icons.event_busy_rounded,
                    title: 'No open slots',
                    message: 'This pro has no availability in the next week.',
                  ),
                )
              else ...[
                SizedBox(
                  height: 70,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    padding: EdgeInsets.zero,
                    itemCount: days.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 9),
                    itemBuilder: (_, i) => _DayCell(
                      day: days[i],
                      active: i == dayIndex,
                      onTap: () => setState(() {
                        _dayIndex = i;
                        _slotIndex = 0;
                      }),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                // Uniform 3-column grid so every slot pill is the same width
                // and the columns line up; scrolls within the remaining sheet
                // height so the CTA below stays pinned.
                Flexible(
                  child: GridView.builder(
                    padding: EdgeInsets.zero,
                    itemCount: slots.length,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 3,
                          mainAxisSpacing: 10,
                          crossAxisSpacing: 10,
                          mainAxisExtent: 46,
                        ),
                    itemBuilder: (_, i) {
                      final taken = isTaken(slots[i]);
                      return _SlotPill(
                        label: slots[i].label,
                        active: i == slotIndex && !taken,
                        enabled: !taken,
                        onTap: () => setState(() => _slotIndex = i),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 16),
                VihiPillButton(
                  label: 'Add to cart',
                  full: true,
                  size: VihiPillButtonSize.lg,
                  icon: Icons.add_shopping_cart_rounded,
                  onPressed: slots.isEmpty || slotIndex < 0
                      ? null
                      : () {
                          final slot = slots[slotIndex];
                          final day = days[dayIndex];
                          Navigator.of(context).pop(
                            SlotSelection(
                              slot.start,
                              '${day.weekday} ${day.dayNum} · ${slot.label}',
                            ),
                          );
                        },
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// A stadium-shaped time-slot pill that fills its grid cell so all pills are
/// the same width and the columns align. A disabled pill (already in the cart)
/// is dimmed, struck through and non-tappable.
class _SlotPill extends StatelessWidget {
  const _SlotPill({
    required this.label,
    required this.active,
    required this.onTap,
    this.enabled = true,
  });

  final String label;
  final bool active;
  final VoidCallback onTap;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final scheme = context.appFontScheme;
    final colors = context.colors;
    final pill = Material(
      color: active ? colors.gold : colors.surface,
      shape: StadiumBorder(
        side: active ? BorderSide.none : BorderSide(color: colors.line),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: enabled ? onTap : null,
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontFamily: scheme.bodyFontFamily,
                fontFamilyFallback: scheme.fontFamilyFallback,
                fontWeight: FontWeight.w600,
                fontSize: 14,
                color: active ? colors.onGold : colors.text,
                decoration: enabled ? null : TextDecoration.lineThrough,
                decorationColor: colors.muted,
              ),
            ),
          ),
        ),
      ),
    );
    return enabled ? pill : Opacity(opacity: 0.45, child: pill);
  }
}

class _DayCell extends StatelessWidget {
  const _DayCell({
    required this.day,
    required this.active,
    required this.onTap,
  });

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
                fontFamily: scheme.bodyFontFamily,
                fontFamilyFallback: scheme.fontFamilyFallback,
                fontWeight: FontWeight.w700,
                fontSize: 19,
                color: active ? colors.onGold : colors.text,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
