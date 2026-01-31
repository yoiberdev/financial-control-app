import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/theme/app_theme.dart';
import 'core/router/app_router.dart';
import 'core/sync/sync_providers.dart';
import 'shared/widgets/offline_banner.dart';

/// Widget principal de la aplicación
class FinancialControlApp extends ConsumerWidget {
  const FinancialControlApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);
    
    // Inicializar el SyncManager (se auto-inicia via provider)
    ref.watch(syncManagerProvider);

    return MaterialApp.router(
      // Configuración básica
      title: 'Control Financiero',
      debugShowCheckedModeBanner: false,

      // Tema
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.system,

      // Router
      routerConfig: router,

      // Builder para mostrar banner offline/sync
      builder: (context, child) {
        return Column(
          children: [
            // Banner de offline y sincronización
            const OfflineBanner(),
            
            // Contenido de la app
            Expanded(child: child ?? const SizedBox.shrink()),
          ],
        );
      },
    );
  }
}
