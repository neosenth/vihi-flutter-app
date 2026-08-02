import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:vihi_api/booking/v1/booking.pb.dart' as bookingv1;

import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/vihi_colors.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/vihi_primitives.dart';
import '../../data/repositories/booking_repository.dart';
import '../booking_status.dart';
import '../providers/booking_providers.dart';

/// Pro's view of a booking. The fulfilment lifecycle lives entirely here —
/// "I'm on my way" → "Start service" → enter the client's completion code to
/// release escrow. Chat is optional ("Message"), never required.
class JobDetailScreen extends ConsumerStatefulWidget {
  const JobDetailScreen({super.key, required this.bookingId});

  final String bookingId;

  @override
  ConsumerState<JobDetailScreen> createState() => _JobDetailScreenState();
}

class _JobDetailScreenState extends ConsumerState<JobDetailScreen> {
  bool _busy = false;

  void _refresh() {
    ref.invalidate(bookingProvider(widget.bookingId));
    ref.invalidate(myJobsProvider);
  }

  void _toast(String m) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));
    }
  }

  Future<void> _start(bool enroute) async {
    setState(() => _busy = true);
    final r = await ref
        .read(bookingRepositoryProvider)
        .startBooking(bookingId: widget.bookingId, enroute: enroute);
    if (!mounted) return;
    setState(() => _busy = false);
    if (!r.isSuccess) {
      _toast(r.error ?? 'Could not update job');
      return;
    }
    _refresh();
  }

  /// Pro-side "can't make it" — a confirmed booking the pro can no longer do.
  /// Cancelling refunds the client's held escrow; gated behind a confirm sheet
  /// because it is destructive for both sides.
  Future<void> _cancel() async {
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(l10n.proJobCancelConfirmTitle),
        content: Text(l10n.proJobCancelConfirmBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(c).pop(false),
            child: Text(l10n.proJobCancelKeep),
          ),
          TextButton(
            onPressed: () => Navigator.of(c).pop(true),
            child: Text(l10n.proJobCancelConfirmCta),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    setState(() => _busy = true);
    final r = await ref
        .read(bookingRepositoryProvider)
        .cancelBooking(bookingId: widget.bookingId, reason: 'pro_cancelled');
    if (!mounted) return;
    setState(() => _busy = false);
    if (!r.isSuccess) {
      _toast(r.error ?? l10n.proJobCancelFailed);
      return;
    }
    _toast(l10n.proJobCancelDone);
    _refresh();
  }

  Future<void> _complete() async {
    final code = await showVihiSheet<String>(
      context: context,
      title: 'Complete the job',
      builder: (c) => const _CompletionCodeSheet(),
    );
    if (code == null || code.trim().isEmpty) return;
    setState(() => _busy = true);
    final r = await ref
        .read(bookingRepositoryProvider)
        .confirmCompletion(bookingId: widget.bookingId, completionCode: code.trim());
    if (!mounted) return;
    setState(() => _busy = false);
    if (!r.isSuccess) {
      _toast(r.error ?? 'That code didn’t match - ask the client to re-check.');
      return;
    }
    _toast('Service completed - payment released to you.');
    _refresh();
  }

  @override
  Widget build(BuildContext context) {
    final async = ref.watch(bookingProvider(widget.bookingId));
    return Scaffold(
      appBar: AppBar(title: Text(AppLocalizations.of(context)!.jobScreenTitle)),
      body: async.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => const VihiPlaceholder(
          icon: Icons.error_outline_rounded,
          title: 'Could not load job',
          message: 'Pull back and try again.',
        ),
        data: (b) => _Body(
          booking: b,
          busy: _busy,
          onStart: _start,
          onComplete: _complete,
          onCancel: _cancel,
        ),
      ),
    );
  }
}

class _Body extends StatelessWidget {
  const _Body({
    required this.booking,
    required this.busy,
    required this.onStart,
    required this.onComplete,
    required this.onCancel,
  });

