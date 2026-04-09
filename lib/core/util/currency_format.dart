import 'package:intl/intl.dart';
import 'package:intl/number_symbols_data.dart';
// ignore: implementation_imports
import 'package:intl/src/intl/constants.dart' as intl_constants;

final List<String> validIsoCurrencyCodes = List.unmodifiable(
  {
        ...currencyFractionDigits.keys.where((code) => code != 'DEFAULT'),
        ...intl_constants.simpleCurrencySymbols.keys,
      }.toList(growable: false)
    ..sort(),
);

String canonicalCurrencyCode(String? value) {
  final normalized = (value ?? '').trim().toUpperCase();
  if (!RegExp(r'^[A-Z]{3}$').hasMatch(normalized)) {
    return '';
  }
  return _isKnownIsoCurrencyCode(normalized) ? normalized : '';
}

String currencySymbolForCode(String? value) {
  final code = canonicalCurrencyCode(value);
  if (code.isEmpty) {
    return '';
  }
  try {
    return NumberFormat.simpleCurrency(name: code).currencySymbol;
  } catch (_) {
    return code;
  }
}

String currencyPickerLabel(String? value) {
  final code = canonicalCurrencyCode(value);
  if (code.isEmpty) {
    return 'Select';
  }
  final symbol = currencySymbolForCode(code);
  if (symbol.isEmpty || symbol.toUpperCase() == code) {
    return code;
  }
  return '$code $symbol';
}

int currencyMinorUnitDigits(String? value) {
  final code = canonicalCurrencyCode(value);
  if (code.isEmpty) {
    return 0;
  }
  return currencyFractionDigits[code] ?? currencyFractionDigits['DEFAULT'] ?? 2;
}

int wholeUnitsToMinorUnits(int wholeUnits, {required String currency}) {
  final factor = _minorUnitFactor(currencyMinorUnitDigits(currency));
  return wholeUnits * factor;
}

String minorUnitsToWholeUnitsString(
  int minorUnits, {
  required String currency,
}) {
  final code = canonicalCurrencyCode(currency);
  if (code.isEmpty) {
    return minorUnits.toString();
  }
  final digits = currencyMinorUnitDigits(code);
  final factor = _minorUnitFactor(digits);
  if (digits == 0 || factor <= 1) {
    return minorUnits.toString();
  }
  return (minorUnits ~/ factor).toString();
}

String formatMinorCurrencyAmount(int minorUnits, String currency) {
  final code = canonicalCurrencyCode(currency);
  if (code.isEmpty) {
    return minorUnits.toString();
  }
  final digits = currencyMinorUnitDigits(code);
  final factor = _minorUnitFactor(digits);
  final absoluteValue = minorUnits.abs();
  final whole = factor <= 1
      ? absoluteValue.toString()
      : (absoluteValue ~/ factor).toString();
  final remainder = factor <= 1 ? 0 : absoluteValue % factor;
  final fraction = digits == 0
      ? ''
      : remainder
            .toString()
            .padLeft(digits, '0')
            .replaceFirst(RegExp(r'0+$'), '');
  final amountText = fraction.isEmpty ? whole : '$whole.$fraction';
  final prefix = currencySymbolForCode(code);
  final sign = minorUnits < 0 ? '-' : '';
  if (prefix.isEmpty || prefix.toUpperCase() == code) {
    return '$sign$code $amountText';
  }
  return '$sign$prefix$amountText';
}

int _minorUnitFactor(int digits) {
  var factor = 1;
  for (var i = 0; i < digits; i++) {
    factor *= 10;
  }
  return factor;
}

bool _isKnownIsoCurrencyCode(String code) {
  return currencyFractionDigits.containsKey(code) ||
      intl_constants.simpleCurrencySymbols.containsKey(code);
}
