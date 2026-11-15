// admin_screen.dart
// -----------------------------------------------------------
// Pantalla del administrador:
//   - Lista TODOS los reportes con su estado.
//   - Permite cambiar el estado (Pendiente, En revisión, Resuelto).
//   - Permite ver el PDF y mandarlo a imprimir.
// -----------------------------------------------------------

import 'package:flutter/material.dart';

import '../models/reporte.dart';
import '../services/api_service.dart';
import '../widgets/estado_chip.dart';
import 'detalle_reporte_screen.dart';
import 'pdf_screen.dart';

class AdminScreen extends StatefulWidget {
  const AdminScreen({super.key});

  @override
  State<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends State<AdminScreen> {
  List<Reporte> _reportes = [];
  bool _cargando = true;
  String? _error;
  int? _actualizandoId; // ID del reporte cuyo estado se está cambiando

  @override
  void initState() {
    super.initState();
    _cargarReportes();
  }

  // Muestra un mensaje en la parte inferior
  void _mostrarMensaje(String texto, {bool esError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(texto),
        backgroundColor: esError ? Colors.red : null,
      ),
    );
  }

  // Pide todos los reportes al backend
  Future<void> _cargarReportes() async {
    setState(() {
      _cargando = true;
      _error = null;
    });
    try {
      final reportes = await ApiService.obtenerReportes();
      setState(() => _reportes = reportes);
    } catch (e) {
      final mensaje = e.toString().replaceFirst('Exception: ', '');
      setState(() => _error = mensaje);
      if (mounted) _mostrarMensaje(mensaje, esError: true);
    } finally {
      if (mounted) setState(() => _cargando = false);
    }
  }

  // Cambia el estado de un reporte y actualiza la lista
  Future<void> _cambiarEstado(Reporte reporte, String nuevoEstado) async {
    if (reporte.estado == nuevoEstado) return;

    setState(() => _actualizandoId = reporte.id);
    try {
      final actualizado = await ApiService.cambiarEstado(reporte.id, nuevoEstado);
      setState(() {
        final indice = _reportes.indexWhere((r) => r.id == reporte.id);
        if (indice != -1) _reportes[indice] = actualizado;
      });
      _mostrarMensaje('Reporte #${reporte.id} ahora está "$nuevoEstado"');
    } catch (e) {
      _mostrarMensaje(e.toString().replaceFirst('Exception: ', ''), esError: true);
    } finally {
      if (mounted) setState(() => _actualizandoId = null);
    }
  }

  void _verPdf(Reporte reporte) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => PdfScreen(reporteId: reporte.id)),
    );
  }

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
        title: const Text('Administrador'),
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
    if (_cargando && _reportes.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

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
            _error ?? 'No hay reportes registrados.',
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 16),
          ),
        ],
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(8),
      itemCount: _reportes.length,
      itemBuilder: (context, index) => _tarjetaReporte(_reportes[index]),
    );
  }

  // Tarjeta de cada reporte con sus acciones
  Widget _tarjetaReporte(Reporte reporte) {
    final actualizando = _actualizandoId == reporte.id;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Encabezado: folio, área y estado
            InkWell(
              onTap: () => _abrirDetalle(reporte),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '#${reporte.id} · ${reporte.area}',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          reporte.descripcion,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          reporte.fechaFormateada,
                          style: const TextStyle(color: Colors.grey),
                        ),
                      ],
                    ),
                  ),
                  EstadoChip(estado: reporte.estado),
                ],
              ),
            ),
            const Divider(),
            // Acciones: cambiar estado, ver PDF, imprimir
            Row(
              children: [
                // Menú para cambiar el estado
                actualizando
                    ? const Padding(
                        padding: EdgeInsets.all(12),
                        child: SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                      )
                    : PopupMenuButton<String>(
                        tooltip: 'Cambiar estado',
                        onSelected: (estado) => _cambiarEstado(reporte, estado),
                        itemBuilder: (_) => estadosDisponibles
                            .map(
                              (estado) => PopupMenuItem(
                                value: estado,
                                child: Row(
                                  children: [
                                    Icon(
                                      estado == reporte.estado
                                          ? Icons.radio_button_checked
                                          : Icons.radio_button_unchecked,
                                      size: 20,
                                    ),
                                    const SizedBox(width: 8),
                                    Text(estado),
                                  ],
                                ),
                              ),
                            )
                            .toList(),
                        child: const Padding(
                          padding: EdgeInsets.all(8),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.edit),
                              SizedBox(width: 4),
                              Text('Estado'),
                            ],
                          ),
                        ),
                      ),
                const Spacer(),
                TextButton.icon(
                  onPressed: () => _verPdf(reporte),
                  icon: const Icon(Icons.picture_as_pdf),
                  label: const Text('Ver PDF'),
                ),
                IconButton(
                  tooltip: 'Imprimir',
                  onPressed: () => imprimirReportePdf(context, reporte.id),
                  icon: const Icon(Icons.print),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

