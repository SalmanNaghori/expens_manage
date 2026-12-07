import 'package:expens_manage/core/l10n/app_strings.dart';
import 'package:intl/intl.dart';

/// Utilities for UTC date storage, day-boundary calculations, and localized
/// display formatting.
abstract final class AppDateUtils {
  /// Returns the current timestamp in UTC.
  static DateTime nowUtc() => DateTime.now().toUtc();

  /// Ensures [dateTime] is represented in UTC.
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

  /// Formats a UTC or local [dateTime] into `dd MMM yyyy` display using `intl`.
  static String formatShortDate(DateTime dateTime, {String? locale}) {
    final local = dateTime.toLocal();
    return DateFormat('dd MMM yyyy', locale).format(local);
  }

  /// Formats a [dateTime] into `MMM yyyy` display (e.g. `Dec 2026`).
  static String formatMonthYear(DateTime dateTime, {String? locale}) {
    final local = dateTime.toLocal();
    return DateFormat('MMM yyyy', locale).format(local);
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
