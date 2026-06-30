import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/vihi_colors.dart';
import '../../../../shared/widgets/vihi_primitives.dart';
import '../../data/repositories/booking_repository.dart';
import '../../domain/booking_draft.dart';

/// Escrow-backed payment methods. NO "cash / pay-after" — escrow always
/// (locked decision #3).
enum _PayMethod { upi, card, wallet }

/// Booking flow step 2: order summary + escrow payment. On pay: CreateBooking →
/// (mock hosted checkout) → ConfirmBookingPayment → Confirmation. No chat.
class SummaryScreen extends ConsumerStatefulWidget {
  const SummaryScreen({super.key, required this.draft});

  final BookingDraft draft;

  @override
  ConsumerState<SummaryScreen> createState() => _SummaryScreenState();
}

class _SummaryScreenState extends ConsumerState<SummaryScreen> {
  _PayMethod _pay = _PayMethod.upi;
  bool _busy = false;

  // Charged total = the amount CreateBooking actually escrows. The backend does
  // not yet price add-ons / visit fee / coupons, so the displayed total is the
  // service price only — never claim to charge more than is escrowed (#18).
  int get _grand => widget.draft.servicePriceMinor;

  // Idempotency: create the booking once; a retry only re-confirms it (#19).
  String? _bookingId;
  String? _intentId;

  Future<void> _pay_() async {
    final d = widget.draft;
    setState(() => _busy = true);
    final repo = ref.read(bookingRepositoryProvider);
    if (_bookingId == null) {
      final created = await repo.createBooking(
        subcategoryId: d.subcategoryId,
        providerId: d.providerId,
        packageId: d.packageId,
        scheduledStart: d.scheduledStart,
        addonIds: d.addons.map((a) => a.id).toList(),
        addressId: d.addressId,
        couponCode: '',
      );
      if (!mounted) return;
      if (!created.isSuccess || created.data == null) {
        setState(() => _busy = false);
        _toast(created.error ?? 'Could not create booking');
        return;
      }
      _bookingId = created.data!.booking.id;
      _intentId = created.data!.paymentIntentId;
    }
    // Mock hosted checkout: the PSP is a mock, so confirm immediately with the
    // returned token. (Real flow opens a hosted checkout webview first.)
    final confirmed = await repo.confirmBookingPayment(
      bookingId: _bookingId!,
      checkoutReturnToken:
          (_intentId?.isNotEmpty ?? false) ? _intentId! : 'mock-return',
    );
    if (!mounted) return;
    setState(() => _busy = false);
    if (!confirmed.isSuccess || confirmed.data == null) {
      _toast(confirmed.error ?? 'Payment could not be confirmed');
      return;
    }
    context.pushReplacement(AppRoutes.bookingConfirm, extra: confirmed.data!);
  }

