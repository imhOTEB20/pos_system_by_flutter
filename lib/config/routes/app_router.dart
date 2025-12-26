import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/presentation/providers/auth_provider.dart';
import '../../features/dashboard/presentation/providers/sucursal_provider.dart';
import '../../features/dashboard/presentation/screens/branch_selection_screen.dart';
import '../../features/dashboard/presentation/screens/main_layout_screen.dart';
import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/ventas/presentation/screens/ventas_screen.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  final authNotifier = ValueNotifier<bool>(false);
  final sucursalNotifier = ValueNotifier<SucursalState?>(null);

  ref.listen(authProvider, (_, next) {
    authNotifier.value = next.isAuthenticated;
  });
  
  ref.listen(sucursalProvider, (_, next) {
    sucursalNotifier.value = next;
  });

  return GoRouter(
    initialLocation: '/login',
    debugLogDiagnostics: true,
    refreshListenable: Listenable.merge([authNotifier, sucursalNotifier]),
    
    redirect: (context, state) {
      final authState = ref.read(authProvider);
      final sucursalState = ref.read(sucursalProvider);

      final isLoggedIn = authState.isAuthenticated;
      final hasSucursal = sucursalState.sucursalActual != null;
      final isLoading = sucursalState.isLoading;

      final currentPath = state.uri.toString();
      final isLoginRoute = currentPath == '/login';

      if (!isLoggedIn) return isLoginRoute ? null : '/login';
      if (isLoading) return null;

      if (!hasSucursal) {
        if (currentPath != '/sucursales') {
          return '/sucursales';
        }
        return null;
      }

      if (isLoginRoute) {
        return '/dashboard';
      }

      return null;
    },

    routes: [
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginScreen(),
      ),
      ShellRoute(
        builder: (context, state, child) => MainLayoutScreen(child: child),
        routes: [
          GoRoute(
            path: '/dashboard', 
            builder: (context, state) => const Scaffold(body: Center(child: Text("Dashboard")))
          ),
          
          // --- AQUÍ ESTÁ EL CAMBIO ---
          GoRoute(
            path: '/ventas', 
            builder: (context, state) => const VentasScreen(), // Usamos la pantalla real
          ),
          // ---------------------------

          GoRoute(
            path: '/sucursales', 
            builder: (context, state) => const BranchSelectionScreen()
          ),
          GoRoute(
            path: '/productos', 
            builder: (context, state) => const Scaffold(body: Center(child: Text("Productos")))
          ),
          GoRoute(
            path: '/clientes', 
            builder: (context, state) => const Scaffold(body: Center(child: Text("Clientes")))
          ),
          GoRoute(
            path: '/config', 
            builder: (context, state) => const Scaffold(body: Center(child: Text("Configuración")))
          ),
        ],
      ),
    ],
  );
});