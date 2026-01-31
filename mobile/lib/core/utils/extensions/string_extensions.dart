/// Extensiones para String
extension StringX on String {
  /// Primera letra mayúscula
  String get capitalize {
    if (isEmpty) return this;
    return '${this[0].toUpperCase()}${substring(1).toLowerCase()}';
  }

  /// Cada palabra con mayúscula inicial
  String get titleCase {
    if (isEmpty) return this;
    return split(' ').map((word) => word.capitalize).join(' ');
  }

  /// Es email válido?
  bool get isValidEmail {
    final regex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    return regex.hasMatch(this);
  }

  /// Es número válido?
  bool get isNumeric {
    final regex = RegExp(r'^-?[0-9]+\.?[0-9]*$');
    return regex.hasMatch(this);
  }

  /// Truncar con ellipsis
  String truncate(int maxLength, {String suffix = '...'}) {
    if (length <= maxLength) return this;
    return '${substring(0, maxLength - suffix.length)}$suffix';
  }

  /// Remover espacios extras
  String get trimAll => replaceAll(RegExp(r'\s+'), ' ').trim();

  /// Es vacío o solo espacios?
  bool get isBlank => trim().isEmpty;

  /// No es vacío ni solo espacios?
  bool get isNotBlank => !isBlank;

  /// Convertir a int o null
  int? toIntOrNull() => int.tryParse(this);

  /// Convertir a double o null
  double? toDoubleOrNull() => double.tryParse(this);

  /// Convertir a DateTime o null
  DateTime? toDateTimeOrNull() => DateTime.tryParse(this);

  /// Iniciales (ej: "Juan Perez" -> "JP")
  String get initials {
    if (isEmpty) return '';
    final words = trim().split(' ').where((w) => w.isNotEmpty).toList();
    if (words.isEmpty) return '';
    if (words.length == 1) return words[0][0].toUpperCase();
    return '${words[0][0]}${words[words.length - 1][0]}'.toUpperCase();
  }

  /// Convertir hex color a int
  int? toColorInt() {
    final hex = replaceAll('#', '');
    if (hex.length == 6) {
      return int.tryParse('FF$hex', radix: 16);
    }
    if (hex.length == 8) {
      return int.tryParse(hex, radix: 16);
    }
    return null;
  }
}

/// Extensiones para String nullable
extension NullableStringX on String? {
  /// Es null o vacío?
  bool get isNullOrEmpty => this == null || this!.isEmpty;

  /// Es null, vacío o solo espacios?
  bool get isNullOrBlank => this == null || this!.isBlank;

  /// Valor o default
  String orDefault([String defaultValue = '']) => this ?? defaultValue;
}
