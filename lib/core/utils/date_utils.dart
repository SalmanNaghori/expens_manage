import 'package:expens_manage/core/const/date_format_constants.dart';
import 'package:expens_manage/core/l10n/app_strings.dart';
import 'package:intl/intl.dart';

/// Utilities for UTC date storage, day-boundary calculations, safe parsing,
/// and locale-aware display formatting backed by [DateFormatConstants].
abstract final class AppDateUtils {
  /// Returns the current timestamp in UTC.
  static DateTime nowUtc() => DateTime.now().toUtc();

  /// Ensures [dateTime] is represented in UTC without mutating the source value.
  static DateTime toUtc(DateTime dateTime) =>
      dateTime.isUtc ? dateTime : dateTime.toUtc();

  /// Returns the UTC start of the calendar day (`00:00:00.000Z`) for [dateTime].
  static DateTime startOfDayUtc(DateTime dateTime) {
    final utc = toUtc(dateTime);
    return DateTime.utc(utc.year, utc.month, utc.day);
  }

  /// Returns the UTC end of the calendar day (`23:59:59.999Z`) for [dateTime].
  static DateTime endOfDayUtc(DateTime dateTime) {
    final utc = toUtc(dateTime);
    return DateTime.utc(utc.year, utc.month, utc.day, 23, 59, 59, 999);
  }

  static String? _safeLocale(String? locale) {
    if (locale == null || locale.trim().isEmpty) {
      return null;
    }
    try {
      return DateFormat.localeExists(locale) ? locale : null;
    } catch (_) {
      return null;
    }
  }

  static String _format(DateTime? dateTime, String pattern, {String? locale}) {
    if (dateTime == null) return '';
    return DateFormat(pattern, _safeLocale(locale)).format(dateTime.toLocal());
  }

  /// Formats [dateTime] as a standard transaction date (`dd MMM yyyy`).
  static String formatTransactionDate(DateTime? dateTime, {String? locale}) =>
      _format(dateTime, DateFormatConstants.transactionDate, locale: locale);

  /// Formats [dateTime] into `dd MMM yyyy` display using `intl`, returning `''`
  /// when [dateTime] is `null`.
  static String formatShortDate(DateTime? dateTime, {String? locale}) =>
      _format(dateTime, DateFormatConstants.transactionDate, locale: locale);

  /// Formats [dateTime] into compact numeric short date (`dd/MM/yy`).
  static String formatCompactSlashDate(DateTime? dateTime, {String? locale}) =>
      _format(dateTime, DateFormatConstants.shortDate, locale: locale);

  /// Formats [dateTime] using a long date display (`dd MMMM yyyy`).
  static String formatDate(DateTime? dateTime, {String? locale}) =>
      _format(dateTime, DateFormatConstants.longDate, locale: locale);

  /// Formats [dateTime] using a full weekday date (`EEEE, dd MMMM yyyy`).
  static String formatFullDate(DateTime? dateTime, {String? locale}) =>
      _format(dateTime, DateFormatConstants.fullDate, locale: locale);

  /// Formats [dateTime] into `dd MMM yyyy, hh:mm a` display.
  static String formatDateWithTime(DateTime? dateTime, {String? locale}) =>
      _format(dateTime, DateFormatConstants.dateWithTime, locale: locale);

  /// Alias for [formatDateWithTime] retained for backward compatibility.
  static String formatDateTime(DateTime? dateTime, {String? locale}) =>
      formatDateWithTime(dateTime, locale: locale);

  /// Formats [dateTime] into `hh:mm a` display.
  static String formatTimeOnly(DateTime? dateTime, {String? locale}) =>
      _format(dateTime, DateFormatConstants.timeOnly, locale: locale);

  /// Formats [dateTime] into `MMM yyyy` display (e.g. `Dec 2026`).
  static String formatMonthYear(DateTime? dateTime, {String? locale}) =>
      _format(dateTime, DateFormatConstants.shortMonthYear, locale: locale);

