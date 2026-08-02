import 'package:fixnum/fixnum.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:vihi_api/booking/v1/booking.pb.dart' as bookingv1;

import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/vihi_colors.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/vihi_primitives.dart';
import '../../../catalog/presentation/providers/catalog_providers.dart';
import '../../data/repositories/booking_repository.dart';
import '../booking_status.dart';
import '../providers/booking_providers.dart';

/// Booking detail: status card + completion code + reschedule/cancel/review.
/// ALL lifecycle actions live here — nothing requires opening chat ("Message"
/// is an optional affordance only).
class BookingDetailScreen extends ConsumerStatefulWidget {
  const BookingDetailScreen({super.key, required this.bookingId});

  final String bookingId;

  @override
  ConsumerState<BookingDetailScreen> createState() => _BookingDetailScreenState();
}

class _BookingDetailScreenState extends ConsumerState<BookingDetailScreen> {
  bool _busy = false;

  void _refresh() {
    ref.invalidate(bookingProvider(widget.bookingId));
    ref.invalidate(myBookingsProvider);
  }

  void _toast(String m) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));
    }
  }

  Future<void> _cancel() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        backgroundColor: context.colors.surface,
        title: Text(AppLocalizations.of(context)!.cancelBookingConfirmTitle),
        content: Text(AppLocalizations.of(context)!.cancelBookingPolicyBody),
        actions: [
          TextButton(
            onPressed: () => c.pop(false),
            child: Text(AppLocalizations.of(context)!.keepBookingAction),
          ),
          TextButton(
            onPressed: () => c.pop(true),
            child: Text(AppLocalizations.of(context)!.cancelBookingAction),
          ),
        ],
      ),
    );
    if (ok != true) return;
    setState(() => _busy = true);
    final r = await ref
        .read(bookingRepositoryProvider)
        .cancelBooking(bookingId: widget.bookingId, reason: 'client_cancelled');
    if (!mounted) return;
    setState(() => _busy = false);
    if (!r.isSuccess) {
      _toast(r.error ?? 'Could not cancel');
      return;
    }
    _refresh();
  }

  Future<void> _reschedule() async {
    final now = DateTime.now();
    final date = await showDatePicker(
      context: context,
      firstDate: now,
      lastDate: now.add(const Duration(days: 60)),
      initialDate: now.add(const Duration(days: 1)),
    );
    if (date == null || !mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: const TimeOfDay(hour: 10, minute: 30),
    );
    if (time == null || !mounted) return;
    final dt = DateTime(date.year, date.month, date.day, time.hour, time.minute);
    setState(() => _busy = true);
    final r = await ref.read(bookingRepositoryProvider).rescheduleBooking(
      bookingId: widget.bookingId,
      newScheduledStart: Int64(dt.millisecondsSinceEpoch),
    );
    if (!mounted) return;
    setState(() => _busy = false);
    if (!r.isSuccess) {
      _toast(r.error ?? 'Could not reschedule');
      return;
    }
    _refresh();
  }

  Future<void> _review() async {
    final submitted = await showVihiSheet<bool>(
      context: context,
      title: 'Rate your service',
      builder: (c) => _ReviewSheet(bookingId: widget.bookingId, ref: ref),
    );
    if (submitted == true) {
      _toast('Thanks for your review!');
      _refresh();
    }
  }

  @override
  Widget build(BuildContext context) {
    final async = ref.watch(bookingProvider(widget.bookingId));
    return Scaffold(
      appBar: AppBar(title: Text(AppLocalizations.of(context)!.bookingScreenTitle)),
      body: async.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => const VihiPlaceholder(
          icon: Icons.error_outline_rounded,
          title: 'Could not load booking',
          message: 'Pull back and try again.',
        ),
        data: (b) => _Body(
          booking: b,
          busy: _busy,
          onCancel: _cancel,
          onReschedule: _reschedule,
          onReview: _review,
        ),
      ),
    );
  }
}

class _Body extends StatelessWidget {
  const _Body({
    required this.booking,
    required this.busy,
    required this.onCancel,
    required this.onReschedule,
    required this.onReview,
  });

  final bookingv1.Booking booking;
  final bool busy;
  final VoidCallback onCancel;
  final VoidCallback onReschedule;
  final VoidCallback onReview;

