import 'package:flutter_riverpod/flutter_riverpod.dart';

// Provider para la fecha seleccionada (filtro)
final selectedDateProvider = StateProvider<DateTime?>((ref) {
  return DateTime.now();
});

// Provider para controlar modales/sheets abiertos
final categoryManagerOpenProvider = StateProvider<bool>((ref) => false);
final recurringManagerOpenProvider = StateProvider<bool>((ref) => false);
final projectionsOpenProvider = StateProvider<bool>((ref) => false);
