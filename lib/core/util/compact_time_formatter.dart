import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';

const Duration _compactTimeFutureSkewTolerance = Duration(seconds: 30);

String formatCompactRelativeOrDate(
  DateTime? timestamp, {
  DateTime? now,
  String locale = 'en-IN',
  String nowLabel = 'now',
}) {
  if (timestamp == null || timestamp.millisecondsSinceEpoch <= 0) {
    return nowLabel;
  }

  final localNow = _normalizeToLocal(now ?? DateTime.now());
  final localTimestamp = _normalizeToLocal(timestamp);

  if (localTimestamp.isAfter(localNow.add(_compactTimeFutureSkewTolerance))) {
    return nowLabel;
  }

  final diff = localNow.difference(localTimestamp);
  if (diff.inSeconds < 1) return nowLabel;
  if (diff.inSeconds < 60) return '${diff.inSeconds}s';
  if (diff.inMinutes < 60) return '${diff.inMinutes}m';
  if (diff.inHours < 24) return '${diff.inHours}h';
  if (diff.inDays < 7) return '${diff.inDays}d';

  final intlLocale = _intlLocale(locale);
  if (localTimestamp.year == localNow.year) {
    return DateFormat('MMM d', intlLocale).format(localTimestamp);
  }
  return DateFormat('MMM d, y', intlLocale).format(localTimestamp);
}

String formatCompactRelativeOrDateFromUnixSeconds(
  int unixSeconds, {
  DateTime? now,
  String locale = 'en-IN',
  String nowLabel = 'now',
}) {
  if (unixSeconds <= 0) return nowLabel;
  return formatCompactRelativeOrDate(
    DateTime.fromMillisecondsSinceEpoch(unixSeconds * 1000, isUtc: true),
    now: now,
    locale: locale,
    nowLabel: nowLabel,
  );
}

String formatCompactRelativeOrDateForContext(
  BuildContext context,
  DateTime? timestamp, {
  DateTime? now,
  String nowLabel = 'now',
}) {
  return formatCompactRelativeOrDate(
    timestamp,
    now: now,
    locale: Localizations.localeOf(context).toLanguageTag(),
    nowLabel: nowLabel,
  );
}

String formatCompactRelativeOrDateFromUnixSecondsForContext(
  BuildContext context,
  int unixSeconds, {
  DateTime? now,
  String nowLabel = 'now',
}) {
  return formatCompactRelativeOrDateFromUnixSeconds(
    unixSeconds,
    now: now,
    locale: Localizations.localeOf(context).toLanguageTag(),
    nowLabel: nowLabel,
  );
}

DateTime _normalizeToLocal(DateTime value) {
  return value.isUtc ? value.toLocal() : value;
}

String _intlLocale(String locale) {
  final trimmed = locale.trim();
  if (trimmed.isEmpty) {
    return 'en_IN';
  }
  return trimmed.replaceAll('-', '_');
}
