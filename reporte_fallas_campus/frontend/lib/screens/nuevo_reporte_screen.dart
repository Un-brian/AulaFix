// nuevo_reporte_screen.dart
// -----------------------------------------------------------
// Formulario para crear un reporte:
//   1. Elegir el área (lista desplegable).
//   2. Escribir una descripción corta.
//   3. Tomar una foto con la cámara (image_picker).
//   4. Enviar al backend (multipart/form-data).
// Valida que todo esté completo antes de enviar.
// -----------------------------------------------------------

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../models/reporte.dart';
import '../services/api_service.dart';
import '../services/historial_local_service.dart';

class NuevoReporteScreen extends StatefulWidget {
  const NuevoReporteScreen({super.key});

  @override
  State<NuevoReporteScreen> createState() => _NuevoReporteScreenState();
}

class _NuevoReporteScreenState extends State<NuevoReporteScreen> {
  // Llave para validar el formulario
  final _formKey = GlobalKey<FormState>();
  // Controlador del campo de descripción
  final _descripcionController = TextEditingController();
  // Objeto para usar la cámara
  final _picker = ImagePicker();

  String? _areaSeleccionada;
  File? _foto;
  bool _enviando = false;

  @override
  void dispose() {
    _descripcionController.dispose();
    super.dispose();
  }

  // Muestra un mensaje en la parte inferior
  void _mostrarMensaje(String texto, {bool esError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(texto),
        backgroundColor: esError ? Colors.red : Colors.green,
      ),
    );
  }

  // Abre la cámara y guarda la foto tomada
  Future<void> _tomarFoto() async {
    try {
      final XFile? imagen = await _picker.pickImage(
        source: ImageSource.camera,
        imageQuality: 70, // Comprime la foto para que pese menos
        maxWidth: 1280, // Reduce el tamaño de la foto
      );
      if (imagen != null) {
        setState(() => _foto = File(imagen.path));
      }
    } catch (e) {
      _mostrarMensaje('No se pudo abrir la cámara: $e', esError: true);
    }
  }

  // Valida y envía el reporte al backend
  Future<void> _enviarReporte() async {
    // 1) Validar área y descripción (validators del formulario)
    final formularioValido = _formKey.currentState!.validate();
    if (!formularioValido) {
      _mostrarMensaje('Completa el área y la descripción', esError: true);
      return;
    }
    // 2) Validar que haya foto
    if (_foto == null) {
      _mostrarMensaje('Debes tomar una foto de la falla', esError: true);
      return;
    }

    // 3) Enviar
    setState(() => _enviando = true);
    try {
      final reporte = await ApiService.crearReporte(
        area: _areaSeleccionada!,
        descripcion: _descripcionController.text.trim(),
        foto: _foto!,
      );

      // Guardamos el ID en el teléfono para el historial
      await HistorialLocalService.guardarId(reporte.id);

      if (!mounted) return;
      _mostrarMensaje('Reporte #${reporte.id} enviado correctamente');
      Navigator.pop(context); // Regresa al menú
    } catch (e) {
      _mostrarMensaje(e.toString().replaceFirst('Exception: ', ''), esError: true);
    } finally {
      if (mounted) setState(() => _enviando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Nuevo reporte')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // ---------- Área ----------
            DropdownButtonFormField<String>(
              decoration: const InputDecoration(
                labelText: 'Área afectada',
                prefixIcon: Icon(Icons.place),
                border: OutlineInputBorder(),
              ),
              hint: const Text('Selecciona un área'),
              items: areasDisponibles
                  .map(
                    (area) => DropdownMenuItem(value: area, child: Text(area)),
                  )
                  .toList(),
              onChanged: _enviando
                  ? null
                  : (valor) => setState(() => _areaSeleccionada = valor),
              validator: (valor) =>
                  valor == null ? 'Selecciona el área afectada' : null,
            ),
            const SizedBox(height: 16),

            // ---------- Descripción ----------
            TextFormField(
              controller: _descripcionController,
              enabled: !_enviando,
              maxLength: 500,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Descripción de la falla',
                hintText: 'Ej. El proyector del aula 5 no enciende',
                prefixIcon: Icon(Icons.description),
                border: OutlineInputBorder(),
              ),
              validator: (valor) {
                if (valor == null || valor.trim().isEmpty) {
                  return 'Escribe una descripción';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),

            // ---------- Foto ----------
            _vistaPreviaFoto(),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: _enviando ? null : _tomarFoto,
              icon: const Icon(Icons.camera_alt),
              label: Text(_foto == null ? 'Tomar foto' : 'Tomar otra foto'),
            ),
            const SizedBox(height: 24),

            // ---------- Botón enviar ----------
            FilledButton.icon(
              onPressed: _enviando ? null : _enviarReporte,
              icon: _enviando
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.send),
              label: Text(_enviando ? 'Enviando...' : 'Enviar reporte'),
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Muestra la foto tomada o un recuadro vacío
  Widget _vistaPreviaFoto() {
    if (_foto == null) {
      return Container(
        height: 200,
        decoration: BoxDecoration(
          color: Colors.grey.shade200,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey),
        ),
        child: const Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.photo_camera, size: 48, color: Colors.grey),
            SizedBox(height: 8),
            Text('Aún no hay foto'),
          ],
        ),
      );
    }
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: Image.file(_foto!, height: 250, fit: BoxFit.cover),
    );
  }
}

