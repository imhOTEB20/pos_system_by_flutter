import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../auth/presentation/providers/auth_provider.dart';
import '../providers/sucursal_provider.dart';

class MainLayoutScreen extends ConsumerWidget {
  final Widget child;

  const MainLayoutScreen({super.key, required this.child});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Datos del estado
    final authState = ref.watch(authProvider);
    final sucursalState = ref.watch(sucursalProvider);
    
    final usuario = authState.usuario;
    final sucursal = sucursalState.sucursalActual;
    final colorScheme = Theme.of(context).colorScheme;

    // LÓGICA DE BLOQUEO:
    // Si no hay sucursal seleccionada, la app está "bloqueada"
    final bool bloqueado = sucursal == null;
    
    // Solo mostramos la pestaña "Sucursales" si es Admin
    final bool esAdmin = usuario?.rol.toUpperCase().contains('ADMIN') ?? false;

    // Calcular índice actual
    final String location = GoRouterState.of(context).uri.toString();
    final int selectedIndex = _calculateSelectedIndex(location);

    return Scaffold(
      body: Row(
        children: [
          // -----------------------------------------------------------
          // MENÚ LATERAL INTELIGENTE
          // -----------------------------------------------------------
          NavigationRail(
            backgroundColor: colorScheme.surface,
            selectedIndex: selectedIndex,
            // Si está bloqueado, interceptamos el clic
            onDestinationSelected: (int index) {
              if (bloqueado) {
                // Si está bloqueado, SOLO permitimos:
                // Índice 5 (Sucursales) o Salir (que no pasa por aquí)
                if (index == 5) {
                   _onItemTapped(index, context);
                } else {
                  // Feedback visual de que está bloqueado
                  ScaffoldMessenger.of(context).removeCurrentSnackBar();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Debes seleccionar una sucursal primero.'),
                      duration: Duration(seconds: 1),
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                }
              } else {
                // Si NO está bloqueado, navegación normal
                _onItemTapped(index, context);
              }
            },
            labelType: NavigationRailLabelType.all,
            leading: Padding(
              padding: const EdgeInsets.symmetric(vertical: 24),
              child: Column(
                children: [
                  Icon(Icons.point_of_sale, size: 40, color: colorScheme.primary),
                  const SizedBox(height: 4),
                  Text("POS", style: TextStyle(color: colorScheme.primary, fontWeight: FontWeight.bold, fontSize: 10)),
                ],
              ),
            ),
            destinations: [
              // 0. Dashboard
              _buildDestination(Icons.dashboard_outlined, Icons.dashboard, 'Inicio', bloqueado),
              // 1. Ventas
              _buildDestination(Icons.shopping_cart_outlined, Icons.shopping_cart, 'Ventas', bloqueado),
              // 2. Productos
              _buildDestination(Icons.inventory_2_outlined, Icons.inventory_2, 'Productos', bloqueado),
              // 3. Clientes
              _buildDestination(Icons.people_outline, Icons.people, 'Clientes', bloqueado),
              // 4. Config
              _buildDestination(Icons.settings_outlined, Icons.settings, 'Config', bloqueado),
              
              // 5. Sucursales (Solo Admin) - NUNCA SE BLOQUEA
              if (esAdmin)
                 const NavigationRailDestination(
                  icon: Icon(Icons.store_mall_directory_outlined),
                  selectedIcon: Icon(Icons.store_mall_directory),
                  label: Text('Sucursales'),
                ),
            ],
            trailing: Expanded(
              child: Align(
                alignment: Alignment.bottomCenter,
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 20),
                  child: IconButton(
                    icon: const Icon(Icons.logout, color: Colors.redAccent),
                    tooltip: 'Cerrar Sesión',
                    onPressed: () => _confirmarSalida(context, ref),
                  ),
                ),
              ),
            ),
          ),
          
          const VerticalDivider(thickness: 1, width: 1),

          // -----------------------------------------------------------
          // CONTENIDO
          // -----------------------------------------------------------
          Expanded(
            child: Column(
              children: [
                // Barra Superior
                Container(
                  height: 64,
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  decoration: BoxDecoration(
                    color: colorScheme.surface,
                    border: Border(bottom: BorderSide(color: colorScheme.outlineVariant.withOpacity(0.5))),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _getPageTitle(location),
                            style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                          ),
                          // Indicador de estado de sucursal
                          if (sucursal != null)
                            Row(
                              children: [
                                Icon(Icons.store, size: 14, color: colorScheme.secondary),
                                const SizedBox(width: 4),
                                Text(sucursal.nombre, style: Theme.of(context).textTheme.bodySmall?.copyWith(color: colorScheme.secondary)),
                              ],
                            )
                          else
                            Row(
                              children: [
                                Icon(Icons.warning_amber_rounded, size: 14, color: colorScheme.error),
                                const SizedBox(width: 4),
                                Text("Sin sucursal seleccionada", style: TextStyle(color: colorScheme.error, fontSize: 12, fontWeight: FontWeight.bold)),
                              ],
                            ),
                        ],
                      ),
                      // Info Usuario
                      Chip(
                        avatar: CircleAvatar(
                          backgroundColor: colorScheme.primary,
                          child: Text(usuario?.nombre[0].toUpperCase() ?? 'U', style: TextStyle(color: colorScheme.onPrimary)),
                        ),
                        label: Text(usuario?.nombre ?? 'Usuario'),
                        side: BorderSide.none,
                      ),
                    ],
                  ),
                ),
                
                // Aquí se muestra la pantalla (Sucursales, Dashboard, etc.)
                Expanded(child: child),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Método auxiliar para construir ítems que se ven "apagados" si están bloqueados
  NavigationRailDestination _buildDestination(IconData icon, IconData selected, String label, bool disabled) {
    final color = disabled ? Colors.grey.withOpacity(0.3) : null;
    return NavigationRailDestination(
      icon: Icon(icon, color: color),
      selectedIcon: Icon(selected, color: color), // Incluso seleccionado se ve gris si está disabled (aunque no debería poder seleccionarse)
      label: Text(label, style: TextStyle(color: color)),
    );
  }

  void _onItemTapped(int index, BuildContext context) {
    switch (index) {
      case 0: context.go('/dashboard'); break;
      case 1: context.go('/ventas'); break;
      case 2: context.go('/productos'); break;
      case 3: context.go('/clientes'); break;
      case 4: context.go('/config'); break;
      case 5: context.go('/sucursales'); break;
    }
  }

  int _calculateSelectedIndex(String location) {
    if (location.startsWith('/dashboard')) return 0;
    if (location.startsWith('/ventas')) return 1;
    if (location.startsWith('/productos')) return 2;
    if (location.startsWith('/clientes')) return 3;
    if (location.startsWith('/config')) return 4;
    if (location.startsWith('/sucursales')) return 5;
    return 0; // Por defecto Dashboard
  }

  String _getPageTitle(String location) {
    if (location.startsWith('/sucursales')) return 'Gestión de Sucursales';
    if (location.startsWith('/dashboard')) return 'Panel de Control';
    if (location.startsWith('/ventas')) return 'Punto de Venta';
    if (location.startsWith('/productos')) return 'Inventario';
    if (location.startsWith('/clientes')) return 'Clientes';
    if (location.startsWith('/config')) return 'Configuración';
    return 'Beauty System';
  }

  void _confirmarSalida(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Cerrar Sesión'),
        content: const Text('¿Estás seguro que deseas salir?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancelar')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () {
              Navigator.pop(ctx);
              ref.read(authProvider.notifier).logout();
            },
            child: const Text('Salir'),
          ),
        ],
      ),
    );
  }
}