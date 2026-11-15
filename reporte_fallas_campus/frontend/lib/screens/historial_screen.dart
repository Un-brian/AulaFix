
// historial_screen.dart
// -----------------------------------------------------------
// Muestra los reportes que ESTE teléfono ha enviado, con su estado.
// 1. Lee los IDs guardados localmente (HistorialLocalService).
// 2. Pide todos los reportes al backend.
// 3. Muestra solo los que coinciden con esos IDs.
// Se puede deslizar hacia abajo para actualizar.
// -----------------------------------------------------------

import 'package:flutter/material.dart';

import '../models/reporte.dart';
import '../services/api_service.dart';
import '../services/historial_local_service.dart';
import '../widgets/estado_chip.dart';
import 'detalle_reporte_screen.dart';

class HistorialScreen extends StatefulWidget {
  const HistorialScreen({super.key});

  @override
  State<HistorialScreen> createState() => _HistorialScreenState();
}

class _HistorialScreenState extends State<HistorialScreen> {
  List<Reporte> _reportes = [];
  bool _cargando = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _cargarReportes();
  }

  // Carga los reportes del usuario
  Future<void> _cargarReportes() async {
    setState(() {
      _cargando = true;
      _error = null;
    });
    try {
      final misIds = await HistorialLocalService.obtenerIds();
      final todos = await ApiService.obtenerReportes();
      setState(() {
        _reportes = todos.where((r) => misIds.contains(r.id)).toList();
      });
    } catch (e) {
      final mensaje = e.toString().replaceFirst('Exception: ', '');
      setState(() => _error = mensaje);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(mensaje), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) setState(() => _cargando = false);
    }
  }

  // Abre el detalle y al regresar recarga (por si cambió algo)
  Future<void> _abrirDetalle(Reporte reporte) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => DetalleReporteScreen(reporteId: reporte.id),
      ),
    );
    _cargarReportes();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mi historial'),
        actions: [
          IconButton(
            tooltip: 'Actualizar',
            icon: const Icon(Icons.refresh),
            onPressed: _cargando ? null : _cargarReportes,
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _cargarReportes,
        child: _construirContenido(),
      ),
    );
  }

  Widget _construirContenido() {
    // Cargando
    if (_cargando && _reportes.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    // Error o lista vacía (se usa ListView para que funcione "deslizar para actualizar")
    if (_error != null || _reportes.isEmpty) {
      return ListView(
        children: [
          const SizedBox(height: 120),
          Icon(
            _error != null ? Icons.cloud_off : Icons.inbox,
            size: 72,
            color: Colors.grey,
          ),
          const SizedBox(height: 12),
          Text(
            _error ?? 'Aún no has enviado reportes desde este teléfono.',
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 16),
          ),
        ],
      );
    }

    // Lista de reportes
    return ListView.builder(
      padding: const EdgeInsets.all(8),
      itemCount: _reportes.length,
      itemBuilder: (context, index) {
        final reporte = _reportes[index];
        return Card(
          child: ListTile(
            leading: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.network(
                reporte.urlImagen,
                width: 56,
                height: 56,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) =>
                    const Icon(Icons.broken_image, size: 40),
              ),
            ),
            title: Text('#${reporte.id} · ${reporte.area}'),
            subtitle: Text(
              '${reporte.descripcion}\n${reporte.fechaFormateada}',
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            isThreeLine: true,
            trailing: EstadoChip(estado: reporte.estado),
            onTap: () => _abrirDetalle(reporte),
          ),
        );
      },
    );
  }
}
