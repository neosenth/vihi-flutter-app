import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vihi_api/booking/v1/booking.pb.dart' as bookingv1;

import '../../../../app.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../../core/theme/vihi_colors.dart';
import '../../../../shared/widgets/vihi_primitives.dart';
import '../../../booking/data/repositories/booking_repository.dart';
import '../providers/pro_mode_providers.dart';

const _kDefaultOpenMinute = 540; // 09:00
const _kDefaultCloseMinute = 1140; // 19:00

/// Working-hours editor (pro Profile → Working hours). 7 day rows, each with
/// an open/closed toggle and tappable open/close times. Changes save straight
/// through SetMyWorkingHours (optimistic, reverted + toasted on failure) —
/// client slot grids are built from these hours.
class ProWorkingHoursScreen extends ConsumerStatefulWidget {
  const ProWorkingHoursScreen({super.key});

  @override
  ConsumerState<ProWorkingHoursScreen> createState() =>
      _ProWorkingHoursScreenState();
}

class _ProWorkingHoursScreenState extends ConsumerState<ProWorkingHoursScreen> {
  /// Local editable copy, keyed by weekday (0 = Sunday), seeded from the server.
  Map<int, bookingv1.WorkingHoursDay>? _days;
  bool _saving = false;

  void _seed(bookingv1.WorkingHours hours) {
    if (_days != null) return;
    final byDay = {for (final d in hours.days) d.weekday: d};
    _days = {
      for (var w = 0; w < 7; w++)
        w: bookingv1.WorkingHoursDay()
          ..mergeFromMessage(
            byDay[w] ??
                (bookingv1.WorkingHoursDay(
                  weekday: w,
                  open: false,
                  openMinute: _kDefaultOpenMinute,
                  closeMinute: _kDefaultCloseMinute,
                )),
          ),
    };
  }

