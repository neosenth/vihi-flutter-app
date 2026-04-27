enum LocalizedContentDisplayMode {
  translated,
  original;

  bool get showOriginal => this == LocalizedContentDisplayMode.original;

  String get storageValue {
    return switch (this) {
      LocalizedContentDisplayMode.translated => 'translated',
      LocalizedContentDisplayMode.original => 'original',
    };
  }

  static LocalizedContentDisplayMode fromStorageValue(String? value) {
    return switch (value?.trim().toLowerCase()) {
      'original' => LocalizedContentDisplayMode.original,
      _ => LocalizedContentDisplayMode.translated,
    };
  }
}
