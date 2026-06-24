import 'package:intl/intl.dart';

/// Formats a **rupee** (major-unit) amount with en-IN grouping, e.g.
/// `₹1,20,000`. Mirrors the design's `fmt`.
String lumeFmt(num rupees) =>
    '₹${NumberFormat.decimalPattern('en_IN').format(rupees)}';

/// Formats a **minor-unit** money amount (paise — the backend representation)
/// as rupees: `lumeFmtMinor(120000)` → `₹1,200`.
String lumeFmtMinor(int minorUnits) => lumeFmt(minorUnits / 100);
