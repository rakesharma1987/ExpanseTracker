import 'package:intl/intl.dart';

class DateHelper {
  DateHelper._();

  static final DateFormat dayMonthYear = DateFormat('dd MMM yyyy');
  static final DateFormat dayMonth = DateFormat('dd MMM');
  static final DateFormat monthYear = DateFormat('MMMM yyyy');
  static final DateFormat monthShortYear = DateFormat('MMM yyyy');
  static final DateFormat time = DateFormat('hh:mm a');
  static final DateFormat isoDate = DateFormat('yyyy-MM-dd');

  static DateTime startOfDay(DateTime d) => DateTime(d.year, d.month, d.day);

  static DateTime endOfDay(DateTime d) =>
      DateTime(d.year, d.month, d.day, 23, 59, 59, 999);

  static DateTime startOfMonth(DateTime d) => DateTime(d.year, d.month, 1);

  static DateTime endOfMonth(DateTime d) =>
      DateTime(d.year, d.month + 1, 0, 23, 59, 59, 999);

  static bool isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  static String relativeLabel(DateTime date) {
    final now = DateTime.now();
    if (isSameDay(date, now)) return 'Today';
    if (isSameDay(date, now.subtract(const Duration(days: 1)))) {
      return 'Yesterday';
    }
    return dayMonthYear.format(date);
  }

  /// List of the last [count] months as DateTime (1st of month), oldest first.
  static List<DateTime> lastMonths(int count, {DateTime? from}) {
    final base = from ?? DateTime.now();
    return List.generate(count, (i) {
      final monthsAgo = count - 1 - i;
      return DateTime(base.year, base.month - monthsAgo, 1);
    });
  }

  static DateTime addMonthsSafe(DateTime date, int months) {
    final totalMonths = date.month - 1 + months;
    final year = date.year + totalMonths ~/ 12;
    final month = totalMonths % 12 + 1;
    final lastDayOfNewMonth = DateTime(year, month + 1, 0).day;
    final day = date.day > lastDayOfNewMonth ? lastDayOfNewMonth : date.day;
    return DateTime(year, month, day, date.hour, date.minute);
  }
}
