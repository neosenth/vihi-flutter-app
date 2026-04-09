import 'package:vihi_api/gig/v1/gig.pb.dart' as gigv1;

const String gigUrgencyRegularKey = 'regular';
const String gigUrgencyHighPriorityKey = 'high_priority';
const String gigUrgencyUrgentKey = 'urgent';

gigv1.GigUrgency gigUrgencyFromKey(String? value) {
  switch ((value ?? '').trim().toLowerCase()) {
    case gigUrgencyRegularKey:
      return gigv1.GigUrgency.GIG_URGENCY_REGULAR;
    case gigUrgencyHighPriorityKey:
      return gigv1.GigUrgency.GIG_URGENCY_HIGH_PRIORITY;
    case gigUrgencyUrgentKey:
      return gigv1.GigUrgency.GIG_URGENCY_URGENT;
    default:
      return gigv1.GigUrgency.GIG_URGENCY_UNSPECIFIED;
  }
}

String gigUrgencyKey(gigv1.GigUrgency urgency) {
  switch (urgency) {
    case gigv1.GigUrgency.GIG_URGENCY_REGULAR:
      return gigUrgencyRegularKey;
    case gigv1.GigUrgency.GIG_URGENCY_HIGH_PRIORITY:
      return gigUrgencyHighPriorityKey;
    case gigv1.GigUrgency.GIG_URGENCY_URGENT:
      return gigUrgencyUrgentKey;
    default:
      return '';
  }
}

String gigUrgencyLabel(gigv1.GigUrgency urgency) {
  switch (urgency) {
    case gigv1.GigUrgency.GIG_URGENCY_URGENT:
      return 'Urgent';
    case gigv1.GigUrgency.GIG_URGENCY_HIGH_PRIORITY:
      return 'High Priority';
    case gigv1.GigUrgency.GIG_URGENCY_REGULAR:
      return 'Regular';
    default:
      return '';
  }
}

bool gigUrgencyHasPriorityBadge(gigv1.GigUrgency urgency) {
  return urgency == gigv1.GigUrgency.GIG_URGENCY_HIGH_PRIORITY ||
      urgency == gigv1.GigUrgency.GIG_URGENCY_URGENT;
}

String normalizedGigUrgencySelection(String? value) {
  final key = gigUrgencyKey(gigUrgencyFromKey(value));
  return key.isEmpty ? gigUrgencyRegularKey : key;
}
