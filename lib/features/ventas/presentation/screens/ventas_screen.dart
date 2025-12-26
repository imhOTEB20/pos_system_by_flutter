import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/services.dart'; // Para el input formatter

import '../../../caja/presentation/providers/caja_provider.dart';
import '../../../caja/presentation/screens/cajas_screen.dart';
import '../../../auth/presentation/providers/auth_provider.dart';

class VentasScreen extends ConsumerStatefulWidget {
  const VentasScreen({super.key});

  @override
  ConsumerState<VentasScreen> createState() => _VentasScreenState();
}

class _VentasScreenState extends ConsumerState<VentasScreen> {

  // DIÁLOGO DE CIERRE DE CAJA
  void _mostrarDialogoCierre(BuildContext context, int idCaja) {
    final montoCtrl = TextEditingController();
    final obsCtrl = TextEditingController();

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.lock_clock, color: Colors.red),
            SizedBox(width: 10),
            Text('Cierre de Caja'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Estás a punto de cerrar el turno. Ingresa el monto final en efectivo encontrado en caja.',
              style: TextStyle(fontSize: 13, color: Colors.grey),
            ),
            const SizedBox(height: 20),
            
            // Campo Monto
            TextField(
              controller: montoCtrl,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,2}'))
              ],
              decoration: const InputDecoration(
                labelText: 'Monto Final (Efectivo) *',
                prefixText: '\$ ',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.money),
              ),
              autofocus: true,
            ),
            const SizedBox(height: 15),

            // Campo Observaciones
            TextField(
              controller: obsCtrl,
              decoration: const InputDecoration(
                labelText: 'Observaciones (Opcional)',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.comment),
              ),
              maxLines: 2,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancelar'),
          ),
          FilledButton.icon(
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            icon: const Icon(Icons.check),
            label: const Text('CERRAR TURNO'),
            onPressed: () async {
              final monto = double.tryParse(montoCtrl.text);
              if (monto == null) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Por favor ingresa un monto válido'))
                );
                return;
              }

              final usuario = ref.read(authProvider).usuario;
              if (usuario != null) {
                Navigator.pop(ctx); // Cerrar diálogo
                try {
                  await ref.read(cajaProvider.notifier).cerrarCaja(
                    usuario.id, 
                    monto, 
                    obsCtrl.text.isEmpty ? 'Cierre de turno' : obsCtrl.text
                  );
                } catch (e) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Error al cerrar: $e'), backgroundColor: Colors.red)
                    );
                  }
                }
              }
            },
          )
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cajaState = ref.watch(cajaProvider);

    // CASO 1: CAJA ABIERTA -> DASHBOARD DE VENTAS
    if (cajaState.cajaSeleccionada != null && cajaState.isCajaAbierta) {
      return Scaffold(
        appBar: AppBar(
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Punto de Venta', style: TextStyle(fontSize: 16)),
              Text(
                'Caja: ${cajaState.cajaSeleccionada!.numeroCaja}', 
                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.normal)
              ),
            ],
          ),
          actions: [
            // BOTÓN DE CIERRE
            Padding(
              padding: const EdgeInsets.only(right: 8.0),
              child: FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: Colors.red.withOpacity(0.1),
                  foregroundColor: Colors.red,
                ),
                icon: const Icon(Icons.logout),
                label: const Text('Cerrar Caja'),
                onPressed: () => _mostrarDialogoCierre(context, cajaState.cajaSeleccionada!.id),
              ),
            )
          ],
        ),
        body: const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.shopping_cart, size: 80, color: Colors.green),
              SizedBox(height: 20),
              Text(
                'CAJA ABIERTA - LISTA PARA VENDER',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              Text('Aquí irá la interfaz de facturación y carrito'),
            ],
          ),
        ),
      );
    }

    // CASO 2: CAJA CERRADA O NO SELECCIONADA -> PANTALLA DE SELECCIÓN
    return const CajasScreen();
  }
}