import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:vihi_api/booking/v1/booking.pb.dart' as bookingv1;

import '../../../../app.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../../core/theme/vihi_colors.dart';
import '../../../../shared/widgets/vihi_primitives.dart';
import '../providers/pro_mode_providers.dart';

/// Pro Earnings tab — stats only (locked decision): real derived earnings
/// (week hero, 7-day chart, month tiles, per-job transactions) from the
/// booking-service aggregate. No wallet/withdraw until a payout system exists.
class ProEarningsScreen extends ConsumerWidget {
  const ProEarningsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = context.appFontScheme;
    final colors = context.colors;
    final l10n = context.l10n;
    final async = ref.watch(myEarningsProvider);

    return Scaffold(
      backgroundColor: colors.bg,
      body: SafeArea(
        bottom: false,
        child: RefreshIndicator(
          color: colors.gold,
          backgroundColor: colors.surface,
          onRefresh: () async => ref.invalidate(myEarningsProvider),
          child: async.when(
            loading: () =>
                Center(child: CircularProgressIndicator(color: colors.gold)),
            error: (_, _) => ListView(
              children: [
                const SizedBox(height: 120),
                VihiPlaceholder(
                  icon: Icons.error_outline_rounded,
                  title: l10n.proEarningsErrorTitle,
                  message: l10n.proEarningsErrorMessage,
                ),
              ],
            ),
            data: (e) => ListView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 130),
              children: [
                Text(
                  l10n.proEarningsTitle,
                  style: TextStyle(
                    fontFamily: scheme.headingFontFamily,
                    fontFamilyFallback: scheme.fontFamilyFallback,
                    fontWeight: FontWeight.w600,
                    fontSize: 32,
                    color: colors.text,
                  ),
                ),
                const SizedBox(height: 16),
                _WeekHero(earnings: e),
                const SizedBox(height: 14),
                _WeekChart(series: e.weekSeries),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: _StatTile(
                        value: vihiFmtMinor(e.monthMinor.toInt()),
                        label: l10n.proEarningsThisMonth,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _StatTile(
                        value: '${e.jobsMonth}',
                        label: l10n.proEarningsJobsDone,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _StatTile(
                        value: vihiFmtMinor(e.avgPerJobMinor.toInt()),
                        label: l10n.proEarningsAvgPerJob,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 26),
                Text(
                  l10n.proEarningsTransactions,
                  style: TextStyle(
                    fontFamily: scheme.headingFontFamily,
                    fontFamilyFallback: scheme.fontFamilyFallback,
                    fontWeight: FontWeight.w600,
                    fontSize: 20,
                    color: colors.text,
                  ),
                ),
                const SizedBox(height: 10),
                if (e.transactions.isEmpty)
                  _EmptyTransactions()
                else
                  Container(
                    decoration: BoxDecoration(
                      color: colors.surface,
                      borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
                      border: Border.all(color: colors.line, width: 1),
                    ),
                    child: Column(
                      children: [
                        for (var i = 0; i < e.transactions.length; i++)
                          _TransactionRow(
                            tx: e.transactions[i],
                            first: i == 0,
                          ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _WeekHero extends StatelessWidget {
  const _WeekHero({required this.earnings});

  final bookingv1.GetMyEarningsResponse earnings;

  @override
  Widget build(BuildContext context) {
    final scheme = context.appFontScheme;
    final colors = context.colors;
    final l10n = context.l10n;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [colors.gold, colors.gold.withValues(alpha: 0.62)],
        ),
        borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.proEarningsThisWeek,
            style: TextStyle(
              fontFamily: scheme.bodyFontFamily,
              fontFamilyFallback: scheme.fontFamilyFallback,
              fontWeight: FontWeight.w600,
              fontSize: 12.5,
              color: colors.onGold.withValues(alpha: 0.8),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            vihiFmtMinor(earnings.weekMinor.toInt()),
            style: TextStyle(
              fontFamily: scheme.headingFontFamily,
              fontFamilyFallback: scheme.fontFamilyFallback,
              fontWeight: FontWeight.w600,
              fontSize: 40,
              color: colors.onGold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            l10n.proEarningsJobsThisWeek(earnings.jobsWeek),
            style: TextStyle(
              fontFamily: scheme.bodyFontFamily,
              fontFamilyFallback: scheme.fontFamilyFallback,
              fontSize: 12,
              color: colors.onGold.withValues(alpha: 0.75),
            ),
          ),
        ],
      ),
    );
  }
}

/// 7 bars, oldest → today; the best day glows gold. Hand-rolled (no chart dep).
class _WeekChart extends StatelessWidget {
  const _WeekChart({required this.series});

  final List<bookingv1.EarningsDay> series;

  @override
  Widget build(BuildContext context) {
    final scheme = context.appFontScheme;
    final colors = context.colors;
    var max = 0;
    for (final d in series) {
      if (d.totalMinor.toInt() > max) max = d.totalMinor.toInt();
    }
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
        border: Border.all(color: colors.line, width: 1),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          for (final d in series)
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 5),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(
                      height: 84,
                      child: Align(
                        alignment: Alignment.bottomCenter,
                        child: FractionallySizedBox(
                          heightFactor: max <= 0
                              ? 0.04
                              : (0.04 + 0.96 * d.totalMinor.toInt() / max),
                          child: Container(
                            width: double.infinity,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(7),
                              color: (max > 0 && d.totalMinor.toInt() == max)
                                  ? colors.gold
                                  : colors.surface2,
                              border: (max > 0 && d.totalMinor.toInt() == max)
                                  ? null
                                  : Border.all(color: colors.line, width: 1),
                              boxShadow:
                                  (max > 0 && d.totalMinor.toInt() == max)
                                      ? [
                                          BoxShadow(
                                            color: colors.gold
                                                .withValues(alpha: 0.45),
                                            blurRadius: 16,
                                            spreadRadius: -3,
                                          ),
                                        ]
                                      : null,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 7),
                    Text(
                      _dayLetter(d.date),
                      style: TextStyle(
                        fontFamily: scheme.bodyFontFamily,
                        fontFamilyFallback: scheme.fontFamilyFallback,
                        fontWeight: FontWeight.w600,
                        fontSize: 11,
                        color: colors.muted,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  String _dayLetter(String yyyymmdd) {
    final parsed = DateTime.tryParse(yyyymmdd);
    if (parsed == null) return '';
    return DateFormat('E').format(parsed).substring(0, 1);
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final scheme = context.appFontScheme;
    final colors = context.colors;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        border: Border.all(color: colors.line, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontFamily: scheme.headingFontFamily,
              fontFamilyFallback: scheme.fontFamilyFallback,
              fontWeight: FontWeight.w600,
              fontSize: 17,
              color: colors.text,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontFamily: scheme.bodyFontFamily,
              fontFamilyFallback: scheme.fontFamilyFallback,
              fontSize: 10.5,
              color: colors.muted,
            ),
          ),
        ],
      ),
    );
  }
}

class _TransactionRow extends StatelessWidget {
  const _TransactionRow({required this.tx, required this.first});

  final bookingv1.EarningsTransaction tx;
  final bool first;

  @override
  Widget build(BuildContext context) {
    final scheme = context.appFontScheme;
    final colors = context.colors;
    final title = tx.clientDisplayName.isEmpty
        ? tx.serviceTitle
        : '${tx.serviceTitle} · ${tx.clientDisplayName}';
    final when = tx.completedAt.toInt() > 0
        ? DateFormat('d MMM').format(
            DateTime.fromMillisecondsSinceEpoch(tx.completedAt.toInt()),
          )
        : '';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        border: first
            ? null
            : Border(top: BorderSide(color: colors.line, width: 1)),
      ),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: colors.surface2,
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(Icons.check_rounded, size: 17, color: colors.gold),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: scheme.bodyFontFamily,
                    fontFamilyFallback: scheme.fontFamilyFallback,
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                    color: colors.text,
                  ),
                ),
                if (when.isNotEmpty) ...[
                  const SizedBox(height: 1),
                  Text(
                    when,
                    style: TextStyle(
                      fontFamily: scheme.bodyFontFamily,
                      fontFamilyFallback: scheme.fontFamilyFallback,
                      fontSize: 12,
                      color: colors.muted,
                    ),
                  ),
                ],
              ],
            ),
          ),
          Text(
            '+${vihiFmtMinor(tx.amountMinor.toInt())}',
            style: TextStyle(
              fontFamily: scheme.bodyFontFamily,
              fontFamilyFallback: scheme.fontFamilyFallback,
              fontWeight: FontWeight.w700,
              fontSize: 14.5,
              color: colors.text,
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyTransactions extends StatelessWidget {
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
        context.l10n.proEarningsEmpty,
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
