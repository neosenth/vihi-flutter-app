import 'package:flutter/material.dart';

import '../../../../../app.dart';
import '../../../../../shared/widgets/vihi_pressable.dart';

class CancelGigBottomSheet extends StatefulWidget {
  final Function(String reason) onCancelGig;

  const CancelGigBottomSheet({super.key, required this.onCancelGig});

  @override
  State<CancelGigBottomSheet> createState() => _CancelGigBottomSheetState();
}

class _CancelGigBottomSheetState extends State<CancelGigBottomSheet> {
  int selectedReasonIndex = 0;
  final TextEditingController otherReasonController = TextEditingController();

  @override
  void dispose() {
    otherReasonController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final reasons = [
      _CancelGigReason(
        l10n.cancelGigReasonResolved,
        'Issue resolved / gig no longer needed',
      ),
      _CancelGigReason(
        l10n.cancelGigReasonProviderElsewhere,
        'Found a service provider elsewhere',
      ),
      _CancelGigReason(
        l10n.cancelGigReasonProviderNotResponding,
        'Provider is not responding',
      ),
      _CancelGigReason(
        l10n.cancelGigReasonProviderLate,
        'Provider is late / delayed',
      ),
      _CancelGigReason(l10n.cancelGigReasonPlansChanged, 'Change in plans'),
      _CancelGigReason(
        l10n.cancelGigReasonBudgetIssue,
        'Price or budget issue',
      ),
    ];
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
      ),
      padding: EdgeInsets.only(
        top: 12,
        left: 24,
        right: 24,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 24),
            Center(
              child: Text(
                l10n.gigDetailsCancelGig,
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
            ),
            const SizedBox(height: 8),
            Center(
              child: Text(
                l10n.cancelGigQuestion,
                style: const TextStyle(fontSize: 16, color: Colors.black87),
              ),
            ),
            const SizedBox(height: 24),
            ...reasons.asMap().entries.map(
              (entry) => VihiPressable(
                onTap: () => setState(() => selectedReasonIndex = entry.key),
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        entry.value.label,
                        style: const TextStyle(
                          fontSize: 16,
                          color: Colors.black87,
                        ),
                      ),
                    ),
                    Container(
                      width: 20,
                      height: 20,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: selectedReasonIndex == entry.key
                              ? const Color(0xFFFF5722)
                              : Colors.grey[400]!,
                          width: 2,
                        ),
                      ),
                      child: selectedReasonIndex == entry.key
                          ? Center(
                              child: Container(
                                width: 10,
                                height: 10,
                                decoration: const BoxDecoration(
                                  color: Color(0xFFFF5722),
                                  shape: BoxShape.circle,
                                ),
                              ),
                            )
                          : null,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              l10n.cancelGigOtherReason,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.black,
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: otherReasonController,
              maxLines: 4,
              decoration: InputDecoration(
                hintText: l10n.cancelGigReasonHint,
                hintStyle: TextStyle(color: Colors.grey[400], fontSize: 14),
                filled: true,
                fillColor: Colors.grey[50],
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: Colors.grey[200]!),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: Colors.grey[200]!),
                ),
              ),
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFD1D5DB),
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(24),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    child: Text(
                      l10n.keepGig,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      final reason = otherReasonController.text.isNotEmpty
                          ? otherReasonController.text
                          : reasons[selectedReasonIndex].value;
                      widget.onCancelGig(reason);
                      Navigator.pop(context);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFE53935),
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(24),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    child: Text(
                      l10n.gigDetailsCancelGig,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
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

class _CancelGigReason {
  const _CancelGigReason(this.label, this.value);

  final String label;
  final String value;
}
