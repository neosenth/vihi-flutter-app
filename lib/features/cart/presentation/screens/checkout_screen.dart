import 'dart:async';

import 'package:connectrpc/connect.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:vihi_api/user/v1/user.pb.dart' as userv1;

import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/vihi_colors.dart';
import '../../../../shared/widgets/vihi_primitives.dart';
import '../../../booking/data/repositories/booking_repository.dart';
import '../../../booking/presentation/providers/booking_providers.dart';
import '../../application/cart_controller.dart';
import '../../domain/cart_item.dart';
import '../widgets/slot_picker_sheet.dart';
import 'cart_confirmation_screen.dart';

/// Per-line hold state on the checkout screen.
enum _LineStatus { holding, held, slotTaken, failed, outOfRange }

/// One cart line as it moves through the hold → pay lifecycle. The [item] is
/// mutable because a re-pick (after a collision) swaps in a new slot, but
/// [cartLineId] stays pinned to the original cart entry so the right line is
/// removed from the cart once paid.
class _HoldLine {
  _HoldLine(this.item) : cartLineId = item.lineId;

  final String cartLineId;
  CartItem item;
  _LineStatus status = _LineStatus.holding;
  String? bookingId;
  String? intentId;
  String? message; // server reason for an outOfRange line
}

/// Checkout = reserve-while-you-pay. On entry we create a real **hold** per cart
/// line (a `pending_payment` booking the backend collision-guards and expires
/// after ~10 min). A countdown reminds the user the slots are held; a collision
/// fails soft to a re-pick on just that line. **Pay** confirms each held booking
/// into escrow, drops the paid lines from the cart, and lands on confirmation.
///
/// This is the second phase of the two-phase create→confirm flow (mirrors
/// `SummaryScreen._pay_`): holds carry `{bookingId, intentId}` so Pay only
/// confirms — it never re-creates — and a retry is idempotent.
class CheckoutScreen extends ConsumerStatefulWidget {
  const CheckoutScreen({
    super.key,
    required this.items,
    required this.addressId,
  });

  final List<CartItem> items;
  final String addressId;

  @override
  ConsumerState<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends ConsumerState<CheckoutScreen> {
  /// Client-side hold window. The server TTL (default 10 min) has sweep grace on
  /// top, so a fixed 10-min client timer always expires first — we never let the
  /// user pay for a slot the sweeper has already reclaimed.
  static const _holdWindow = Duration(minutes: 10);

  late final List<_HoldLine> _lines;
  Timer? _ticker;
  Duration _remaining = _holdWindow;
  bool _paying = false;
  bool _expired = false;

  @override
  void initState() {
    super.initState();
    _lines = [for (final it in widget.items) _HoldLine(it)];
    _startTimer();
    WidgetsBinding.instance.addPostFrameCallback((_) => _holdAll());
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  void _startTimer() {
    _ticker = Timer.periodic(const Duration(seconds: 1), (t) {
      final next = _remaining - const Duration(seconds: 1);
      if (next <= Duration.zero) {
        t.cancel();
        if (!mounted) return;
        setState(() {
          _remaining = Duration.zero;
          _expired = true;
        });
      } else {
        if (!mounted) return;
        setState(() => _remaining = next);
      }
    });
  }

  Future<void> _holdAll() => Future.wait(_lines.map(_holdLine));

  /// Creates (or re-creates, after a re-pick) the hold for a single line.
  Future<void> _holdLine(_HoldLine line) async {
    if (!mounted || _expired) return;
    setState(() => line.status = _LineStatus.holding);
    final repo = ref.read(bookingRepositoryProvider);
    final res = await repo.createBooking(
      subcategoryId: line.item.subcategoryId,
      providerId: line.item.providerId,
      packageId: line.item.packageId,
      scheduledStart: line.item.scheduledStart,
      addressId: widget.addressId,
    );
    if (!mounted) return;
    setState(() {
      if (res.isSuccess && res.data != null) {
        line.bookingId = res.data!.booking.id;
        line.intentId = res.data!.paymentIntentId;
        line.status = _LineStatus.held;
      } else if (res.code == Code.alreadyExists) {
        // Someone grabbed this slot first — fail soft, the user re-picks.
        line.status = _LineStatus.slotTaken;
      } else if (res.code == Code.failedPrecondition) {
        // Out of coverage / not accepting — re-picking a slot won't help; surface
        // the server reason and mark it non-retryable (change address / remove).
        line.status = _LineStatus.outOfRange;
        line.message = res.error;
      } else {
        line.status = _LineStatus.failed;
      }
    });
  }

  /// Re-pick a new slot for a line whose slot was taken (or that failed), then
  /// re-hold just that line.
  Future<void> _repick(_HoldLine line) async {
    if (_expired || _paying) return;
    final sel = await showSlotPickerSheet(
      context,
      providerId: line.item.providerId,
      packageId: line.item.packageId,
      packageTitle: line.item.title,
    );
    if (sel == null || !mounted) return;
    setState(() {
      line.item = line.item.copyWith(
        scheduledStart: sel.start,
        slotLabel: sel.label,
      );
    });
    await _holdLine(line);
  }

  /// Confirm every held booking into escrow, drop the paid lines from the cart,
  /// and land on the confirmation screen. Partial-failure tolerant: unpaid lines
  /// stay in the cart.
  Future<void> _pay() async {
    if (_paying || _expired) return;
    final held = _lines.where((l) => l.status == _LineStatus.held).toList();
    if (held.isEmpty) return;
    setState(() => _paying = true);
    final repo = ref.read(bookingRepositoryProvider);

    final paidCartLineIds = <String>[];
    final counts = <String, int>{}; // providerName -> confirmed count (ordered)
    String? firstError;

    for (final line in held) {
      final confirmed = await repo.confirmBookingPayment(
        bookingId: line.bookingId!,
        checkoutReturnToken: (line.intentId?.isNotEmpty ?? false)
            ? line.intentId!
            : 'mock-return',
      );
      if (!confirmed.isSuccess) {
        firstError ??=
            confirmed.error ?? 'Could not confirm ${line.item.title}';
        // Hold expired server-side between create and pay → let the user re-pick.
        if (confirmed.code == Code.failedPrecondition) {
          if (mounted) setState(() => line.status = _LineStatus.slotTaken);
        }
        continue;
      }
      paidCartLineIds.add(line.cartLineId);
      counts.update(line.item.providerName, (c) => c + 1, ifAbsent: () => 1);
    }

    if (!mounted) return;
    setState(() => _paying = false);

    // Drop only the lines that actually paid; anything else stays in the cart.
    final cart = ref.read(cartProvider.notifier);
    for (final id in paidCartLineIds) {
      cart.removeLine(id);
    }

    if (paidCartLineIds.isEmpty) {
      _toast(firstError ?? 'Could not confirm your booking');
      return;
    }
    _ticker?.cancel();
    final summary = <CartConfirmEntry>[
      for (final e in counts.entries) (providerName: e.key, count: e.value),
    ];
    context.pushReplacement(AppRoutes.cartConfirm, extra: summary);
  }

  void _toast(String m) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));

