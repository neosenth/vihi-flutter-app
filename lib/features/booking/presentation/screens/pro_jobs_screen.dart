import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:vihi_api/booking/v1/booking.pb.dart' as bookingv1;

import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/vihi_colors.dart';
import '../../../../shared/widgets/vihi_primitives.dart';
import '../booking_status.dart';
import '../providers/booking_providers.dart';

/// Pro Jobs tab — requests / scheduled / completed, from the booking-service.
/// Tapping a job opens job detail (en-route → start → completion-code → release).
/// No chat dependency.
class ProJobsScreen extends ConsumerStatefulWidget {
  const ProJobsScreen({super.key});

  @override
  ConsumerState<ProJobsScreen> createState() => _ProJobsScreenState();
}

class _ProJobsScreenState extends ConsumerState<ProJobsScreen> {
  bookingv1.JobListFilter _filter =
      bookingv1.JobListFilter.JOB_LIST_FILTER_REQUESTS;

  @override
  Widget build(BuildContext context) {
    final scheme = context.appFontScheme;
    final colors = context.colors;
    final async = ref.watch(myJobsProvider(_filter));
    // "New" carries the pending count (design: `New · n`) — these are paid,
    // confirmed bookings awaiting the pro's attention, not offers.
    final newCount = ref
            .watch(
              myJobsProvider(bookingv1.JobListFilter.JOB_LIST_FILTER_REQUESTS),
            )
            .asData
            ?.value
            .length ??
        0;

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
              child: Text(
                'Jobs',
                style: TextStyle(
                  fontFamily: scheme.headingFontFamily,
                  fontFamilyFallback: scheme.fontFamilyFallback,
                  fontWeight: FontWeight.w600,
                  fontSize: 32,
                  color: colors.text,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 4),
              child: Row(
                children: [
                  _chip(
                    newCount > 0 ? 'New · $newCount' : 'New',
                    bookingv1.JobListFilter.JOB_LIST_FILTER_REQUESTS,
                  ),
                  const SizedBox(width: 8),
                  _chip('Scheduled', bookingv1.JobListFilter.JOB_LIST_FILTER_SCHEDULED),
                  const SizedBox(width: 8),
                  _chip('Completed', bookingv1.JobListFilter.JOB_LIST_FILTER_COMPLETED),
                ],
              ),
            ),
            Expanded(
              child: async.when(
                loading: () =>
                    Center(child: CircularProgressIndicator(color: colors.gold)),
                error: (_, _) => const VihiPlaceholder(
                  icon: Icons.error_outline_rounded,
                  title: 'Could not load jobs',
                  message: 'Pull to refresh and try again.',
                ),
                data: (jobs) {
                  if (jobs.isEmpty) {
                    return VihiPlaceholder(
                      icon: Icons.check_circle_outline_rounded,
                      title: 'All caught up',
                      message: _emptyMessage(),
                    );
                  }
                  return RefreshIndicator(
                    onRefresh: () async => ref.invalidate(myJobsProvider(_filter)),
                    color: colors.gold,
                    backgroundColor: colors.surface,
                    child: ListView.separated(
                      padding: const EdgeInsets.fromLTRB(20, 14, 20, 120),
                      itemCount: jobs.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 13),
                      itemBuilder: (_, i) => _JobCard(booking: jobs[i]),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _emptyMessage() {
    switch (_filter) {
      case bookingv1.JobListFilter.JOB_LIST_FILTER_SCHEDULED:
        return 'No scheduled jobs right now.';
      case bookingv1.JobListFilter.JOB_LIST_FILTER_COMPLETED:
        return 'Your completed jobs will appear here.';
      default:
        return 'No new booking requests right now.';
    }
  }

  Widget _chip(String label, bookingv1.JobListFilter f) => VihiChip(
    label: label,
    active: _filter == f,
    onTap: () => setState(() => _filter = f),
  );
}

class _JobCard extends StatelessWidget {
  const _JobCard({required this.booking});

  final bookingv1.Booking booking;

  bool get _isDone =>
      booking.status == bookingv1.BookingStatus.BOOKING_STATUS_COMPLETED ||
      booking.status == bookingv1.BookingStatus.BOOKING_STATUS_RELEASED;

  @override
  Widget build(BuildContext context) {
    final scheme = context.appFontScheme;
    final colors = context.colors;
    final clientName = booking.hasClient() && booking.client.displayName.isNotEmpty
        ? booking.client.displayName
        : 'Client';
    final color = bookingStatusColor(colors, booking.status);
    final when = booking.scheduledStart.toInt() > 0
        ? DateFormat('EEE d MMM · h:mm a').format(
            DateTime.fromMillisecondsSinceEpoch(booking.scheduledStart.toInt()),
          )
        : '-';
    return GestureDetector(
      onTap: () => context.push(AppRoutes.jobDetailWith(booking.id)),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
          border: Border.all(color: colors.line, width: 1),
        ),
        child: Column(
          children: [
            Row(
              children: [
                VihiProAvatar(
                  name: clientName,
                  imageUrl: booking.hasClient() ? booking.client.avatarUrl : '',
                  size: 48,
                ),
                const SizedBox(width: 13),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        clientName,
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
                        booking.serviceTitle,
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
                  // The pro's pay for this job (their own service price), not
                  // the client's total (which includes fees/addons/discounts).
                  _isDone
                      ? '+${vihiFmtMinor(booking.servicePriceMinor.toInt())}'
                      : vihiFmtMinor(booking.servicePriceMinor.toInt()),
                  style: TextStyle(
                    fontFamily: scheme.headingFontFamily,
                    fontFamilyFallback: scheme.fontFamilyFallback,
                    fontWeight: FontWeight.w600,
                    fontSize: 18,
                    color: colors.text,
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Divider(height: 1, color: colors.line),
            ),
            Row(
              children: [
                Icon(Icons.calendar_today_rounded, size: 15, color: colors.gold),
                const SizedBox(width: 7),
                Expanded(
                  child: Text(
                    when,
                    style: TextStyle(
                      fontFamily: scheme.bodyFontFamily,
                      fontFamilyFallback: scheme.fontFamilyFallback,
                      fontSize: 13,
                      color: colors.text,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(AppSpacing.radiusFull),
                  ),
                  child: Text(
                    bookingStatusLabel(booking.status),
                    style: TextStyle(
                      fontFamily: scheme.bodyFontFamily,
                      fontFamilyFallback: scheme.fontFamilyFallback,
                      fontWeight: FontWeight.w700,
                      fontSize: 11.5,
                      color: color,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
