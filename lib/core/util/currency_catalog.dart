import 'package:world_countries/world_countries.dart';

import 'currency_format.dart';

final List<CurrencyCatalogEntry> _currencyCatalogEntries =
    _buildCurrencyCatalogEntries();
final Map<String, CurrencyCatalogEntry> _currencyCatalogByCode = {
  for (final entry in _currencyCatalogEntries) entry.code: entry,
};

List<CurrencyCatalogEntry> currencyCatalogEntries() =>
    List.unmodifiable(_currencyCatalogEntries);

String formatMinorCurrencyAmountWithCatalog(int minorUnits, String currency) {
  final code = canonicalCurrencyCode(currency);
  if (code.isEmpty) {
    return minorUnits.toString();
  }
  final entry = currencyCatalogEntryForCode(code);
  if (entry == null || entry.symbol.isEmpty) {
    return formatMinorCurrencyAmount(minorUnits, code);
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
  final sign = minorUnits < 0 ? '-' : '';
  return '$sign${entry.symbol}$amountText';
}

CurrencyCatalogEntry? currencyCatalogEntryForCode(String? value) {
  final code = canonicalCurrencyCode(value);
  if (code.isEmpty) {
    return null;
  }
  return _currencyCatalogByCode[code];
}

class CurrencyCatalogEntry {
  CurrencyCatalogEntry({required this.currency, required this.countries})
    : searchIndex = _buildSearchIndex(currency, countries);

  final FiatCurrency currency;
  final List<WorldCountry> countries;
  final String searchIndex;

  String get code => currency.code;

  String get currencyName => currency.name;

  String get symbol {
    final value = currency.symbol;
    if (value == null || value.isEmpty || value.toUpperCase() == code) {
      return '';
    }
    return value;
  }

  WorldCountry? get primaryCountry =>
      countries.isEmpty ? null : countries.first;

  String get leadingText {
    final country = primaryCountry;
    if (country?.emoji case final emoji?) {
      return emoji;
    }
    if (symbol.isNotEmpty) {
      return symbol;
    }
    return code;
  }

  String get inlineLabel => symbol.isEmpty ? code : '$code $symbol';

  String get subtitle {
    final country = primaryCountry;
    if (country == null) {
      return code;
    }
    final suffix = countries.length > 1 ? ' +${countries.length - 1} more' : '';
    return '${country.name.common}$suffix • $code';
  }

  static String _buildSearchIndex(
    FiatCurrency currency,
    List<WorldCountry> countries,
  ) {
    final buffer = <String>[
      currency.code,
      currency.name,
      ...currency.namesNative,
      if (currency.symbol != null) currency.symbol!,
      ...countries.map((country) => country.name.common),
      ...countries.map((country) => country.name.official),
      ...countries.map((country) => country.codeShort),
    ];
    return buffer
        .map((value) => value.trim().toLowerCase())
        .where((value) => value.isNotEmpty)
        .join(' ');
  }
}

List<CurrencyCatalogEntry> _buildCurrencyCatalogEntries() {
  final countryMap = FiatCurrency.list.byCountryMap();
  final entries = FiatCurrency.list
      .map((currency) {
        final countries = countryMap[currency] ?? const <WorldCountry>[];
        return CurrencyCatalogEntry(currency: currency, countries: countries);
      })
      .toList(growable: false);

  entries.sort((left, right) {
    final byName = left.currencyName.toLowerCase().compareTo(
      right.currencyName.toLowerCase(),
    );
    if (byName != 0) {
      return byName;
    }
    return left.code.compareTo(right.code);
  });
  return entries;
}

int _minorUnitFactor(int digits) {
  var factor = 1;
  for (var i = 0; i < digits; i++) {
    factor *= 10;
  }
  return factor;
}