  // Grouped per provider, insertion order preserved (mirrors the cart screen).
  Map<String, List<_HoldLine>> get _byProvider {
    final out = <String, List<_HoldLine>>{};
    for (final l in _lines) {
      out.putIfAbsent(l.item.providerId, () => []).add(l);
    }
    return out;
  }

  int get _heldTotal => _lines
      .where((l) => l.status == _LineStatus.held)
      .fold<int>(0, (s, l) => s + l.item.priceMinor);
  int get _heldCount =>
      _lines.where((l) => l.status == _LineStatus.held).length;
  bool get _anyHolding =>
      _lines.any((l) => l.status == _LineStatus.holding);
  int get _needsAttention => _lines
      .where((l) =>
          l.status == _LineStatus.slotTaken ||
          l.status == _LineStatus.failed ||
          l.status == _LineStatus.outOfRange)
      .length;

  @override
  Widget build(BuildContext context) {
    final scheme = context.appFontScheme;
    final colors = context.colors;
    final addresses =
        ref.watch(clientAddressesProvider).asData?.value ?? const [];
    userv1.ClientAddress? address;
    for (final a in addresses) {
      if (a.id == widget.addressId) {
        address = a;
        break;
      }
    }

    return Scaffold(
      backgroundColor: colors.background,
      appBar: AppBar(
        backgroundColor: colors.background,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        title: Text(
          'Checkout',
          style: TextStyle(
            fontFamily: scheme.headingFontFamily,
            fontFamilyFallback: scheme.fontFamilyFallback,
            fontWeight: FontWeight.w600,
            fontSize: 22,
            color: colors.text,
          ),
        ),
        leading: IconButton(
          icon: Icon(Icons.arrow_back_rounded, color: colors.text),
          onPressed: () => context.pop(),
        ),
      ),
      body: Stack(
        children: [
          ListView(
            padding: const EdgeInsets.only(top: 4, bottom: 160),
            children: [
              _CountdownBanner(remaining: _remaining, expired: _expired),
              for (final entry in _byProvider.entries)
                _ProviderGroup(
                  lines: entry.value,
                  expired: _expired,
                  onRepick: _repick,
                ),
              const Padding(
                padding: EdgeInsets.fromLTRB(20, 16, 20, 12),
                child: VihiSectionHead(title: 'Where?'),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: _AddressCard(address: address),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 18, 24, 0),
                child: Row(
                  children: [
                    Icon(Icons.shield_outlined,
                        size: 16, color: colors.gold),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'No payment is taken in the app. You pay each '
                        'professional directly after the service.',
                        style: TextStyle(
                          fontFamily: scheme.bodyFontFamily,
                          fontFamilyFallback: scheme.fontFamilyFallback,
                          fontSize: 12.5,
                          height: 1.4,
                          color: colors.muted,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          _PayBar(
            expired: _expired,
            paying: _paying,
            holding: _anyHolding,
            heldTotal: _heldTotal,
            heldCount: _heldCount,
            needsAttention: _needsAttention,
            onPay: _pay,
            onBackToCart: () => context.pop(),
          ),
        ],
      ),
    );
  }
}

/// Calm "slots held" countdown; warms to red under two minutes, and flips to an
/// expired notice once the window lapses.
class _CountdownBanner extends StatelessWidget {
  const _CountdownBanner({required this.remaining, required this.expired});

  final Duration remaining;
  final bool expired;

  String get _mmss {
    final m = remaining.inMinutes;
    final s = remaining.inSeconds % 60;
    return '$m:${s.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final scheme = context.appFontScheme;
    final colors = context.colors;
    final urgent = !expired && remaining.inSeconds <= 120;
    final Color accent = expired
        ? colors.error
        : urgent
            ? colors.warning
            : colors.gold;
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 12, 20, 4),
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 13),
      decoration: BoxDecoration(
        color: accent.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        border: Border.all(color: accent.withValues(alpha: 0.45), width: 1),
      ),
      child: Row(
        children: [
          Icon(
            expired ? Icons.timer_off_rounded : Icons.lock_clock_rounded,
            size: 19,
            color: accent,
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Text(
              expired
                  ? 'Your held slots expired - start again from the cart.'
                  : 'Your slots are held while you confirm.',
              style: TextStyle(
                fontFamily: scheme.bodyFontFamily,
                fontFamilyFallback: scheme.fontFamilyFallback,
                fontWeight: FontWeight.w600,
                fontSize: 13,
                color: colors.text,
              ),
            ),
          ),
          if (!expired) ...[
            const SizedBox(width: 10),
            Text(
              _mmss,
              style: TextStyle(
                fontFamily: scheme.headingFontFamily,
                fontFamilyFallback: scheme.fontFamilyFallback,
                fontWeight: FontWeight.w700,
                fontSize: 16,
                color: accent,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _ProviderGroup extends StatelessWidget {
  const _ProviderGroup({
    required this.lines,
    required this.expired,
    required this.onRepick,
  });

  final List<_HoldLine> lines;
  final bool expired;
  final ValueChanged<_HoldLine> onRepick;

  @override
  Widget build(BuildContext context) {
    final scheme = context.appFontScheme;
    final colors = context.colors;
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 10, 20, 0),
      padding: const EdgeInsets.all(15),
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
                name: lines.first.item.providerName,
                imageUrl: lines.first.item.providerAvatarUrl,
                size: 38,
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Text(
                  lines.first.item.providerName,
                  style: TextStyle(
                    fontFamily: scheme.bodyFontFamily,
                    fontFamilyFallback: scheme.fontFamilyFallback,
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                    color: colors.text,
                  ),
                ),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Divider(height: 1, color: colors.line),
          ),
          for (final line in lines)
            _LineRow(
              line: line,
              expired: expired,
              onRepick: () => onRepick(line),
            ),
        ],
      ),
    );
  }
}

class _LineRow extends StatelessWidget {
  const _LineRow({
    required this.line,
    required this.expired,
    required this.onRepick,
  });

  final _HoldLine line;
  final bool expired;
  final VoidCallback onRepick;

  @override
  Widget build(BuildContext context) {
    final scheme = context.appFontScheme;
    final colors = context.colors;
    final needsRepick = !expired &&
        (line.status == _LineStatus.slotTaken ||
            line.status == _LineStatus.failed);
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        onTap: needsRepick ? onRepick : null,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      line.item.title,
                      style: TextStyle(
                        fontFamily: scheme.bodyFontFamily,
                        fontFamilyFallback: scheme.fontFamilyFallback,
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                        color: colors.text,
                      ),
                    ),
                    const SizedBox(height: 3),
                    _StatusLine(status: line.status, slotLabel: line.item.slotLabel, expired: expired, message: line.message),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Text(
                vihiFmtMinor(line.item.priceMinor),
                style: TextStyle(
                  fontFamily: scheme.bodyFontFamily,
                  fontFamilyFallback: scheme.fontFamilyFallback,
                  fontWeight: FontWeight.w700,
                  fontSize: 14,
                  color: line.status == _LineStatus.held
                      ? colors.text
                      : colors.muted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatusLine extends StatelessWidget {
  const _StatusLine({
    required this.status,
    required this.slotLabel,
    required this.expired,
    this.message,
  });

  final _LineStatus status;
  final String slotLabel;
  final bool expired;
  final String? message;

  @override
  Widget build(BuildContext context) {
    final scheme = context.appFontScheme;
    final colors = context.colors;
    late final IconData icon;
    late final Color color;
    late final String label;
    switch (status) {
      case _LineStatus.holding:
        icon = Icons.hourglass_top_rounded;
        color = colors.muted;
        label = 'Holding your slot…';
      case _LineStatus.held:
        icon = Icons.event_available_rounded;
        color = expired ? colors.error : colors.success;
        label = slotLabel.isEmpty ? 'Slot held' : slotLabel;
      case _LineStatus.slotTaken:
        icon = Icons.event_busy_rounded;
        color = colors.warning;
        label = 'Slot just taken - tap to pick another';
      case _LineStatus.failed:
        icon = Icons.refresh_rounded;
        color = colors.error;
        label = 'Couldn\'t hold - tap to retry';
      case _LineStatus.outOfRange:
        icon = Icons.location_off_rounded;
        color = colors.error;
        label = (message?.trim().isNotEmpty ?? false)
            ? message!.trim()
            : "This pro doesn't cover this address";
    }
    return Row(
      children: [
        Icon(icon, size: 12, color: color),
        const SizedBox(width: 5),
        Expanded(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontFamily: scheme.bodyFontFamily,
              fontFamilyFallback: scheme.fontFamilyFallback,
              fontSize: 12,
              fontWeight:
                  status == _LineStatus.held ? FontWeight.w400 : FontWeight.w600,
              color: color,
            ),
          ),
        ),
      ],
    );
  }
}

class _AddressCard extends StatelessWidget {
  const _AddressCard({required this.address});

  final userv1.ClientAddress? address;

  @override
  Widget build(BuildContext context) {
    final scheme = context.appFontScheme;
    final colors = context.colors;
    final a = address;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 14),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        border: Border.all(color: colors.line, width: 1),
      ),
      child: Row(
        children: [
          Icon(Icons.location_on_outlined, size: 20, color: colors.gold),
          const SizedBox(width: 13),
          Expanded(
            child: a == null
                ? Text(
                    'Selected address',
                    style: TextStyle(
                      fontFamily: scheme.bodyFontFamily,
                      fontFamilyFallback: scheme.fontFamilyFallback,
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                      color: colors.text,
                    ),
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        a.label,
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
                        '${a.line1}, ${a.area}'.trim(),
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
        ],
      ),
    );
  }
}

class _PayBar extends StatelessWidget {
  const _PayBar({
    required this.expired,
    required this.paying,
    required this.holding,
    required this.heldTotal,
    required this.heldCount,
    required this.needsAttention,
    required this.onPay,
    required this.onBackToCart,
  });

  final bool expired;
  final bool paying;
  final bool holding;
  final int heldTotal;
  final int heldCount;
  final int needsAttention;
  final VoidCallback onPay;
  final VoidCallback onBackToCart;

  @override
  Widget build(BuildContext context) {
    final scheme = context.appFontScheme;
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
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (!expired && needsAttention > 0)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Text(
                  needsAttention == 1
                      ? '1 slot needs a new time - tap it to re-pick.'
                      : '$needsAttention slots need a new time - tap each to re-pick.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: scheme.bodyFontFamily,
                    fontFamilyFallback: scheme.fontFamilyFallback,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: colors.warning,
                  ),
                ),
              ),
            if (expired)
              VihiPillButton(
                label: 'Back to cart',
                full: true,
                size: VihiPillButtonSize.lg,
                icon: Icons.arrow_back_rounded,
                onPressed: onBackToCart,
              )
            else
              VihiPillButton(
                label: paying
                    ? 'Confirming…'
                    : holding
                        ? 'Holding slots…'
                        : 'Confirm booking',
                full: true,
                size: VihiPillButtonSize.lg,
                icon: Icons.event_available_rounded,
                onPressed:
                    (paying || holding || heldCount == 0) ? null : onPay,
              ),
          ],
        ),
      ),
    );
  }
}
