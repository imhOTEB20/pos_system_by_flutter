import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../providers/sucursal_provider.dart';
import '../../domain/sucursal_model.dart';

class BranchSelectionScreen extends ConsumerWidget {
  const BranchSelectionScreen({super.key});

  // DIÁLOGO REUTILIZABLE (Crear / Editar)
  void _mostrarDialogoFormulario(BuildContext context, WidgetRef ref, {Sucursal? sucursalEditar}) {
    final esEdicion = sucursalEditar != null;
    
    final nombreCtrl = TextEditingController(text: sucursalEditar?.nombre ?? '');
    final direccionCtrl = TextEditingController(text: sucursalEditar?.direccion ?? '');
    final telefonoCtrl = TextEditingController(text: sucursalEditar?.telefono ?? '');
    final emailCtrl = TextEditingController(text: sucursalEditar?.email ?? '');
    
    final formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        title: Row(
          children: [
            Icon(esEdicion ? Icons.edit : Icons.store, color: Colors.blueAccent),
            const SizedBox(width: 10),
            Text(esEdicion ? 'Editar Sucursal' : 'Nueva Sucursal'),
          ],
        ),
        content: Form(
          key: formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (!esEdicion)
                  const Padding(
                    padding: EdgeInsets.only(bottom: 20),
                    child: Text('Se creará automáticamente la "Caja Principal".', style: TextStyle(fontSize: 12, color: Colors.grey)),
                  ),
                
                TextFormField(
                  controller: nombreCtrl, 
                  decoration: const InputDecoration(labelText: 'Nombre Sucursal *', border: OutlineInputBorder(), prefixIcon: Icon(Icons.business)),
                  validator: (v) => v!.isEmpty ? 'Requerido' : null,
                ),
                const SizedBox(height: 15),
                TextField(controller: direccionCtrl, decoration: const InputDecoration(labelText: 'Dirección', border: OutlineInputBorder(), prefixIcon: Icon(Icons.map))),
                const SizedBox(height: 15),
                TextField(controller: telefonoCtrl, keyboardType: TextInputType.phone, decoration: const InputDecoration(labelText: 'Teléfono', border: OutlineInputBorder(), prefixIcon: Icon(Icons.phone))),
                const SizedBox(height: 15),
                TextField(controller: emailCtrl, keyboardType: TextInputType.emailAddress, decoration: const InputDecoration(labelText: 'Email', border: OutlineInputBorder(), prefixIcon: Icon(Icons.email))),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancelar')),
          FilledButton(
            onPressed: () async {
              if (formKey.currentState!.validate()) {
                Navigator.pop(ctx);
                try {
                  if (esEdicion) {
                    // Lógica de Edición
                    final editada = Sucursal(
                      id: sucursalEditar.id,
                      nombre: nombreCtrl.text,
                      direccion: direccionCtrl.text,
                      telefono: telefonoCtrl.text,
                      email: emailCtrl.text,
                      activo: sucursalEditar.activo, // Mantiene estado
                    );
                    await ref.read(sucursalProvider.notifier).editarSucursal(editada);
                  } else {
                    // Lógica de Creación
                    await ref.read(sucursalProvider.notifier).crearNueva(
                      nombreCtrl.text, direccionCtrl.text, telefonoCtrl.text, emailCtrl.text
                    );
                  }
                } catch (e) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red));
                  }
                }
              }
            },
            child: Text(esEdicion ? 'Guardar Cambios' : 'Crear'),
          )
        ],
      ),
    );
  }

  // ... _confirmarEliminar (igual que antes) ...
  void _confirmarEliminar(BuildContext context, WidgetRef ref, Sucursal sucursal) {
     // ... (tu código existente de eliminar)
      showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('¿Eliminar ${sucursal.nombre}?'),
        content: const Text('CUIDADO: Esto borrará la sucursal. Para recuperarla, contacta al administrador del sistema.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancelar')),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              ref.read(sucursalProvider.notifier).eliminarSucursal(sucursal.id);
            },
            child: const Text('ELIMINAR', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sucursalState = ref.watch(sucursalProvider);
    final listaMostrar = sucursalState.listaFiltrada;
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('Administración de Sucursales'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.add_business),
            tooltip: 'Crear Nueva Sucursal',
            onPressed: () => _mostrarDialogoFormulario(context, ref), // Usamos la nueva función
          ),
          const SizedBox(width: 16),
        ],
      ),
      body: Column(
        children: [
          // Filtro Activos
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                FilterChip(
                  label: const Text('Ver solo activos'),
                  selected: sucursalState.mostrarSoloActivos,
                  onSelected: (bool value) => ref.read(sucursalProvider.notifier).toggleFiltroActivos(value),
                  checkmarkColor: Colors.white,
                ),
              ],
            ),
          ),
          
          Expanded(
            child: sucursalState.isLoading
              ? const Center(child: CircularProgressIndicator()) // El overlay global tapa esto, pero por si acaso
              : listaMostrar.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.domain_disabled, size: 80, color: Colors.grey), 
                          const SizedBox(height: 20),
                          Text(sucursalState.sucursales.isEmpty ? 'No hay sucursales.' : 'No hay sucursales activas.'),
                          const SizedBox(height: 20),
                          FilledButton.icon(
                            icon: const Icon(Icons.add),
                            label: const Text('Crear Primera Sucursal'),
                            onPressed: () => _mostrarDialogoFormulario(context, ref),
                          ),
                        ],
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
                      itemCount: listaMostrar.length,
                      itemBuilder: (context, index) {
                        final sucursal = listaMostrar[index];
                        final esActiva = sucursal.activo;

                        return Card(
                          margin: const EdgeInsets.only(bottom: 12),
                          color: esActiva ? null : Theme.of(context).colorScheme.surfaceContainerHighest.withOpacity(0.5),
                          child: ListTile(
                            contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                            leading: CircleAvatar(
                              backgroundColor: esActiva ? Theme.of(context).colorScheme.primaryContainer : Colors.grey,
                              child: Text(sucursal.nombre.isNotEmpty ? sucursal.nombre[0].toUpperCase() : '?', style: TextStyle(color: esActiva ? Theme.of(context).colorScheme.onPrimaryContainer : Colors.white)),
                            ),
                            title: Text(sucursal.nombre, style: TextStyle(fontWeight: FontWeight.bold, decoration: esActiva ? null : TextDecoration.lineThrough, color: esActiva ? null : Colors.grey)),
                            subtitle: Text(sucursal.direccion),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                // BOTÓN EDITAR (NUEVO)
                                IconButton(
                                  icon: const Icon(Icons.edit, color: Colors.blue),
                                  tooltip: 'Editar Datos',
                                  onPressed: () => _mostrarDialogoFormulario(context, ref, sucursalEditar: sucursal),
                                ),
                                
                                // BOTÓN ESTADO
                                IconButton(
                                  icon: Icon(esActiva ? Icons.check_circle : Icons.unpublished, color: esActiva ? Colors.green : Colors.orange),
                                  tooltip: esActiva ? 'Desactivar' : 'Activar',
                                  onPressed: () => ref.read(sucursalProvider.notifier).cambiarEstado(sucursal),
                                ),
                                
                                // BOTÓN ELIMINAR
                                IconButton(
                                  icon: const Icon(Icons.delete_outline, color: Colors.grey),
                                  onPressed: () => _confirmarEliminar(context, ref, sucursal),
                                ),
                                const SizedBox(width: 8),

                                // BOTÓN SELECCIONAR
                                FilledButton.icon(
                                  icon: const Icon(Icons.login),
                                  label: const Text('Entrar'),
                                  onPressed: esActiva ? () {
                                    ref.read(sucursalProvider.notifier).seleccionarSucursal(sucursal);
                                    context.go('/dashboard'); 
                                  } : null,
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
          ),
        ],
      ),
    );
  }
}