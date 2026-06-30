import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:intl_phone_field/countries.dart';

import '../../app.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/constants/app_typography.dart';
import '../../core/theme/vihi_colors.dart';
import 'vihi_search_field.dart';
import 'vihi_pressable.dart';
import 'vihi_text_field.dart' hide VihiSearchField;

/// Visual treatment for [VihiPhoneField].
///
/// - [boxed] (default): rounded country chip + filled input (the standard form
///   look used across the app).
/// - [underline]: borderless `+CC` + underlined input on a transparent ground —
///   the dark-luxury auth treatment.
enum VihiPhoneFieldStyle { boxed, underline }

class VihiPhoneFieldValue {
  final Country country;
  final String nationalNumber;
  final String e164;
  final bool isValid;
  final int minLength;
  final int maxLength;

  const VihiPhoneFieldValue({
    required this.country,
    required this.nationalNumber,
    required this.e164,
    required this.isValid,
    required this.minLength,
    required this.maxLength,
  });

  String lengthHint(BuildContext context) {
    if (minLength == maxLength) {
      return context.l10n.phoneEnterDigits(maxLength);
    }
    return context.l10n.phoneEnterDigitRange(minLength, maxLength);
  }
}

class VihiParsedPhoneNumber {
  final Country country;
  final String nationalNumber;

  const VihiParsedPhoneNumber({
    required this.country,
    required this.nationalNumber,
  });

  String get e164 => '+${country.fullCountryCode}$nationalNumber';
}

VihiParsedPhoneNumber? parsePhoneNumberForVihiField(String rawValue) {
  final trimmedValue = rawValue.trim();
  if (!trimmedValue.startsWith('+')) {
    return null;
  }

  final digits = trimmedValue.replaceAll(RegExp(r'\D'), '');
  if (digits.isEmpty) {
    return null;
  }

  final orderedCountries = [...countries]
    ..sort(
      (a, b) => b.fullCountryCode.length.compareTo(a.fullCountryCode.length),
    );

  for (final country in orderedCountries) {
    if (!digits.startsWith(country.fullCountryCode)) {
      continue;
    }
    final nationalNumber = digits.substring(country.fullCountryCode.length);
    final isValid =
        nationalNumber.length >= country.minLength &&
        nationalNumber.length <= country.maxLength;
    if (!isValid) {
      continue;
    }
    return VihiParsedPhoneNumber(
      country: country,
      nationalNumber: nationalNumber,
    );
  }

  return null;
}

class VihiPhoneFieldController extends ChangeNotifier {
  VihiParsedPhoneNumber? _phoneNumber;
  int _version = 0;

  int get version => _version;
  VihiParsedPhoneNumber? get phoneNumber => _phoneNumber;

  bool setPhoneNumber(String rawValue) {
    final parsed = parsePhoneNumberForVihiField(rawValue);
    if (parsed == null) {
      return false;
    }
    _phoneNumber = parsed;
    _version += 1;
    notifyListeners();
    return true;
  }
}

class VihiPhoneField extends StatefulWidget {
  final ValueChanged<VihiPhoneFieldValue> onChanged;
  final VihiPhoneFieldController? controller;
  final String? initialCountryCode;
  final String? initialValue;
  final String? hintText;
  final String? labelText;
  final bool showLengthHint;
  final VihiPhoneFieldStyle style;

  const VihiPhoneField({
    super.key,
    required this.onChanged,
    this.controller,
    this.initialCountryCode = 'IN',
    this.initialValue,
    this.hintText,
    this.labelText,
    this.showLengthHint = true,
    this.style = VihiPhoneFieldStyle.boxed,
  });

  @override
  State<VihiPhoneField> createState() => _VihiPhoneFieldState();
}

class _VihiPhoneFieldState extends State<VihiPhoneField> {
  late Country _selectedCountry;
  final TextEditingController _numberController = TextEditingController();
  int _appliedControllerVersion = 0;

  @override
  void initState() {
    super.initState();
    _selectedCountry = countries.firstWhere(
      (c) => c.code == widget.initialCountryCode,
      orElse: () => countries.firstWhere((c) => c.code == 'IN'),
    );
    if (widget.initialValue != null) {
      _numberController.text = _truncateToMaxLength(
        _normalizedDigits(widget.initialValue!),
      );
    }
    widget.controller?.addListener(_applyControllerValue);
    _applyControllerValue();
  }