  Future<void> _save() async {
    final days = _days;
    if (days == null) return;
    setState(() => _saving = true);
    final hours = bookingv1.WorkingHours(
      days: [for (var w = 0; w < 7; w++) days[w]!],
    );
    final r = await ref.read(bookingRepositoryProvider).setMyWorkingHours(hours);
    if (!mounted) return;
    setState(() => _saving = false);
    if (!r.isSuccess) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.proWorkingHoursSaveFailed)),
      );
      // Re-seed from the server on next build.
      setState(() => _days = null);
      ref.invalidate(myWorkingHoursProvider);
      return;
    }
    ref.invalidate(myWorkingHoursProvider);
  }

  void _toggleDay(int weekday, bool open) {
    setState(() {
      final d = _days![weekday]!;
      d.open = open;
      if (open && d.closeMinute <= d.openMinute) {
        d.openMinute = _kDefaultOpenMinute;
        d.closeMinute = _kDefaultCloseMinute;
      }
    });
    _save();
  }

  Future<void> _editTime(int weekday, {required bool isOpenTime}) async {
    final d = _days![weekday]!;
    final initial = isOpenTime ? d.openMinute : d.closeMinute;
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: initial ~/ 60, minute: initial % 60),
    );
    if (picked == null || !mounted) return;
    final minute = picked.hour * 60 + picked.minute;
    setState(() {
      if (isOpenTime) {
        d.openMinute = minute;
        if (d.closeMinute <= minute) d.closeMinute = minute + 60;
      } else {
        d.closeMinute = minute;
        if (d.openMinute >= minute) {
          d.openMinute = (minute - 60).clamp(0, 24 * 60 - 1);
        }
      }
    });
    _save();
  }

  String _fmt(BuildContext context, int minute) => MaterialLocalizations.of(
        context,
      ).formatTimeOfDay(TimeOfDay(hour: minute ~/ 60, minute: minute % 60));

  @override
  Widget build(BuildContext context) {
    final scheme = context.appFontScheme;
    final colors = context.colors;
    final l10n = context.l10n;
    final async = ref.watch(myWorkingHoursProvider);
    async.whenData(_seed);
    final days = _days;

    // Monday-first display over the 0=Sunday data; locale-aware day names.
    const order = [1, 2, 3, 4, 5, 6, 0];
    final monday = DateTime(2024, 1, 1); // a known Monday
    final dayNames = [
      for (var i = 0; i < 7; i++)
        DateFormat.EEEE().format(monday.add(Duration(days: i))),
    ];

    return Scaffold(
      backgroundColor: colors.bg,
      appBar: AppBar(
        backgroundColor: colors.bg,
        elevation: 0,
        title: Text(l10n.proProfileWorkingHours),
        actions: [
          if (_saving)
            Padding(
              padding: const EdgeInsets.only(right: 18),
              child: SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: colors.gold,
                ),
              ),
            ),
        ],
      ),
      body: days == null
          ? (async.hasError
              ? VihiPlaceholder(
                  icon: Icons.error_outline_rounded,
                  title: l10n.proWorkingHoursErrorTitle,
                  message: l10n.proWorkingHoursErrorMessage,
                )
              : Center(child: CircularProgressIndicator(color: colors.gold)))
          : ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
              children: [
                Text(
                  l10n.proWorkingHoursSubtitle,
                  style: TextStyle(
                    fontFamily: scheme.bodyFontFamily,
                    fontFamilyFallback: scheme.fontFamilyFallback,
                    fontSize: 12.5,
                    color: colors.muted,
                  ),
                ),
                const SizedBox(height: 14),
                Container(
                  decoration: BoxDecoration(
                    color: colors.surface,
                    borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
                    border: Border.all(color: colors.line, width: 1),
                  ),
                  child: Column(
                    children: [
                      for (var i = 0; i < order.length; i++)
                        _DayRow(
                          name: dayNames[i],
                          day: days[order[i]]!,
                          first: i == 0,
                          onToggle: (v) => _toggleDay(order[i], v),
                          onEditOpen: () =>
                              _editTime(order[i], isOpenTime: true),
                          onEditClose: () =>
                              _editTime(order[i], isOpenTime: false),
                          fmt: (m) => _fmt(context, m),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  decoration: BoxDecoration(
                    color: colors.goldTint,
                    borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
                    border: Border.all(color: colors.gold, width: 1),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.bolt_rounded, size: 20, color: colors.gold),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          l10n.proWorkingHoursTip,
                          style: TextStyle(
                            fontFamily: scheme.bodyFontFamily,
                            fontFamilyFallback: scheme.fontFamilyFallback,
                            fontSize: 13,
                            height: 1.45,
                            color: colors.text,
                          ),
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

class _DayRow extends StatelessWidget {
  const _DayRow({
    required this.name,
    required this.day,
    required this.first,
    required this.onToggle,
    required this.onEditOpen,
    required this.onEditClose,
    required this.fmt,
  });

  final String name;
  final bookingv1.WorkingHoursDay day;
  final bool first;
  final ValueChanged<bool> onToggle;
  final VoidCallback onEditOpen;
  final VoidCallback onEditClose;
  final String Function(int minute) fmt;

  @override
  Widget build(BuildContext context) {
    final scheme = context.appFontScheme;
    final colors = context.colors;
    final l10n = context.l10n;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
      decoration: BoxDecoration(
        border: first
            ? null
            : Border(top: BorderSide(color: colors.line, width: 1)),
      ),
      child: Opacity(
        opacity: day.open ? 1 : 0.6,
        child: Row(
          children: [
            Switch(
              value: day.open,
              onChanged: onToggle,
              activeTrackColor: colors.gold,
              activeThumbColor: colors.onGold,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                name,
                style: TextStyle(
                  fontFamily: scheme.bodyFontFamily,
                  fontFamilyFallback: scheme.fontFamilyFallback,
                  fontWeight: FontWeight.w600,
                  fontSize: 14.5,
                  color: colors.text,
                ),
              ),
            ),
            if (day.open)
              Row(
                children: [
                  _TimeChip(label: fmt(day.openMinute), onTap: onEditOpen),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 5),
                    child: Text(
                      '–',
                      style: TextStyle(color: colors.muted, fontSize: 13),
                    ),
                  ),
                  _TimeChip(label: fmt(day.closeMinute), onTap: onEditClose),
                ],
              )
            else
              Text(
                l10n.proWorkingHoursDayOff,
                style: TextStyle(
                  fontFamily: scheme.bodyFontFamily,
                  fontFamilyFallback: scheme.fontFamilyFallback,
                  fontSize: 13,
                  color: colors.muted,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _TimeChip extends StatelessWidget {
  const _TimeChip({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = context.appFontScheme;
    final colors = context.colors;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
        decoration: BoxDecoration(
          color: colors.surface2,
          borderRadius: BorderRadius.circular(AppSpacing.radiusFull),
          border: Border.all(color: colors.line, width: 1),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontFamily: scheme.bodyFontFamily,
            fontFamilyFallback: scheme.fontFamilyFallback,
            fontWeight: FontWeight.w600,
            fontSize: 12.5,
            color: colors.text,
          ),
        ),
      ),
    );
  }
}
