import 'package:hive_flutter/hive_flutter.dart';

import 'hive_boxes.dart';

/// Inicialización y configuración de Hive
class HiveInit {
  static bool _initialized = false;

  /// Inicializa Hive y registra adaptadores
  /// Llamar en main() antes de runApp()
  static Future<void> init() async {
    if (_initialized) return;

    // Inicializar Hive para Flutter
    await Hive.initFlutter();

    // Los adaptadores se registrarán cuando se creen los features
    // Esto permite que cada feature registre sus propios adaptadores

    _initialized = true;
  }

  /// Abre las cajas necesarias
  /// Llamar después de registrar adaptadores
  static Future<void> openBoxes() async {
    await Future.wait([
      Hive.openBox<Map<dynamic, dynamic>>(HiveBoxes.syncMetadata),
      Hive.openBox<Map<dynamic, dynamic>>(HiveBoxes.settings),
    ]);
  }

  /// Limpia todos los datos locales
  /// Usar con precaución - borra todo
  static Future<void> clearAll() async {
    for (final boxName in HiveBoxes.all) {
      if (Hive.isBoxOpen(boxName)) {
        await Hive.box(boxName).clear();
      }
    }
  }

  /// Cierra todas las cajas
  static Future<void> closeAll() async {
    await Hive.close();
    _initialized = false;
  }

  /// Elimina una caja específica
  static Future<void> deleteBox(String boxName) async {
    if (Hive.isBoxOpen(boxName)) {
      await Hive.box(boxName).deleteFromDisk();
    } else {
      await Hive.deleteBoxFromDisk(boxName);
    }
  }

  /// Obtiene metadata de sincronización
  static Box<Map<dynamic, dynamic>> get syncMetadataBox =>
      Hive.box<Map<dynamic, dynamic>>(HiveBoxes.syncMetadata);

  /// Obtiene la última fecha de sincronización para una entidad
  static DateTime? getLastSync(String entity) {
    final data = syncMetadataBox.get(entity);
    if (data == null) return null;
    final timestamp = data['lastSync'] as int?;
    if (timestamp == null) return null;
    return DateTime.fromMillisecondsSinceEpoch(timestamp);
  }

  /// Guarda la fecha de sincronización para una entidad
  static Future<void> setLastSync(String entity, DateTime date) async {
    await syncMetadataBox.put(entity, {
      'lastSync': date.millisecondsSinceEpoch,
    });
  }
}
