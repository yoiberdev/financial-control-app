import 'package:intl/intl.dart';

class Formatters {
  static final NumberFormat _currencyFormat = NumberFormat.currency(
    locale: 'es_PE',
    symbol: 'S/ ',
    decimalDigits: 2,
  );

  static final DateFormat _dateFormat = DateFormat('dd/MM/yyyy');
  static final DateFormat _monthYearFormat = DateFormat('MMMM yyyy', 'es');
  static final DateFormat _shortDateFormat = DateFormat('dd MMM', 'es');
  static final DateFormat _isoFormat = DateFormat('yyyy-MM-dd');

  static String formatCurrency(double amount) {
    return _currencyFormat.format(amount);
  }

  static String formatDate(DateTime date) {
    return _dateFormat.format(date);
  }

  static String formatMonthYear(DateTime date) {
    final formatted = _monthYearFormat.format(date);
    return formatted[0].toUpperCase() + formatted.substring(1);
  }

  static String formatShortDate(DateTime date) {
    return _shortDateFormat.format(date);
  }

  static String toIsoDate(DateTime date) {
    return _isoFormat.format(date);
  }

  static DateTime parseIsoDate(String date) {
    return DateTime.parse(date);
  }

  static String formatPercentage(double value) {
    return '${value.toStringAsFixed(1)}%';
  }
}
