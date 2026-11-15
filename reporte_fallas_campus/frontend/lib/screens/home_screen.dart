// home_screen.dart
// -----------------------------------------------------------
// Pantalla principal (menú) con tres opciones:
//   1. Nuevo reporte
//   2. Mi historial
//   3. Administrador
// -----------------------------------------------------------

import 'package:flutter/material.dart';

import 'admin_screen.dart';
import 'historial_screen.dart';
import 'nuevo_reporte_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  // Abre otra pantalla
  void _abrir(BuildContext context, Widget pantalla) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => pantalla),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Reporte de Fallas del Campus'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Icon(Icons.build_circle, size: 96, color: Colors.indigo),
          const SizedBox(height: 8),
          const Text(
            '¿Viste algo descompuesto en el campus?\n¡Repórtalo!',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 18),
          ),
          const SizedBox(height: 24),
          _OpcionMenu(
            icono: Icons.add_a_photo,
            titulo: 'Nuevo reporte',
            subtitulo: 'Toma una foto y describe la falla',
            onTap: () => _abrir(context, const NuevoReporteScreen()),
          ),
          _OpcionMenu(
            icono: Icons.history,
            titulo: 'Mi historial',
            subtitulo: 'Consulta el estado de tus reportes',
            onTap: () => _abrir(context, const HistorialScreen()),
          ),
          _OpcionMenu(
            icono: Icons.admin_panel_settings,
            titulo: 'Administrador',
            subtitulo: 'Gestiona todos los reportes e imprime PDFs',
            onTap: () => _abrir(context, const AdminScreen()),
          ),
        ],
      ),
    );
  }
}

// Tarjeta reutilizable para cada opción del menú
class _OpcionMenu extends StatelessWidget {
  final IconData icono;
  final String titulo;
  final String subtitulo;
  final VoidCallback onTap;

  const _OpcionMenu({
    required this.icono,
    required this.titulo,
    required this.subtitulo,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: Icon(icono, size: 36, color: Theme.of(context).colorScheme.primary),
        title: Text(titulo, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(subtitulo),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}

