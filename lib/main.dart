import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:window_manager/window_manager.dart';

import 'config/theme/app_theme.dart';
import 'features/auth/presentation/providers/auth_provider.dart';
import 'features/dashboard/presentation/providers/sucursal_provider.dart';
import 'core/utils/loader_controller.dart';
import 'config/routes/app_router.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await windowManager.ensureInitialized();

  WindowOptions windowOptions = const WindowOptions(
    size: Size(1280, 720),
    center: true,
    title: 'Beauty System POS',
    minimumSize: Size(800, 600),
  );

  windowManager.waitUntilReadyToShow(windowOptions, () async {
    await windowManager.show();
    await windowManager.focus();
  });

  runApp(const ProviderScope(child: MyApp()));
}

class MyApp extends ConsumerWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // 1. Escuchar Auth para Inicializar o Limpiar
    ref.listen(authProvider, (prev, next) {
      if (next.isAuthenticated && next.usuario != null) {
        ref.read(sucursalProvider.notifier).inicializar(next.usuario!);
      } else if (!next.isAuthenticated) {
        ref.read(sucursalProvider.notifier).limpiar();
      }
    });

    final router = ref.watch(appRouterProvider);

    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      title: 'Beauty POS',
      theme: AppTheme(palette: AppPalette.blueOcean).getTheme(),
      routerConfig: router,
      // AGREGAR ESTO:
      builder: (context, child) {
        return Stack(
          children: [
            // La App normal
            child!,
            
            // El Overlay de Carga
            ValueListenableBuilder<bool>(
              valueListenable: LoaderController().isLoading,
              builder: (context, isLoading, _) {
                if (!isLoading) return const SizedBox.shrink();
                
                return Container(
                  color: Colors.black.withOpacity(0.5), // Fondo semitransparente
                  child: const Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CircularProgressIndicator(color: Colors.white),
                        SizedBox(height: 20),
                        Text(
                          "CARGANDO...",
                          style: TextStyle(
                            color: Colors.white, 
                            fontSize: 16, 
                            fontWeight: FontWeight.bold,
                            decoration: TextDecoration.none // Para quitar subrayado feo
                          ),
                        )
                      ],
                    ),
                  ),
                );
              },
            ),
          ],
        );
      },
    );
  }
}