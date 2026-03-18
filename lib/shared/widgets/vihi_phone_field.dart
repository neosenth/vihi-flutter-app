import 'package:flutter/material.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:intl_phone_field/countries.dart';
import 'package:intl_phone_field/phone_number.dart';

import '../../core/constants/app_spacing.dart';
import 'vihi_search_field.dart';
import 'vihi_text_field.dart' hide VihiSearchField;

class VihiPhoneField extends StatefulWidget {
  final ValueChanged<PhoneNumber> onChanged;
  final String? initialCountryCode;
  final String? initialValue;
  final String? hintText;
  final String? labelText;

  const VihiPhoneField({
    super.key,
    required this.onChanged,
    this.initialCountryCode = 'IN',
    this.initialValue,
    this.hintText,
    this.labelText,
  });

  @override
  State<VihiPhoneField> createState() => _VihiPhoneFieldState();
}

class _VihiPhoneFieldState extends State<VihiPhoneField> {
  late Country _selectedCountry;
  final TextEditingController _numberController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _selectedCountry = countries.firstWhere(
      (c) => c.code == widget.initialCountryCode,
      orElse: () => countries.firstWhere((c) => c.code == 'IN'),
    );
    if (widget.initialValue != null) {
      _numberController.text = widget.initialValue!;
    }
  }

  void _onChanged() {
    final number = _numberController.text.replaceAll(RegExp(r'\D'), '');
    widget.onChanged(
      PhoneNumber(
        countryISOCode: _selectedCountry.code,
        countryCode: _selectedCountry.dialCode,
        number: number,
      ),
    );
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
      });
      _onChanged();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Country Code Picker
        GestureDetector(
          onTap: _showCountryPicker,
          child: Container(
            height: 54, // Match VihiTextField height
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
            decoration: BoxDecoration(
              color: colorScheme.surface,
              borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
              border: Border.all(
                color: colorScheme.outline.withValues(alpha: 0.5),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '+${_selectedCountry.dialCode}',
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
        const SizedBox(width: AppSpacing.sm),
        // Phone Number Field
        Expanded(
          child: VihiTextField(
            controller: _numberController,
            hint: widget.hintText ?? 'Enter your mobile number',
            label: widget.labelText,
            keyboardType: TextInputType.phone,
            onChanged: (_) => _onChanged(),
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

    return DraggableScrollableSheet(
      initialChildSize: 0.7,
      maxChildSize: 0.9,
      minChildSize: 0.5,
      expand: false,
      builder: (context, scrollController) {
        return Column(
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
              child: VihiSearchField(
                controller: _searchController,
                hintText: 'Search country...',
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
                    title: Text(country.name),
                    trailing: Text(
                      '+${country.dialCode}',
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
        );
      },
    );
  }
}