  void _toast(String m) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));

  @override
  Widget build(BuildContext context) {
    final scheme = context.appFontScheme;
    final colors = context.colors;
    final d = widget.draft;
    return Scaffold(
      body: Stack(
        children: [
          ListView(
            padding: const EdgeInsets.only(bottom: 150),
            children: [
              SafeArea(
                bottom: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
                  child: Row(
                    children: [
                      Material(
                        color: colors.surface2,
                        shape: const CircleBorder(),
                        clipBehavior: Clip.antiAlias,
                        child: InkWell(
                          onTap: () => context.pop(),
                          child: SizedBox(
                            width: 42,
                            height: 42,
                            child: Center(
                              child: Icon(Icons.arrow_back_rounded,
                                  size: 20, color: colors.text),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        'Order summary',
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
              _Card(
                margin: const EdgeInsets.fromLTRB(20, 18, 20, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        VihiProAvatar(
                          name: d.providerName,
                          imageUrl: d.providerAvatarUrl,
                          size: 48,
                        ),
                        const SizedBox(width: 13),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                d.serviceTitle,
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
                                'with ${d.providerName}',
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
                    const _Divider(),
                    _IconLine(icon: Icons.calendar_today_rounded, text: d.slotLabel),
                    if (d.addressLabel.isNotEmpty)
                      _IconLine(
                        icon: Icons.location_on_outlined,
                        text: '${d.addressLabel} — ${d.addressLine}',
                      ),
                  ],
                ),
              ),
              const Padding(
                padding: EdgeInsets.fromLTRB(20, 22, 20, 14),
                child: VihiSectionHead(title: 'Payment'),
              ),
              for (final m in _PayMethod.values)
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
                  child: _PayRow(
                    method: m,
                    selected: _pay == m,
                    onTap: () => setState(() => _pay = m),
                  ),
                ),
              // bill
              _Card(
                margin: const EdgeInsets.fromLTRB(20, 18, 20, 0),
                child: Column(
                  children: [
                    _BillRow(label: d.serviceTitle, value: vihiFmtMinor(d.servicePriceMinor)),
                    // Add-ons are sent to the pro but not yet priced server-side,
                    // so they are not charged — shown as Included, never added to
                    // the escrowed total.
                    for (final a in d.addons)
                      _BillRow(label: a.name, value: 'Included'),
                    const _Divider(),
                    _BillRow(label: 'Total', value: vihiFmtMinor(_grand), strong: true),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
                child: Row(
                  children: [
                    Icon(Icons.shield_outlined, size: 16, color: colors.gold),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Paid securely into escrow — released to your pro only after the service is done.',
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
          Positioned(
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
              child: VihiPillButton(
                label: _busy ? 'Processing…' : 'Pay ${vihiFmtMinor(_grand)}',
                full: true,
                size: VihiPillButtonSize.lg,
                icon: Icons.lock_rounded,
                onPressed: _busy ? null : _pay_,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({required this.child, required this.margin});
  final Widget child;
  final EdgeInsets margin;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      margin: margin,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
        border: Border.all(color: colors.line, width: 1),
      ),
      child: child,
    );
  }
}

class _Divider extends StatelessWidget {
  const _Divider();
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 12),
    child: Divider(height: 1, color: context.colors.line),
  );
}

class _IconLine extends StatelessWidget {
  const _IconLine({required this.icon, required this.text});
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

class _PayRow extends StatelessWidget {
  const _PayRow({required this.method, required this.selected, required this.onTap});
  final _PayMethod method;
  final bool selected;
  final VoidCallback onTap;

  ({String title, String sub, IconData icon}) get _spec => switch (method) {
    _PayMethod.upi => (title: 'UPI', sub: 'GPay · PhonePe', icon: Icons.account_balance_wallet_outlined),
    _PayMethod.card => (title: 'Card', sub: '•••• 4291', icon: Icons.credit_card_rounded),
    _PayMethod.wallet => (title: 'ViHi Wallet', sub: 'Balance ₹450', icon: Icons.wallet_rounded),
  };

  @override
  Widget build(BuildContext context) {
    final scheme = context.appFontScheme;
    final colors = context.colors;
    final s = _spec;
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
            Icon(s.icon, size: 20, color: selected ? colors.gold : colors.muted),
            const SizedBox(width: 13),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    s.title,
                    style: TextStyle(
                      fontFamily: scheme.bodyFontFamily,
                      fontFamilyFallback: scheme.fontFamilyFallback,
                      fontWeight: FontWeight.w700,
                      fontSize: 14.5,
                      color: colors.text,
                    ),
                  ),
                  Text(
                    s.sub,
                    style: TextStyle(
                      fontFamily: scheme.bodyFontFamily,
                      fontFamilyFallback: scheme.fontFamilyFallback,
                      fontSize: 12,
                      color: colors.muted,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: selected ? colors.gold : Colors.transparent,
                border: selected ? null : Border.all(color: colors.lineStrong, width: 2),
              ),
              child: selected
                  ? Icon(Icons.check_rounded, size: 13, color: colors.onGold)
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}

class _BillRow extends StatelessWidget {
  const _BillRow({
    required this.label,
    required this.value,
    this.strong = false,
  });
  final String label;
  final String value;
  final bool strong;

  @override
  Widget build(BuildContext context) {
    final scheme = context.appFontScheme;
    final colors = context.colors;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontFamily: scheme.bodyFontFamily,
              fontFamilyFallback: scheme.fontFamilyFallback,
              fontWeight: strong ? FontWeight.w700 : FontWeight.w500,
              fontSize: strong ? 16 : 13.5,
              color: strong ? colors.text : colors.muted,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontFamily: strong ? scheme.headingFontFamily : scheme.bodyFontFamily,
              fontFamilyFallback: scheme.fontFamilyFallback,
              fontWeight: FontWeight.w600,
              fontSize: strong ? 22 : 13.5,
              color: colors.text,
            ),
          ),
        ],
      ),
    );
  }
}