  final bookingv1.Booking booking;
  final bool busy;
  final void Function(bool enroute) onStart;
  final VoidCallback onComplete;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final scheme = context.appFontScheme;
    final colors = context.colors;
    final status = booking.status;
    final clientName = booking.hasClient() && booking.client.displayName.isNotEmpty
        ? booking.client.displayName
        : 'Client';
    final when = booking.scheduledStart.toInt() > 0
        ? DateFormat('EEE d MMM · h:mm a').format(
            DateTime.fromMillisecondsSinceEpoch(booking.scheduledStart.toInt()),
          )
        : '-';

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 36),
      children: [
        // Client + service header
        Row(
          children: [
            VihiProAvatar(
              name: clientName,
              imageUrl: booking.hasClient() ? booking.client.avatarUrl : '',
              size: 56,
              ring: true,
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    clientName,
                    style: TextStyle(
                      fontFamily: scheme.headingFontFamily,
                      fontFamilyFallback: scheme.fontFamilyFallback,
                      fontWeight: FontWeight.w600,
                      fontSize: 24,
                      color: colors.text,
                    ),
                  ),
                  Text(
                    booking.serviceTitle,
                    style: TextStyle(
                      fontFamily: scheme.bodyFontFamily,
                      fontFamilyFallback: scheme.fontFamilyFallback,
                      fontSize: 13.5,
                      color: colors.muted,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        _StatusCard(status: status),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
            border: Border.all(color: colors.line, width: 1),
          ),
          child: Column(
            children: [
              _Line(icon: Icons.calendar_today_rounded, text: when),
              if (booking.addressLine.isNotEmpty || booking.addressLabel.isNotEmpty)
                _Line(
                  icon: Icons.location_on_outlined,
                  text: [booking.addressLabel, booking.addressLine]
                      .where((s) => s.isNotEmpty)
                      .join(' - '),
                ),
              _Line(
                icon: Icons.payments_outlined,
                // The pro's own pay for this job (their service price).
                text:
                    'Pays ${vihiFmtMinor(booking.servicePriceMinor.toInt())} on completion',
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        _PrimaryAction(status: status, busy: busy, onStart: onStart, onComplete: onComplete),
        const SizedBox(height: 10),
        // Optional only — fulfilment never requires chat. Call appears only
        // while the server exposes the client's phone (active jobs).
        Row(
          children: [
            Expanded(
              child: VihiPillButton(
                label: 'Message',
                variant: VihiPillButtonVariant.ghost,
                full: true,
                icon: Icons.chat_bubble_outline_rounded,
                onPressed: booking.hasClient()
                    ? () => context.push(AppRoutes.chatWithUser(booking.clientId))
                    : null,
              ),
            ),
            if (booking.clientPhone.isNotEmpty) ...[
              const SizedBox(width: 10),
              Expanded(
                child: VihiPillButton(
                  label: 'Call',
                  variant: VihiPillButtonVariant.ghost,
                  full: true,
                  icon: Icons.call_outlined,
                  onPressed: () => launchUrl(
                    Uri(scheme: 'tel', path: booking.clientPhone),
                  ),
                ),
              ),
            ],
            const SizedBox(width: 10),
            Expanded(
              child: VihiPillButton(
                label: 'Navigate',
                variant: VihiPillButtonVariant.outline,
                full: true,
                icon: Icons.navigation_outlined,
                onPressed:
                    (booking.addressLat != 0 || booking.addressLng != 0)
                        ? () => launchUrl(
                              Uri.parse(
                                'https://www.google.com/maps/dir/?api=1&destination=${booking.addressLat},${booking.addressLng}',
                              ),
                              mode: LaunchMode.externalApplication,
                            )
                        : null,
              ),
            ),
          ],
        ),
        if (status == bookingv1.BookingStatus.BOOKING_STATUS_CONFIRMED) ...[
          const SizedBox(height: 18),
          Center(
            child: TextButton(
              onPressed: busy ? null : onCancel,
              child: Text(
                AppLocalizations.of(context)!.proJobCancelCta,
                style: TextStyle(
                  fontFamily: scheme.bodyFontFamily,
                  fontFamilyFallback: scheme.fontFamilyFallback,
                  fontWeight: FontWeight.w600,
                  fontSize: 13.5,
                  color: colors.error,
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

/// The status pill + 4-step progress (Confirmed → On the way → In progress → Done).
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
          if (step >= 0) ...[
            const SizedBox(height: 18),
            Row(
              children: [
                for (var i = 0; i < kBookingSteps.length; i++) ...[
                  _Dot(active: i <= step),
                  if (i < kBookingSteps.length - 1) Expanded(child: _Bar(active: i < step)),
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

class _PrimaryAction extends StatelessWidget {
  const _PrimaryAction({
    required this.status,
    required this.busy,
    required this.onStart,
    required this.onComplete,
  });

  final bookingv1.BookingStatus status;
  final bool busy;
  final void Function(bool enroute) onStart;
  final VoidCallback onComplete;

  @override
  Widget build(BuildContext context) {
    switch (status) {
      case bookingv1.BookingStatus.BOOKING_STATUS_CONFIRMED:
        return VihiPillButton(
          label: "I'm on my way",
          full: true,
          size: VihiPillButtonSize.lg,
          icon: Icons.directions_car_rounded,
          onPressed: busy ? null : () => onStart(true),
        );
      case bookingv1.BookingStatus.BOOKING_STATUS_PRO_ENROUTE:
        return VihiPillButton(
          label: 'Start service',
          full: true,
          size: VihiPillButtonSize.lg,
          icon: Icons.play_arrow_rounded,
          onPressed: busy ? null : () => onStart(false),
        );
      case bookingv1.BookingStatus.BOOKING_STATUS_IN_PROGRESS:
        return VihiPillButton(
          label: 'Enter completion code',
          full: true,
          size: VihiPillButtonSize.lg,
          icon: Icons.lock_open_rounded,
          onPressed: busy ? null : onComplete,
        );
      case bookingv1.BookingStatus.BOOKING_STATUS_COMPLETED:
      case bookingv1.BookingStatus.BOOKING_STATUS_RELEASED:
        return _DoneBanner();
      default:
        return const SizedBox.shrink();
    }
  }
}

class _DoneBanner extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final scheme = context.appFontScheme;
    final colors = context.colors;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.goldTint,
        borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
        border: Border.all(color: colors.gold, width: 1),
      ),
      child: Row(
        children: [
          Icon(Icons.check_circle_rounded, color: colors.gold, size: 24),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'Completed - payment released to you.',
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

class _CompletionCodeSheet extends StatefulWidget {
  const _CompletionCodeSheet();

  @override
  State<_CompletionCodeSheet> createState() => _CompletionCodeSheetState();
}

class _CompletionCodeSheetState extends State<_CompletionCodeSheet> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = context.appFontScheme;
    final colors = context.colors;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Ask the client for their 4-digit completion code. Entering it marks the '
          'service done. Collect your payment from the client directly.',
          style: TextStyle(
            fontFamily: scheme.bodyFontFamily,
            fontFamilyFallback: scheme.fontFamilyFallback,
            fontSize: 13.5,
            height: 1.45,
            color: colors.muted,
          ),
        ),
        const SizedBox(height: 16),
        TextField(
          controller: _controller,
          keyboardType: TextInputType.number,
          textAlign: TextAlign.center,
          maxLength: 6,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          style: TextStyle(
            fontFamily: scheme.headingFontFamily,
            fontFamilyFallback: scheme.fontFamilyFallback,
            fontSize: 32,
            letterSpacing: 8,
            color: colors.text,
          ),
          decoration: InputDecoration(
            hintText: AppLocalizations.of(context)!.completionCodeHint,
            counterText: '',
          ),
        ),
        const SizedBox(height: 16),
        VihiPillButton(
          label: 'Confirm completion',
          full: true,
          size: VihiPillButtonSize.lg,
          onPressed: () => Navigator.of(context).pop(_controller.text),
        ),
        const SizedBox(height: 8),
      ],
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
      child: active ? Icon(Icons.check, size: 9, color: colors.onGold) : null,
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
