import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/caja_model.dart';
import '../providers/caja_provider.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../dashboard/presentation/providers/sucursal_provider.dart';

class CajasScreen extends ConsumerStatefulWidget {
  const CajasScreen({super.key});

  @override
  ConsumerState<CajasScreen> createState() => _CajasScreenState();
}

class _CajasScreenState extends ConsumerState<CajasScreen> {
  @override
  void initState() {
    super.initState();
    // Cargar cajas al iniciar, usando la sucursal seleccionada
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final sucursal = ref.read(sucursalProvider).sucursalActual;
      if (sucursal != null) {
        ref.read(cajaProvider.notifier).cargarCajasPorSucursal(sucursal.id);
      }
    });
  }

  // Diálogo para Crear/Editar
  void _showCajaForm(BuildContext context, {Caja? caja}) {
    final isEdit = caja != null;
    final numCtrl = TextEditingController(text: caja?.numeroCaja ?? '');
    final descCtrl = TextEditingController(text: caja?.descripcion ?? '');
    final formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(isEdit ? 'Editar Caja' : 'Nueva Caja'),
        content: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: numCtrl,
                decoration: const InputDecoration(labelText: 'Número de Caja'),
                validator: (v) => v!.isEmpty ? 'Requerido' : null,
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: descCtrl,
                decoration: const InputDecoration(labelText: 'Descripción'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancelar')),
          FilledButton(
            onPressed: () async {
              if (formKey.currentState!.validate()) {
                final sucursal = ref.read(sucursalProvider).sucursalActual;
                if (sucursal == null) return;

                Navigator.pop(ctx);
                try {
                  if (isEdit) {
                    await ref.read(cajaProvider.notifier).editarCaja(
                      caja.id, numCtrl.text, descCtrl.text, sucursal.id, caja.activo
                    );
                  } else {
                    await ref.read(cajaProvider.notifier).crearCaja(
                      numCtrl.text, descCtrl.text, sucursal.id
                    );
                  }
                } catch (e) {
                  if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
                }
              }
            },
            child: const Text('Guardar'),
          )
        ],
      ),
    );
  }

  // Diálogo para ABRIR CAJA
  void _showAperturaDialog(BuildContext context, Caja caja) {
    final montoCtrl = TextEditingController();
    
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Abrir ${caja.numeroCaja}'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Ingrese el monto inicial de efectivo en caja:'),
            const SizedBox(height: 20),
            TextField(
              controller: montoCtrl,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,2}'))],
              decoration: const InputDecoration(
                labelText: 'Monto Inicial',
                prefixText: '\$ ',
                border: OutlineInputBorder(),
              ),
              autofocus: true,
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancelar')),
          FilledButton(
            onPressed: () async {
              final monto = double.tryParse(montoCtrl.text) ?? 0.0;
              final usuario = ref.read(authProvider).usuario;
              
              if (usuario != null) {
                Navigator.pop(ctx);
                // Primero seleccionamos la caja en el provider
                await ref.read(cajaProvider.notifier).seleccionarCaja(caja);
                // Luego ejecutamos la apertura
                await ref.read(cajaProvider.notifier).abrirCaja(usuario.id, monto);
              }
            },
            child: const Text('ABRIR TURNO'),
          )
        ],
      ),
    );
  }

  Color _getCardColor(Caja caja, BuildContext context) {
    if (!caja.activo) return Colors.grey.shade200; // Inactiva
    if (caja.abierta) return Colors.green.shade100; // Abierta (Verde claro)
    return Colors.red.shade100; // Cerrada (Rojo claro)
  }

  // Helper para el color del icono/texto
  Color _getContentColor(Caja caja) {
    if (!caja.activo) return Colors.grey;
    if (caja.abierta) return Colors.green.shade900;
    return Colors.red.shade900;
  }

  @override
  Widget build(BuildContext context) {
    final cajaState = ref.watch(cajaProvider);
    final usuario = ref.watch(authProvider).usuario;
    final isAdmin = usuario?.rol == 'ADMIN';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Selección de Caja'),
        actions: [
          if (isAdmin)
            FilledButton.icon(
              icon: const Icon(Icons.add),
              label: const Text('Nueva Caja'),
              onPressed: () => _showCajaForm(context),
            ),
          const SizedBox(width: 16),
        ],
      ),
      body: cajaState.isLoading && cajaState.cajas.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : cajaState.cajas.isEmpty
              ? const Center(child: Text("No hay cajas en esta sucursal."))
              : GridView.builder(
                  padding: const EdgeInsets.all(20),
                  gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 350, // Un poco más ancho para que quepa info
                    childAspectRatio: 3 / 2.2,
                    crossAxisSpacing: 20,
                    mainAxisSpacing: 20,
                  ),
                  itemCount: cajaState.cajas.length,
                  itemBuilder: (context, index) {
                    final caja = cajaState.cajas[index];
                    final contentColor = _getContentColor(caja);
                    
                    return Card(
                      elevation: 4,
                      // APLICAMOS EL COLOR SOLICITADO
                      color: _getCardColor(caja, context),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            // Encabezado (Estado)
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Icon(Icons.point_of_sale, size: 40, color: contentColor),
                                Chip(
                                  // Etiqueta dinámica
                                  label: Text(
                                    !caja.activo ? 'Inactiva' : (caja.abierta ? 'ABIERTA' : 'CERRADA'),
                                    style: TextStyle(
                                      color: contentColor, 
                                      fontWeight: FontWeight.bold
                                    ),
                                  ),
                                  backgroundColor: Colors.white.withOpacity(0.5),
                                ),
                              ],
                            ),
                            
                            // Info Principal
                            Column(
                              children: [
                                Text(
                                  caja.numeroCaja, 
                                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                    color: contentColor,
                                    fontWeight: FontWeight.bold
                                  )
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  caja.descripcion,
                                  style: Theme.of(context).textTheme.bodySmall?.copyWith(color: contentColor),
                                  textAlign: TextAlign.center,
                                ),
                              ],
                            ),

                            // Acciones
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                              children: [
                                // BOTÓN DE ACCIÓN PRINCIPAL (Abrir/Entrar)
                                FilledButton(
                                  style: FilledButton.styleFrom(
                                    // Cambia el color del botón según el estado
                                    backgroundColor: caja.abierta ? Colors.white : (caja.activo ? Colors.red : Colors.grey),
                                    foregroundColor: caja.abierta ? Colors.green : Colors.white,
                                  ),
                                  onPressed: caja.activo ? () async {
                                    if (caja.abierta) {
                                      // Si YA está abierta (backend dice true), entramos directo
                                      await ref.read(cajaProvider.notifier).seleccionarCaja(caja);
                                    } else {
                                      // Si está cerrada, mostramos diálogo de apertura
                                      if (context.mounted) _showAperturaDialog(context, caja);
                                    }
                                  } : null,
                                  child: Text(caja.abierta ? 'INGRESAR' : 'ABRIR'),
                                ),

                                // Acciones Admin
                                if (isAdmin) ...[
                                  IconButton(
                                    icon: Icon(Icons.edit, color: contentColor.withOpacity(0.7)),
                                    tooltip: 'Editar',
                                    onPressed: () => _showCajaForm(context, caja: caja),
                                  ),
                                  IconButton(
                                    icon: Icon(Icons.delete, color: contentColor.withOpacity(0.7)),
                                    tooltip: 'Eliminar',
                                    onPressed: () {
                                      final sucursal = ref.read(sucursalProvider).sucursalActual;
                                      if (sucursal != null) {
                                        ref.read(cajaProvider.notifier).eliminarCaja(caja.id, sucursal.id);
                                      }
                                    },
                                  ),
                                ]
                              ],
                            )
                          ],
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}