  @override
  void didUpdateWidget(covariant VihiPhoneField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller?.removeListener(_applyControllerValue);
      _appliedControllerVersion = 0;
      widget.controller?.addListener(_applyControllerValue);
      _applyControllerValue();
    }
  }

  @override
  void dispose() {
    widget.controller?.removeListener(_applyControllerValue);
    _numberController.dispose();
    super.dispose();
  }

  String _normalizedDigits(String rawValue) {
    return rawValue.replaceAll(RegExp(r'\D'), '');
  }

  String _truncateToMaxLength(String digits) {
    if (digits.length <= _selectedCountry.maxLength) {
      return digits;
    }
    return digits.substring(0, _selectedCountry.maxLength);
  }

  VihiPhoneFieldValue _currentValue() {
    final nationalNumber = _normalizedDigits(_numberController.text);
    final isValid =
        nationalNumber.length >= _selectedCountry.minLength &&
        nationalNumber.length <= _selectedCountry.maxLength;
    final e164 = nationalNumber.isEmpty
        ? ''
        : '+${_selectedCountry.fullCountryCode}$nationalNumber';

    return VihiPhoneFieldValue(
      country: _selectedCountry,
      nationalNumber: nationalNumber,
      e164: e164,
      isValid: isValid,
      minLength: _selectedCountry.minLength,
      maxLength: _selectedCountry.maxLength,
    );
  }

  void _emitChanged() {
    widget.onChanged(_currentValue());
  }

  void _applyControllerValue() {
    final controller = widget.controller;
    final phoneNumber = controller?.phoneNumber;
    if (controller == null ||
        phoneNumber == null ||
        controller.version == _appliedControllerVersion) {
      return;
    }

    _appliedControllerVersion = controller.version;
    setState(() {
      _selectedCountry = phoneNumber.country;
      _numberController.value = TextEditingValue(
        text: _truncateToMaxLength(phoneNumber.nationalNumber),
        selection: TextSelection.collapsed(
          offset: _truncateToMaxLength(phoneNumber.nationalNumber).length,
        ),
      );
    });
    _emitChanged();
  }

  void _onChanged(String value) {
    final normalizedDigits = _truncateToMaxLength(_normalizedDigits(value));
    if (normalizedDigits != value) {
      _numberController.value = TextEditingValue(
        text: normalizedDigits,
        selection: TextSelection.collapsed(offset: normalizedDigits.length),
      );
    }
    _emitChanged();
  }

  Future<void> _showCountryPicker() async {
    final country = await showModalBottomSheet<Country>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppSpacing.radiusLg),
        ),
      ),
      builder: (context) =>
          _CountryPickerSheet(initialCountry: _selectedCountry),
    );

    if (country != null) {
      setState(() {
        _selectedCountry = country;
        final truncatedDigits = _truncateToMaxLength(
          _normalizedDigits(_numberController.text),
        );
        _numberController.value = TextEditingValue(
          text: truncatedDigits,
          selection: TextSelection.collapsed(offset: truncatedDigits.length),
        );
      });
      _emitChanged();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final currentValue = _currentValue();
    final showError =
        currentValue.nationalNumber.isNotEmpty && !currentValue.isValid;
    final helperColor = showError
        ? colorScheme.error
        : colorScheme.onSurfaceVariant;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        widget.style == VihiPhoneFieldStyle.underline
            ? _underlineInputRow(context, showError)
            : _boxedInputRow(context, theme, colorScheme, showError),
        if (widget.showLengthHint) ...[
          const SizedBox(height: AppSpacing.xs),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
            child: Text(
              currentValue.lengthHint(context),
              style: theme.textTheme.bodySmall?.copyWith(
                color: helperColor,
                fontWeight: showError ? FontWeight.w600 : FontWeight.w400,
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _boxedInputRow(
    BuildContext context,
    ThemeData theme,
    ColorScheme colorScheme,
    bool showError,
  ) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        VihiPressable(
          onTap: _showCountryPicker,
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          decoration: BoxDecoration(
            color: colorScheme.surface,
            borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
            border: Border.all(
              color: showError
                  ? colorScheme.error
                  : colorScheme.outline.withValues(alpha: 0.5),
            ),
          ),
          child: SizedBox(
            height: 54,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    _selectedCountry.flag,
                    style: const TextStyle(fontSize: 18),
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  Text(
                    '+${_selectedCountry.displayCC}',
                    style: theme.textTheme.bodyLarge?.copyWith(
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  Icon(
                    Iconsax.arrow_down_1_copy,
                    size: 16,
                    color: colorScheme.onSurface.withValues(alpha: 0.7),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: VihiTextField(
            controller: _numberController,
            hint: widget.hintText ?? 'Enter your mobile number',
            label: widget.labelText,
            keyboardType: TextInputType.phone,
            autofillHints: const [AutofillHints.telephoneNumber],
            maxLength: _selectedCountry.maxLength,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            onChanged: _onChanged,
            decoration: VihiInputDecorations.standard(
              context,
              labelText: widget.labelText,
              hintText: widget.hintText ?? context.l10n.phoneEnterMobileNumber,
              counterText: '',
              enabledBorderColor: showError ? colorScheme.error : null,
              focusedBorderColor: showError ? colorScheme.error : null,
              errorBorderColor: colorScheme.error,
            ),
          ),
        ),
      ],
    );
  }

  Widget _underlineInputRow(BuildContext context, bool showError) {
    final colors = context.colors;
    final scheme = context.appFontScheme;
    final TextStyle digitStyle = TextStyle(
      fontFamily: scheme.bodyFontFamily,
      fontFamilyFallback: scheme.fontFamilyFallback,
      fontSize: 21,
      fontWeight: FontWeight.w600,
      letterSpacing: 1.5,
      color: colors.text,
    );
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        VihiPressable(
          onTap: _showCountryPicker,
          semanticLabel: context.l10n.selectCountryCode,
          borderRadius: BorderRadius.circular(8),
          child: Padding(
            // Extra top padding lifts the hit target to >=44px while the visible
            // `+CC` stays baseline-aligned with the underlined number field.
            padding: const EdgeInsets.only(bottom: 10, right: 2, top: 14),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '+${_selectedCountry.displayCC}',
                  style: digitStyle.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(width: 3),
                Icon(
                  Iconsax.arrow_down_1_copy,
                  size: 15,
                  color: colors.muted,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: VihiTextField(
            controller: _numberController,
            hint: widget.hintText ?? context.l10n.phoneEnterMobileNumber,
            keyboardType: TextInputType.phone,
            autofillHints: const [AutofillHints.telephoneNumber],
            maxLength: _selectedCountry.maxLength,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            onChanged: _onChanged,
            style: digitStyle,
            decoration: InputDecoration(
              isDense: true,
              filled: false,
              counterText: '',
              contentPadding: const EdgeInsets.only(bottom: 9, top: 4),
              hintText: widget.hintText ?? context.l10n.phoneEnterMobileNumber,
              hintStyle: TextStyle(
                fontFamily: scheme.bodyFontFamily,
                fontFamilyFallback: scheme.fontFamilyFallback,
                fontSize: 16,
                fontWeight: FontWeight.w500,
                color: colors.muted,
              ),
              enabledBorder: UnderlineInputBorder(
                borderSide: BorderSide(
                  color: showError ? colors.error : colors.lineStrong,
                  width: 1.5,
                ),
              ),
              focusedBorder: UnderlineInputBorder(
                borderSide: BorderSide(
                  color: showError ? colors.error : colors.gold,
                  width: 2,
                ),
              ),
              errorBorder: UnderlineInputBorder(
                borderSide: BorderSide(color: colors.error, width: 1.5),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _CountryPickerSheet extends StatefulWidget {
  final Country initialCountry;

  const _CountryPickerSheet({required this.initialCountry});

  @override
  State<_CountryPickerSheet> createState() => _CountryPickerSheetState();
}

class _CountryPickerSheetState extends State<_CountryPickerSheet> {
  late List<Country> _filteredCountries;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _filteredCountries = countries;
    _searchController.addListener(_filterCountries);
  }

  void _filterCountries() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      _filteredCountries = countries.where((country) {
        return country.name.toLowerCase().contains(query) ||
            country.dialCode.contains(query) ||
            country.code.toLowerCase().contains(query);
      }).toList();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final languageCode = Localizations.localeOf(context).languageCode;

    return DraggableScrollableSheet(
      initialChildSize: 0.7,
      maxChildSize: 0.9,
      minChildSize: 0.5,
      expand: false,
      builder: (context, scrollController) {
        return SafeArea(
          top: false,
          child: Column(
            children: [
              const SizedBox(height: AppSpacing.sm),
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: theme.colorScheme.outlineVariant,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: VihiSearchBar(
                  controller: _searchController,
                  hintText: context.l10n.searchCountryHint,
                ),
              ),
              Expanded(
                child: ListView.builder(
                  controller: scrollController,
                  itemCount: _filteredCountries.length,
                  itemBuilder: (context, index) {
                    final country = _filteredCountries[index];
                    return ListTile(
                      leading: Text(
                        country.flag,
                        style: const TextStyle(fontSize: 24),
                      ),
                      title: Text(country.localizedName(languageCode)),
                      trailing: Text(
                        '+${country.displayCC}',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.primary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      onTap: () => Navigator.pop(context, country),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
