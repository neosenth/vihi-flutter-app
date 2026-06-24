import 'package:intl/intl.dart';

/// Formats a **rupee** (major-unit) amount with en-IN grouping, e.g.
/// `₹1,20,000`. Mirrors the design's `fmt`.
String vihiFmt(num rupees) =>
    '₹${NumberFormat.decimalPattern('en_IN').format(rupees)}';

/// Formats a **minor-unit** money amount (paise — the backend representation)
/// as rupees: `vihiFmtMinor(120000)` → `₹1,200`.
String vihiFmtMinor(int minorUnits) => vihiFmt(minorUnits / 100);
