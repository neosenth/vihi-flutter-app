import 'package:flutter/material.dart';
import 'package:vihi_api/gig/v1/gig.pb.dart' as gigv1;

import '../../domain/gig_urgency.dart';

IconData? gigUrgencyIcon(
  gigv1.GigUrgency urgency, {
  bool showRegular = false,
}) {
  switch (urgency) {
    case gigv1.GigUrgency.GIG_URGENCY_URGENT:
      return Icons.priority_high_rounded;
    case gigv1.GigUrgency.GIG_URGENCY_HIGH_PRIORITY:
      return Icons.bolt_rounded;
    case gigv1.GigUrgency.GIG_URGENCY_REGULAR:
      return showRegular ? Icons.check_circle_outline_rounded : null;
    default:
      return showRegular ? Icons.check_circle_outline_rounded : null;
  }
}

IconData? gigUrgencySelectionIcon(
  String? urgencyKey, {
  bool showRegular = false,
}) {
  return gigUrgencyIcon(
    gigUrgencyFromKey(urgencyKey),
    showRegular: showRegular,
  );
}
