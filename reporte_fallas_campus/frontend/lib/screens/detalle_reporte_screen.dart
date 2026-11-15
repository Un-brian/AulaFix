// detalle_reporte_screen.dart
// -----------------------------------------------------------
// Muestra el detalle de un reporte: foto, área, descripción,
// fecha y estado. Incluye botones para ver e imprimir el PDF.
// Recibe solo el ID y consulta los datos actualizados al backend.
// -----------------------------------------------------------

import 'package:flutter/material.dart';

import '../models/reporte.dart';
import '../services/api_service.dart';
import '../widgets/estado_chip.dart';
import 'pdf_screen.dart';

class DetalleReporteScreen extends StatefulWidget {
  final int reporteId;

  const DetalleReporteScreen({super.key, required this.reporteId});

  @override
  State<DetalleReporteScreen> createState() => _DetalleReporteScreenState();
}

class _DetalleReporteScreenState extends State<DetalleReporteScreen> {
  Reporte? _reporte;
  bool _cargando = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _cargarDetalle();
  }

  // Pide el reporte al backend (GET /reportes/<id>)
  Future<void> _cargarDetalle() async {
    setState(() {
      _cargando = true;
      _error = null;
    });
    try {
      final reporte = await ApiService.obtenerReporte(widget.reporteId);
      setState(() => _reporte = reporte);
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Reporte #${widget.reporteId}')),
      body: _construirContenido(),
    );
  }

  Widget _construirContenido() {
    if (_cargando) {
      return const Center(child: CircularProgressIndicator());
    }

    final reporte = _reporte;
    if (_error != null || reporte == null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, size: 64, color: Colors.red),
            const SizedBox(height: 8),
            Text(_error ?? 'No se encontró el reporte'),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: _cargarDetalle,
              icon: const Icon(Icons.refresh),
              label: const Text('Reintentar'),
            ),
          ],
        ),
      );
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Foto del reporte
        ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Image.network(
            reporte.urlImagen,
            height: 260,
            fit: BoxFit.cover,
            // Indicador mientras carga la imagen
            loadingBuilder: (context, child, progreso) {
              if (progreso == null) return child;
              return const SizedBox(
                height: 260,
                child: Center(child: CircularProgressIndicator()),
              );
            },
            // Si la imagen no carga, mostramos un ícono
            errorBuilder: (context, error, stackTrace) => Container(
              height: 260,
              color: Colors.grey.shade300,
              child: const Icon(Icons.broken_image, size: 64),
            ),
          ),
        ),
        const SizedBox(height: 16),

        // Estado
        Row(
          children: [
            const Text('Estado: ', style: TextStyle(fontSize: 16)),
            EstadoChip(estado: reporte.estado),
          ],
        ),
        const SizedBox(height: 8),

        // Datos
        Card(
          child: Column(
            children: [
              ListTile(
                leading: const Icon(Icons.place),
                title: const Text('Área'),
                subtitle: Text(reporte.area),
              ),
              ListTile(
                leading: const Icon(Icons.description),
                title: const Text('Descripción'),
                subtitle: Text(reporte.descripcion),
              ),
              ListTile(
                leading: const Icon(Icons.calendar_today),
                title: const Text('Fecha'),
                subtitle: Text(reporte.fechaFormateada),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Botones del PDF
        FilledButton.icon(
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => PdfScreen(reporteId: reporte.id)),
          ),
          icon: const Icon(Icons.picture_as_pdf),
          label: const Text('Ver PDF'),
        ),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed: () => imprimirReportePdf(context, reporte.id),
          icon: const Icon(Icons.print),
          label: const Text('Imprimir PDF'),
        ),
      ],
    );
  }
}
