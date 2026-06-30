import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:vihi_api/user/v1/user.pb.dart' as userv1;

import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../../core/theme/vihi_colors.dart';
import '../../../../shared/widgets/location/shared_location_picker_screen.dart';
import '../../../../shared/widgets/location/shared_location_picker_types.dart';
import '../../../../shared/widgets/vihi/vihi_chip.dart';
import '../../../../shared/widgets/vihi_button.dart';
import '../../../../shared/widgets/vihi_text_field.dart';
import '../../data/address_mutations.dart';
import '../providers/active_location_provider.dart';

/// The address label is chosen with pills; "Other" reveals a free-text field.
enum _LabelKind { home, work, other }

/// Create / edit a saved booking address. The precise location is captured via
/// the shared map picker (reverse-geocoded), and label/flat details are typed.
class AddressEditScreen extends ConsumerStatefulWidget {
  const AddressEditScreen({super.key, this.existing});

  final userv1.ClientAddress? existing;

  @override
  ConsumerState<AddressEditScreen> createState() => _AddressEditScreenState();
}

class _AddressEditScreenState extends ConsumerState<AddressEditScreen> {
  late final TextEditingController _label;
  late final TextEditingController _line1;
  final FocusNode _labelFocus = FocusNode();
  late _LabelKind _labelKind;
  double? _lat;
  double? _lng;
  // Where the map picker should open for a brand-new address before the user
  // has confirmed a pin — seeded from the active browsing location (the address
  // bridge). Distinct from [_lat]/[_lng] so we never save an unconfirmed pin.
  double? _seedLat;
  double? _seedLng;
  String _area = '';
  String _city = '';
  late bool _isDefault;
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    // Derive the pill from the saved label; anything that isn't Home/Work
    // (including a blank new address) starts as a custom "Other" name.
    final existingLabel = (e?.label ?? '').trim();
    final lower = existingLabel.toLowerCase();
    if (existingLabel.isEmpty || lower == 'home') {
      _labelKind = _LabelKind.home;
    } else if (lower == 'work') {
      _labelKind = _LabelKind.work;
    } else {
      _labelKind = _LabelKind.other;
    }
    // The controller only backs the "Other" free-text field.
    _label = TextEditingController(
      text: _labelKind == _LabelKind.other ? existingLabel : '',
    );
    _line1 = TextEditingController(text: e?.line1 ?? '');
    _area = e?.area ?? '';
    _city = e?.city ?? '';
    _isDefault = e?.isDefault ?? false;
    if (e != null && (e.lat != 0 || e.lng != 0)) {
      _lat = e.lat;
      _lng = e.lng;
    } else if (e == null) {
      // Address bridge: open the map picker centred on wherever the user is
      // already browsing (a just-logged-in guest who picked a city/location),
      // so adding their first address starts in the right place.
      final active = ref.read(activeLocationProvider).asData?.value.active;
      if (active != null && (active.lat != 0 || active.lng != 0)) {
        _seedLat = active.lat;
        _seedLng = active.lng;
        if (_city.isEmpty) _city = active.city;
      }
    }
  }

  @override
  void dispose() {
    _label.dispose();
    _line1.dispose();
    _labelFocus.dispose();
    super.dispose();
  }

  /// The label that gets saved: the pill name for Home/Work, else the typed
  /// custom name.
  String get _effectiveLabel => switch (_labelKind) {
        _LabelKind.home => 'Home',
        _LabelKind.work => 'Work',
        _LabelKind.other => _label.text.trim(),
      };

  void _selectLabel(_LabelKind kind) {
    setState(() {
      _labelKind = kind;
      _error = null;
    });
    if (kind == _LabelKind.other) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _labelFocus.requestFocus();
      });
    } else {
      _labelFocus.unfocus();
    }
  }

  bool get _hasLocation => _lat != null && _lng != null;

  Future<void> _pickOnMap() async {
    final seed = _hasLocation
        ? SharedLocationPickerSeed(latitude: _lat!, longitude: _lng!)
        : (_seedLat != null && _seedLng != null
            ? SharedLocationPickerSeed(latitude: _seedLat!, longitude: _seedLng!)
            : null);
    final result = await Navigator.of(context).push<SharedLocationPickerResult>(
      MaterialPageRoute(
        builder: (_) => SharedLocationPickerScreen(
          args: SharedLocationPickerArgs.post(
            initialSelection: seed,
            titleOverride: 'Pick your address',
            confirmActionLabelOverride: 'Use this location',
          ),
        ),
      ),
    );
    if (result == null || !mounted) return;
    // localityLabel is "Area, City"; split on the last comma for city.
    final locality = result.localityDisplayLabel.trim();
    String area = locality;
    String city = locality;
    final comma = locality.lastIndexOf(',');
    if (comma > 0) {
      area = locality.substring(0, comma).trim();
      city = locality.substring(comma + 1).trim();
    }
    setState(() {
      _lat = result.latitude;
      _lng = result.longitude;
      _area = area;
      _city = city.isNotEmpty ? city : locality;
      if (_line1.text.trim().isEmpty) {
        _line1.text = result.preciseDisplayLabel.trim();
      }
    });
  }

  Future<void> _save() async {
    if (_saving) return;
    if (!_hasLocation) {
      setState(() => _error = 'Pick your location on the map first.');
      return;
    }
    final label = _effectiveLabel;
    if (label.isEmpty) {
      setState(() => _error = 'Give this address a name.');
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final addr = userv1.ClientAddress(
        id: widget.existing?.id ?? '',
        label: label,
        line1: _line1.text.trim(),
        area: _area,
        city: _city,
        lat: _lat!,
        lng: _lng!,
        isDefault: _isDefault,
      );
      final saved = await ref.read(addressMutationsProvider).upsert(addr);
      // Return the saved id so callers (e.g. the cart) can auto-select the new
      // address. upsert() already invalidated clientAddressesProvider, so any
      // fire-and-forget caller just sees the refreshed list. Older callers
      // ignored the result, so widening bool->String is back-compatible.
      if (mounted) context.pop(saved.id);
    } catch (_) {
      if (mounted) {
        setState(() {
          _error = "Couldn't save the address. Please try again.";
          _saving = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final editing = widget.existing != null;
    return Scaffold(
      backgroundColor: colors.bg,
      appBar: AppBar(
        backgroundColor: colors.bg,
        surfaceTintColor: Colors.transparent,
        title: Text(editing ? 'Edit address' : 'Add address'),
        leading: IconButton(
          icon: Icon(Icons.arrow_back_rounded, color: colors.text),
          onPressed: () => context.pop(),
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.pagePaddingHorizontal,
            vertical: 12,
          ),
          children: [
            _LocationCard(
              hasLocation: _hasLocation,
              area: _area,
              city: _city,
              onTap: _pickOnMap,
            ),
            const SizedBox(height: 18),
            _LabelSelector(
              kind: _labelKind,
              controller: _label,
              focusNode: _labelFocus,
              onSelect: _selectLabel,
            ),
            const SizedBox(height: 14),
            VihiTextField(
              label: 'Flat / house / street',
              hint: 'Flat 4B, 12th Main…',
              controller: _line1,
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Switch(
                  value: _isDefault,
                  onChanged: (v) => setState(() => _isDefault = v),
                  activeTrackColor: colors.gold,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Set as default address',
                    style: TextStyle(color: colors.text, fontSize: 14),
                  ),
                ),
              ],
            ),
            if (_error != null) ...[
              const SizedBox(height: 12),
              Text(
                _error!,
                style: TextStyle(color: colors.error, fontSize: 13),
              ),
            ],
            const SizedBox(height: 24),
            VihiButton(
              text: editing ? 'Save changes' : 'Save address',
              isLoading: _saving,
              onPressed: _save,
            ),
          ],
        ),
      ),
    );
  }
}

