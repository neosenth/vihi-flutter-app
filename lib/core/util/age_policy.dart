class AgePolicy {
  const AgePolicy._();

  static const int minimumAge = 18;

  static DateTime dateOnly(DateTime value) {
    return DateTime(value.year, value.month, value.day);
  }

  static DateTime adultCutoff({DateTime? now}) {
    final today = dateOnly(now ?? DateTime.now());
    final cutoffYear = today.year - minimumAge;
    final lastDayInCutoffMonth = DateTime(cutoffYear, today.month + 1, 0).day;
    final cutoffDay = today.day.clamp(1, lastDayInCutoffMonth).toInt();
    return DateTime(cutoffYear, today.month, cutoffDay);
  }

  static bool isEligibleDateOfBirth(DateTime dateOfBirth, {DateTime? now}) {
    final birthday = dateOnly(dateOfBirth);
    final today = dateOnly(now ?? DateTime.now());
    if (birthday.isAfter(today)) return false;
    return !birthday.isAfter(adultCutoff(now: today));
  }
}
