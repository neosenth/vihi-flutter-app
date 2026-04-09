import '../../../../core/util/currency_format.dart';
import 'package:vihi_api/gig/v1/gig.pbenum.dart' as gigv1;

String aiAnalysisUrgencyFromProto(gigv1.GigUrgency urgency) {
  switch (urgency) {
    case gigv1.GigUrgency.GIG_URGENCY_URGENT:
      return 'urgent';
    case gigv1.GigUrgency.GIG_URGENCY_HIGH_PRIORITY:
      return 'high_priority';
    case gigv1.GigUrgency.GIG_URGENCY_REGULAR:
      return 'regular';
    case gigv1.GigUrgency.GIG_URGENCY_UNSPECIFIED:
      return '';
  }
  return '';
}

String aiAnalysisGigTypeFromProto(gigv1.GigType gigType) {
  switch (gigType) {
    case gigv1.GigType.GIG_TYPE_ONSITE:
      return 'onsite';
    case gigv1.GigType.GIG_TYPE_REMOTE:
      return 'remote';
    case gigv1.GigType.GIG_TYPE_HYBRID:
      return 'hybrid';
    case gigv1.GigType.GIG_TYPE_UNSPECIFIED:
      return '';
  }
  return '';
}

String canonicalAiUrgencyKey(String value) {
  switch (value) {
    case 'urgent':
      return 'urgent';
    case 'high_priority':
      return 'high_priority';
    case 'regular':
      return 'regular';
    default:
      return '';
  }
}

String canonicalAiGigTypeKey(String value) {
  switch (value) {
    case 'onsite':
      return 'onsite';
    case 'remote':
      return 'remote';
    case 'hybrid':
      return 'hybrid';
    default:
      return '';
  }
}

String canonicalAiCurrencyCode(String value) {
  return canonicalCurrencyCode(value);
}

String aiAnalysisDisplayAmountFromWholeUnits(int wholeUnits) {
  if (wholeUnits <= 0) return '';
  return wholeUnits.toString();
}

String formatAiSuggestedAmount({
  required String currency,
  required String amount,
}) {
  final trimmedAmount = amount.trim();
  if (trimmedAmount.isEmpty) return '';

  switch (canonicalAiCurrencyCode(currency)) {
    case 'USD':
      return '\$$trimmedAmount';
    case 'INR':
      return '₹$trimmedAmount';
    case final code when code.isNotEmpty:
      return '$code $trimmedAmount';
    default:
      return trimmedAmount;
  }
}
