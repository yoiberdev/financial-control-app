import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'app.dart';
import 'core/storage/hive/hive_init.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Configurar orientación (solo portrait)
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // Inicializar localización para formato de fechas en español
  await initializeDateFormatting('es', null);

  // Inicializar Hive (storage local)
  await HiveInit.init();
  await HiveInit.openBoxes();

  // Ejecutar app con Riverpod
  runApp(
    const ProviderScope(
      child: FinancialControlApp(),
    ),
  );
}
