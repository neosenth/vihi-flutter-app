import 'package:flutter/foundation.dart';

enum SharedLocationPickerMode { chat, post }

@immutable
class SharedLocationPickerSeed {
  const SharedLocationPickerSeed({
    required this.latitude,
    required this.longitude,
    this.placeId,
    this.localityLabel,
    this.fullAddress,
    this.displayLabel,
  });

  final double latitude;
  final double longitude;
  final String? placeId;
  final String? localityLabel;
  final String? fullAddress;
  final String? displayLabel;

  String labelForMode(SharedLocationPickerMode mode) {
    final locality = localityLabel?.trim() ?? '';
    final full = fullAddress?.trim() ?? '';
    final display = displayLabel?.trim() ?? '';
    if (mode == SharedLocationPickerMode.chat) {
      if (full.isNotEmpty) return full;
      if (display.isNotEmpty) return display;
      return locality;
    }
    if (locality.isNotEmpty) return locality;
    if (full.isNotEmpty) return full;
    return display;
  }

  String get resolvedDisplayLabel {
    return labelForMode(SharedLocationPickerMode.post);
  }
}

@immutable
class SharedLocationPickerArgs {
  const SharedLocationPickerArgs({
    required this.mode,
    this.initialSelection,
    this.initialCameraLocation,
    this.titleOverride,
    this.confirmActionLabelOverride,
    this.currentLocationActionLabelOverride,
  });

  const SharedLocationPickerArgs.chat({
    this.initialSelection,
    this.initialCameraLocation,
    this.titleOverride,
    this.confirmActionLabelOverride,
    this.currentLocationActionLabelOverride,
  }) : mode = SharedLocationPickerMode.chat;

  const SharedLocationPickerArgs.post({
    this.initialSelection,
    this.initialCameraLocation,
    this.titleOverride,
    this.confirmActionLabelOverride,
    this.currentLocationActionLabelOverride,
  }) : mode = SharedLocationPickerMode.post;

  final SharedLocationPickerMode mode;
  final SharedLocationPickerSeed? initialSelection;
  final SharedLocationPickerSeed? initialCameraLocation;
  final String? titleOverride;
  final String? confirmActionLabelOverride;
  final String? currentLocationActionLabelOverride;

  SharedLocationPickerArgs forMode(SharedLocationPickerMode nextMode) {
    return SharedLocationPickerArgs(
      mode: nextMode,
      initialSelection: initialSelection,
      initialCameraLocation: initialCameraLocation,
      titleOverride: titleOverride,
      confirmActionLabelOverride: confirmActionLabelOverride,
      currentLocationActionLabelOverride: currentLocationActionLabelOverride,
    );
  }

  String get title =>
      titleOverride ??
      (mode == SharedLocationPickerMode.chat
          ? 'Send Location'
          : 'Select Location');

  String get confirmActionLabel =>
      confirmActionLabelOverride ??
      (mode == SharedLocationPickerMode.chat
          ? 'Send This Location'
          : 'Use This Location');

  String get currentLocationActionLabel =>
      currentLocationActionLabelOverride ??
      (mode == SharedLocationPickerMode.chat
          ? 'Send your current location'
          : 'Use current location');
}

@immutable
class SharedLocationPickerResult {
  const SharedLocationPickerResult({
    required this.latitude,
    required this.longitude,
    required this.displayLabel,
    this.placeId,
    this.localityLabel,
    this.fullAddress,
    this.snapshotPath,
  });

  final double latitude;
  final double longitude;
  final String displayLabel;
  final String? placeId;
  final String? localityLabel;
  final String? fullAddress;
  final String? snapshotPath;

  String get localityDisplayLabel {
    final locality = localityLabel?.trim() ?? '';
    if (locality.isNotEmpty) return locality;
    final full = fullAddress?.trim() ?? '';
    if (full.isNotEmpty) return full;
    return displayLabel.trim();
  }

  String get preciseDisplayLabel {
    final full = fullAddress?.trim() ?? '';
    if (full.isNotEmpty) return full;
    final display = displayLabel.trim();
    if (display.isNotEmpty) return display;
    return localityLabel?.trim() ?? '';
  }

  String labelForMode(SharedLocationPickerMode mode) {
    return mode == SharedLocationPickerMode.chat
        ? preciseDisplayLabel
        : localityDisplayLabel;
  }

  bool get hasResolvedAddress {
    return (fullAddress?.trim().isNotEmpty ?? false) ||
        (localityLabel?.trim().isNotEmpty ?? false);
  }

  SharedLocationPickerResult copyWith({
    double? latitude,
    double? longitude,
    String? displayLabel,
    Object? placeId = _unset,
    Object? localityLabel = _unset,
    Object? fullAddress = _unset,
    Object? snapshotPath = _unset,
  }) {
    return SharedLocationPickerResult(
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      displayLabel: displayLabel ?? this.displayLabel,
      placeId: placeId == _unset ? this.placeId : placeId as String?,
      localityLabel: localityLabel == _unset
          ? this.localityLabel
          : localityLabel as String?,
      fullAddress: fullAddress == _unset
          ? this.fullAddress
          : fullAddress as String?,
      snapshotPath: snapshotPath == _unset
          ? this.snapshotPath
          : snapshotPath as String?,
    );
  }

  SharedLocationPickerSeed toSeed() {
    return SharedLocationPickerSeed(
      latitude: latitude,
      longitude: longitude,
      placeId: placeId,
      localityLabel: localityLabel,
      fullAddress: fullAddress,
      displayLabel: displayLabel,
    );
  }

  static const _unset = Object();
}