  @override
  Widget build(BuildContext context) {
    final scheme = context.appFontScheme;
    final colors = context.colors;
    final status = booking.status;
    final proName =
        booking.hasProvider() ? publicUserName(booking.provider) : 'Your pro';
    final when = booking.scheduledStart.toInt() > 0
        ? DateFormat('EEE d MMM · h:mm a').format(
            DateTime.fromMillisecondsSinceEpoch(booking.scheduledStart.toInt()),
          )
        : '-';

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 36),
      children: [
        _StatusCard(status: status),
        if (bookingShowsCompletionCode(status) &&
            booking.completionCode.isNotEmpty) ...[
          const SizedBox(height: 14),
          _CompletionCode(code: booking.completionCode),
        ],
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
            border: Border.all(color: colors.line, width: 1),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  VihiProAvatar(
                    name: proName,
                    imageUrl: booking.hasProvider() ? booking.provider.avatarUrl : '',
                    size: 46,
                  ),
                  const SizedBox(width: 13),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          booking.serviceTitle,
                          style: TextStyle(
                            fontFamily: scheme.bodyFontFamily,
                            fontFamilyFallback: scheme.fontFamilyFallback,
                            fontWeight: FontWeight.w700,
                            fontSize: 15,
                            color: colors.text,
                          ),
                        ),
                        Text(
                          'with $proName',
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
                ],
              ),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Divider(height: 1, color: colors.line),
              ),
              _Line(icon: Icons.calendar_today_rounded, text: when),
              if (booking.addressLabel.isNotEmpty)
                _Line(
                  icon: Icons.location_on_outlined,
                  text: '${booking.addressLabel} - ${booking.addressLine}',
                ),
              _Line(
                icon: Icons.payments_outlined,
                text:
                    'Pay your pro directly · ${vihiFmtMinor(booking.totalMinor.toInt())}',
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        if (bookingCanModify(status)) ...[
          Row(
            children: [
              Expanded(
                child: VihiPillButton(
                  label: 'Reschedule',
                  variant: VihiPillButtonVariant.outline,
                  full: true,
                  onPressed: busy ? null : onReschedule,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: VihiPillButton(
                  label: 'Cancel',
                  variant: VihiPillButtonVariant.ghost,
                  full: true,
                  onPressed: busy ? null : onCancel,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
        ],
        if (bookingCanReview(status)) ...[
          VihiPillButton(
            label: 'Leave a review',
            full: true,
            icon: Icons.star_rounded,
            onPressed: busy ? null : onReview,
          ),
          const SizedBox(height: 10),
        ],
        // Optional only — chat is never required by the flow.
        VihiPillButton(
          label: 'Message $proName',
          variant: VihiPillButtonVariant.ghost,
          full: true,
          icon: Icons.chat_bubble_outline_rounded,
          onPressed: booking.hasProvider()
              ? () => context.push(AppRoutes.chatWithUser(booking.providerId))
              : null,
        ),
      ],
    );
  }
}

class _StatusCard extends StatelessWidget {
  const _StatusCard({required this.status});
  final bookingv1.BookingStatus status;

  @override
  Widget build(BuildContext context) {
    final scheme = context.appFontScheme;
    final colors = context.colors;
    final color = bookingStatusColor(colors, status);
    final step = bookingStep(status);
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
        border: Border.all(color: colors.line, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(AppSpacing.radiusFull),
                ),
                child: Text(
                  bookingStatusLabel(status),
                  style: TextStyle(
                    fontFamily: scheme.bodyFontFamily,
                    fontFamilyFallback: scheme.fontFamilyFallback,
                    fontWeight: FontWeight.w700,
                    fontSize: 12.5,
                    color: color,
                  ),
                ),
              ),
            ],
          ),
          if (step >= 0) ...[
            const SizedBox(height: 18),
            Row(
              children: [
                for (var i = 0; i < kBookingSteps.length; i++) ...[
                  _Dot(active: i <= step),
                  if (i < kBookingSteps.length - 1)
                    Expanded(child: _Bar(active: i < step)),
                ],
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                for (final label in kBookingSteps)
                  Expanded(
                    child: Text(
                      label,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: scheme.bodyFontFamily,
                        fontFamilyFallback: scheme.fontFamilyFallback,
                        fontSize: 9.5,
                        fontWeight: FontWeight.w600,
                        color: colors.muted,
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _Dot extends StatelessWidget {
  const _Dot({required this.active});
  final bool active;
  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      width: 14,
      height: 14,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: active ? colors.gold : colors.surface2,
        border: active ? null : Border.all(color: colors.lineStrong),
      ),
      child: active
          ? Icon(Icons.check, size: 9, color: colors.onGold)
          : null,
    );
  }
}

class _Bar extends StatelessWidget {
  const _Bar({required this.active});
  final bool active;
  @override
  Widget build(BuildContext context) => Container(
    height: 2,
    margin: const EdgeInsets.symmetric(horizontal: 4),
    color: active ? context.colors.gold : context.colors.lineStrong,
  );
}

class _CompletionCode extends StatelessWidget {
  const _CompletionCode({required this.code});
  final String code;

  @override
  Widget build(BuildContext context) {
    final scheme = context.appFontScheme;
    final colors = context.colors;
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: colors.goldTint,
        borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
        border: Border.all(color: colors.gold, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'COMPLETION CODE',
            style: TextStyle(
              fontFamily: scheme.bodyFontFamily,
              fontFamilyFallback: scheme.fontFamilyFallback,
              fontWeight: FontWeight.w700,
              fontSize: 10.5,
              letterSpacing: 1.4,
              color: colors.gold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            code,
            style: TextStyle(
              fontFamily: scheme.headingFontFamily,
              fontFamilyFallback: scheme.fontFamilyFallback,
              fontWeight: FontWeight.w600,
              fontSize: 40,
              letterSpacing: 8,
              color: colors.text,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Share this with your pro once the service is done to mark your booking complete.',
            style: TextStyle(
              fontFamily: scheme.bodyFontFamily,
              fontFamilyFallback: scheme.fontFamilyFallback,
              fontSize: 12.5,
              height: 1.4,
              color: colors.muted,
            ),
          ),
        ],
      ),
    );
  }
}

class _Line extends StatelessWidget {
  const _Line({required this.icon, required this.text});
  final IconData icon;
  final String text;
  @override
  Widget build(BuildContext context) {
    final scheme = context.appFontScheme;
    final colors = context.colors;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          Icon(icon, size: 18, color: colors.gold),
          const SizedBox(width: 11),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontFamily: scheme.bodyFontFamily,
                fontFamilyFallback: scheme.fontFamilyFallback,
                fontSize: 13.5,
                color: colors.text.withValues(alpha: 0.9),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ReviewSheet extends StatefulWidget {
  const _ReviewSheet({required this.bookingId, required this.ref});
  final String bookingId;
  final WidgetRef ref;

  @override
  State<_ReviewSheet> createState() => _ReviewSheetState();
}

class _ReviewSheetState extends State<_ReviewSheet> {
  int _score = 5;
  final _controller = TextEditingController();
  bool _busy = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() => _busy = true);
    final r = await widget.ref.read(bookingRepositoryProvider).submitRating(
      bookingId: widget.bookingId,
      score: _score,
      reviewText: _controller.text.trim(),
    );
    if (!mounted) return;
    setState(() => _busy = false);
    if (!r.isSuccess) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(r.error ?? 'Could not submit review')),
      );
      return;
    }
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (var i = 1; i <= 5; i++)
              IconButton(
                onPressed: () => setState(() => _score = i),
                icon: Icon(
                  i <= _score ? Icons.star_rounded : Icons.star_outline_rounded,
                  size: 36,
                  color: context.colors.gold,
                ),
              ),
          ],
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _controller,
          maxLines: 3,
          style: TextStyle(color: context.colors.text),
          decoration: InputDecoration(
            hintText: AppLocalizations.of(context)!.reviewNoteHint,
          ),
        ),
        const SizedBox(height: 16),
        VihiPillButton(
          label: _busy ? 'Submitting…' : 'Submit review',
          full: true,
          size: VihiPillButtonSize.lg,
          onPressed: _busy ? null : _submit,
        ),
        const SizedBox(height: 8),
      ],
    );
  }
}
