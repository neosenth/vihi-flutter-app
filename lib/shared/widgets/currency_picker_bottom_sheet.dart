import 'package:flutter/material.dart';
import 'package:world_countries/world_countries.dart';

import '../../app.dart';
import '../../core/theme/vihi_colors.dart';
import '../../core/util/currency_catalog.dart';
import '../../core/util/currency_format.dart';
import 'vihi_text_field.dart';

List<CurrencyCatalogEntry> get _currencyPickerEntries =>
    currencyCatalogEntries();

Future<String?> showCurrencyPickerBottomSheet(
  BuildContext context, {
  String selectedCode = '',
}) {
  return showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (context) =>
        _CurrencyPickerSheet(selectedCode: canonicalCurrencyCode(selectedCode)),
  );
}

class _CurrencyPickerSheet extends StatefulWidget {
  const _CurrencyPickerSheet({required this.selectedCode});

  final String selectedCode;

  @override
  State<_CurrencyPickerSheet> createState() => _CurrencyPickerSheetState();
}

class _CurrencyPickerSheetState extends State<_CurrencyPickerSheet> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<CurrencyCatalogEntry> get _filteredEntries {
    final normalized = _searchController.text.trim().toLowerCase();
    if (normalized.isEmpty) {
      return _withSelectedFirst(_currencyPickerEntries);
    }
    return _withSelectedFirst(
      _currencyPickerEntries
          .where((entry) => entry.searchIndex.contains(normalized))
          .toList(growable: false),
    );
  }

  List<CurrencyCatalogEntry> _withSelectedFirst(
    List<CurrencyCatalogEntry> entries,
  ) {
    if (widget.selectedCode.isEmpty) {
      return entries;
    }
    final selected = <CurrencyCatalogEntry>[];
    final others = <CurrencyCatalogEntry>[];
    for (final entry in entries) {
      if (entry.code == widget.selectedCode) {
        selected.add(entry);
      } else {
        others.add(entry);
      }
    }
    return [...selected, ...others];
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final media = MediaQuery.of(context);
    final keyboardInset = media.viewInsets.bottom;
    final safeBottom = media.padding.bottom;
    final availableHeight =
        media.size.height - media.padding.top - keyboardInset;
    final preferredHeight = media.size.height * 0.52;
    final sheetHeight = preferredHeight < availableHeight
        ? preferredHeight
        : availableHeight;

    return AnimatedPadding(
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOut,
      padding: EdgeInsets.only(bottom: keyboardInset),
      child: Align(
        alignment: Alignment.bottomCenter,
        child: Container(
          height: sheetHeight,
          width: double.infinity,
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
            boxShadow: const [
              BoxShadow(
                color: Color.fromRGBO(0, 0, 0, 0.14),
                blurRadius: 16,
                offset: Offset(0, -4),
              ),
            ],
          ),
          child: SafeArea(
            top: false,
            child: Column(
              children: [
                const SizedBox(height: 12),
                Container(
                  width: 48,
                  height: 5,
                  decoration: BoxDecoration(
                    color: colors.textPrimary,
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
                const SizedBox(height: 18),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: TextField(
                    controller: _searchController,
                    textInputAction: TextInputAction.search,
                    decoration: VihiInputDecorations.standard(
                      context,
                      hintText: context.l10n.searchCurrencyHint,
                      prefixIcon: Icon(
                        Icons.search_rounded,
                        color: colors.textSecondary,
                        size: 20,
                      ),
                      fillColor: colors.surface,
                      floatingLabelBehavior: FloatingLabelBehavior.never,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 18,
                      ),
                      enabledBorderColor: colors.primary,
                      focusedBorderColor: colors.primary,
                    ),
                    onChanged: (_) => setState(() {}),
                  ),
                ),
                const SizedBox(height: 14),
                Expanded(
                  child: _filteredEntries.isEmpty
                      ? Center(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 24),
                            child: Text(
                              context.l10n.noCurrenciesMatchSearch,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: colors.textSecondary,
                                fontSize: 15,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        )
                      : ListView.separated(
                          padding: EdgeInsets.fromLTRB(
                            20,
                            0,
                            20,
                            safeBottom > 0 ? safeBottom : 16,
                          ),
                          keyboardDismissBehavior:
                              ScrollViewKeyboardDismissBehavior.onDrag,
                          itemCount: _filteredEntries.length,
                          separatorBuilder: (context, index) =>
                              const SizedBox(height: 10),
                          itemBuilder: (context, index) {
                            final entry = _filteredEntries[index];
                            return _CurrencyPickerRow(
                              entry: entry,
                              isSelected: entry.code == widget.selectedCode,
                              onTap: () =>
                                  Navigator.of(context).pop(entry.code),
                            );
                          },
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CurrencyPickerRow extends StatelessWidget {
  const _CurrencyPickerRow({
    required this.entry,
    required this.isSelected,
    required this.onTap,
  });

  final CurrencyCatalogEntry entry;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          curve: Curves.easeOut,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: isSelected
                ? colors.primary.withValues(alpha: 0.05)
                : colors.surface,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: isSelected
                  ? colors.primary.withValues(alpha: 0.18)
                  : colors.border.withValues(alpha: 0.12),
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: isSelected
                      ? colors.surface
                      : colors.backgroundSecondary,
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: entry.primaryCountry != null
                    ? ClipOval(
                        child: CountryFlag.simplified(
                          entry.primaryCountry!,
                          width: 30,
                          height: 30,
                        ),
                      )
                    : Text(
                        entry.leadingText,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: isSelected
                              ? colors.primary
                              : colors.textSecondary,
                          fontSize: entry.leadingText.length > 2 ? 13 : 20,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      entry.currencyName,
                      style: TextStyle(
                        color: colors.textPrimary,
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      entry.subtitle,
                      style: TextStyle(
                        color: colors.textSecondary,
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              _CurrencySelectionIndicator(isSelected: isSelected),
            ],
          ),
        ),
      ),
    );
  }
}

class _CurrencySelectionIndicator extends StatelessWidget {
  const _CurrencySelectionIndicator({required this.isSelected});

  final bool isSelected;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      width: 28,
      height: 28,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: isSelected ? colors.primary : colors.textSecondary,
          width: 2,
        ),
      ),
      alignment: Alignment.center,
      child: isSelected
          ? Container(
              width: 12,
              height: 12,
              decoration: BoxDecoration(
                color: colors.primary,
                shape: BoxShape.circle,
              ),
            )
          : null,
    );
  }
}