/// Pill selector for the address label: Home / Work / Other. Choosing "Other"
/// reveals a free-text field to name the address (Home/Work are implicit).
class _LabelSelector extends StatelessWidget {
  const _LabelSelector({
    required this.kind,
    required this.controller,
    required this.focusNode,
    required this.onSelect,
  });

  final _LabelKind kind;
  final TextEditingController controller;
  final FocusNode focusNode;
  final ValueChanged<_LabelKind> onSelect;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final scheme = context.appFontScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 8),
          child: Text(
            'Label',
            style: TextStyle(
              fontFamily: scheme.bodyFontFamily,
              fontFamilyFallback: scheme.fontFamilyFallback,
              color: colors.borderFocused,
              fontSize: 12,
            ),
          ),
        ),
        Row(
          children: [
            VihiChip(
              label: 'Home',
              active: kind == _LabelKind.home,
              onTap: () => onSelect(_LabelKind.home),
            ),
            const SizedBox(width: 10),
            VihiChip(
              label: 'Work',
              active: kind == _LabelKind.work,
              onTap: () => onSelect(_LabelKind.work),
            ),
            const SizedBox(width: 10),
            VihiChip(
              label: 'Other',
              active: kind == _LabelKind.other,
              onTap: () => onSelect(_LabelKind.other),
            ),
          ],
        ),
        if (kind == _LabelKind.other) ...[
          const SizedBox(height: 14),
          VihiTextField(
            label: 'Name this address',
            hint: 'Mom’s place, Gym, Studio…',
            controller: controller,
            focusNode: focusNode,
            textInputAction: TextInputAction.done,
          ),
        ],
      ],
    );
  }
}

class _LocationCard extends StatelessWidget {
  const _LocationCard({
    required this.hasLocation,
    required this.area,
    required this.city,
    required this.onTap,
  });

  final bool hasLocation;
  final String area;
  final String city;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final label = [area, city].where((s) => s.trim().isNotEmpty).join(', ');
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
          border: Border.all(color: colors.line, width: 1),
        ),
        child: Row(
          children: [
            Icon(Icons.map_outlined, size: 22, color: colors.gold),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    hasLocation ? 'Location set' : 'Pick location on map',
                    style: TextStyle(
                      color: colors.text,
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  if (hasLocation && label.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: colors.muted, fontSize: 13),
                    ),
                  ],
                ],
              ),
            ),
            Icon(Icons.chevron_right_rounded, color: colors.muted),
          ],
        ),
      ),
    );
  }
}