  /// Formats [dateTime] into `MMMM yyyy` display (e.g. `December 2026`).
  static String formatFullMonthYear(DateTime? dateTime, {String? locale}) =>
      _format(dateTime, DateFormatConstants.monthYear, locale: locale);

  /// Formats [dateTime] into `dd MMM` display (e.g. `08 Dec`).
  static String formatDayMonth(DateTime? dateTime, {String? locale}) =>
      _format(dateTime, DateFormatConstants.dayMonth, locale: locale);

  /// Formats [dateTime] as `todayLabel`, `yesterdayLabel`, or a short localized
  /// date. Inject [now] in tests for deterministic results.
  static String formatRelativeDate(
    DateTime? dateTime, {
    DateTime? now,
    String? locale,
    String todayLabel = 'Today',
    String yesterdayLabel = 'Yesterday',
  }) {
    if (dateTime == null) return '';
    final target = dateTime.toLocal();
    final ref = (now ?? DateTime.now()).toLocal();
    final targetDay = DateTime(target.year, target.month, target.day);
    final refDay = DateTime(ref.year, ref.month, ref.day);
    final diffDays = refDay.difference(targetDay).inDays;
    if (diffDays == 0) return todayLabel;
    if (diffDays == 1) return yesterdayLabel;
    return formatShortDate(dateTime, locale: locale);
  }

  /// Formats [dateTime] as `Today, 02:30 PM`, `Yesterday, 05:45 PM`, or `08 Dec 2026, 02:30 PM`.
  static String formatRelativeDateWithTime(
    DateTime? dateTime, {
    DateTime? now,
    String? locale,
    String todayLabel = 'Today',
    String yesterdayLabel = 'Yesterday',
  }) {
    if (dateTime == null) return '';
    final target = dateTime.toLocal();
    final ref = (now ?? DateTime.now()).toLocal();
    final targetDay = DateTime(target.year, target.month, target.day);
    final refDay = DateTime(ref.year, ref.month, ref.day);
    final diffDays = refDay.difference(targetDay).inDays;
    final timeStr = formatTimeOnly(dateTime, locale: locale);
    if (diffDays == 0) return '$todayLabel, $timeStr';
    if (diffDays == 1) return '$yesterdayLabel, $timeStr';
    return formatDateWithTime(dateTime, locale: locale);
  }

  /// Formats [dateTime] in `yyyy-MM-dd` (UTC calendar date) for CSV/XLSX export.
  static String formatIsoDate(DateTime? dateTime) {
    if (dateTime == null) return '';
    return DateFormat(DateFormatConstants.isoDate).format(toUtc(dateTime));
  }

  /// Formats [dateTime] in `yyyyMMdd` (UTC calendar date) for export filenames.
  static String formatCompactFileDate(DateTime? dateTime) {
    if (dateTime == null) return '';
    return DateFormat(
      DateFormatConstants.compactFileDate,
    ).format(toUtc(dateTime));
  }

  /// Safely parses an ISO-8601 date string into UTC, returning `null` if
  /// [raw] is null, blank, or invalid.
  static DateTime? tryParseIsoUtc(String? raw) {
    if (raw == null || raw.trim().isEmpty) return null;
    final parsed = DateTime.tryParse(raw.trim());
    return parsed == null ? null : toUtc(parsed);
  }

  /// Formats a [dateTime] as ISO-8601 UTC string for backup/export payloads.
  static String toIsoUtcString(DateTime dateTime) =>
      toUtc(dateTime).toIso8601String();

  /// Returns a time-of-day greeting (`5–11` morning, `12–16` afternoon,
  /// `17–20` evening, otherwise night).
  static String greeting({DateTime? now}) {
    final hour = (now ?? DateTime.now()).hour;
    if (hour >= 5 && hour <= 11) {
      return AppStrings.greetingMorning;
    }
    if (hour >= 12 && hour <= 16) {
      return AppStrings.greetingAfternoon;
    }
    if (hour >= 17 && hour <= 20) {
      return AppStrings.greetingEvening;
    }
    return AppStrings.greetingNight;
  }
}
