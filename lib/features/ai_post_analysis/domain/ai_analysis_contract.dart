import '../../../../core/util/currency_format.dart';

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
