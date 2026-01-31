import 'package:intl/intl.dart';

/// Extensiones para números
extension DoubleX on double {
  /// Formato de moneda: "$1,234.56"
  String toCurrency({String symbol = '\$', int decimals = 2}) {
    final formatter = NumberFormat.currency(
      symbol: symbol,
      decimalDigits: decimals,
    );
    return formatter.format(this);
  }

  /// Formato de moneda compacto: "$1.2K"
  String toCompactCurrency({String symbol = '\$'}) {
    if (abs() >= 1000000) {
      return '$symbol${(this / 1000000).toStringAsFixed(1)}M';
    }
    if (abs() >= 1000) {
      return '$symbol${(this / 1000).toStringAsFixed(1)}K';
    }
    return toCurrency(symbol: symbol);
  }

  /// Formato con signo: "+$100.00" o "-$50.00"
  String toSignedCurrency({String symbol = '\$'}) {
    final sign = this >= 0 ? '+' : '';
    return '$sign${toCurrency(symbol: symbol)}';
  }

  /// Formato de porcentaje: "75.5%"
  String toPercent({int decimals = 1}) {
    return '${toStringAsFixed(decimals)}%';
  }

  /// Redondear a N decimales
  double roundTo(int decimals) {
    final mod = 10.0 * decimals;
    return (this * mod).round() / mod;
  }

  /// Es positivo?
  bool get isPositive => this > 0;

  /// Es negativo?
  bool get isNegative => this < 0;

  /// Es cero?
  bool get isZero => this == 0;

  /// Valor absoluto
  double get absoluteValue => abs();

  /// Limitar entre min y max
  double clampBetween(double min, double max) => clamp(min, max).toDouble();
}

extension IntX on int {
  /// Formato con separador de miles: "1,234"
  String get formatted {
    final formatter = NumberFormat('#,###');
    return formatter.format(this);
  }

  /// Duración en días
  Duration get days => Duration(days: this);

  /// Duración en horas
  Duration get hours => Duration(hours: this);

  /// Duración en minutos
  Duration get minutes => Duration(minutes: this);

  /// Duración en segundos
  Duration get seconds => Duration(seconds: this);

  /// Es par?
  bool get isEven => this % 2 == 0;

  /// Es impar?
  bool get isOdd => this % 2 != 0;

  /// Convertir a moneda (centavos a dólares)
  double get toDollars => this / 100;
}

/// Extensiones para num (aplica a int y double)
extension NumX on num {
  /// Porcentaje de otro número
  double percentOf(num total) {
    if (total == 0) return 0;
    return (this / total) * 100;
  }

  /// Es mayor que cero?
  bool get isPositiveAmount => this > 0;

  /// Es menor que cero?
  bool get isNegativeAmount => this < 0;
}
