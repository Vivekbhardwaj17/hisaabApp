import 'package:intl/intl.dart';

class Formatters {
  Formatters._();

  static final _currency = NumberFormat.currency(locale: 'en_IN', symbol: '₹', decimalDigits: 0);
  static final _currencyPrecise = NumberFormat.currency(locale: 'en_IN', symbol: '₹', decimalDigits: 2);
  static final _dayMonth = DateFormat('d MMM');
  static final _dayMonthYear = DateFormat('d MMM yyyy');
  static final _fullDate = DateFormat('EEEE, d MMMM yyyy');
  static final _time = DateFormat('hh:mm a');
  static final _monthYear = DateFormat('MMMM yyyy');
  static final _monthShort = DateFormat('MMM');

  static String currency(num value) => _currency.format(value);

  static String currencyPrecise(num value) => _currencyPrecise.format(value);

  static String dayMonth(DateTime date) => _dayMonth.format(date);

  static String dayMonthYear(DateTime date) => _dayMonthYear.format(date);

  static String fullDate(DateTime date) => _fullDate.format(date);

  static String time(DateTime date) => _time.format(date);

  static String monthYear(DateTime date) => _monthYear.format(date);

  static String monthShort(DateTime date) => _monthShort.format(date);

  static String groupLabel(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final target = DateTime(date.year, date.month, date.day);
    final diff = today.difference(target).inDays;

    if (diff == 0) return 'Today';
    if (diff == 1) return 'Yesterday';
    if (date.year == now.year) return dayMonth(date);
    return dayMonthYear(date);
  }
}
