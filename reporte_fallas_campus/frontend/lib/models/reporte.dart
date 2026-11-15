// reporte.dart
// -----------------------------------------------------------
// Modelo que representa un reporte de falla.
// Convierte el JSON que manda Flask en un objeto de Dart.
// -----------------------------------------------------------

import '../config/api_config.dart';

class Reporte {
  final int id;
  final String area;
  final String descripcion;
  final String imagen; // nombre del archivo en el servidor
  final String estado;
  final DateTime fechaCreacion;

  Reporte({
    required this.id,
    required this.area,
    required this.descripcion,
    required this.imagen,
    required this.estado,
    required this.fechaCreacion,
  });

  // Crea un Reporte a partir del JSON recibido del backend
  factory Reporte.fromJson(Map<String, dynamic> json) {
    return Reporte(
      id: json['id'] as int,
      area: json['area'] as String,
      descripcion: json['descripcion'] as String,
      imagen: json['imagen'] as String,
      estado: json['estado'] as String,
      fechaCreacion: DateTime.parse(json['fecha_creacion'] as String),
    );
  }

  // URL completa para mostrar la foto con Image.network
  String get urlImagen => ApiConfig.urlImagen(imagen);

  // Fecha en formato legible: 14/11/2026 18:30
  String get fechaFormateada {
    String dosDigitos(int n) => n.toString().padLeft(2, '0');
    final f = fechaCreacion;
    return '${dosDigitos(f.day)}/${dosDigitos(f.month)}/${f.year} '
        '${dosDigitos(f.hour)}:${dosDigitos(f.minute)}';
  }
}

// Listas de valores permitidos (deben coincidir con las del backend)
const List<String> areasDisponibles = [
  'Biblioteca',
  'Laboratorio',
  'Aulas',
  'Baños',
  'Estacionamiento',
  'Pasillos',
  'Otro',
];

const List<String> estadosDisponibles = [
  'Pendiente',
  'En revisión',
  'Resuelto',
];

