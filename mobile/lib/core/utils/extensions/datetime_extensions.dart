import 'package:intl/intl.dart';

/// Extensiones para DateTime
extension DateTimeX on DateTime {
  /// Es hoy?
  bool get isToday {
    final now = DateTime.now();
    return year == now.year && month == now.month && day == now.day;
  }

  /// Es ayer?
  bool get isYesterday {
    final yesterday = DateTime.now().subtract(const Duration(days: 1));
    return year == yesterday.year &&
        month == yesterday.month &&
        day == yesterday.day;
  }

  /// Es esta semana?
  bool get isThisWeek {
    final now = DateTime.now();
    final startOfWeek = now.subtract(Duration(days: now.weekday - 1));
    final endOfWeek = startOfWeek.add(const Duration(days: 6));
    return isAfter(startOfWeek.subtract(const Duration(days: 1))) &&
        isBefore(endOfWeek.add(const Duration(days: 1)));
  }

  /// Es este mes?
  bool get isThisMonth {
    final now = DateTime.now();
    return year == now.year && month == now.month;
  }

  /// Inicio del día (00:00:00)
  DateTime get startOfDay => DateTime(year, month, day);

  /// Fin del día (23:59:59)
  DateTime get endOfDay => DateTime(year, month, day, 23, 59, 59);

  /// Inicio del mes
  DateTime get startOfMonth => DateTime(year, month, 1);

  /// Fin del mes
  DateTime get endOfMonth => DateTime(year, month + 1, 0);

  /// Inicio del año
  DateTime get startOfYear => DateTime(year, 1, 1);

  /// Fin del año
  DateTime get endOfYear => DateTime(year, 12, 31);

  /// Formato relativo (Hoy, Ayer, o fecha)
  String get relativeFormat {
    if (isToday) return 'Hoy';
    if (isYesterday) return 'Ayer';
    if (isThisWeek) return DateFormat('EEEE', 'es').format(this);
    if (isThisMonth) return DateFormat('d MMM', 'es').format(this);
    return DateFormat('d MMM yyyy', 'es').format(this);
  }

  /// Formato de hora
  String get timeFormat => DateFormat('HH:mm').format(this);

  /// Formato corto: "12 Ene"
  String get shortFormat => DateFormat('d MMM', 'es').format(this);

  /// Formato completo: "12 de Enero de 2024"
  String get fullFormat => DateFormat('d \'de\' MMMM \'de\' yyyy', 'es').format(this);

  /// Formato mes y año: "Enero 2024"
  String get monthYearFormat {
    final formatted = DateFormat('MMMM yyyy', 'es').format(this);
    return formatted[0].toUpperCase() + formatted.substring(1);
  }

  /// Formato ISO para API
  String get isoFormat => toIso8601String();

  /// Días hasta esta fecha desde hoy
  int get daysFromNow {
    final now = DateTime.now().startOfDay;
    final target = startOfDay;
    return target.difference(now).inDays;
  }

  /// Texto de días restantes
  String get daysRemainingText {
    final days = daysFromNow;
    if (days < 0) return 'Hace ${-days} días';
    if (days == 0) return 'Hoy';
    if (days == 1) return 'Mañana';
    if (days < 7) return 'En $days días';
    if (days < 30) return 'En ${(days / 7).floor()} semanas';
    if (days < 365) return 'En ${(days / 30).floor()} meses';
    return 'En ${(days / 365).floor()} años';
  }
}

/// Clase helper para rangos de fecha
class DateRange {
  final DateTime start;
  final DateTime end;

  const DateRange({required this.start, required this.end});

  /// Rango para hoy
  factory DateRange.today() {
    final now = DateTime.now();
    return DateRange(start: now.startOfDay, end: now.endOfDay);
  }

  /// Rango para esta semana
  factory DateRange.thisWeek() {
    final now = DateTime.now();
    final startOfWeek = now.subtract(Duration(days: now.weekday - 1));
    final endOfWeek = startOfWeek.add(const Duration(days: 6));
    return DateRange(
      start: startOfWeek.startOfDay,
      end: endOfWeek.endOfDay,
    );
  }

  /// Rango para este mes
  factory DateRange.thisMonth() {
    final now = DateTime.now();
    return DateRange(
      start: now.startOfMonth,
      end: now.endOfMonth.endOfDay,
    );
  }

  /// Rango para este año
  factory DateRange.thisYear() {
    final now = DateTime.now();
    return DateRange(
      start: now.startOfYear,
      end: now.endOfYear.endOfDay,
    );
  }

  /// Rango para un mes específico
  factory DateRange.forMonth(int year, int month) {
    final start = DateTime(year, month, 1);
    final end = DateTime(year, month + 1, 0);
    return DateRange(start: start, end: end.endOfDay);
  }

  /// Días en el rango
  int get days => end.difference(start).inDays + 1;

  /// Contiene una fecha?
  bool contains(DateTime date) {
    return date.isAfter(start.subtract(const Duration(seconds: 1))) &&
        date.isBefore(end.add(const Duration(seconds: 1)));
  }
}

/// Tipo de rango de fecha para filtros
enum DateRangeType {
  today,
  week,
  month,
  year,
  custom,
}

extension DateRangeTypeX on DateRangeType {
  String get label => switch (this) {
        DateRangeType.today => 'Hoy',
        DateRangeType.week => 'Semana',
        DateRangeType.month => 'Mes',
        DateRangeType.year => 'Año',
        DateRangeType.custom => 'Personalizado',
      };

  DateRange toDateRange() => switch (this) {
        DateRangeType.today => DateRange.today(),
        DateRangeType.week => DateRange.thisWeek(),
        DateRangeType.month => DateRange.thisMonth(),
        DateRangeType.year => DateRange.thisYear(),
        DateRangeType.custom => DateRange.thisMonth(), // Default
      };
}
