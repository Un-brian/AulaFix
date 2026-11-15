// pdf_screen.dart
// -----------------------------------------------------------
// Pantalla que descarga el PDF de un reporte desde Flask y lo
// muestra con el widget PdfPreview del paquete "printing".
// PdfPreview ya trae botones para IMPRIMIR y COMPARTIR.
//
// También incluye la función imprimirReportePdf(), que abre
// directamente el diálogo de impresión de Android.
// -----------------------------------------------------------

import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:printing/printing.dart';

import '../services/api_service.dart';

class PdfScreen extends StatefulWidget {
  final int reporteId;

  const PdfScreen({super.key, required this.reporteId});

  @override
  State<PdfScreen> createState() => _PdfScreenState();
}

class _PdfScreenState extends State<PdfScreen> {
  Uint8List? _bytesPdf; // Contenido del PDF descargado
  bool _cargando = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _descargarPdf();
  }

  // Descarga el PDF del backend
  Future<void> _descargarPdf() async {
    setState(() {
      _cargando = true;
      _error = null;
    });
    try {
      final bytes = await ApiService.descargarPdf(widget.reporteId);
      setState(() => _bytesPdf = bytes);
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
    Widget contenido;

    if (_cargando) {
      contenido = const Center(child: CircularProgressIndicator());
    } else if (_error != null || _bytesPdf == null) {
      contenido = Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, size: 64, color: Colors.red),
            const SizedBox(height: 8),
            Text(_error ?? 'No se pudo cargar el PDF'),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: _descargarPdf,
              icon: const Icon(Icons.refresh),
              label: const Text('Reintentar'),
            ),
          ],
        ),
      );
    } else {
      // PdfPreview muestra el PDF y agrega botones de imprimir / compartir
      contenido = PdfPreview(
        build: (formato) async => _bytesPdf!,
        pdfFileName: 'reporte_${widget.reporteId}.pdf',
        canChangePageFormat: false,
        canChangeOrientation: false,
        canDebug: false,
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text('PDF del reporte #${widget.reporteId}')),
      body: contenido,
    );
  }
}

// Descarga el PDF y abre el diálogo de impresión del sistema.
// Se puede llamar desde cualquier pantalla (admin o detalle).
Future<void> imprimirReportePdf(BuildContext context, int reporteId) async {
  final messenger = ScaffoldMessenger.of(context);
  messenger.showSnackBar(
    const SnackBar(content: Text('Preparando PDF para imprimir...')),
  );
  try {
    final bytes = await ApiService.descargarPdf(reporteId);
    await Printing.layoutPdf(
      name: 'reporte_$reporteId.pdf',
      onLayout: (formato) async => bytes,
    );
  } catch (e) {
    messenger.showSnackBar(
      SnackBar(
        content: Text(e.toString().replaceFirst('Exception: ', '')),
        backgroundColor: Colors.red,
      ),
    );
  }
}

