import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

class DateTimeUtils {
  DateTimeUtils._();

  static DateTime dateOnly(DateTime date) =>
      DateTime(date.year, date.month, date.day);

  static String toIsoDate(DateTime date) {
    final y = date.year.toString().padLeft(4, '0');
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  static DateTime fromIsoDate(String isoDate) {
    final parts = isoDate.split('-');
    return DateTime(
      int.parse(parts[0]),
      int.parse(parts[1]),
      int.parse(parts[2]),
    );
  }

  static int toMinutes(TimeOfDay time) => time.hour * 60 + time.minute;

  static TimeOfDay fromMinutes(int minutes) =>
      TimeOfDay(hour: (minutes ~/ 60) % 24, minute: minutes % 60);

  static String formatFullDate(DateTime date, String localeCode) {
    return DateFormat('EEEE, d MMMM yyyy', localeCode).format(date);
  }

  static String formatMediumDate(DateTime date, String localeCode) {
    return DateFormat('EEE, d MMM', localeCode).format(date);
  }

  static String formatShortDate(DateTime date, String localeCode) {
    return DateFormat('d MMM', localeCode).format(date);
  }

  static String formatMonthYear(DateTime date, String localeCode) {
    return DateFormat('MMMM yyyy', localeCode).format(date);
  }

  static String formatWeekdayShort(DateTime date, String localeCode) {
    return DateFormat('E', localeCode).format(date);
  }

  static String formatMinutes(int minutes, String localeCode) {
    final dt = DateTime(2026, 1, 1, (minutes ~/ 60) % 24, minutes % 60);
    return DateFormat.jm(localeCode).format(dt);
  }

  /// Returns Monday..Sunday for the week containing [date].
  static List<DateTime> weekDaysFor(DateTime date) {
    final normalized = dateOnly(date);
    final diffFromMonday = normalized.weekday - DateTime.monday;
    final monday = normalized.subtract(Duration(days: diffFromMonday));
    return List<DateTime>.generate(
      7,
      (index) => monday.add(Duration(days: index)),
    );
  }

  static bool isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;
}
