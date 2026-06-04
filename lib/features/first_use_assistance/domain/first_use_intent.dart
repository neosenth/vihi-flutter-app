enum FirstUseIntent {
  none('none'),
  getHelp('get_help'),
  findWork('find_work'),
  skipped('skipped');

  const FirstUseIntent(this.storageValue);

  final String storageValue;

  static FirstUseIntent fromStorageValue(String? value) {
    for (final intent in FirstUseIntent.values) {
      if (intent.storageValue == value) return intent;
    }
    return FirstUseIntent.none;
  }
}
